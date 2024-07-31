import 'package:share_plus/share_plus.dart';
import 'package:dio/dio.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:path/path.dart' as path;
import 'package:http/http.dart' as http;
import 'package:yap/utils/custom_bloc_observer.dart';

class ShareService with BaseRepository {
  Future<ShareResult> share({
    required String pageId,
    required int resourceId,
    String? text,
    String? subject,
    List<String>? imageLinks,
    String? link,
    List<String>? allowedTargets,
  }) async {
    try {
      String? shareText = text;
      List<XFile> files = [];

      if (link != null && link.isNotEmpty) {
        shareText = (shareText ?? '') + '\n\n' + link;
      }

      if (imageLinks != null && imageLinks.isNotEmpty) {
        files = await getImagesAsXFiles(imageLinks);
      }

      ShareResult result =
          const ShareResult('false', ShareResultStatus.unavailable);

      if (files.isNotEmpty) {
        result = await Share.shareXFiles(
          files,
          text: shareText,
          subject: subject,
        );
      } else if (shareText != null && shareText.isNotEmpty) {
        result = await Share.shareWithResult(
          shareText,
          subject: subject,
        );
      } else {
        throw Exception('Nothing to share');
      }

      await _logShareToApi(pageId, resourceId, result.status.toString());
      return result;
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }

  Future<List<XFile>> getImagesAsXFiles(List<String> imageUrls) async {
    List<XFile> xFiles = [];
    final tempDir = await getTemporaryDirectory();

    for (String url in imageUrls) {
      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
          final filePath = '${tempDir.path}/$fileName';

          File file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);

          XFile xFile = XFile(filePath, mimeType: 'image/jpeg');

          xFiles.add(xFile);
          await file.delete();
        }
      } catch (e, s) {
        handleError(e, stackTrace: s);
      }
    }

    return xFiles;
  }

  Future<void> _logShareToApi(
      String pageId, int resourceId, String status) async {
    try {
      await dio.post(
        '/share',
        data: {
          'timestamp': DateTime.now().toIso8601String(),
          'status': status,
          'page_id': pageId,
          'resource_id': resourceId,
        },
      );
    } catch (e, s) {
      handleError(e, stackTrace: s);
    }
  }
}
