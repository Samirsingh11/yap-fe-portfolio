import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

import 'package:yap/utils/logger.dart';

class LocalStorage {
  static const _id = 'LocalStorage';

  const LocalStorage._();

  static SharedPreferences? _prefs;

  static bool get isInitialized => _prefs != null;

  static Future<void> initialize({bool isNotif = false}) async {
    if (isInitialized) return;

    try {
      _prefs = await SharedPreferences.getInstance();

      if (_prefs != null && !isNotif) {
        log<LocalStorage>(
          msg: 'Initialized with ${_prefs?.getKeys().length} entries',
        );
      }
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }

  static Future<void> reload() async {
    if (!isInitialized) return;

    try {
      await _prefs?.reload();
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }

  static Future<void> write(
    String key,
    dynamic value, {
    bool logStatus = true,
    bool rethrowError = false,
  }) async {
    try {
      if (value == null) {
        await _prefs?.remove(key);
      } else {
        if (value is String) await _prefs?.setString(key, value);
        if (value is bool) await _prefs?.setBool(key, value);
        if (value is double) await _prefs?.setDouble(key, value);
        if (value is int) await _prefs?.setInt(key, value);
        if (value is List) {
          await _prefs?.setStringList(
            key,
            value
                .map((e) => e is String ? e : jsonEncode(e))
                .cast<String>()
                .toList(),
          );
        }
      }

      if (logStatus && _prefs != null) {
        log<LocalStorage>(msg: 'Added $key = $value');
      }
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
      if (rethrowError) rethrow;
    }
  }

  static T? read<T>(
    String key, {
    bool checkHive = true,
    bool logStatus = true,
  }) {
    // for backwards compatibility
    if (checkHive && HiveStorage.containsKey(key)) {
      final value = HiveStorage.read<T>(key, shouldLog: logStatus);
      HiveStorage.remove(key, logStatus: logStatus);
      write(key, value, logStatus: logStatus);
      return value;
    }

    assert(
      !['Object', 'dynamic'].contains(T.toString()),
      'T must be a primitive type. Please pass expected type, like read<String>() if you are expecting a String as output.',
    );

    final value = _prefs?.get(key);

    if (value != null &&
        value is! T &&
        (T.toString() != 'List<String>' ||
            !key.startsWith('cr_recent_search'))) {
      remove(key, logStatus: logStatus);
      return null;
    }

    T? v;

    if (value is List) {
      if (T.toString() == 'List<String>') {
        v = value
            .map((e) {
              try {
                return jsonDecode(e).toString();
              } catch (_) {
                return e;
              }
            })
            .toList()
            .cast<String>() as T;
      } else {
        v = value.map((e) {
          try {
            return jsonDecode(e);
          } catch (_) {
            return e;
          }
        }).toList() as T;
      }
    }

    v ??= value as T?;

    if (logStatus && _prefs != null) {
      log<LocalStorage>(
          msg:
              'Read $key = ${v is List ? '(List with ${v.length} entries)' : v is Map ? '(Map with ${v.length} entries)' : v}');
    }
    return v;
  }

  static bool containsKey(String key) => _prefs?.containsKey(key) ?? false;

  static Future<void> remove(
    String key, {
    bool logStatus = true,
  }) async {
    try {
      await _prefs?.remove(key);
      if (logStatus && _prefs != null) log<LocalStorage>(msg: 'Removed $key');
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }

  static Future<void> removeKeys(List<String> keys) async {
    try {
      await Future.wait(keys.map((key) async {
        await _prefs?.remove(key);
      }));
      if (_prefs != null) log<LocalStorage>(msg: 'Removed $keys');
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }

  static Future<void> clear() async {
    try {
      await _prefs?.clear();
      if (_prefs != null) log<LocalStorage>(msg: 'Cleared');
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
    }
  }
}
