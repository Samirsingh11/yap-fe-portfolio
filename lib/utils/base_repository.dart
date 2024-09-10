import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/splash/view/maintenance_screen.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/services/encryption_service.dart';
import 'package:yap/services/token_storage.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/logger.dart';
import 'package:yap/widgets/custom_snack_bar.dart';

extension BoolParsing on String {
  bool parseBool() {
    if (this.toLowerCase() == 'true') {
      return true;
    } else if (this.toLowerCase() == 'false') {
      return false;
    }

    return false;
  }
}

class CustomDioOptions extends Options {
  static const _defaultShowErrorSnackBar = true;
  static const _showErrorSnackBarKey = 'showErrorSnackBar';

  static const _defaultFromBg = false;
  static const _fromBgKey = 'fromBg';

  static const _defaultAllowMultipleCallsKey = true;
  static const _allowMultipleCallsKey = 'allowMultipleCalls';

  static const _defaultUpdateCancelTokensKey = true;
  static const _updateCancelTokensKey = 'updateCancelTokens';

  static const _defaultRequiresAuthKey = true;
  static const _requiresAuthKey = 'requiresAuth';

  static bool getShowErrorSnackBarValue(Map<String, dynamic>? extra) =>
      extra?[_showErrorSnackBarKey] ?? _defaultShowErrorSnackBar;

  static bool getFromBg(Map<String, dynamic>? extra) =>
      extra?[_fromBgKey] ?? _defaultFromBg;

  static bool getAllowMultipleCallsValue(Map<String, dynamic>? extra) =>
      extra?[_allowMultipleCallsKey] ?? _defaultAllowMultipleCallsKey;

  static bool getUpdateCancelTokensValue(Map<String, dynamic>? extra) =>
      extra?[_updateCancelTokensKey] ?? _defaultUpdateCancelTokensKey;

  static bool getRequiresAuthValue(Map<String, dynamic>? extra) =>
      extra?[_requiresAuthKey] ?? _defaultRequiresAuthKey;

  CustomDioOptions(
      {bool showErrorSnackBar = _defaultShowErrorSnackBar,
      bool allowMultipleCalls = _defaultAllowMultipleCallsKey,
      bool updateCancelTokens = _defaultUpdateCancelTokensKey,
      bool requiresAuth = _defaultRequiresAuthKey,
      bool fromBg = _defaultFromBg})
      : super(
          extra: {
            _showErrorSnackBarKey: showErrorSnackBar,
            _allowMultipleCallsKey: allowMultipleCalls,
            _updateCancelTokensKey: updateCancelTokens,
            _requiresAuthKey: requiresAuth,
            _fromBgKey: fromBg,
          },
        );
}

/// Logger for logging requests in debug mode
final _apiLogger = kDebugMode
    ? PrettyDioLogger(
        requestHeader: false,
        requestBody: Constants.isDevApp,
        responseBody: Constants.isDevApp,
        logPrint: (obj) => log(
          id: 'DioLogger',
          msg: obj,
          logMsgToCrashReportTool: false,
        ),
      )
    : null;

String _getCancelTokenKey(RequestOptions options) =>
    '${options.method}_${options.uri}';

// holds session calls before app goes in background
final _currentlyActiveCallsBeforeBackground = <String>[];

final _cancelTokens = <String, CancelToken>{};

void _handleCancelledCall(DioException err, ErrorInterceptorHandler handler) {
  final customError = DioException(
    requestOptions: err.requestOptions,
    response: Response(
      data: {
        if (err.response?.data is Map) ...?err.response?.data,
        'message': '',
      },
      requestOptions: err.requestOptions,
    ),
    type: DioExceptionType.badResponse,
  );

  return handler.reject(customError);
}

