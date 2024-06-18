import 'dart:developer' as devtools show log;
import 'dart:io' show Platform;

// import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

void log<T>({
  dynamic msg,
  dynamic error,
  String? id,
  StackTrace? stackTrace,
  bool logMsgToCrashReportTool = true,
  bool logErrorToCrashReportTool = true,
  bool fatal = false,
  bool appendTime = false,
}) {
  final isTest = Platform.environment.containsKey('FLUTTER_TEST');

  id ??= T.toString();
  if (id.toString() == 'dynamic') id = 'log';

  if (error != null) {
    if (error is ErrorDescription) {
      error = {
        'name': error.name,
        'tooltip': error.tooltip,
        'type': error.runtimeType,
        'exception': error.exception,
        'value': error.valueToString(),
      };
    }

    if (logErrorToCrashReportTool) {
      if (!isTest) {
        // FirebaseCrashlytics.instance
        //     .recordError(
        //       error,
        //       stackTrace,
        //       reason: msg,
        //       information: [id],
        //       fatal: fatal,
        //       printDetails: false,
        //     )
        //     .catchError((_) {});
      }
    }
  } else {
    if (logMsgToCrashReportTool) {
      if (!isTest) {
        // FirebaseCrashlytics.instance.log('$id: $msg').catchError((_) {});
      }
    }
  }

  final timeString =
      appendTime ? '(${DateTime.now().toString().split(' ').last})' : '';

  if (kDebugMode) {
    devtools.log(
      msg.toString(),
      error: error,
      name: '$id$timeString',
      stackTrace: stackTrace,
    );
  }
}
