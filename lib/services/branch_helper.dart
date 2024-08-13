import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:yap/utils/constants.dart';

class BranchHelper {
  BranchHelper._internal();

  static BranchHelper get instance => _instance;

  static final _instance = BranchHelper._internal();

  Future<String> createLink(
      {String title = '', String desc = '', String imgPath = ''}) async {
    BranchUniversalObject buo = BranchUniversalObject(
      canonicalIdentifier: 'flutter/branch',
      //canonicalUrl: '',
      title: title,
      imageUrl:
          imgPath != '' ? '${Constants.inviteImgBaseUrl}$imgPath' : imgPath,
      contentDescription: desc,
      publiclyIndex: true,
      locallyIndex: true,
    );
    BranchLinkProperties lp = BranchLinkProperties(feature: 'sharing');
    lp.addControlParam('\$uri_redirect_mode', '1');
    BranchResponse response =
        await FlutterBranchSdk.getShortUrl(buo: buo, linkProperties: lp);
    if (response.success) {
      return response.result;
    }
    throw Error();
  }
}