final _interceptors = <Interceptor>[
  EncryptionInterceptor(),
  InterceptorsWrapper(
    onRequest: (options, handler) {
      options.headers['platformUnqid'] = Globals.deviceId;
      options.headers['ngrok-skip-browser-warning'] = '1';
      options.headers['appV'] = Globals.appVersion?.toString();
      options.headers['os'] = Platform.operatingSystem;

      if (!CustomDioOptions.getUpdateCancelTokensValue(options.extra)) {
        return handler.next(options);
      }

      final shouldAllowMultipleCalls =
          CustomDioOptions.getAllowMultipleCallsValue(options.extra);

      final cancelTokenKey = _getCancelTokenKey(options);

      if (_cancelTokens[cancelTokenKey] != null && !shouldAllowMultipleCalls) {
        _cancelTokens[cancelTokenKey]!.cancel();
        _cancelTokens.remove(cancelTokenKey);

        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
          ),
        );
      } else {
        final cancelToken = CancelToken();
        _cancelTokens[cancelTokenKey] = cancelToken;
        options.cancelToken = cancelToken;
        handler.next(options);
      }
    },
    onResponse: (response, handler) {
      if (!CustomDioOptions.getUpdateCancelTokensValue(
          response.requestOptions.extra)) {
        return handler.next(response);
      }

      final cancelTokenKey = _getCancelTokenKey(response.requestOptions);
      _cancelTokens.remove(cancelTokenKey);
      handler.next(response);
    },
    onError: (err, handler) {
      if (!CustomDioOptions.getUpdateCancelTokensValue(
          err.requestOptions.extra)) {
        return handler.next(err);
      }

      final cancelTokenKey = _getCancelTokenKey(err.requestOptions);
      _cancelTokens.remove(cancelTokenKey);
      handler.next(err);
    },
  ),
  InterceptorsWrapper(
    onError: (err, handler) {
      if (err.type == DioExceptionType.cancel) {
        return _handleCancelledCall(err, handler);
      } else {
        return handler.next(err);
      }
    },
  ),
  _AuthInterceptor(),
  _RetryInterceptor(),
  InterceptorsWrapper(
    onResponse: (options, handler) {
      final responseHeaders = options.headers;

      final snackBarDuration = responseHeaders.value('snack_bar_time_milis');
      final snackBarMilis =
          snackBarDuration == null ? null : int.tryParse(snackBarDuration);

      final successMsg = responseHeaders.value('success_message');
      if (successMsg != null) {
        showSuccessSnackBar(successMsg, showDuration: snackBarMilis);
      }

      final errorMsg = responseHeaders.value('error_message');
      if (errorMsg != null) {
        showErrorSnackBar(errorMsg, showDuration: snackBarMilis);
      }

      // final msgScreen = responseHeaders.value('message_screen_data');
      // if (msgScreen != null) {
      //   final json = jsonDecode(msgScreen);
      //   final msgData = MessageData.fromJson(json['data']);
      //
      //   final showCount = json['show_count'];
      //   final minHrsCount = json['min_hrs_count'];
      //   String? slickUserId = json['slick_user_id'];
      //
      //   if (slickUserId == null && AppsSwitcherIcon.isOnDiscovery) {
      //     final authBloc = BlocProvider.of<AuthBloc>(Globals.getContext());
      //     final currUser = (authBloc.state is AuthAuthenticated)
      //         ? (authBloc.state as AuthAuthenticated).user
      //         : null;
      //
      //     slickUserId = currUser?.discoveryUserDetails?.userId;
      //   }
      //
      //   CommonPageHandler.handleMessage(
      //     Globals.getContext(),
      //     message: msgData,
      //     slickUserId: slickUserId,
      //     lastSeenTimeKey: 'header_banner_msg_last_time',
      //     showCountLocalKey: 'header_banner_msg_show_count',
      //     showCount: showCount,
      //     minHrsCount: minHrsCount,
      //   );
      // }

      final shouldReInitConstants =
          responseHeaders.value('re_do_app') == 'true';
      if (shouldReInitConstants) {
        // TODO: re-init constants
        // initConstantsAndRestartApp(
        //   Globals.getContext(),
        //   fetchUserAgain: true,
        // );

        Globals.navigatorKey.currentState!.pushNamedAndRemoveUntil(
          SplashScreen.id,
          (route) => false,
        );
      }

      handler.next(options);
    },
    onError: (error, handler) {
      if (error.response == null) return handler.next(error);

      final responseHeaders = error.response!.headers;

      final shouldReInitConstants =
          responseHeaders.value('restart_app') == 'true';

      if (shouldReInitConstants) {
        // TODO: re-init constants
        // initConstantsAndRestartApp(
        //   Globals.getContext(),
        //   fetchUserAgain: true,
        // );
      }

      handler.next(error);
    },
  ),
  if (_apiLogger != null) _apiLogger!,
];

