import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mime/mime.dart';

// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';

enum S3UploaderType { general, inviteCard }

/// A custom error message class.
class S3ErrorMessage {
  final String message;

  const S3ErrorMessage(this.message);
}

class S3UploadHandler with BaseRepository {
  S3UploadHandler._internal();

  static S3UploadHandler get instance => _instance;

  static final _instance = S3UploadHandler._internal();

  String _getSignedUrlCallPath(S3UploaderType type) {
    switch (type) {
      case S3UploaderType.general:
        return '/img_handler/up';
      case S3UploaderType.inviteCard:
        return '/img_handler/invite_card';
      default:
        final suffix = convertCamelCaseToSnakeCase(type.name);
        return '/img_handler/up_$suffix';
    }
  }

  Future<String> _getUploadUrl(String fileType,
      {required S3UploaderType type,
      required bool showErrorSnackBar,
      dynamic? meta}) async {
    final path = _getSignedUrlCallPath(type);

    final res = await dio.post(
      path,
      options: CustomDioOptions(showErrorSnackBar: showErrorSnackBar),
      data: {'type': fileType, 'meta': meta},
    );

    return res.data;
  }

  Future<String> uploadFile(File file,
      {S3UploaderType type = S3UploaderType.general,
      bool showErrorSnackBar = true,
      ProgressCallback? onSendProgress,
      ProgressCallback? onReceiveProgress,
      CancelToken? cancelToken,
      double? maxFileSizeMb,
      dynamic? meta}) async {
    final fileName = file.path.split('/').last;
    final mimeType = lookupMimeType(fileName)!;
    final extension = mimeType.split('/').last;

    final url = await _getUploadUrl(extension,
        type: type, showErrorSnackBar: showErrorSnackBar, meta: meta);

    try {
      final res = await Dio().put(
        url,
        data: file.openRead(),
        onReceiveProgress: onReceiveProgress,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
        options: Options(
          extra: CustomDioOptions(showErrorSnackBar: showErrorSnackBar).extra,
          sendTimeout: Constants.lateInitdioSendTimeoutS3Upload,
          receiveTimeout: Constants.lateInitdioReceiveTimeoutS3Upload,
          headers: {
            'Authorization': null,
            'Content-Type': mimeType,
            'Content-Length': await file.length(),
            if (maxFileSizeMb != null)
              'X-Goog-Content-Length-Range':
                  '0,${(maxFileSizeMb * 1024 * 1024).floor()}',
          },
        ),
      );

      if (Constants.lateInituseS3UploadSuccessChecks &&
          (res.statusCode != 200 || isNullOrBlank(res.headers.value('etag')))) {
        throw const S3ErrorMessage('Failed to upload image!');
      }

      final uri = Uri.parse(url);
      return uri.path.replaceFirst('/', '');
    } catch (e) {
      rethrow;
    }
  }

  Future<File> downloadFile(
    String url, {
    required String fileName,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final filePath = path.join(tempDir.path, fileName);

    await dio.download(
      url,
      filePath,
      options: Options(headers: {'Authorization': null}),
    );

    return File(filePath);
  }
}
