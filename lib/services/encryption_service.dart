import 'dart:async';
import 'package:dio/dio.dart';
import 'package:encrypt/encrypt.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'dart:math';

class EncryptionRepoHandler with BaseRepository {
  EncryptionRepoHandler._internal();

  static EncryptionRepoHandler get instance => _instance;

  static final _instance = EncryptionRepoHandler._internal();

  Future<String> getKey() async {
    final response = await dio.get(
      '/rs',
    );
    final createTime = DateTime.fromMillisecondsSinceEpoch(
            int.parse(response.headers.value('ct')!))
        .toUtc();

    final parsedCode =
        AESEncryptor.instance._decryptCode(createTime, response.data);

    return parsedCode;
  }
}

BigInt parseBase36(String base36String) {
  return BigInt.parse(base36String, radix: 36);
}

String intToBase36(BigInt number) {
  return number.toRadixString(36);
}

class AESEncryptor {
  AESEncryptor._();

  static final AESEncryptor _instance = AESEncryptor._();

  static AESEncryptor get instance => _instance;

  static const _ivLength = 16;

  final Map<int, String> _val = {};
  final Map<int, Completer<String>> _pendingCalls = {};

  DateTime lastAppliedForFetch =
      getUtcCurrTime().add(const Duration(minutes: -10));

  static Encrypter _getEncryptor({String? secretOverride}) {
    final key = Key.fromUtf8(
      secretOverride ?? Constants.secret,
    );
    return Encrypter(AES(
      key,
    ));
  }

  int getMinutesUntilNowSinceLastMidnight(DateTime time) {
    int minutesUntilMidnight = (time.hour * 60 + time.minute);
    return minutesUntilMidnight;
  }

  int getQuad(DateTime time) {
    return (getMinutesUntilNowSinceLastMidnight(time) / Constants.quadraints)
            .floor() +
        1;
  }

  Future<void> refetchKeys() async {
    final now = getUtcCurrTime();
    await _getKey(now, hardForce: true);
  }

  Future<String> _getKey(DateTime time,
      {bool force = false, bool hardForce = false}) async {
    final quad = getQuad(time);

    String? data = _val[quad];

    final now = getUtcCurrTime();
    bool under10Seconds = false;

    if (now.difference(lastAppliedForFetch).inSeconds < 10) {
      under10Seconds = true;
    }

    if (data != null &&
        (force && under10Seconds == false || !force) &&
        !hardForce) {
      return data;
    }

    if (_pendingCalls[quad] != null) {
      return await _pendingCalls[quad]!.future;
    }

    final completer = Completer<String>();
    _pendingCalls[quad] = completer;

    try {
      final key = await EncryptionRepoHandler._instance.getKey();
      _val[quad] = key;
      lastAppliedForFetch = getUtcCurrTime();

      completer.complete(key);
      return key;
    } catch (e) {
      completer.completeError(e);
      rethrow;
    } finally {
      _pendingCalls.remove(quad);
    }
  }

  Future<String> encrypt(
    String text, {
    required DateTime time,
    String? ivOverride,
  }) async {
    final key = await _getKey(time);
    final encrypter = _getEncryptor(secretOverride: key);
    final ivString = generateRandomString(_ivLength);
    final iv = IV.fromUtf8(ivString);
    final encrypted = encrypter.encrypt(text, iv: iv);
    return '$ivString${encrypted.base64}';
  }

  Future<String> encryptText(String text, String key) async {
    final encrypter = _getEncryptor(secretOverride: key);
    final ivString = generateRandomString(_ivLength);
    final iv = IV.fromUtf8(ivString);
    final encrypted = encrypter.encrypt(text, iv: iv);
    return '$ivString${encrypted.base64}';
  }

