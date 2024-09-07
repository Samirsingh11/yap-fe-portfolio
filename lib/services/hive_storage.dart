import 'dart:async';
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/logger.dart';

class HiveStorage {
  static const _id = 'HiveStorage';
  const HiveStorage._();

  static const _boxName = 'yap';
  static Box? _yapBox;
  static bool isInitialized = _yapBox != null;

  static Future<void> initialize({String? boxSuffix}) async {
    try {
      await Hive.initFlutter();
      _yapBox = await Hive.openBox('${_boxName}_${boxSuffix ?? 'default'}');

      if (_yapBox != null) {
        log<HiveStorage>(msg: 'Initialized with ${_yapBox?.length} entries');
      }
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }

  static void write(
    String key,
    dynamic value, {
    bool shouldLog = true,
  }) async {
    try {
      await _yapBox?.put(
        key,
        value is List
            ? value
                .map((e) => e is String ? e : jsonEncode(e))
                .cast<String>()
                .toList()
            : value,
      );

      if (shouldLog && _yapBox != null) {
        log<HiveStorage>(msg: 'Added $key = $value');
      }
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }

  static T? read<T>(
    String key, {
    bool shouldLog = true,
  }) {
    assert(
      !['Object', 'dynamic'].contains(T.toString()),
      'T must be a primitive type. Please pass expected type, like read<String>() if you are expecting a String as output.',
    );

    final value = _yapBox?.get(key);

    if (value != null && value is! T) {
      remove(key, logStatus: shouldLog);
      return null;
    }

    T? v;

    if (value is List) {
      v = value.map((e) {
        try {
          return jsonDecode(e);
        } catch (_) {
          return e;
        }
      }).toList() as T;
    }

    v ??= value as T?;

    if (shouldLog && _yapBox != null) {
      log<HiveStorage>(
          msg:
              'Read $key = ${v is List ? '(List with ${v.length} entries)' : v is Map ? '(Map with ${v.length} entries)' : v}');
    }
    return v;
  }

  static void removeKeys(List<String> keys) async {
    try {
      await _yapBox?.deleteAll(keys);
      if (_yapBox != null) log<HiveStorage>(msg: 'Removed $keys');
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }

  static bool containsKey(String key) => _yapBox?.containsKey(key) ?? false;

  static void remove(
    String key, {
    bool logStatus = true,
  }) async {
    try {
      await _yapBox?.delete(key);

      if (logStatus && _yapBox != null) {
        log<HiveStorage>(msg: 'Removed $key');
      }
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }

  static void clear() async {
    try {
      await _yapBox?.clear();

      if (_yapBox != null) log<HiveStorage>(msg: 'Cleared');
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }
}
