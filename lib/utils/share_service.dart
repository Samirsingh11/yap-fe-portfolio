import 'package:appinio_social_share/appinio_social_share.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:dio/dio.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:snapkit/snapkit.dart';
import 'package:social_share/social_share.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/inventory.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/services/native_imesssage_service.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:path/path.dart' as path;
import 'package:http/http.dart' as http;
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';

class ShareServiceResponse {
  final ShareResult shareServiceResponse;
  final Map<ProductMainFeaturesEnum, Inventory>? inventoryUpdate;

  const ShareServiceResponse({
    required this.shareServiceResponse,
    this.inventoryUpdate,
  });
}

class ShareService with BaseRepository {
  Future<ShareServiceResponse> share(
      {required String pageId,
      required int resourceId,
      String? text,
      String? subject,
      List<String>? imageLinks,
      List<XFile>? files,
      String? filePath,
      bool? shareOnInstagram,
      bool? shareOnInstagramChat,
      bool? shareOnSnapchat,
      String? link,
      List<String>? allowedTargets,
      String? toNumber,
      bool? onlyImessage}) async {
    files ??= [];
    await Clipboard.setData(ClipboardData(text: Constants.yapAppDeeplink));

    if (imageLinks != null && imageLinks.isNotEmpty) {
      files = await getImagesAsXFiles(imageLinks);
    }
    if (onlyImessage == true && toNumber != null && text != null) {
      if (toNumber.length > 10) {
        toNumber = '+${toNumber}';
      }
      final response =
          await NativeIMessageService.sendMessage(toNumber, text, files: files);

      final logShareData = await _logShareToApi(
        pageId,
        resourceId,
        response.toString(),
        'imessage',
      );

      return ShareServiceResponse(
          inventoryUpdate: logShareData,
          shareServiceResponse: ShareResult(
            'imessage',
            response,
          ));
    }

    if (shareOnInstagram == true && filePath != null) {
      await InstagramStoryShare.share(
        appId: Constants.lateInitInstaAppId ?? 'abc',
        imagePath: filePath,
        attributionURL: Constants.lateInitInstagramAttributionURL,
        backgroundBottomColor: '#000000',
        backgroundTopColor: '#000000',
      );
      final logShareData = await _logShareToApi(
        pageId,
        resourceId,
        'success',
        'instagram',
      );
      return ShareServiceResponse(
          inventoryUpdate: logShareData,
          shareServiceResponse: const ShareResult(
            'instagram',
            ShareResultStatus.success,
          ));
    } else if (shareOnInstagram == true) {
      return const ShareServiceResponse(
          shareServiceResponse: ShareResult(
        'instagram',
        ShareResultStatus.dismissed,
      ));
    }

    if (shareOnInstagramChat == true && text != null) {
      AppinioSocialShare appinioSocialShare = AppinioSocialShare();
      appinioSocialShare.iOS.shareToInstagramDirect(text);

      final logShareData = await _logShareToApi(
        pageId,
        resourceId,
        'success',
        'instagram_chat',
      );

      return ShareServiceResponse(
          inventoryUpdate: logShareData,
          shareServiceResponse: const ShareResult(
            'instagram_chat',
            ShareResultStatus.success,
          ));
    }

    if (shareOnSnapchat == true) {
      await SnapchatShare.shareImageToSnapchat(filePath!);

      final logShareData = await _logShareToApi(
        pageId,
        resourceId,
        'success',
        'snapchat',
      );
      return ShareServiceResponse(
          inventoryUpdate: logShareData,
          shareServiceResponse: const ShareResult(
            'snapchat',
            ShareResultStatus.success,
          ));
    }

    try {
      String? shareText = text;

      if (link != null && link.isNotEmpty) {
        shareText = (shareText ?? '') + '\n\n' + link;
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

      final logShareData = await _logShareToApi(
        pageId,
        resourceId,
        result.status.toString(),
        result.raw,
      );
      return ShareServiceResponse(
          shareServiceResponse: result, inventoryUpdate: logShareData);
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

  Future<Map<ProductMainFeaturesEnum, Inventory>> _logShareToApi(
      String pageId, int resourceId, String status, String raw) async {
    try {
      final response = await dio.post(
        '/share',
        data: {
          'timestamp': DateTime.now().toIso8601String(),
          'status': status,
          'raw': raw,
          'page_id': pageId,
          'resource_id': resourceId,
        },
      );

      Map<ProductMainFeaturesEnum, Inventory> funcResponse = {};
      if (response.data != null && (response.data is Map)
          ? (response.data as Map).isNotEmpty
          : !isNullOrBlank(response.data)) {
        const productMainFeaturesEnumConverter =
            ProductMainFeaturesEnumConverter();
        (response.data as Map<String, dynamic>).forEach((key, value) {
          funcResponse[productMainFeaturesEnumConverter.fromJson(key)] =
              Inventory.fromJson(value);
        });
      }

      return funcResponse;
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }
}

class SnapchatShare {
  static const MethodChannel _channel = MethodChannel('snapchat_share');

  static Future<void> shareImageToSnapchat(String imagePath) async {
    try {
      await _channel
          .invokeMethod('shareImageToSnapchat', {'imagePath': imagePath});
    } on PlatformException catch (_) {}
  }
}

class InstagramStoryShare {
  static Future<bool> share({
    required String appId,
    required String imagePath,
    String? attributionURL,
    String backgroundTopColor = '#000000',
    String backgroundBottomColor = '#000000',
  }) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        return false;
      }

      final bytes = await file.readAsBytes();
      final image = base64Encode(bytes);

      final params = {
        'background_top_color': backgroundTopColor,
        'background_bottom_color': backgroundBottomColor,
        'app_id': appId,
        'image_data': Uri.encodeComponent('data:image/jpeg;base64,$image'),
      };

      if (attributionURL != null) {
        params['attribution_url'] = Uri.encodeComponent(attributionURL);
      }

      final queryString =
          params.entries.map((e) => '${e.key}=${e.value}').join('&');

      final url = Uri.parse('instagram-stories://share?$queryString');

      final result = await launchUrl(url, mode: LaunchMode.externalApplication);
      return result;
    } catch (e) {
      return false;
    }
  }
}