mixin BaseRepository {
  static final Dio _dio = BaseRepository._getDioInstance();

  static Dio _getDioInstance({bool handleSslCertificate = true}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: Constants.apiBaseUrl,
        headers: {'Content-Type': 'application/json'},
        connectTimeout:
            Constants.isDevApp ? null : Constants.defaultDioConnectTimeout,
        sendTimeout:
            Constants.isDevApp ? null : Constants.defaultDioSendTimeout,
        receiveTimeout:
            Constants.isDevApp ? null : Constants.defaultDioReceiveTimeout,
      ),
    )..interceptors.addAll(_interceptors);

    return dio;
  }

  static void updateDio({
    Duration? sendTimeout,
    Duration? receiveTimeout,
  }) {
    if (sendTimeout != null) _dio.options.sendTimeout = sendTimeout;
    if (receiveTimeout != null) _dio.options.receiveTimeout = receiveTimeout;
  }

  /// listens to server sent events (SSE)
  static Stream<String> listenToSseEvents({
    required String baseUrl,
  }) async* {
    final res = await _dio.get<ResponseBody>(
      baseUrl,
      options: Options(
        headers: {
          'Accept': 'text/event-stream',
          'Cache-Control': 'no-cache',
        },
        responseType: ResponseType.stream,
      ),
    );

    final unit8Transformer =
        StreamTransformer<Uint8List, List<int>>.fromHandlers(
      handleData: (data, sink) => sink.add(List<int>.from(data)),
    );

    yield* res.data!.stream
        .transform(unit8Transformer)
        .transform(const Utf8Decoder());
  }

  static Future<void> healthCheck() => _dio.get(Constants.apiHealthCheckPath);

  static Future<void> appInstall(String key) => _dio.post(
        Constants.appInstallPath,
        data: {'key': key},
      );

  static void cancelAllCalls() {
    log<BaseRepository>(
      msg: 'Cancelling all API calls...${_cancelTokens.length} calls found!',
    );

    if (_cancelTokens.isEmpty) return;

    for (final cancelToken in _cancelTokens.values) {
      cancelToken.cancel();
    }

    log<BaseRepository>(msg: 'Cancelled ${_cancelTokens.length} API calls!');
    _cancelTokens.clear();
  }

  static void updateActiveCallsInCurrentSession() =>
      _currentlyActiveCallsBeforeBackground.addAll(_cancelTokens.keys);

  static bool hasLastSessionCall(String apiPath) =>
      _currentlyActiveCallsBeforeBackground.contains(apiPath);

  static bool clearLastSessionCall(String apiPath) =>
      _currentlyActiveCallsBeforeBackground.remove(apiPath);

  static Duration get dioConnectTimeout =>
      _dio.options.connectTimeout ?? Constants.defaultDioConnectTimeout;

  static Duration get dioReceiveTimeout =>
      _dio.options.receiveTimeout ?? Constants.defaultDioReceiveTimeout;

  @protected
  Dio get dio => _dio;

  @protected
  Dio getRetryDio(String apiPath) {
    return createDio(
      Constants.apiBaseUrl,
      handleSslCertificate: apiPath != '/app/constants',
    )..interceptors.removeWhere((e) => e is _RetryInterceptor);
  }

  @protected
  Dio createDio(
    String baseUrl, {
    Dio? baseDio,
    bool addInterceptors = true,
    bool handleSslCertificate = true,
  }) {
    baseDio ??= dio;

    final newDio = Dio(
      baseDio.options.copyWith(baseUrl: baseUrl),
    );

    if (addInterceptors) {
      newDio.interceptors.addAll(_interceptors);
    } else {
      // add logger only
      if (_apiLogger != null) newDio.interceptors.add(_apiLogger!);
    }

    return newDio;
  }
}

Future<Response> _retryRequest(
  Dio retryDio, {
  required RequestOptions requestOptions,
  int retryCount = 1,
}) async {
  return await retryDio.request(
    requestOptions.path,
    cancelToken: requestOptions.cancelToken,
    data: requestOptions.data,
    onReceiveProgress: requestOptions.onReceiveProgress,
    onSendProgress: requestOptions.onSendProgress,
    queryParameters: requestOptions.queryParameters,
    options: Options(
      method: requestOptions.method,
      sendTimeout: requestOptions.sendTimeout,
      responseType: requestOptions.responseType,
      responseDecoder: requestOptions.responseDecoder,
      requestEncoder: requestOptions.requestEncoder,
      receiveTimeout: requestOptions.receiveTimeout,
      receiveDataWhenStatusError: requestOptions.receiveDataWhenStatusError,
      maxRedirects: requestOptions.maxRedirects,
      listFormat: requestOptions.listFormat,
      followRedirects: requestOptions.followRedirects,
      extra: requestOptions.extra,
      contentType: requestOptions.contentType,
      headers: {
        '__retry_count__': retryCount.toString(),
        ...requestOptions.headers,
      },
      validateStatus: requestOptions.validateStatus,
    ),
  );
}

