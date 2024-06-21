import 'package:yap/services/local_storage.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/logger.dart';

class TokensStorage {
  const TokensStorage._();

  static const _id = 'TokensStorage';

  static const _accessTokenKey = 'accessToken';
  static const _refreshTokenKey = 'refreshToken';

  static String? _accessToken;
  static String? get accessToken => _accessToken;

  static String? _refreshToken;
  static String? get refreshToken => _refreshToken;

  static Future<void> initializeTokens() async {
    Future<void> initializeAccessToken() async {
      try {
        final encryptedToken = LocalStorage.read<List>(
          _accessTokenKey,
          checkHive: false,
          logStatus: false,
        );

        if (encryptedToken != null) {
          // _accessToken = RsaHandler.decrypt(encryptedToken.cast<String>());
          _accessToken = encryptedToken.join();

          final decoded = decodeJWT(_accessToken!);
          Globals.lastAuthenticatedUserId = decoded['userId'];
        }

        log<TokensStorage>(msg: 'Initialized access token: $_accessToken');
      } catch (e, s) {
        handleError(
          e,
          stackTrace: s,
          id: _id,
          showSnackBar: false,
        );
      }
    }

    Future<void> initializeRefreshToken() async {
      try {
        final encryptedToken = LocalStorage.read<List>(
          _refreshTokenKey,
          checkHive: false,
          logStatus: false,
        );

        if (encryptedToken != null) {
          // TODO: decrypt token
          // _refreshToken = RsaHandler.decrypt(encryptedToken.cast<String>());
          _refreshToken = encryptedToken.join();
        }

        log<TokensStorage>(msg: 'Initialized refresh token: $_refreshToken');
      } catch (e, s) {
        handleError(
          e,
          stackTrace: s,
          id: _id,
          showSnackBar: false,
        );
      }
    }

    await Future.wait([
      initializeAccessToken(),
      initializeRefreshToken(),
    ]);
  }

  static Future<void> setAccessToken(String? newAccessToken) async {
    if (newAccessToken?.startsWith('\$argon') ?? false) {
      return;
    }

    if (accessToken == newAccessToken) return;

    try {
      await LocalStorage.write(
        _accessTokenKey,
        // RsaHandler.encrypt(newAccessToken!),
        [newAccessToken!],
        logStatus: false,
      );
    } catch (e, s) {
      handleError(
        e,
        stackTrace: s,
        id: _id,
        showSnackBar: false,
      );
    }

    _accessToken = newAccessToken;
    log<TokensStorage>(msg: 'Updated access token: $newAccessToken');
  }

  /// Similar to [setAccessToken]
  static Future<void> setRefreshToken(String? newRefreshToken) async {
    if (newRefreshToken?.startsWith('\$argon') ?? false) {
      return;
    }

    if (refreshToken == newRefreshToken) return;

    try {
      await LocalStorage.write(
        _refreshTokenKey,
        // RsaHandler.encrypt(newRefreshToken!),
        [newRefreshToken!],
        logStatus: false,
      );
    } catch (e, s) {
      handleError(
        e,
        stackTrace: s,
        id: _id,
        showSnackBar: false,
      );
    }

    _refreshToken = newRefreshToken;
    log<TokensStorage>(msg: 'Updated refresh token: $newRefreshToken');
  }

  /// Internally calls both [setAccessToken] and [setRefreshToken] methods
  static Future<void> setTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      setAccessToken(accessToken),
      setRefreshToken(refreshToken),
    ]);
  }

  /// Deletes the access and refresh tokens from the local storage
  static Future<void> deleteTokens() async {
    Future<void> deleteAccessToken() async {
      try {
        await LocalStorage.remove(
          _accessTokenKey,
          logStatus: false,
        );
      } catch (e, s) {
        handleError(
          e,
          stackTrace: s,
          id: _id,
          showSnackBar: false,
        );
      }

      _accessToken = null;
      log<TokensStorage>(msg: 'Deleted access token!');
    }

    Future<void> deleteRefreshToken() async {
      try {
        await LocalStorage.remove(
          _refreshTokenKey,
          logStatus: false,
        );
      } catch (e, s) {
        handleError(
          e,
          stackTrace: s,
          id: _id,
          showSnackBar: false,
        );
      }

      _refreshToken = null;
      log<TokensStorage>(msg: 'Deleted refresh token!');
    }

    await Future.wait([
      deleteAccessToken(),
      deleteRefreshToken(),
    ]);
  }
}
