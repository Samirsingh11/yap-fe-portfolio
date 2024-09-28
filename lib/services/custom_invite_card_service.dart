import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:yap/features/home/inbox/model/inbox_question_options.dart';
import 'package:yap/services/branch_helper.dart';
import 'package:yap/services/models/share_drip.dart';
import 'package:yap/services/s3_upload_handler.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_invite_card.dart';
import 'package:yap/widgets/screenshot_helper.dart';

class InviteImageHandler with BaseRepository {
  InviteImageHandler._internal();

  static InviteImageHandler get instance => _instance;

  static final _instance = InviteImageHandler._internal();

  Future<void> inviteLinkCreated(
      {required String link, required String path, dynamic meta}) async {
    await dio
        .post('/links_data', data: {'link': link, 'path': path, 'meta': meta});
  }

  Future<ShareDripData> getDripData({required String pnId}) async {
    final data = await dio.post('/polls/share', data: {'pnId': pnId});

    return ShareDripData.fromJson(data.data);
  }
}

// Future<String> uploadData(File file, String shareText) {}

Future<String> createBranchLinkHandler(
  BuildContext context,
  Widget widget,
  dynamic meta,
  String shareText,
  Size size,
  double quality, {
  int imageLoadTime = 100,
  bool getXFileAndAddToLinkAsync = false,
  bool getXFile = false,
}) async {
  final completer = Completer<String>();

  OverlayEntry? overlayEntry;
  overlayEntry = OverlayEntry(
    builder: (BuildContext context) => Opacity(
      opacity: 0.0,
      child: ScreenshotWidget(
        quality: quality,
        size: size,
        imageLoadTimeMin: imageLoadTime,
        onScreenshotTaken: (Uint8List screenShotData) async {
          try {
            final tempDir = await getTemporaryDirectory();
            final file = await File('${tempDir.path}/screenshot.png').create();
            await file.writeAsBytes(screenShotData);
            final fileName = await S3UploadHandler.instance
                .uploadFile(file, type: S3UploaderType.inviteCard, meta: meta);

            final dynamicLink = await BranchHelper.instance.createLink(
                title: shareText, imgPath: fileName.split('/').last);

            await InviteImageHandler._instance
                .inviteLinkCreated(link: dynamicLink, path: fileName);

            completer.complete(dynamicLink);
          } catch (e) {
            print('error: ${e}');
            completer.completeError(e);
          } finally {
            overlayEntry!.remove();
          }
        },
        child: widget,
      ),
    ),
  );

  final overlay = Globals.navigatorKey.currentState?.overlay;
  if (overlay != null) {
    overlay.insert(overlayEntry);
  } else {
    completer.completeError(Exception('No root overlay found'));
  }

  return await completer.future;
}

Future<String> getPersonalCard(
  BuildContext context, {
  required String forNumberId,
  required String title,
  required String initials,
  required String subTitle,
  required String? imageUrl,
  required String imgSubtitle,
  required int? gradientNum,
  required String shareText,
  bool getXFileAndAddToLinkAsync = false,
  bool getXFile = false,
}) async {
  if (Constants.InitializeBranch == false) {
    return Constants.inviteLink;
  }
  final widget = InviteProfilePersonalCard(context,
      title: title,
      imageUrl: imageUrl,
      imgSubtitle: imgSubtitle,
      initials: initials,
      subTitle: subTitle,
      initialsGradient: gradientNum ?? 1);
  return await createBranchLinkHandler(
      context,
      widget,
      {
        'num': forNumberId,
        'type': 1,
      },
      shareText,
      const Size(535, 880),
      Constants.shareType1ImageQuality,
      getXFile: getXFile,
      getXFileAndAddToLinkAsync: getXFileAndAddToLinkAsync);
}

Future<String> getPersonalQr(
  BuildContext context, {
  required String title,
  required String forNumberId,
  required String shareText,
  bool getXFileAndAddToLinkAsync = false,
  bool getXFile = false,
}) async {
  if (Constants.InitializeBranch == false) {
    return Constants.inviteLink;
  }
  final widget = InviteProfileQeCard(
    context,
    title: title,
  );

  return await createBranchLinkHandler(
      context,
      widget,
      {'num': forNumberId, 'type': 2},
      shareText,
      const Size(386, 440),
      Constants.shareType2ImageQuality,
      getXFile: getXFile,
      getXFileAndAddToLinkAsync: getXFileAndAddToLinkAsync);
}

