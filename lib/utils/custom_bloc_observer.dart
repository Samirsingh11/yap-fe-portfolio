import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/logger.dart';
import 'package:yap/widgets/custom_snack_bar.dart';

bool getIsNoInternetError(Object? error) =>
    error is SocketException ||
    error is HttpException ||
    error is HandshakeException;

({
  String? errorMessage,
  bool logErrorToCrashReportTool,
}) getErrorMessage(
  dynamic error, {
  String? suffix,
}) {
  String? errorMessage;

  bool isEmptyErrMsgFromApi = false;
  bool logErrorToCrashReportTool = true;

  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        logErrorToCrashReportTool =
            error.type == DioExceptionType.connectionTimeout ||
                error.type == DioExceptionType.sendTimeout;

        errorMessage =
            'oops, looks like it took a little too long. Try again in a bit!';
        break;
      case DioExceptionType.badResponse:
        logErrorToCrashReportTool = false;

        if (error.response?.data is Map &&
            error.response!.data!.containsKey('message')) {
          final apiErrMsg = error.response!.data['message'];

          isEmptyErrMsgFromApi = isNullOrBlank(apiErrMsg);

          if (isEmptyErrMsgFromApi) {
            errorMessage = null;
          } else {
            errorMessage = apiErrMsg;
          }
        } else {
          errorMessage = null;
          isEmptyErrMsgFromApi = true;
        }
        break;
      case DioExceptionType.cancel:
        logErrorToCrashReportTool = false;
        return (
          errorMessage: null,
          logErrorToCrashReportTool: logErrorToCrashReportTool,
        );
      case DioExceptionType.unknown:
        final err = error.error;
        if (getIsNoInternetError(err)) {
          final isCertificateError = err is HandshakeException &&
              err.osError?.message != null &&
              err.osError!.message.contains('CERTIFICATE_VERIFY_FAILED');

          if (isCertificateError) {
            logErrorToCrashReportTool = true;
          } else {
            logErrorToCrashReportTool = false;
            errorMessage =
                'oops, no internet! check your connection and try again.';
          }
        }
        break;
      default:
        break;
    }
  } else if (getIsNoInternetError(error)) {
    logErrorToCrashReportTool = false;
    errorMessage = 'oops, no internet! check your connection and try again.';
  }

  if (!isEmptyErrMsgFromApi) {
    errorMessage ??=
        'looks like something broke🥴try again later, or hit up support if this keeps happening';
  }

  if (suffix != null && errorMessage != null) {
    errorMessage = '$errorMessage $suffix';
  }

  return (
    errorMessage: errorMessage,
    logErrorToCrashReportTool: logErrorToCrashReportTool,
  );
}

void handleError(
  dynamic error, {
  String? apiPath,
  String? id,
  StackTrace? stackTrace,
  String? suffix,
  bool isDismissible = true,
  bool showSnackBar = true,
  bool fatal = false,
}) async {
  stackTrace ??= StackTrace.current;

  final (
    errorMessage: errorMessage,
    logErrorToCrashReportTool: logErrorToCrashReportTool,
  ) = getErrorMessage(error, suffix: suffix);

  if (isNullOrBlank(errorMessage)) showSnackBar = false;

  // if (apiPath != null &&
  //     showSnackBar &&
  //     BaseRepository.hasLastSessionCall(apiPath)) {
  //   showSnackBar = !BaseRepository.clearLastSessionCall(apiPath);
  // }

  log(
    id: '${id ?? 'ErrorHandler'}${kDebugMode ? '' : '(SnackBar: $showSnackBar): $errorMessage'}',
    msg: errorMessage,
    error: error,
    stackTrace: stackTrace,
    fatal: fatal,
    logErrorToCrashReportTool: logErrorToCrashReportTool,
  );

  if (errorMessage !=
      'oops, looks like it took a little too long. Try again in a bit!') {
    if (showSnackBar) {
      if (isDismissible) {
        showErrorSnackBar(errorMessage ?? Constants.errorMessage);
      } else {
        showErrorSnackBar(
          errorMessage ?? Constants.errorMessage,
        );
      }
    }
  }
}

class CustomBlocObserver extends BlocObserver {
  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    handleError(
      error,
      stackTrace: stackTrace,
      showSnackBar: false,
      id: bloc.runtimeType.toString(),
    );
  }

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    log(id: bloc.runtimeType.toString(), msg: 'Created ${bloc.runtimeType}()');
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    log(id: bloc.runtimeType.toString(), msg: 'Closed ${bloc.runtimeType}()');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    log(id: bloc.runtimeType.toString(), msg: change);
  }
}
