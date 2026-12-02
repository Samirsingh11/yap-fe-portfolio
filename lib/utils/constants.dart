import 'package:flutter/material.dart';
import 'package:yap/features/auth/enum/question_flow.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';

class Constants {
  static Duration otpExpirationDuration = const Duration(seconds: 30);
  static const screenTransitionDuration = Duration(milliseconds: 600);

  static const firstNameLimit = 30;
  static const lastNameLimit = 30;

  static const smileEmojiUrl =
      'https://cdn.pixabay.com/photo/2016/11/29/12/13/fence-1869401_1280.jpg';

  static const faq = '';
  // static const termsOfUse = 'https://portfolio.example.invalid/terms_of_service';
  // static const privaryPolicy = 'https://portfolio.example.invalid/privacy_policy';
  // static const aboutUs = 'https://portfolio.example.invalid/';

  static const minImageAspectRatio = 0.5;
  static const maxImageAspectRatio = 1.5;

  static const faqLink = 'https://portfolio.example.invalid/faq';
  static const helpAndSupportLink = 'https://portfolio.example.invalid/email_us';
  static const tncLink = 'https://portfolio.example.invalid/terms_of_service';
  static const privacyPolicyLink = 'https://portfolio.example.invalid/privacy_policy';
  static const aboutUsLink = 'https://portfolio.example.invalid';

  // ignore: unused_field
  // static const _devApiBaseUrl = 'https://portfolio.example.invalid/';
  static const _devApiBaseUrl = 'http://127.0.0.1:3000/';

  // img
  static const profilePicErrorPngPath = 'assets/images/profilePicError.png';