  Future<String> decrypt(String text,
      {required DateTime time, String? ivOverride, bool retry = false}) async {
    final key = await _getKey(time, hardForce: retry);

    final encrypter = _getEncryptor(secretOverride: key);
    String decrypted;

    try {
      final ivString = text.substring(0, _ivLength);
      IV iv = IV.fromUtf8(ivString);

      text = text.substring(_ivLength);

      decrypted = encrypter.decrypt(Encrypted.from64(text), iv: iv);
    } catch (e) {
      if (retry != true) {
        await _getKey(time);
        return await decrypt(text, time: time, retry: true);
      }
      rethrow;
    }
    return decrypted;
  }

  Future<String> decryptTest(String text, String key) async {
    final encrypter = _getEncryptor(secretOverride: key);
    final ivString = text.substring(0, _ivLength);
    IV iv = IV.fromUtf8(ivString);

    text = text.substring(
      _ivLength,
    );
    final decrypted = encrypter.decrypt(Encrypted.from64(text), iv: iv);

    return decrypted;
  }

  String _decryptCode(DateTime time, String textBlock) {
    List<String> codes = [];
    const int codeLength = 4;
    const int singleCodeBlocLength = 79;
    Map<int, bool> availablePositions = {};

    for (int idx = 0;
        idx < singleCodeBlocLength * 8;
        idx += singleCodeBlocLength) {
      final singleCodeBloc =
          textBlock.substring(idx, idx + singleCodeBlocLength);

      int seed = _generateSeed(time, (idx / singleCodeBlocLength).floor());

      int randomIndex =
          (_seededRandom(seed) * (singleCodeBlocLength - codeLength)).floor();

      String extractedCode = singleCodeBloc.substring(
        randomIndex,
        randomIndex + codeLength,
      );

      codes.add(extractedCode);
    }
    final offShiftNum = BigInt.from(getOffShiftNumber(time));

    String key = '';

    BigInt mod = BigInt.from(1679616);

    for (int index = 0; index < codes.length; index++) {
      var ele = codes[index];
      final BigInt base36Val = parseBase36(ele);
      BigInt originalVal;

      if (index % 2 == 0) {
        originalVal = ((base36Val - offShiftNum + mod) % mod);
      } else {
        originalVal = ((base36Val + offShiftNum) % mod);
      }

      String newCode = intToBase36(originalVal).padLeft(4, '0');
      key += newCode;
    }
    return key;
  }

  double _seededRandom(int seed) {
    double x = sin(seed) * 10000;
    final data = x - x.floorToDouble();
    return data;
  }

  int _generateSeed(DateTime time, int idx) {
    String formattedDate = '${time.year}'
        '${time.month.toString().padLeft(2, '0')}'
        '${time.day.toString().padLeft(2, '0')}'
        '${time.hour.toString().padLeft(2, '0')}'
        '${time.minute.toString().padLeft(2, '0')}'
        '$idx';

    return int.parse(formattedDate);
  }

// export const generateOffshiftNumber = (now: Date, maxValue = 26655) => {
//   let minVal = 10000;
//   if (maxValue < minVal || maxValue > 26655) {
//     maxValue = 26655;
//   }

//   const isEvenDate = now.getDate() % 2 === 0;

//   const quadrant = getQuadrant(now.getHours());

//   const seed = `${now.getFullYear()}${(now.getMonth() + 1)
//     .toString()
//     .padStart(2, '0')}${now.getDate().toString().padStart(2, '0')}${quadrant}`;

//   function _seededRandom(seed) {
//     let x = Math.sin(seed) * 10000;
//     return x - Math.floor(x);
//   }

//   let randomValue = _seededRandom(parseInt(seed));
//   let number = Math.floor(randomValue * (maxValue - minVal)) + minVal;

//   return { number: number, now };
// };

  int getOffShiftNumber(DateTime time, {int maxValue = 26655}) {
    int minVal = 10000;

    if (maxValue < minVal || maxValue > 26655) {
      maxValue = 26655;
    }

    final quad = getQuad(time);
    final seed = '${time.year}'
        '${time.month.toString().padLeft(2, '0')}'
        '${time.day.toString().padLeft(2, '0')}'
        '$quad';

    final randomVal = _seededRandom(int.parse(seed));

    final offShift = (randomVal * (maxValue - minVal)).floor() + minVal;

    return offShift;
  }
}