class EncryptionInterceptor extends Interceptor with BaseRepository {
  EncryptionInterceptor();

  final List<String> exemptRoutes = ['/rs'];

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    if (exemptRoutes.contains(options.path) ||
        options.baseUrl != Constants.apiBaseUrl) {
      return handler.next(options);
    }
    if (options.data != null && options.data is Map<String, dynamic>) {
      try {
        final time = getUtcCurrTime();
        final encryptedData = await AESEncryptor.instance
            .encrypt(jsonEncode(options.data), time: time);
        options.data = {'encryptedData': encryptedData};

        options.headers['st'] = time.toIso8601String();
      } catch (e) {
        rethrow;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
      Response response, ResponseInterceptorHandler handler) async {
    if (exemptRoutes.contains(response.requestOptions.path) ||
        response.requestOptions.baseUrl != Constants.apiBaseUrl) {
      return handler.next(response);
    }
    if (response.data != null && response.data is Map<String, dynamic>) {
      final createTime = response.headers.value('ct');
      try {
        final decryptedData = await AESEncryptor.instance.decrypt(
            response.data['encryptedData'],
            time: DateTime.fromMillisecondsSinceEpoch(int.parse(createTime!)));
        response.data = jsonDecode(decryptedData);
      } catch (e) {
        rethrow;
      }
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    if (exemptRoutes.contains(err.requestOptions.path) ||
        err.requestOptions.baseUrl != Constants.apiBaseUrl) {
      return handler.next(err);
    }

    if (err.response != null &&
        (err.response!.headers.value('rs') == 'true' ||
            err.response!.headers.value('rs') == true)) {
      await AESEncryptor.instance.refetchKeys();
      return handler.resolve(
        await _retryRequest(
          getRetryDio(err.requestOptions.path),
          requestOptions: err.requestOptions,
        ),
      );
    }

    if (err.response?.data != null &&
        err.response!.data is Map<String, dynamic>) {
      final createTime = err.response!.headers.value('ct');
      try {
        final decryptedData = await AESEncryptor.instance.decrypt(
            err.response!.data['encryptedData'],
            time: DateTime.fromMillisecondsSinceEpoch(int.parse(createTime!)));
        err.response!.data = jsonDecode(decryptedData);
      } catch (e) {
        rethrow;
      }
    }
    handler.next(err);
  }
}

class _AuthInterceptor extends Interceptor with BaseRepository {
  static const _unauthorizedStatusCodes = [401, 403];

  static const _accessTokenMessages = {
    401: [
      'Unauthorized',
    ],
    403: [
      'Your account has been banned. Email us at contact@example.invalid if any concerns.',
      'You have deactivated your account. Please login to activate it.',
      'You are logged out.',
    ],
  };

  static const _refreshTokenMessages = {
    401: [
      'Cannot find this authenticated user.',
      'Access Denied.',
      'Unauthorized',
    ],
    403: [],
  };

  static const _refreshTokenPath = '/auth/refresh';

  static Future<Response>? _refreshTokenFuture;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (TokensStorage.accessToken != null) {
      final requiresAuth = CustomDioOptions.getRequiresAuthValue(options.extra);

      if (requiresAuth) {
        options.headers.putIfAbsent(
          'Authorization',
          () => 'Bearer ${TokensStorage.accessToken}',
        );
      }
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    String? accessToken;
    String? refreshToken;
    bool? afrd;
    bool? ari;
    bool? ara;

    String? afrdStr = response.headers.value('afrd_do');
    if (afrdStr != null) {
      Globals.redDotInboxBloc.add(
          RedDotInboxEventUpdate(addFriendScreenRedDot: afrdStr.parseBool()));
    }

    String? ariStr = response.headers.value('air_do');
    if (ariStr != null) {
      BlocCache.getBloc<InboxActivityBloc>()
          .add(const InboxActivityInitialize());
    }

    String? araStr = response.headers.value('ara_do');
    if (araStr != null) {
      BlocCache.getBloc<InboxNotificationBloc>()
          .add(const InboxNotificationInitialize());
    }

    // check header for access token
    accessToken = response.headers.value('x-at');
    if (accessToken == null && response.data is Map) {
      accessToken = response.data['access_token'];
    }

    // check header for refresh token
    refreshToken = response.headers.value('x-rt');
    if (refreshToken == null && response.data is Map) {
      refreshToken = response.data['refresh_token'];
    }

    if (accessToken != null && refreshToken != null) {
      await TokensStorage.setTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    } else if (accessToken != null) {
      await TokensStorage.setAccessToken(accessToken);
    } else if (refreshToken != null) {
      await TokensStorage.setRefreshToken(refreshToken);
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final errorMsg = getErrorMessage(err).errorMessage;

    bool isConstantsInitialized = false;

    try {
      Constants.lateInitCheckMsgConditionForUnauthorizedStatusCode;
      isConstantsInitialized = true;
    } catch (_) {}

    if (_unauthorizedStatusCodes.contains(err.response?.statusCode) &&
        (isConstantsInitialized &&
                Constants.lateInitCheckMsgConditionForUnauthorizedStatusCode
            ? _accessTokenMessages[err.response?.statusCode]!.contains(errorMsg)
            : true)) {
      // should have refresh token locally
      if (TokensStorage.refreshToken != null &&
          err.requestOptions.path != _refreshTokenPath) {
        log<_AuthInterceptor>(
          msg:
              'Unauthorized, Updating tokens! (${err.requestOptions.path})[${err.response?.statusCode}]',
        );

        final dio = createDio(Constants.apiBaseUrl);
        dio.interceptors.removeWhere((e) => e is _AuthInterceptor);

        try {
          _refreshTokenFuture ??= dio.post(
            _refreshTokenPath,
            options: Options(
              headers: {
                'Authorization': 'Bearer ${TokensStorage.refreshToken}',
              },
              extra: CustomDioOptions(updateCancelTokens: false).extra,
            ),
          );

          final tokenRes = await _refreshTokenFuture!;

          _refreshTokenFuture = null;

          final accessToken = tokenRes.data['access_token'];
          final refreshToken = tokenRes.data['refresh_token'];

          if (accessToken != null && refreshToken != null) {
            await TokensStorage.setTokens(
              accessToken: accessToken,
              refreshToken: refreshToken,
            );

            return handler.resolve(
              await _retryRequest(
                getRetryDio(err.requestOptions.path),
                requestOptions: err.requestOptions.copyWith(headers: {
                  'Authorization': 'Bearer $accessToken',
                }),
              ),
            );
          }
        } catch (e, s) {
          _refreshTokenFuture = null;

          if (e is DioException) {
            final refreshErrorMessage = getErrorMessage(e).errorMessage;

            if (!(_unauthorizedStatusCodes.contains(e.response?.statusCode) &&
                (isConstantsInitialized &&
                        Constants
                            .lateInitCheckMsgConditionForUnauthorizedStatusCode
                    ? _refreshTokenMessages[e.response?.statusCode]!
                        .contains(refreshErrorMessage)
                    : true))) {
              log<_AuthInterceptor>(
                msg: 'Error while refreshing token: "$refreshErrorMessage"',
                error: e,
                stackTrace: s,
              );

              return handler.next(e);
            }
          }
        }

        _refreshTokenFuture = null;
      }

      if (Globals.getContext() != null) {
        BlocProvider.of<AuthBloc>(
          // ignore: use_build_context_synchronously
          Globals.getContext()!,
          listen: false,
        ).add(AuthLogout());
      }

      final loggedOutErrMsg = Constants.logoutErrorMessage;
      final customError = DioException(
        requestOptions: err.requestOptions,
        response: Response(
          data: {
            if (err.response?.data is Map) ...?err.response?.data,
            'message': loggedOutErrMsg,
          },
          requestOptions: err.requestOptions,
        ),
        type: DioExceptionType.badResponse,
      );

      showErrorSnackBar(loggedOutErrMsg);

      Globals.navigatorKey.currentState!.pushNamedAndRemoveUntil(
          SplashScreen.id, (route) => false,
          arguments: {'hardLogout': true});

      final cancelTokenKey = _getCancelTokenKey(err.requestOptions);
      _cancelTokens.remove(cancelTokenKey);

      // TODO: logout
      // ignore: use_build_context_synchronously
      // logoutCommands(Globals.getContext());
      return super.onError(customError, handler);
    }

    super.onError(err, handler);
  }
}

class _RetryInterceptor extends Interceptor with BaseRepository {
  static Future<void>? _certificateUpdateFuture;

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) async {
    final statusCode = error.response?.statusCode;

    final err = error.error;
    final isCertificateError = error.requestOptions.path != '/app/constants' &&
        err is HandshakeException &&
        err.osError?.message != null &&
        err.osError!.message.contains('CERTIFICATE_VERIFY_FAILED');

    final isInternetError = !isCertificateError &&
        (getIsNoInternetError(error.error) ||
            error.type == DioExceptionType.connectionTimeout);

    if (!isInternetError &&
        !isCertificateError &&
        (error.type != DioExceptionType.badResponse || statusCode == null)) {
      handleError(
        error,
        stackTrace: error.stackTrace,
        apiPath: error.requestOptions.path,
        id: 'BaseRepository',
        showSnackBar: CustomDioOptions.getShowErrorSnackBarValue(
          error.requestOptions.extra,
        ),
      );

      return handler.next(error);
    }

    // retry request
    int numberOfRetries = 0;
    List<Duration> retryDelays = [];

    if (isInternetError || (statusCode != null && statusCode > 500)) {
      numberOfRetries = 3;
      retryDelays = const [
        Duration.zero,
        Duration(seconds: 1),
        Duration(seconds: 2),
      ];
    } else if (isCertificateError) {
      // TODO: re-init constants service
      // _certificateUpdateFuture ??= ConstantsService.initialize(
      //   Globals.getContext(),
      //   showErrorSnackBar: false,
      // );

      try {
        await _certificateUpdateFuture!;

        numberOfRetries = 1;
        retryDelays = const [Duration.zero];
      } catch (_) {}

      _certificateUpdateFuture = null;
    }

    if (numberOfRetries == 0) {
      handleError(
        error,
        stackTrace: error.stackTrace,
        apiPath: error.requestOptions.path,
        id: 'BaseRepository',
        showSnackBar: CustomDioOptions.getShowErrorSnackBarValue(
          error.requestOptions.extra,
        ),
      );

      return handler.next(error);
    }

    log<_RetryInterceptor>(
      msg:
          'API call "${error.requestOptions.path}" failed with error: "${error.message}" and type "${error.type}(${error.response?.statusCode})',
    );

    int currRetryCount = 0;

    while (currRetryCount < numberOfRetries) {
      final delay = retryDelays[currRetryCount];

      currRetryCount++;

      final isLastRetry = currRetryCount == numberOfRetries;

      log<_RetryInterceptor>(
        msg:
            'Retrying request "${error.requestOptions.path}" in ${delay.inSeconds} second(s)...',
      );

      await Future.delayed(delay);

      try {
        final res = await _retryRequest(
          getRetryDio(error.requestOptions.path),
          requestOptions: error.requestOptions,
          retryCount: currRetryCount,
        );

        log<_RetryInterceptor>(
          msg:
              'Resolved request "${error.requestOptions.path}" after $currRetryCount retries!',
        );

        return handler.resolve(res);
      } catch (e, s) {
        if (e is! DioException) {
          return _handleCancelledCall(
            DioException(requestOptions: RequestOptions(path: '')),
            handler,
          );
        }

        error = e;

        if (isLastRetry) {
          log<_RetryInterceptor>(
            msg:
                'Failed to resolve request "${error.requestOptions.path}" in $numberOfRetries retries. Throwing error!',
            error: e,
            stackTrace: s,
          );

          handleError(
            error,
            stackTrace: error.stackTrace,
            apiPath: error.requestOptions.path,
            id: 'BaseRepository',
            showSnackBar: CustomDioOptions.getShowErrorSnackBarValue(
              error.requestOptions.extra,
            ),
          );

          final statusCode = error.response?.statusCode;

          if (statusCode != null && statusCode > 500) {
            if (error.requestOptions.path != Constants.apiHealthCheckPath) {
              BaseRepository.cancelAllCalls();

              Globals.navigatorKey.currentState?.pushNamedAndRemoveUntil(
                MaintenanceScreen.id,
                (route) => false,
              );

              error = DioException(
                requestOptions: error.requestOptions,
                response: Response(
                  data: {
                    if (error.response?.data is Map) ...?error.response?.data,
                    'message': '',
                  },
                  requestOptions: error.requestOptions,
                ),
                type: DioExceptionType.badResponse,
              );
            }

            return handler.next(error);
          } else {
            log<_RetryInterceptor>(
              msg:
                  'Error while retrying request "${error.requestOptions.path}" in $currRetryCount retries!',
            );
          }
        }
      }
    }
  }
}