  // ignore: unused_field
  static const _productionApiBaseUrl = 'https://portfolio.example.invalid/';
  static const _productionApiBaseUrlInd = 'https://portfolio.example.invalid/';
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:3000/',
  );

  static const isDevApp = apiBaseUrl == _devApiBaseUrl;

  static const defaultDioConnectTimeout = Duration(seconds: 30);
  static const defaultDioSendTimeout = Duration(seconds: 30);
  static const defaultDioReceiveTimeout = Duration(seconds: 30);

  static const apiHealthCheckPath = '/app/health';
  static const appInstallPath = '/constants/update_count';

  static RegExp get linkRegex => RegExp(
        '(${r"""(?<=[\s"'.(){}[\]!?&|<>*^%$#+=,:;`~\/\\\n-]|^)(?:https?:\/\/[^ .\s".<>`\\\n]+(?:\.[^ .\s".<>`\\\n]+)*|www\.[^ .\s"'.:(){}[\]!?&|<>*^%$#@+=,:;`~\\\n\/]+\.[^ .\s".<>`\\\n]+(?:\.[^ .\s".<>`\\\n]+)*)([^ \s"'.(){}[\]!?<>^,:;`\\\n])(?=[\s"'.(){}[\]!?&|<>*^%$#@+=,:;`~\\\n-]|$)"""})|(${r"""(?<=[\s"'.(){}[\]!?&|<>*^%$#+=,:;`~\/\\\n-]|^)(?:(?:https?|ftp):\/\/)?(?:[\w/\-?=%]+\.)+("""}${Constants.lateInittlds.join('|')}${r""")(?=[\s"'.(){}[\]!?&|<>*^%$#@+=,:;`~\\\n-]|$)"""})',
      );

  static final emojiRegex = RegExp(
    r'[#*0-9]\uFE0F?\u20E3|[\xA9\xAE\u203C\u2049\u2122\u2139\u2194-\u2199\u21A9\u21AA\u231A\u231B\u2328\u23CF\u23ED-\u23EF\u23F1\u23F2\u23F8-\u23FA\u24C2\u25AA\u25AB\u25B6\u25C0\u25FB\u25FC\u25FE\u2600-\u2604\u260E\u2611\u2614\u2615\u2618\u2620\u2622\u2623\u2626\u262A\u262E\u262F\u2638-\u263A\u2640\u2642\u2648-\u2653\u265F\u2660\u2663\u2665\u2666\u2668\u267B\u267E\u267F\u2692\u2694-\u2697\u2699\u269B\u269C\u26A0\u26A7\u26AA\u26B0\u26B1\u26BD\u26BE\u26C4\u26C8\u26CF\u26D1\u26D3\u26E9\u26F0-\u26F5\u26F7\u26F8\u26FA\u2702\u2708\u2709\u270F\u2712\u2714\u2716\u271D\u2721\u2733\u2734\u2744\u2747\u2757\u2763\u27A1\u2934\u2935\u2B05-\u2B07\u2B1B\u2B1C\u2B55\u3030\u303D\u3297\u3299]\uFE0F?|[\u261D\u270C\u270D](?:\uFE0F|\uD83C[\uDFFB-\uDFFF])?|[\u270A\u270B](?:\uD83C[\uDFFB-\uDFFF])?|[\u23E9-\u23EC\u23F0\u23F3\u25FD\u2693\u26A1\u26AB\u26C5\u26CE\u26D4\u26EA\u26FD\u2705\u2728\u274C\u274E\u2753-\u2755\u2795-\u2797\u27B0\u27BF\u2B50]|\u26F9(?:\uFE0F|\uD83C[\uDFFB-\uDFFF])?(?:\u200D[\u2640\u2642]\uFE0F?)?|\u2764\uFE0F?(?:\u200D(?:\uD83D\uDD25|\uD83E\uDE79))?|\uD83C(?:[\uDC04\uDD70\uDD71\uDD7E\uDD7F\uDE02\uDE37\uDF21\uDF24-\uDF2C\uDF36\uDF7D\uDF96\uDF97\uDF99-\uDF9B\uDF9E\uDF9F\uDFCD\uDFCE\uDFD4-\uDFDF\uDFF5\uDFF7]\uFE0F?|[\uDF85\uDFC2\uDFC7](?:\uD83C[\uDFFB-\uDFFF])?|[\uDFC3\uDFC4\uDFCA](?:\uD83C[\uDFFB-\uDFFF])?(?:\u200D[\u2640\u2642]\uFE0F?)?|[\uDFCB\uDFCC](?:\uFE0F|\uD83C[\uDFFB-\uDFFF])?(?:\u200D[\u2640\u2642]\uFE0F?)?|[\uDCCF\uDD8E\uDD91-\uDD9A\uDE01\uDE1A\uDE2F\uDE32-\uDE36\uDE38-\uDE3A\uDE50\uDE51\uDF00-\uDF20\uDF2D-\uDF35\uDF37-\uDF7C\uDF7E-\uDF84\uDF86-\uDF93\uDFA0-\uDFC1\uDFC5\uDFC6\uDFC8\uDFC9\uDFCF-\uDFD3\uDFE0-\uDFF0\uDFF8-\uDFFF]|\uDDE6\uD83C[\uDDE8-\uDDEC\uDDEE\uDDF1\uDDF2\uDDF4\uDDF6-\uDDFA\uDDFC\uDDFD\uDDFF]|\uDDE7\uD83C[\uDDE6\uDDE7\uDDE9-\uDDEF\uDDF1-\uDDF4\uDDF6-\uDDF9\uDDFB\uDDFC\uDDFE\uDDFF]|\uDDE8\uD83C[\uDDE6\uDDE8\uDDE9\uDDEB-\uDDEE\uDDF0-\uDDF5\uDDF7\uDDFA-\uDDFF]|\uDDE9\uD83C[\uDDEA\uDDEC\uDDEF\uDDF0\uDDF2\uDDF4\uDDFF]|\uDDEA\uD83C[\uDDE6\uDDE8\uDDEA\uDDEC\uDDED\uDDF7-\uDDFA]|\uDDEB\uD83C[\uDDEE-\uDDF0\uDDF2\uDDF4\uDDF7]|\uDDEC\uD83C[\uDDE6\uDDE7\uDDE9-\uDDEE\uDDF1-\uDDF3\uDDF5-\uDDFA\uDDFC\uDDFE]|\uDDED\uD83C[\uDDF0\uDDF2\uDDF3\uDDF7\uDDF9\uDDFA]|\uDDEE\uD83C[\uDDE8-\uDDEA\uDDF1-\uDDF4\uDDF6-\uDDF9]|\uDDEF\uD83C[\uDDEA\uDDF2\uDDF4\uDDF5]|\uDDF0\uD83C[\uDDEA\uDDEC-\uDDEE\uDDF2\uDDF3\uDDF5\uDDF7\uDDFC\uDDFE\uDDFF]|\uDDF1\uD83C[\uDDE6-\uDDE8\uDDEE\uDDF0\uDDF7-\uDDFB\uDDFE]|\uDDF2\uD83C[\uDDE6\uDDE8-\uDDED\uDDF0-\uDDFF]|\uDDF3\uD83C[\uDDE6\uDDE8\uDDEA-\uDDEC\uDDEE\uDDF1\uDDF4\uDDF5\uDDF7\uDDFA\uDDFF]|\uDDF4\uD83C\uDDF2|\uDDF5\uD83C[\uDDE6\uDDEA-\uDDED\uDDF0-\uDDF3\uDDF7-\uDDF9\uDDFC\uDDFE]|\uDDF6\uD83C\uDDE6|\uDDF7\uD83C[\uDDEA\uDDF4\uDDF8\uDDFA\uDDFC]|\uDDF8\uD83C[\uDDE6-\uDDEA\uDDEC-\uDDF4\uDDF7-\uDDF9\uDDFB\uDDFD-\uDDFF]|\uDDF9\uD83C[\uDDE6\uDDE8\uDDE9\uDDEB-\uDDED\uDDEF-\uDDF4\uDDF7\uDDF9\uDDFB\uDDFC\uDDFF]|\uDDFA\uD83C[\uDDE6\uDDEC\uDDF2\uDDF3\uDDF8\uDDFE\uDDFF]|\uDDFB\uD83C[\uDDE6\uDDE8\uDDEA\uDDEC\uDDEE\uDDF3\uDDFA]|\uDDFC\uD83C[\uDDEB\uDDF8]|\uDDFD\uD83C\uDDF0|\uDDFE\uD83C[\uDDEA\uDDF9]|\uDDFF\uD83C[\uDDE6\uDDF2\uDDFC]|\uDFF3\uFE0F?(?:\u200D(?:\u26A7\uFE0F?|\uD83C\uDF08))?|\uDFF4(?:\u200D\u2620\uFE0F?|\uDB40\uDC67\uDB40\uDC62\uDB40(?:\uDC65\uDB40\uDC6E\uDB40\uDC67|\uDC73\uDB40\uDC63\uDB40\uDC74|\uDC77\uDB40\uDC6C\uDB40\uDC73)\uDB40\uDC7F)?)|\uD83D(?:[\uDC08\uDC26](?:\u200D\u2B1B)?|[\uDC3F\uDCFD\uDD49\uDD4A\uDD6F\uDD70\uDD73\uDD76-\uDD79\uDD87\uDD8A-\uDD8D\uDDA5\uDDA8\uDDB1\uDDB2\uDDBC\uDDC2-\uDDC4\uDDD1-\uDDD3\uDDDC-\uDDDE\uDDE1\uDDE3\uDDE8\uDDEF\uDDF3\uDDFA\uDECB\uDECD-\uDECF\uDEE0-\uDEE5\uDEE9\uDEF0\uDEF3]\uFE0F?|[\uDC42\uDC43\uDC46-\uDC50\uDC66\uDC67\uDC6B-\uDC6D\uDC72\uDC74-\uDC76\uDC78\uDC7C\uDC83\uDC85\uDC8F\uDC91\uDCAA\uDD7A\uDD95\uDD96\uDE4C\uDE4F\uDEC0\uDECC](?:\uD83C[\uDFFB-\uDFFF])?|[\uDC6E\uDC70\uDC71\uDC73\uDC77\uDC81\uDC82\uDC86\uDC87\uDE45-\uDE47\uDE4B\uDE4D\uDE4E\uDEA3\uDEB4-\uDEB6](?:\uD83C[\uDFFB-\uDFFF])?(?:\u200D[\u2640\u2642]\uFE0F?)?|[\uDD74\uDD90](?:\uFE0F|\uD83C[\uDFFB-\uDFFF])?|[\uDC00-\uDC07\uDC09-\uDC14\uDC16-\uDC25\uDC27-\uDC3A\uDC3C-\uDC3E\uDC40\uDC44\uDC45\uDC51-\uDC65\uDC6A\uDC79-\uDC7B\uDC7D-\uDC80\uDC84\uDC88-\uDC8E\uDC90\uDC92-\uDCA9\uDCAB-\uDCFC\uDCFF-\uDD3D\uDD4B-\uDD4E\uDD50-\uDD67\uDDA4\uDDFB-\uDE2D\uDE2F-\uDE34\uDE37-\uDE44\uDE48-\uDE4A\uDE80-\uDEA2\uDEA4-\uDEB3\uDEB7-\uDEBF\uDEC1-\uDEC5\uDED0-\uDED2\uDED5-\uDED7\uDEDC-\uDEDF\uDEEB\uDEEC\uDEF4-\uDEFC\uDFE0-\uDFEB\uDFF0]|\uDC15(?:\u200D\uD83E\uDDBA)?|\uDC3B(?:\u200D\u2744\uFE0F?)?|\uDC41\uFE0F?(?:\u200D\uD83D\uDDE8\uFE0F?)?|\uDC68(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:\uDC8B\u200D\uD83D)?\uDC68|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D(?:[\uDC68\uDC69]\u200D\uD83D(?:\uDC66(?:\u200D\uD83D\uDC66)?|\uDC67(?:\u200D\uD83D[\uDC66\uDC67])?)|[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uDC66(?:\u200D\uD83D\uDC66)?|\uDC67(?:\u200D\uD83D[\uDC66\uDC67])?)|\uD83E[\uDDAF-\uDDB3\uDDBC\uDDBD])|\uD83C(?:\uDFFB(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:\uDC8B\u200D\uD83D)?\uDC68\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D\uDC68\uD83C[\uDFFC-\uDFFF])))?|\uDFFC(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:\uDC8B\u200D\uD83D)?\uDC68\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D\uDC68\uD83C[\uDFFB\uDFFD-\uDFFF])))?|\uDFFD(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:\uDC8B\u200D\uD83D)?\uDC68\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D\uDC68\uD83C[\uDFFB\uDFFC\uDFFE\uDFFF])))?|\uDFFE(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:\uDC8B\u200D\uD83D)?\uDC68\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D\uDC68\uD83C[\uDFFB-\uDFFD\uDFFF])))?|\uDFFF(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:\uDC8B\u200D\uD83D)?\uDC68\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D\uDC68\uD83C[\uDFFB-\uDFFE])))?))?|\uDC69(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:\uDC8B\u200D\uD83D)?[\uDC68\uDC69]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D(?:[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uDC66(?:\u200D\uD83D\uDC66)?|\uDC67(?:\u200D\uD83D[\uDC66\uDC67])?|\uDC69\u200D\uD83D(?:\uDC66(?:\u200D\uD83D\uDC66)?|\uDC67(?:\u200D\uD83D[\uDC66\uDC67])?))|\uD83E[\uDDAF-\uDDB3\uDDBC\uDDBD])|\uD83C(?:\uDFFB(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:[\uDC68\uDC69]|\uDC8B\u200D\uD83D[\uDC68\uDC69])\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D[\uDC68\uDC69]\uD83C[\uDFFC-\uDFFF])))?|\uDFFC(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:[\uDC68\uDC69]|\uDC8B\u200D\uD83D[\uDC68\uDC69])\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D[\uDC68\uDC69]\uD83C[\uDFFB\uDFFD-\uDFFF])))?|\uDFFD(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:[\uDC68\uDC69]|\uDC8B\u200D\uD83D[\uDC68\uDC69])\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D[\uDC68\uDC69]\uD83C[\uDFFB\uDFFC\uDFFE\uDFFF])))?|\uDFFE(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:[\uDC68\uDC69]|\uDC8B\u200D\uD83D[\uDC68\uDC69])\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D[\uDC68\uDC69]\uD83C[\uDFFB-\uDFFD\uDFFF])))?|\uDFFF(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D\uD83D(?:[\uDC68\uDC69]|\uDC8B\u200D\uD83D[\uDC68\uDC69])\uD83C[\uDFFB-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83D[\uDC68\uDC69]\uD83C[\uDFFB-\uDFFE])))?))?|\uDC6F(?:\u200D[\u2640\u2642]\uFE0F?)?|\uDD75(?:\uFE0F|\uD83C[\uDFFB-\uDFFF])?(?:\u200D[\u2640\u2642]\uFE0F?)?|\uDE2E(?:\u200D\uD83D\uDCA8)?|\uDE35(?:\u200D\uD83D\uDCAB)?|\uDE36(?:\u200D\uD83C\uDF2B\uFE0F?)?)|\uD83E(?:[\uDD0C\uDD0F\uDD18-\uDD1F\uDD30-\uDD34\uDD36\uDD77\uDDB5\uDDB6\uDDBB\uDDD2\uDDD3\uDDD5\uDEC3-\uDEC5\uDEF0\uDEF2-\uDEF8](?:\uD83C[\uDFFB-\uDFFF])?|[\uDD26\uDD35\uDD37-\uDD39\uDD3D\uDD3E\uDDB8\uDDB9\uDDCD-\uDDCF\uDDD4\uDDD6-\uDDDD](?:\uD83C[\uDFFB-\uDFFF])?(?:\u200D[\u2640\u2642]\uFE0F?)?|[\uDDDE\uDDDF](?:\u200D[\u2640\u2642]\uFE0F?)?|[\uDD0D\uDD0E\uDD10-\uDD17\uDD20-\uDD25\uDD27-\uDD2F\uDD3A\uDD3F-\uDD45\uDD47-\uDD76\uDD78-\uDDB4\uDDB7\uDDBA\uDDBC-\uDDCC\uDDD0\uDDE0-\uDDFF\uDE70-\uDE7C\uDE80-\uDE88\uDE90-\uDEBD\uDEBF-\uDEC2\uDECE-\uDEDB\uDEE0-\uDEE8]|\uDD3C(?:\u200D[\u2640\u2642]\uFE0F?|\uD83C[\uDFFB-\uDFFF])?|\uDDD1(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\uD83C[\uDF3E\uDF73\uDF7C\uDF84\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83E\uDDD1))|\uD83C(?:\uDFFB(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D(?:\uD83D\uDC8B\u200D)?\uD83E\uDDD1\uD83C[\uDFFC-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF84\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83E\uDDD1\uD83C[\uDFFB-\uDFFF])))?|\uDFFC(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D(?:\uD83D\uDC8B\u200D)?\uD83E\uDDD1\uD83C[\uDFFB\uDFFD-\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF84\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83E\uDDD1\uD83C[\uDFFB-\uDFFF])))?|\uDFFD(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D(?:\uD83D\uDC8B\u200D)?\uD83E\uDDD1\uD83C[\uDFFB\uDFFC\uDFFE\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF84\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83E\uDDD1\uD83C[\uDFFB-\uDFFF])))?|\uDFFE(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D(?:\uD83D\uDC8B\u200D)?\uD83E\uDDD1\uD83C[\uDFFB-\uDFFD\uDFFF]|\uD83C[\uDF3E\uDF73\uDF7C\uDF84\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83E\uDDD1\uD83C[\uDFFB-\uDFFF])))?|\uDFFF(?:\u200D(?:[\u2695\u2696\u2708]\uFE0F?|\u2764\uFE0F?\u200D(?:\uD83D\uDC8B\u200D)?\uD83E\uDDD1\uD83C[\uDFFB-\uDFFE]|\uD83C[\uDF3E\uDF73\uDF7C\uDF84\uDF93\uDFA4\uDFA8\uDFEB\uDFED]|\uD83D[\uDCBB\uDCBC\uDD27\uDD2C\uDE80\uDE92]|\uD83E(?:[\uDDAF-\uDDB3\uDDBC\uDDBD]|\uDD1D\u200D\uD83E\uDDD1\uD83C[\uDFFB-\uDFFF])))?))?|\uDEF1(?:\uD83C(?:\uDFFB(?:\u200D\uD83E\uDEF2\uD83C[\uDFFC-\uDFFF])?|\uDFFC(?:\u200D\uD83E\uDEF2\uD83C[\uDFFB\uDFFD-\uDFFF])?|\uDFFD(?:\u200D\uD83E\uDEF2\uD83C[\uDFFB\uDFFC\uDFFE\uDFFF])?|\uDFFE(?:\u200D\uD83E\uDEF2\uD83C[\uDFFB-\uDFFD\uDFFF])?|\uDFFF(?:\u200D\uD83E\uDEF2\uD83C[\uDFFB-\uDFFE])?))?)',
  );

  static final premiumCardImg = [
    'assets/images/premium_1.png',
    'assets/images/premium_2.png',
    'assets/images/premium_3.png',
    'assets/images/premium_4.png',
    'assets/images/premium_5.png',
  ];

  static const quadraints = 10;
  // not for init
  static late int? AuthUserId = null;

  static late String secret;

  static Map<int, String> inviteLinkData = {};

  static late bool lateInitCheckMsgConditionForUnauthorizedStatusCode = false;
  static late Duration? lateInitdioSendTimeoutS3Upload =
      const Duration(seconds: 60000);
  static late Duration? lateInitdioReceiveTimeoutS3Upload =
      Duration(seconds: 60000);
  static late bool lateInituseS3UploadSuccessChecks = true;
  static late bool lateInitclearMemoryCacheOnImageLoadError = true;
  static late bool lateInituseCachedImage = true;
  static late String lateInitSvTimezone = 'UTC';
  static late List<String> lateInittlds = [];

  static late int lateInitFirstNameChangeCount = 2;
  static late int lateInitLastNameChangeCount = 2;
  static late int lateInitGenderChangeCount = 2;
  static late int lateInitGradeChangeCount = 5;
  static late int lateInitInstiChangeCount = 2;

  static late int lateInitTotalContactsInvite = 3;

  static late String lateInitWaitlistScreenTitle = 'good things';
  static late String? lateInitWaitlistScreenSubTitle = 'are worth the wait';
  static late int lateInitWaitlistScreenNumber = 30;
  static late String? lateInitWaitlistScreenImg = null;
  static late String? lateInitInstaAppId = 'abc';

  // settings page
  static late String lateInitShareAppCopy =
      'hey, check out the Yap app to see who is yapping about you:\nhttps://portfolio.example.invalid/';
  static late String lateInitRateAppLink =
      'https://apps.apple.com/app/yap-see-who-is-yapping/id0';
  static late String lateInitBuyMeACoffeeLink =
      'https://portfolio.example.invalid/support';

  static late String lateInitInstagramAttributionURL = 'https://portfolio.example.invalid/';

  static late bool showInstagramShare = false;
  static late bool instagramInstalled = false;

  static late Map<String, int> notifsProcessed = {};

  // colors
  static late List<Color> lateInitColorPalette = const [
    Color(0xFF1AD3FF),
    Color(0xFFC87FFF),
    Color(0xffFC669E),
    Color(0xffFF8736),
    Color(0xffFF8736),
    Color(0xffFF8736)
  ];

  static late List<Color> lateInitShareDripColors = const [
    Color(0xFF1AD3FF),
    Color(0xFFC87FFF),
    Color(0xffFC669E),
    Color(0xffFF8736),
    Color(0xffFF8736),
    Color(0xffFF8736)
  ];

  static late List<List<Color>> initialsColorsBackgroundGradient = [
    const [
      Color(0xFFAB59EC),
      Color(0xFFDA5F6E),
    ],
    const [Color(0xff59E3EC), Color(0xff5F6CDA)]
  ];

  static late int inviteScreenCacheTtlSeconds = 60 * 15;

  static late int snapchatLimit = 15;

  static late String settingsScreenShareText =
      'hey, check out the Yap app:\nhttps://portfolio.example.invalid/';

  static late String profileScreenOtherProfileShareText =
      'hey, check out <First name>’s profile on Yap: https://portfolio.example.invalid/';

  final profileScreenOtherProfileShareTextFunc = ({required String name}) =>
      profileScreenOtherProfileShareText.replaceAll('<First name>', name ?? '');

  static late String profileScreenSameProfileShareText =
      'hey, check out my profile on Yap:\nhttps://portfolio.example.invalid/';

  static late String friendsTileShareText =
      'hey, check out <First name>’s profile on Yap: <link>';

  final friendsTileShareTextFunc = (String name, String link) =>
      friendsTileShareText
          .replaceAll('<First name>', name)
          .replaceAll('<link>', link);
  // 'hey, check out <First name>’s profile on Yap: <link>';

  static late String inboxScreenInviteFinalStrBtnTxt =
      'invite friends to reveal name';

  static late String transcationScreenEmptyStateTitle =
      'there aren\'t any purchases yet';
  static late String transcationScreenEmptyStateSubTitle =
      'get premium now and enjoy some exclusive features!';

  static late String locationRejectMessage =
      'this app only works with friends, location helps us identify your friends';

  static late String contactsRejectMessage =
      'this app only works with friends, contacts helps us identify your friends';

  static late String contactAccessInviteFromBehalfStr =
      'yap literally only works with friends, we will invite your friends on your behalf';

  static late int searchDebouncerMilis = 250;

  // from here

  static late String profileScreenErrorMessageTitle =
      'uh oh! looks like something broke';
  static late String profileScreenErrorMessageSubtitle = 'try again shortly';

  static late int imgLoadTimeMilis = 5 * 1000; // make this less

  static late String inviteImgBaseUrl = 'http://portfolio.example.invalid/';

  static late String sharePersonalCardSubtitle = 'see who’s yapping about you';

  static late List<String> premiumSubtitles = [
    'reveal 3 names per week',
    'double your coins on polls',
    'get 5 hints per week',
    'get 350 coins per week',
    'get 2 rewinds per week'
  ];

  static late List<String> premiumIconsUrls = [];

  static late int MilisInboxLoadTime = 0;

  static late String? qrImageLInk = null;

  static late int inviteWithDripTimeOutMilis = 0;

  static late String shareQuestionPrompt =
      'count on them to always ask only the important questions';

  static late String? shareQuestionImgUrl = null;

  static late String shareQuestionEmoji = '🤌';

  static late String InviteType3ShareText =
      'someone from <Sender Institute> is yapping about you';

  final InviteType3ShareTextGet = (String insti) =>
      InviteType3ShareText.replaceAll('<Sender Institute>', insti);

  static late String InviteType2ShareText = 'add me on yap';

  static late String InviteType1ShareText = 'get this app';

  static late String yapInstiName = 'yap Insti';

  static late String yapUserStr = 'yap user';

  static late String yapAppDeeplink = 'https://portfolio.example.invalid/';

  static late String embeddedTitleDeeplink = 'early access invite';

  static late double shareType1ImageQuality = 1.0;
  static late double shareType2ImageQuality = 1.0;
  static late double shareType3ImageQuality = 1.0;

  static late int inviteQueEmojiImgTimeoutMilis = 500;

  static late String errorMessage =
      'Oops, something went wrong. Please try again later or contact support if the issue continues.';
  static late String logoutErrorMessage =
      'Oops, you\'ve been logged out! Time to log back in and start yapping';

  static late bool showCanDonate = true;

  static late bool inAppWebView = false;

  static late int eventsGapMinutes = 1;

  static late Map<dynamic, dynamic>? socialShareData = {};

  static late bool InitializeMixPannel = true;
  static late bool InitializeBranch = true;

  static String? mixPannelToken = null;

  static String inviteLink = 'https://portfolio.example.invalid/';

  static late String permissionSettingsScreenTitle = 'see who’s yapping around';
  static late String permissionSettingsScreenSubTitle =
      'your privacy is our top priority. we use these access to improve your experience on the app and do not share it with any third parties';

  static late String notificationbottomSheetTitle =
      'stay in the loop on everything';
  static late String notificationbottomSheetSubtitle =
      'turn on notifications, so you don\'t miss what your friends are yapping about';
  static late String notificationBtnText = 'turn on notifications';

  static late String permissionSettingsScreenBtnText = 'go to settings';
  static late String permissionSettingsScreenLocationTitle =
      'location helps us suggest friends from nearby institutions on the app';
  static late String permissionSettingsScreenContactTitle =
      'we take contact access to make your suggestions better';

  static late int notificationPopupDuration = 60 * 60 * 1000;

  static late bool awaitForContacts = false;

  static late bool showUpdatePopup = false;
  static late String showUpdateBannerPopupTitle = 'Yap became even cooler';
  static late String showUpdateBannerPopupSubTitle =
      'update the app to to start yapping';
  static late String showUpdateBannerPopupBtnTxt = 'update now';
  static late bool showUpdatePopNotForce = true;

  static late int otherUserObjRefresh = 20 * 1000;
  static late String snapchatDefaultUrl = 'https://www.snapchat.com/add/';
  static late bool showDeleteAccbottomSheetModal = false;
  static late bool onRequestEncCheck = false;

  static late bool showPremiumPopUpOnPayButton = true;
  static late bool showPremiumPopupTos = true;
  static late String premiumExplainerCardPopupTitle = 'get premium';

  static late bool showPremiumPage = true;

  static late String donationSubtitle =
      'your kind donation supports our developers.\nno app content included.';

  static late String snapchatShareText = '';

  static late bool snapchatShareEnabled = true;

  static late double inboxScreenShotHeight = 454;
  static late double inboxScreenShotWidth = 320;

  static late double inboxScreenshotQuality = 3.0;

  static late bool notificationPermissionDeniedBannerShow = true;

  static late String signupPhoneNumberScreenHintText = '0000000000';

  static late int MultipleSwitchAnimationSetStateDebouncerMilis = 500;
  static late int MultipleSwitchAnimationSetStateDebouncerFallBackMilis = 1000;

  static late int SingleSwitchAnimationSetStateDebouncerMilis = 500;
  static late int SingleSwitchAnimationSetStateDebouncerFallBackMilis = 650;
  static late int SingleSwitchAnimationSetStateDebouncerFinalWaitMilis = 1000;

  static late bool questionColorShow = true;

  static late String friendsPageTitle = 'friends';

  static late String friendsPageEmptyStateTitle = 'no activity here';
  static late String? friendsPageEmptyStateSubtitle = null;

  static late int sendYapDirectlyProductId = 4;

  static late String? questionScreenToSendYapBtnText = 'send yap';
  static late String? questionScreenToSendYapsearchFieldPage = 'search friends';
  static late String? questionScreenToSendYapsubtitle =
      'select someone to send a YAP';
  static late String? questionScreenToSendYaptitle =
      'send a YAP to someone directly';

  static late bool sendYapToSomeoneQuestionScreen = true;

  static late bool friendsPageVisible = true;

  static late bool relationCheck = false;

  static late List<RelationsStatusEnum> relationsStatusChecks = [
    RelationsStatusEnum.approved,
    RelationsStatusEnum.sent
  ];

  static late bool friendsSearch = false;
  static late String deactivateAccPopupTitle = 'deactivate account?';
  static late String deactivateAccPopup =
      'your friends will not be able to see your account. you can reactivate your account by logging in again.';
  static late String delAccListtitle = 'delete your account?';
  static late String delAccListSubtitle =
      'all account information will be deleted, this cannot be undone or recovered';
  static late String delAccSecondTitle = 'are you sure?';
  static late String delAccSecondSubTitle =
      'you can deactivate your account instead';

  static late String delAccFinalPopupTitle =
      'are you sure you want to delete your account?';
  static late String delAccFinalPopupSubtitle =
      'your friends will not be able to see your account. you can reactivate your account by logging in again.';

  static late bool initializeFacebookAppevents = true;

  static late bool trackFacebookLoginSignupEvents = true;

  static late bool invitePopupOnSendYapToAnyone = true;
  static late bool inviteImessageSendYapToAnyone = true;

  static late String invitePopupOnSendYapToAnyoneTitle =
      'oops! <Contact Name> isn\'t on the app yet';
  static late String invitePopupOnSendYapToAnyoneSubTitle =
      'invite them and they\'ll get your YAP anonymously when they join 👀';
  static late String invitePopupOnSendYapToAnyoneBtnTitle = 'invite';

  static late QuestionFlow questionFlow = QuestionFlow.flow1;

  static late int questionScreenTollTipAfterConsicutiveSkip = 2;

  static late int maxToolTipShownTimes = 4;

  static late String toolTipStr = 'send YAP to your friend directly';

  static late int sendYapToUserProductId = 4;

  static late int toolTipDurationMilis = 4 * 1000;

  static late int inboxShareCount = 1;

  static late int yapShareCount = 1;

  static late List<String> shareTextsInsta = [
    'click the <img_path=\'assets/images/insta_text_1.png\',height=20,width=20> button',
    'click the <img_path=\'assets/images/insta_text_2.png\',height=24,width=53> button',
    'paste your link!',
    'frame your link'
  ];
  static late List<String> shareTextsSnapchat = [
    'click the <img_path=\'assets/images/snap_text_1.png\',height=20,width=20> button',
    'click the button',
    'paste your link!',
    'frame your link'
  ];

  static late List<String> imgUrlsShareInstagram = [
    'assets/images/insta_1.png',
    'assets/images/insta_2.png',
    'assets/images/insta_3.png',
    'assets/images/insta_4.png',
  ];
  static late List<String> imgUrlsShareSnapchat = [
    'assets/images/snap_1.png',
    'assets/images/snap_2.png',
    'assets/images/snap_3.png',
    'assets/images/snap_4.png',
  ];

  static late List<String> btnTextsShareInstagram = [
    'next',
    'next',
    'next',
    'share on instagram'
  ];
  static late List<String> btnTextsShareSnapchat = [
    'next',
    'next',
    'next',
    'share on snapchat'
  ];

  static late int inviteScreenFinalInviteFirstAfter = 2000;

  static late String shareBtnTxtReveal = 'reveal full name';

  static late String shareBottomSheetTitle = 'how to share the referral link';

  static late String linkCopiedToClipboard = 'link copied to clipboard!';

  static late bool questionEmptyShareInstagram = true;
  static late int shareInstaQuestionLoadAfter = 15000;

  static late String bringYourFriendsTxt = 'bring your friends';

  static late int fallbackScreenshotWidgetWait = 2000;

  static late int shareSheetInboxImgLoadTime = 5000;

  static late double SendYapDirectlyPrice = 250;

  static late bool AlwaysCopyOnBackground = false;
}