Future<String> getDripCard(
  BuildContext context, {
  required String firstName,
  required String secondName,
  required String forNumberId,
  Uint8List? firstUserImage,
  String? secondUsrImageUrl,
  required String shareText,
  bool getXFileAndAddToLinkAsync = false,
  bool getXFile = false,
}) async {
  if (Constants.InitializeBranch == false) {
    return Constants.inviteLink;
  }
  ShareDripData? extraData;
  try {
    extraData = await InviteImageHandler._instance
        .getDripData(pnId: forNumberId)
        .timeout(Duration(milliseconds: Constants.inviteWithDripTimeOutMilis));
    // ignore: empty_catches
  } catch (e) {}

  try {
    List<InboxQuestionOption> options = [];

    options.add(InboxQuestionOption(
        id: 1, type: 'incontact', name: firstName, localImg: firstUserImage));
    options.add(InboxQuestionOption(
        id: 2, type: 'friend', name: secondName, imageUrl: secondUsrImageUrl));

    if (extraData != null) {
      options.addAll(extraData.options);
    } else {
      options.add(const InboxQuestionOption(id: 3, type: 'contact'));
      options.add(const InboxQuestionOption(id: 4, type: 'contact'));
    }

    options = options.sublist(0, 4);
    options.shuffle(Random());

    int selectedIdx =
        options.indexWhere((ele) => ele.id == 1 && ele.type == 'incontact');

    final widget = DripScreenShareCard(Globals.getContext() ?? context,
        options: options,
        emoji: extraData?.emoji ?? Constants.shareQuestionEmoji,
        imageUrl: extraData?.imgUrl ?? Constants.shareQuestionImgUrl,
        questionPrompt: extraData?.prompt ?? Constants.shareQuestionPrompt,
        selectedIdx: selectedIdx,
        imageLoadTime: Constants.inviteQueEmojiImgTimeoutMilis);
    return await createBranchLinkHandler(
        Globals.getContext() ?? context,
        widget,
        {'num': forNumberId, 'type': 3},
        shareText,
        const Size(360, 406),
        Constants.shareType3ImageQuality,
        imageLoadTime: Constants.inviteQueEmojiImgTimeoutMilis,
        getXFile: getXFile,
        getXFileAndAddToLinkAsync: getXFileAndAddToLinkAsync);
  } catch (e) {
    rethrow;
  }
}

Future<String> getInviteCardLink(BuildContext context,
    {required String forNumberId,
    required int cardType,
    required String toUserShareName,
    required String userSharingName,
    Uint8List? firstUserImage,
    String? secondUsrImageUrl,
    required String initials,
    required int? gradientNum,
    bool getXFileAndAddToLinkAsync = false,
    bool getXFile = false,
    required String shareText}) async {
  switch (cardType) {
    case 1:
      return await getPersonalCard(context,
          forNumberId: forNumberId,
          title: toUserShareName,
          initials: initials,
          subTitle: Constants.sharePersonalCardSubtitle,
          imageUrl: secondUsrImageUrl,
          imgSubtitle: userSharingName,
          gradientNum: gradientNum,
          shareText: shareText,
          getXFile: getXFile,
          getXFileAndAddToLinkAsync: getXFileAndAddToLinkAsync);
    case 2:
      return await getPersonalQr(context,
          title: userSharingName,
          forNumberId: forNumberId,
          shareText: shareText,
          getXFile: getXFile,
          getXFileAndAddToLinkAsync: getXFileAndAddToLinkAsync);
    case 3:
      return await getDripCard(context,
          firstName: toUserShareName,
          secondName: userSharingName,
          firstUserImage: firstUserImage,
          secondUsrImageUrl: secondUsrImageUrl,
          forNumberId: forNumberId,
          shareText: shareText,
          getXFile: getXFile,
          getXFileAndAddToLinkAsync: getXFileAndAddToLinkAsync);
    default:
      return await getPersonalCard(context,
          forNumberId: forNumberId,
          title: toUserShareName,
          initials: initials,
          subTitle: Constants.sharePersonalCardSubtitle,
          imageUrl: secondUsrImageUrl,
          imgSubtitle: userSharingName,
          gradientNum: gradientNum,
          shareText: shareText,
          getXFile: getXFile,
          getXFileAndAddToLinkAsync: getXFileAndAddToLinkAsync);
  }
}

String shareTextHandler(int type, String instiName) {
  switch (type) {
    case 1:
      return Constants.InviteType1ShareText;
    case 2:
      return Constants.InviteType2ShareText;
    case 3:
      return Constants().InviteType3ShareTextGet(instiName);
    default:
      return Constants.InviteType3ShareText;
  }
}
