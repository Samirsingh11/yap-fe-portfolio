import 'dart:io';

import 'package:flutter/material.dart';
import 'package:reflectable/reflectable.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/enum/question_flow.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/parse_color_from_hex.dart';

class ConstantsService {
  ConstantsService._();

  static Future<void> initialize() async {
    final data = await AuthRepository.instance.getConstants();

    Constants.lateInitFirstNameChangeCount =
        data['lateInitFirstNameChangeCount'] ??
            Constants.lateInitFirstNameChangeCount;
    Constants.lateInitLastNameChangeCount =
        data['lateInitLastNameChangeCount'] ??
            Constants.lateInitLastNameChangeCount;
    Constants.lateInitGenderChangeCount = data['lateInitGenderChangeCount'] ??
        Constants.lateInitGenderChangeCount;
    Constants.lateInitGradeChangeCount =
        data['lateInitGradeChangeCount'] ?? Constants.lateInitGradeChangeCount;
    Constants.lateInitInstiChangeCount =
        data['lateInitInstiChangeCount'] ?? Constants.lateInitInstiChangeCount;
    Constants.lateInitTotalContactsInvite =
        data['lateInitTotalContactsInvite'] ??
            Constants.lateInitTotalContactsInvite;

    Constants.lateInitCheckMsgConditionForUnauthorizedStatusCode =
        data['lateInitCheckMsgConditionForUnauthorizedStatusCode'] ??
            Constants.lateInitCheckMsgConditionForUnauthorizedStatusCode;

    Constants.lateInitdioSendTimeoutS3Upload =
        Duration(seconds: (data['lateInitdioSendTimeoutS3Upload'] ?? 60000));

    Constants.lateInitdioReceiveTimeoutS3Upload =
        Duration(seconds: data['lateInitdioReceiveTimeoutS3Upload'] ?? 60000);

    Constants.lateInituseS3UploadSuccessChecks =
        data['lateInituseS3UploadSuccessChecks'] ??
            Constants.lateInituseS3UploadSuccessChecks;

    Constants.lateInitclearMemoryCacheOnImageLoadError =
        data['lateInitclearMemoryCacheOnImageLoadError'] ??
            Constants.lateInitclearMemoryCacheOnImageLoadError;

    Constants.lateInituseCachedImage =
        data['lateInituseCachedImage'] ?? Constants.lateInituseCachedImage;

    Constants.lateInitSvTimezone =
        data['lateInitSvTimezone'] ?? Constants.lateInitSvTimezone;

    Constants.lateInittlds = data['lateInittlds'] ?? Constants.lateInittlds;

    Constants.lateInitColorPalette = data['lateInitColorPalette']
            ?.map((e) => parseColorFromHex(e))
            .cast<Color>()
            .toList() ??
        Constants.lateInitColorPalette;
    Constants.lateInitShareDripColors = data['lateInitShareDripColors']
            ?.map((e) => parseColorFromHex(e))
            .cast<Color>()
            .toList() ??
        Constants.lateInitShareDripColors;

    Constants.lateInitWaitlistScreenTitle =
        data['lateInitWaitlistScreenTitle'] ??
            Constants.lateInitWaitlistScreenTitle;
    Constants.lateInitWaitlistScreenSubTitle =
        data['lateInitWaitlistScreenSubTitle'] ??
            Constants.lateInitWaitlistScreenSubTitle;
    Constants.lateInitWaitlistScreenNumber =
        data['lateInitWaitlistScreenNumber'] ??
            Constants.lateInitWaitlistScreenNumber;
    Constants.lateInitWaitlistScreenImg = data['lateInitWaitlistScreenImg'] ??
        Constants.lateInitWaitlistScreenImg;
    Constants.lateInitInstaAppId =
        data['lateInitInstaAppId'] ?? Constants.lateInitInstaAppId;
    Constants.lateInitShareAppCopy =
        data['lateInitShareAppCopy'] ?? Constants.lateInitShareAppCopy;
    Constants.lateInitRateAppLink =
        data['lateInitRateAppLink'] ?? Constants.lateInitRateAppLink;
    Constants.lateInitBuyMeACoffeeLink =
        data['lateInitBuyMeACoffeeLink'] ?? Constants.lateInitBuyMeACoffeeLink;
    Constants.lateInitInstagramAttributionURL =
        data['lateInitInstagramAttributionURL'] ??
            Constants.lateInitInstagramAttributionURL;
    Constants.showInstagramShare =
        data['showInstagramShare'] ?? Constants.showInstagramShare;
    Constants.inviteScreenCacheTtlSeconds =
        data['inviteScreenCacheTtlSeconds'] ??
            Constants.inviteScreenCacheTtlSeconds;

    Constants.snapchatLimit = data['snapchatLimit'] ?? Constants.snapchatLimit;

    Constants.inviteScreenCacheTtlSeconds =
        data['inviteScreenCacheTtlSeconds'] ??
            Constants.inviteScreenCacheTtlSeconds;
    Constants.snapchatLimit = data['snapchatLimit'] ?? Constants.snapchatLimit;
    Constants.settingsScreenShareText =
        data['settingsScreenShareText'] ?? Constants.settingsScreenShareText;
    Constants.profileScreenOtherProfileShareText =
        data['profileScreenOtherProfileShareText'] ??
            Constants.profileScreenOtherProfileShareText;

    Constants.profileScreenSameProfileShareText =
        data['profileScreenSameProfileShareText'] ??
            Constants.profileScreenSameProfileShareText;
    Constants.friendsTileShareText =
        data['friendsTileShareText'] ?? Constants.friendsTileShareText;
    Constants.inboxScreenInviteFinalStrBtnTxt =
        data['inboxScreenInviteFinalStrBtnTxt'] ??
            Constants.inboxScreenInviteFinalStrBtnTxt;
    Constants.transcationScreenEmptyStateTitle =
        data['transcationScreenEmptyStateTitle'] ??
            Constants.transcationScreenEmptyStateTitle;
    Constants.transcationScreenEmptyStateSubTitle =
        data['transcationScreenEmptyStateSubTitle'] ??
            Constants.transcationScreenEmptyStateSubTitle;

    Constants.locationRejectMessage =
        data['locationRejectMessage'] ?? Constants.locationRejectMessage;
    Constants.contactsRejectMessage =
        data['contactsRejectMessage'] ?? Constants.contactsRejectMessage;

    Constants.contactAccessInviteFromBehalfStr =
        data['contactAccessInviteFromBehalfStr'] ??
            Constants.contactAccessInviteFromBehalfStr;

    Constants.searchDebouncerMilis =
        data['searchDebouncerMilis'] ?? Constants.searchDebouncerMilis;

    Constants.showCanDonate = data['showCanDonate'] ?? Constants.showCanDonate;
    Constants.inAppWebView = data['inAppWebView'] ?? Constants.inAppWebView;

    if (data['initialsBgColors'] != null) {
      if (data['initialsBgColorsOverride'] == true) {
        Constants.initialsColorsBackgroundGradient = [];
      }
      (data['initialsBgColors'] as List<List<Color>>).forEach((ele) =>
          Constants.initialsColorsBackgroundGradient.add([
            colorFromHex(ele.first as String),
            colorFromHex(ele.last as String)
          ]));
    }

    Constants.profileScreenErrorMessageTitle =
        data['profileScreenErrorMessageTitle'] ??
            Constants.profileScreenErrorMessageTitle;
    Constants.profileScreenErrorMessageSubtitle =
        data['profileScreenErrorMessageSubtitle'] ??
            Constants.profileScreenErrorMessageSubtitle;
    Constants.imgLoadTimeMilis =
        data['imgLoadTimeMilis'] ?? Constants.imgLoadTimeMilis;
    Constants.inviteImgBaseUrl =
        data['inviteImgBaseUrl'] ?? Constants.inviteImgBaseUrl;
    Constants.sharePersonalCardSubtitle = data['sharePersonalCardSubtitle'] ??
        Constants.sharePersonalCardSubtitle;

    if ((data['premiumSubtitles'] as List?)?.isNotEmpty == true) {
      Constants.premiumSubtitles = [];
      (data['premiumSubtitles'] as List).forEach((ele) {
        Constants.premiumSubtitles.add(ele);
      });
    }

    if ((data['premiumIconsUrls'] as List?)?.isNotEmpty == true) {
      Constants.premiumIconsUrls = [];

      (data['premiumIconsUrls'] as List).forEach((ele) {
        Constants.premiumIconsUrls.add(ele);
      });
    }

    Constants.MilisInboxLoadTime =
        data['MilisInboxLoadTime'] ?? Constants.MilisInboxLoadTime;
    Constants.qrImageLInk = data['qrImageLInk'] ?? Constants.qrImageLInk;
    Constants.inviteWithDripTimeOutMilis = data['inviteWithDripTimeOutMilis'] ??
        Constants.inviteWithDripTimeOutMilis;

    Constants.shareQuestionPrompt =
        data['shareQuestionPrompt'] ?? Constants.shareQuestionPrompt;
    Constants.shareQuestionImgUrl =
        data['shareQuestionImgUrl'] ?? Constants.shareQuestionImgUrl;
    Constants.InviteType3ShareText =
        data['InviteType3ShareText'] ?? Constants.InviteType3ShareText;

    Constants.InviteType2ShareText =
        data['InviteType2ShareText'] ?? Constants.InviteType2ShareText;
    Constants.InviteType1ShareText =
        data['InviteType1ShareText'] ?? Constants.InviteType1ShareText;
    Constants.yapInstiName = data['yapInstiName'] ?? Constants.yapInstiName;
    Constants.yapUserStr = data['yapUserStr'] ?? Constants.yapUserStr;
    Constants.yapAppDeeplink =
        data['yapAppDeeplink'] ?? Constants.yapAppDeeplink;
    Constants.embeddedTitleDeeplink =
        data['embeddedTitleDeeplink'] ?? Constants.embeddedTitleDeeplink;
    Constants.shareType1ImageQuality =
        data['shareType1ImageQuality'] ?? Constants.shareType1ImageQuality;
    Constants.shareType2ImageQuality =
        data['shareType2ImageQuality'] ?? Constants.shareType2ImageQuality;
    Constants.shareType3ImageQuality =
        data['shareType3ImageQuality'] ?? Constants.shareType3ImageQuality;

    Constants.inviteQueEmojiImgTimeoutMilis =
        data['inviteQueEmojiImgTimeoutMilis'] ??
            Constants.inviteQueEmojiImgTimeoutMilis;
    Constants.errorMessage = data['errorMessage'] ?? Constants.errorMessage;
    Constants.logoutErrorMessage =
        data['logoutErrorMessage'] ?? Constants.logoutErrorMessage;
    Constants.showCanDonate = data['showCanDonate'] ?? Constants.showCanDonate;
    Constants.inAppWebView = data['inAppWebView'] ?? Constants.inAppWebView;
    Constants.eventsGapMinutes =
        data['eventsGapMinutes'] ?? Constants.eventsGapMinutes;
    Constants.socialShareData =
        data['socialShareData'] ?? Constants.socialShareData;
    Constants.InitializeMixPannel =
        data['InitializeMixPannel'] ?? Constants.InitializeMixPannel;
    Constants.InitializeBranch =
        data['InitializeBranch'] ?? Constants.InitializeBranch;

    Constants.mixPannelToken =
        data['mixPannelToken'] ?? Constants.mixPannelToken;

    Constants.permissionSettingsScreenTitle =
        data['permissionSettingsScreenTitle'] ??
            Constants.permissionSettingsScreenTitle;
    Constants.permissionSettingsScreenSubTitle =
        data['permissionSettingsScreenSubTitle'] ??
            Constants.permissionSettingsScreenSubTitle;
    Constants.notificationbottomSheetTitle =
        data['notificationbottomSheetTitle'] ??
            Constants.notificationbottomSheetTitle;
    Constants.notificationbottomSheetSubtitle =
        data['notificationbottomSheetSubtitle'] ??
            Constants.notificationbottomSheetSubtitle;
    Constants.notificationBtnText =
        data['notificationBtnText'] ?? Constants.notificationBtnText;
    Constants.permissionSettingsScreenBtnText =
        data['permissionSettingsScreenBtnText'] ??
            Constants.permissionSettingsScreenBtnText;
    Constants.permissionSettingsScreenLocationTitle =
        data['permissionSettingsScreenLocationTitle'] ??
            Constants.permissionSettingsScreenLocationTitle;
    Constants.permissionSettingsScreenContactTitle =
        data['permissionSettingsScreenContactTitle'] ??
            Constants.permissionSettingsScreenContactTitle;
    Constants.notificationPopupDuration = data['notificationPopupDuration'] ??
        Constants.notificationPopupDuration;

    Constants.awaitForContacts =
        data['awaitForContacts'] ?? Constants.awaitForContacts;

    Constants.showUpdatePopup =
        data['showUpdatePopup'] ?? Constants.showUpdatePopup;
    Constants.showUpdateBannerPopupTitle = data['showUpdateBannerPopupTitle'] ??
        Constants.showUpdateBannerPopupTitle;
    Constants.showUpdateBannerPopupSubTitle =
        data['showUpdateBannerPopupSubTitle'] ??
            Constants.showUpdateBannerPopupSubTitle;
    Constants.showUpdateBannerPopupBtnTxt =
        data['showUpdateBannerPopupBtnTxt'] ??
            Constants.showUpdateBannerPopupBtnTxt;

    Constants.showUpdatePopNotForce =
        data['showUpdatePopNotForce'] ?? Constants.showUpdatePopNotForce;

    Constants.otherUserObjRefresh =
        data['otherUserObjRefresh'] ?? Constants.otherUserObjRefresh;
    Constants.snapchatDefaultUrl =
        data['snapchatDefaultUrl'] ?? Constants.snapchatDefaultUrl;
    Constants.showDeleteAccbottomSheetModal =
        data['showDeleteAccbottomSheetModal'] ??
            Constants.showDeleteAccbottomSheetModal;

    Constants.showPremiumPopUpOnPayButton =
        data['showPremiumPopUpOnPayButton'] ??
            Constants.showPremiumPopUpOnPayButton;
    Constants.showPremiumPopupTos =
        data['showPremiumPopupTos'] ?? Constants.showPremiumPopupTos;

    Constants.premiumExplainerCardPopupTitle =
        data['premiumExplainerCardPopupTitle'] ??
            Constants.premiumExplainerCardPopupTitle;

    Constants.showPremiumPage =
        data['showPremiumPage'] ?? Constants.showPremiumPage;

    Constants.donationSubtitle =
        data['donationSubtitle'] ?? Constants.donationSubtitle;

    Constants.snapchatShareText =
        data['snapchatShareText'] ?? Constants.snapchatShareText;

    Constants.snapchatShareEnabled =
        data['snapchatShareEnabled'] ?? Constants.snapchatShareEnabled;

    Constants.shareQuestionEmoji =
        data['shareQuestionEmoji'] ?? Constants.shareQuestionEmoji;

    Constants.inboxScreenShotHeight =
        data['inboxScreenShotHeight'] ?? Constants.inboxScreenShotHeight;
    Constants.inboxScreenShotWidth =
        data['inboxScreenShotWidth'] ?? Constants.inboxScreenShotWidth;

    Constants.inboxScreenshotQuality =
        data['inboxScreenshotQuality'] ?? Constants.inboxScreenshotQuality;

    Constants.notificationPermissionDeniedBannerShow =
        data['notificationPermissionDeniedBannerShow'] ??
            Constants.notificationPermissionDeniedBannerShow;

    Constants.signupPhoneNumberScreenHintText =
        data['signupPhoneNumberScreenHintText'] ??
            Constants.signupPhoneNumberScreenHintText;

    Constants.MultipleSwitchAnimationSetStateDebouncerMilis =
        data['MultipleSwitchAnimationSetStateDebouncerMilis'] ??
            Constants.MultipleSwitchAnimationSetStateDebouncerMilis;
    Constants.MultipleSwitchAnimationSetStateDebouncerFallBackMilis =
        data['MultipleSwitchAnimationSetStateDebouncerFallBackMilis'] ??
            Constants.MultipleSwitchAnimationSetStateDebouncerFallBackMilis;
    Constants.SingleSwitchAnimationSetStateDebouncerMilis =
        data['SingleSwitchAnimationSetStateDebouncerMilis'] ??
            Constants.SingleSwitchAnimationSetStateDebouncerMilis;
    Constants.SingleSwitchAnimationSetStateDebouncerFallBackMilis =
        data['SingleSwitchAnimationSetStateDebouncerFallBackMilis'] ??
            Constants.SingleSwitchAnimationSetStateDebouncerFallBackMilis;
    Constants.SingleSwitchAnimationSetStateDebouncerFinalWaitMilis =
        data['SingleSwitchAnimationSetStateDebouncerFinalWaitMilis'] ??
            Constants.SingleSwitchAnimationSetStateDebouncerFinalWaitMilis;
    Constants.questionColorShow =
        data['questionColorShow'] ?? Constants.questionColorShow;
    Constants.friendsPageTitle =
        data['friendsPageTitle'] ?? Constants.friendsPageTitle;
    Constants.friendsPageEmptyStateTitle = data['friendsPageEmptyStateTitle'] ??
        Constants.friendsPageEmptyStateTitle;
    Constants.friendsPageEmptyStateSubtitle =
        data['friendsPageEmptyStateSubtitle'] ??
            Constants.friendsPageEmptyStateSubtitle;
    Constants.sendYapDirectlyProductId =
        data['sendYapDirectlyProductId'] ?? Constants.sendYapDirectlyProductId;
    Constants.questionScreenToSendYapBtnText =
        data['questionScreenToSendYapBtnText'] ??
            Constants.questionScreenToSendYapBtnText;
    Constants.questionScreenToSendYapsearchFieldPage =
        data['questionScreenToSendYapsearchFieldPage'] ??
            Constants.questionScreenToSendYapsearchFieldPage;
    Constants.questionScreenToSendYapsubtitle =
        data['questionScreenToSendYapsubtitle'] ??
            Constants.questionScreenToSendYapsubtitle;
    Constants.questionScreenToSendYaptitle =
        data['questionScreenToSendYaptitle'] ??
            Constants.questionScreenToSendYaptitle;
    Constants.sendYapToSomeoneQuestionScreen =
        data['sendYapToSomeoneQuestionScreen'] ??
            Constants.sendYapToSomeoneQuestionScreen;
    Constants.friendsPageVisible =
        data['friendsPageVisible'] ?? Constants.friendsPageVisible;
    Constants.relationCheck = data['relationCheck'] ?? Constants.relationCheck;
    Constants.friendsSearch = data['friendsSearch'] ?? Constants.friendsSearch;

    if (data['relationsStatusChecks'] != null &&
        (data['relationsStatusChecks'] as List).isNotEmpty) {
      final relationsStatusChecks = [];
      for (var ele in (data['relationsStatusChecks'] as List)) {
        final str = RelationsStatusEnum.fromString(ele);
        if (str != RelationsStatusEnum.none) {
          relationsStatusChecks.add(str);
        }
      }
    }

    Constants.deactivateAccPopup =
        data['deactivateAccPopup'] ?? Constants.deactivateAccPopup;
    Constants.delAccListtitle =
        data['delAccListtitle'] ?? Constants.delAccListtitle;
    Constants.delAccListSubtitle =
        data['delAccListSubtitle'] ?? Constants.delAccListSubtitle;
    Constants.delAccSecondTitle =
        data['delAccSecondTitle'] ?? Constants.delAccSecondTitle;
    Constants.delAccSecondSubTitle =
        data['delAccSecondSubTitle'] ?? Constants.delAccSecondSubTitle;
    Constants.delAccFinalPopupTitle =
        data['delAccFinalPopupTitle'] ?? Constants.delAccFinalPopupTitle;
    Constants.delAccFinalPopupSubtitle =
        data['delAccFinalPopupSubtitle'] ?? Constants.delAccFinalPopupSubtitle;

    Constants.deactivateAccPopupTitle =
        data['deactivateAccPopupTitle'] ?? Constants.deactivateAccPopupTitle;

    Constants.initializeFacebookAppevents =
        data['initializeFacebookAppevents'] ??
            Constants.initializeFacebookAppevents;
    Constants.trackFacebookLoginSignupEvents =
        data['trackFacebookLoginSignupEvents'] ??
            Constants.trackFacebookLoginSignupEvents;

    Constants.invitePopupOnSendYapToAnyone =
        data['invitePopupOnSendYapToAnyone'] ??
            Constants.invitePopupOnSendYapToAnyone;
    Constants.inviteImessageSendYapToAnyone =
        data['inviteImessageSendYapToAnyone'] ??
            Constants.inviteImessageSendYapToAnyone;
    Constants.invitePopupOnSendYapToAnyoneTitle =
        data['invitePopupOnSendYapToAnyoneTitle'] ??
            Constants.invitePopupOnSendYapToAnyoneTitle;
    Constants.invitePopupOnSendYapToAnyoneSubTitle =
        data['invitePopupOnSendYapToAnyoneSubTitle'] ??
            Constants.invitePopupOnSendYapToAnyoneSubTitle;
    Constants.invitePopupOnSendYapToAnyoneBtnTitle =
        data['invitePopupOnSendYapToAnyoneBtnTitle'] ??
            Constants.invitePopupOnSendYapToAnyoneBtnTitle;

    Constants.questionFlow = data['questionFlow'] != null
        ? QuestionFlow.fromJson(data['questionFlow'])
        : Constants.questionFlow;

    if (data['questionFlow'] != null) {
      Constants.questionFlow = QuestionFlow.fromJson(data['questionFlow']);
    }

    Constants.questionScreenTollTipAfterConsicutiveSkip =
        data['questionScreenTollTipAfterConsicutiveSkip'] ??
            Constants.questionScreenTollTipAfterConsicutiveSkip;
    Constants.maxToolTipShownTimes =
        data['maxToolTipShownTimes'] ?? Constants.maxToolTipShownTimes;
    Constants.toolTipStr = data['toolTipStr'] ?? Constants.toolTipStr;
    Constants.sendYapToUserProductId =
        data['sendYapToUserProductId'] ?? Constants.sendYapToUserProductId;
    Constants.toolTipDurationMilis =
        data['toolTipDurationMilis'] ?? Constants.toolTipDurationMilis;
    Constants.inboxShareCount =
        data['inboxShareCount'] ?? Constants.inboxShareCount;
    Constants.yapShareCount = data['yapShareCount'] ?? Constants.yapShareCount;

    if (data['shareTextsInsta'] != null && data['shareTextsInsta'] is List) {
      Constants.shareTextsInsta = [];
      for (var ele in (data['shareTextsInsta'] as List)) {
        Constants.shareTextsInsta.add(ele);
      }
    }

    if (data['shareTextsSnapchat'] != null &&
        data['shareTextsSnapchat'] is List) {
      Constants.shareTextsSnapchat = [];
      for (var ele in (data['shareTextsSnapchat'] as List)) {
        Constants.shareTextsSnapchat.add(ele);
      }
    }

    if (data['imgUrlsShareInstagram'] != null &&
        data['imgUrlsShareInstagram'] is List) {
      Constants.imgUrlsShareInstagram = [];
      for (var ele in (data['imgUrlsShareInstagram'] as List)) {
        Constants.imgUrlsShareInstagram.add(ele);
      }
    }

    if (data['imgUrlsShareSnapchat'] != null &&
        data['imgUrlsShareSnapchat'] is List) {
      Constants.imgUrlsShareSnapchat = [];
      for (var ele in (data['imgUrlsShareSnapchat'] as List)) {
        Constants.imgUrlsShareSnapchat.add(ele);
      }
    }

    if (data['btnTextsShareInstagram'] != null &&
        data['btnTextsShareInstagram'] is List) {
      Constants.btnTextsShareInstagram = [];
      for (var ele in (data['btnTextsShareInstagram'] as List)) {
        Constants.btnTextsShareInstagram.add(ele);
      }
    }

    if (data['btnTextsShareSnapchat'] != null &&
        data['btnTextsShareSnapchat'] is List) {
      Constants.btnTextsShareSnapchat = [];
      for (var ele in (data['btnTextsShareSnapchat'] as List)) {
        Constants.btnTextsShareSnapchat.add(ele);
      }
    }

    Constants.inviteScreenFinalInviteFirstAfter =
        data['inviteScreenFinalInviteFirstAfter'] ??
            Constants.inviteScreenFinalInviteFirstAfter;
    Constants.shareBtnTxtReveal =
        data['shareBtnTxtReveal'] ?? Constants.shareBtnTxtReveal;
    Constants.shareBottomSheetTitle =
        data['shareBottomSheetTitle'] ?? Constants.shareBottomSheetTitle;
    Constants.linkCopiedToClipboard =
        data['linkCopiedToClipboard'] ?? Constants.linkCopiedToClipboard;
    Constants.questionEmptyShareInstagram =
        data['questionEmptyShareInstagram'] ??
            Constants.questionEmptyShareInstagram;
    Constants.shareInstaQuestionLoadAfter =
        data['shareInstaQuestionLoadAfter'] ??
            Constants.shareInstaQuestionLoadAfter;
    Constants.bringYourFriendsTxt =
        data['bringYourFriendsTxt'] ?? Constants.bringYourFriendsTxt;
    Constants.fallbackScreenshotWidgetWait =
        data['fallbackScreenshotWidgetWait'] ??
            Constants.fallbackScreenshotWidgetWait;
    Constants.shareSheetInboxImgLoadTime = data['shareSheetInboxImgLoadTime'] ??
        Constants.shareSheetInboxImgLoadTime;
    Constants.SendYapDirectlyPrice =
        data['SendYapDirectlyPrice'] ?? Constants.SendYapDirectlyPrice;

    Constants.AlwaysCopyOnBackground =
        data['AlwaysCopyOnBackground'] ?? Constants.AlwaysCopyOnBackground;
  }
}
