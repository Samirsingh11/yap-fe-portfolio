import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:snapkit/snapkit.dart';
import 'package:social_share/social_share.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/inbox/model/inbox_question.dart';
import 'package:yap/features/home/inbox/model/inbox_question_options.dart';
import 'package:yap/features/home/invite/invite_screen.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/home/profile/widgets/product_card_builder.dart';
import 'package:yap/features/test/test_screen.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/routeObserver.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_crousels.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_text_image_processor.dart';
import 'package:yap/widgets/custom_toggle.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/loading_overlay.dart';
import 'package:yap/widgets/price_builder.dart';
import 'package:yap/widgets/screenshot_helper.dart';
import 'package:yap/widgets/test_snackbar.dart';

enum ShareMedium { instagram, snapchat }

class InboxQuestionView extends StatefulWidget {
  InboxQuestion data;
  Map<int, InboxQuestion> inboxDataCache;
  final Color bgColor;

  static const id = 'InboxQuestionView';

  InboxQuestionView(
      {super.key,
      required this.data,
      required this.bgColor,
      required this.inboxDataCache});

  @override
  State<InboxQuestionView> createState() => _InboxQuestionViewState();
}

class _InboxQuestionViewState extends State<InboxQuestionView> {
  static const String id = 'InboxQuestionView';

  bool isLoading = false;

  bool bottomSheetOpened = false;
  bool isSnapchatInstalledBool = false;

  Future<bool> isSnapchatInstalled() async {
    Globals.snapkit ??= new Snapkit();

    isSnapchatInstalledBool = Constants.snapchatShareEnabled &&
        (await Globals.snapkit!.isSnapchatInstalled);
    return isSnapchatInstalledBool;
  }

  Widget _buildOption(BuildContext context,
      {required InboxQuestionOption option, required bool? selectedOpt}) {
    final isNotVisible = option.type == 'contact' ? true : false;
    return isNotVisible
        ? Image.asset(
            'assets/images/option_hidden.png',
            width: 154.w,
            height: 60.h,
          )
        : Opacity(
            opacity: selectedOpt != true ? 0.3 : 1,
            child: Container(
              height: 60.h,
              decoration: BoxDecoration(
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFDADADA),
                    offset: Offset(0, 4),
                    blurRadius: 0,
                    spreadRadius: 0,
                    blurStyle: BlurStyle.inner,
                  ),
                ],
                color: context.tokens.staticWhite,
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              child: Row(
                children: [
                  CustomImageHandler(
                    fontSizeFor: 36,
                    width: 36.w,
                    height: 36.h,
                    imageUrl: option.imageUrl,
                    fullName: option.name,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      option.name!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        height: 0.h,
                        fontWeight: FontWeight.w500,
                        color: context.tokens.staticBlack,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildOptionWithoutScale(BuildContext context,
      {required InboxQuestionOption option, required bool? selectedOpt}) {
    final isNotVisible = option.type == 'contact' ? true : false;
    return isNotVisible
        ? Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            width: 60, // Set the container width to match the height
            height: 60,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/option_hidden.png',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
          )
        : Opacity(
            opacity: selectedOpt != true ? 0.3 : 1,
            child: Container(
              width: 154,
              height: 60,
              decoration: BoxDecoration(
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFDADADA),
                    offset: Offset(0, 4),
                    blurRadius: 0,
                    spreadRadius: 0,
                    blurStyle: BlurStyle.inner,
                  ),
                ],
                color: context.tokens.staticWhite,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  CustomImageHandler(
                    fontSizeFor: 36,
                    width: 36,
                    height: 36,
                    imageUrl: option.imageUrl,
                    fullName: option.name,
                    initialsTextStyle: const TextStyle(
                        fontFamily: 'Kalam',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1,
                        color: Color(0xFFFFFFFF)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      option.name!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        height: 0,
                        fontWeight: FontWeight.w500,
                        color: context.tokens.staticBlack,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  @override
  void initState() {
    Globals.mixpannel?.track('inbox detailed page landed', properties: {});

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool loaderbottomSheetOpened = false;
    bool normalbottomSheetOpened = false;

    Uint8List? photoData = Globals.inboxScreenShotcache[widget.data.id];

    bool takingScreeenshot = false;

    Future<void> getScreenShotData() async {
      takingScreeenshot = true;
      await isSnapchatInstalled();
      Completer<void> completer = Completer<void>();

      // screenshotController
      //     .captureFromWidget(
      //   ,
      //   delay: Duration(milliseconds: Constants.MilisInboxLoadTime),
      //   targetSize: ,
      //   pixelRatio: 3.0,
      // )
      //     .then((data) {
      //   photoData = data;
      //   completer.complete();
      // }).catchError((error) {
      //   completer.completeError(error);
      // });

      // await completer.future;

      OverlayEntry? overlayEntry;
      overlayEntry = OverlayEntry(
        builder: (BuildContext context) => Opacity(
          opacity: 0.0,
          child: ScreenshotWidget(
            quality: Constants.inboxScreenshotQuality,
            size: Size(Constants.inboxScreenShotWidth,
                Constants.inboxScreenShotHeight),
            imageLoadTimeMin: Constants.imgLoadTimeMilis,
            onScreenshotTaken: (Uint8List screenShotData) async {
              try {
                photoData = screenShotData;
                if (photoData != null) {
                  Globals.inboxScreenShotcache[widget.data.id] = photoData!;
                }
                completer.complete();
              } catch (e) {
                completer.completeError(e);
              } finally {
                overlayEntry!.remove();
              }
            },
            child: screenshotOptionsWidget(Globals.getContext() ?? context),
          ),
        ),
      );

      final overlay = Globals.navigatorKey.currentState?.overlay;
      if (overlay != null) {
        overlay.insert(overlayEntry);
      } else {
        completer.completeError(Exception('No root overlay found'));
      }

      takingScreeenshot = false;

      return await completer.future;
    }

    void shareButtomSheet(BuildContext context,
        {bool toggle = false, ShareMedium? medium, required int id}) {
      final CustomToggle rootToggleController = CustomToggle();
      final CustomCarouselController _controller = CustomCarouselController();

      bool initial = true;

      CustomBottomSheet.show(
          context: context,
          headHoveringWidgets: toggle == false ||
                  (isSnapchatInstalledBool && Constants.instagramInstalled) ==
                      false
              ? null
              : CustomToggleWidget(
                  firstOptionActiveWidget: CustomImageHandler(
                    fontSizeFor: 31,
                    width: 64.w,
                    height: 31.h,
                    imagePath: 'assets/images/instagram_active.png',
                  ),
                  firstOptionInactiveWidget: CustomImageHandler(
                    fontSizeFor: 31,
                    width: 64.w,
                    height: 31.h,
                    imagePath: 'assets/images/instagram_inactive.png',
                  ),
                  secondOptionActiveWidget: CustomImageHandler(
                    fontSizeFor: 31,
                    width: 64.w,
                    height: 31.h,
                    imagePath: 'assets/images/snapchat_active.png',
                  ),
                  secondOptionInactiveWidget: CustomImageHandler(
                    fontSizeFor: 31,
                    width: 64.w,
                    height: 31.h,
                    imagePath: 'assets/images/snapchat_inactive.png',
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(220)),
                  height: 40,
                  width: 138,
                  controller: rootToggleController,
                ),
          builder: (builder) {
            return ListenableBuilder(
                listenable: rootToggleController,
                builder: (context, state) {
                  final initialMedium = Constants.instagramInstalled
                      ? ShareMedium.instagram
                      : ShareMedium.snapchat;

                  final defaultMedium = initial
                      ? medium ?? initialMedium
                      : rootToggleController.isFirstOptionSelected
                          ? initialMedium
                          : ShareMedium.snapchat;

                  if (initial == false) {
                    Globals.mixpannel?.track('share toggle action taken',
                        properties: {
                          'current_medium': defaultMedium.toString()
                        });
                  }

                  initial = false;

                  medium = defaultMedium;

                  final titleElement = defaultMedium == ShareMedium.instagram
                      ? Constants.shareTextsInsta
                      : Constants.shareTextsSnapchat;
                  final imgElement = defaultMedium == ShareMedium.instagram
                      ? Constants.imgUrlsShareInstagram
                      : Constants.imgUrlsShareSnapchat;
                  final btnTexts = defaultMedium == ShareMedium.instagram
                      ? Constants.btnTextsShareInstagram
                      : Constants.btnTextsShareSnapchat;

                  Globals.mixpannel?.track(
                      'inbox reveal share buttom sheet opened',
                      properties: {'id': id});
                  return SizedBox(
                    height: 510.h,
                    child: Column(
                      children: [
                        SizedBox(
                          height: 6.h,
                        ),
                        Text(
                          Constants.shareBottomSheetTitle,
                          style: context.textTheme.headingMedium?.copyWith(
                              color: context.tokens.contentPrimaryColor),
                        ),
                        SizedBox(
                          height: 12.h,
                        ),
                        CustomCarousel(
                          controller: _controller,
                          items: titleElement.asMap().entries.map((entry) {
                            final index = entry.key;
                            final r = entry.value;
                            return Column(
                              children: [
                                SizedBox(
                                  height: 12.h,
                                ),
                                TextImageProcessor.processShareText(r,
                                    style: context.textTheme.labelXLarge
                                        ?.copyWith(
                                            color: context
                                                .tokens.contentPrimaryColor)),
                                SizedBox(
                                  height: 16.h,
                                ),
                                if (imgElement.elementAtOrNull(index) != null)
                                  CustomImageHandler(
                                    fontSizeFor: 31,
                                    height: 238.h,
                                    width: 328.w,
                                    borderRadius: 16,
                                    shape: BoxShape.rectangle,
                                    toFitImage: true,
                                    imageLoadTimeMilis:
                                        Constants.shareSheetInboxImgLoadTime,
                                    imagePath: imgElement.elementAt(index),
                                    imageUrl: imgElement.elementAt(index),
                                  ),
                              ],
                            );
                          }).toList(),
                          height: 346,
                          enableAutoPlay: false,
                          enlargeCenterPage: false,
                          // viewportFraction: 0.8,
                          indicatorPosition: IndicatorPosition.top,
                          indicatorMargin: EdgeInsets.symmetric(vertical: 12.h),
                          indicatorBuilder:
                              (context, currentIndex, itemCount, pageDelta) {
                            return NumberedCircleIndicator(
                              currentIndex: currentIndex,
                              itemCount: itemCount,
                              pageDelta: pageDelta,
                            );
                          },
                        ),
                        SizedBox(
                          height: 12.h,
                        ),
                        ListenableBuilder(
                            listenable: _controller,
                            builder: (context, _) {
                              return CustomButton(
                                  width: 320.w,
                                  height: 48.h,
                                  ontap: () async {
                                    final takeShareAction =
                                        _controller.currentIndex ==
                                            (titleElement.length - 1);

                                    if (takeShareAction) {
                                      setState(() {
                                        isLoading = true;
                                      });
                                    }
                                    if (photoData == null &&
                                        (takeShareAction != true
                                            ? !takingScreeenshot
                                            : true)) {
                                      await getScreenShotData();
                                    }

                                    if (takeShareAction) {
                                      final Uint8List arr = photoData!;

                                      if (arr.isNotEmpty) {
                                        final tempDir =
                                            await getTemporaryDirectory();
                                        final file = await File(
                                                '${tempDir.path}/screenshot.png')
                                            .create();
                                        await file.writeAsBytes(arr);

                                        XFile xFile = XFile(file.path,
                                            mimeType: 'image/png');
                                        await Clipboard.setData(ClipboardData(
                                            text: Constants.yapAppDeeplink));

                                        final shareResponse =
                                            await ShareService().share(
                                                pageId:
                                                    'share-purpose_${InboxQuestionView.id}',
                                                resourceId: widget.data.id,
                                                files: [xFile],
                                                filePath: file.path,
                                                link: Constants.yapAppDeeplink,
                                                text: Constants.yapAppDeeplink,
                                                shareOnInstagram: medium ==
                                                    ShareMedium.instagram,
                                                shareOnSnapchat: medium ==
                                                    ShareMedium.snapchat);

                                        final authBloc =
                                            BlocCache.getBloc<AuthBloc>();

                                        authBloc.add(AuthRefetchUser());

                                        if (shareResponse.inventoryUpdate
                                                    ?.isNotEmpty ==
                                                true &&
                                            mounted) {
                                          BlocCache.getBloc<InventoryBloc>()
                                              .add(InventoryEventUpdate(
                                                  data: shareResponse
                                                      .inventoryUpdate!,
                                                  toAdd: true));
                                        }

                                        Globals.mixpannel?.track(
                                            'share action taken',
                                            properties: {
                                              'inbox_top_share_btn': true,
                                              'medium': shareResponse
                                                  .shareServiceResponse.raw,
                                              'status': shareResponse
                                                  .shareServiceResponse.status
                                                  .toString(),
                                            });
                                        if (takeShareAction) {
                                          setState(() {
                                            isLoading = false;
                                          });
                                        }

                                        Navigator.pop(
                                            Globals.getContext() ?? context);
                                      }
                                    } else {
                                      _controller.nextPage();
                                    }
                                  },
                                  child: Text(
                                    btnTexts.elementAtOrNull(
                                            _controller.currentIndex) ??
                                        'next',
                                    style: context.textTheme.labelLarge
                                        ?.copyWith(
                                            color: context.tokens.staticWhite),
                                  ));
                            }),
                        SizedBox(
                          height: 20.h,
                        )
                      ],
                    ),
                  );
                });
          });
    }

    Future<void> doReveal(
        {required bool doHintReveal, bool userOpened = false}) async {
      if (loaderbottomSheetOpened == false) {
        loaderbottomSheetOpened = true;
        loaderbottomSheet(() {
          loaderbottomSheetOpened = false;
        });
      }
      final state = BlocCache.getBloc<InventoryBloc>().state;
      if (doHintReveal) {
        if (state is InventoryStateLoaded &&
            widget.data.hintRevealed == null &&
            state.data[ProductMainFeaturesEnum.hint]?.isValid == true) {
          final hintString = await InboxRepositoryImpl.instance
              .hintReveal(questionId: widget.data.id);

          BlocCache.getBloc<InventoryBloc>()
              .add(InventoryEventConsumer(data: ProductMainFeaturesEnum.hint));
          widget.data = widget.data.copyWith(hintRevealed: hintString);

          widget.inboxDataCache[widget.data.id] = widget.data;
        }
      } else {
        if (state is InventoryStateLoaded &&
            widget.data.nameRevealed == null &&
            state.data[ProductMainFeaturesEnum.reveal]?.isValid == true) {
          final revealUserId = await InboxRepositoryImpl.instance
              .nameReveal(questionId: widget.data.id);
          widget.data = widget.data.copyWith(nameRevealed: revealUserId);
          widget.inboxDataCache[widget.data.id] = widget.data;
          BlocCache.getBloc<InventoryBloc>().add(
              InventoryEventConsumer(data: ProductMainFeaturesEnum.reveal));
          if (normalbottomSheetOpened) {
            Navigator.pop(Globals.getContext() ?? context);
          }
          if (loaderbottomSheetOpened) {
            Navigator.pop(Globals.getContext() ?? context);
          }
          Navigator.pushNamed(Globals.getContext() ?? context, ProfileScreen.id,
              arguments: {
                'userId': revealUserId,
              });

          return;
        }
      }
      if (loaderbottomSheetOpened) {
        Navigator.pop(Globals.getContext() ?? context);
      }
      if (normalbottomSheetOpened) {
        Navigator.pop(Globals.getContext() ?? context);
      }
      normalbottomSheetOpened = true;
      widget.data = widget.data.copyWith(
          toShare: widget.data.toShare == true
              ? isSnapchatInstalledBool || Constants.instagramInstalled
              : false);
      questionbottomSheet(
          Globals.getContext() ?? context, widget.data, doReveal, userOpened,
          shareButtomSheet: shareButtomSheet, () {
        normalbottomSheetOpened = false;
      }, () {
        if (loaderbottomSheetOpened == false) {
          loaderbottomSheetOpened = true;
          Navigator.pop(context);
          loaderbottomSheet(() {
            loaderbottomSheetOpened = false;
          });
        }
      });
    }

    getScreenShotData();

    return LoadingOverlay(
        isLoading: isLoading,
        child: Scaffold(
            backgroundColor: widget.bgColor,
            appBar: AppBar(
              toolbarHeight: 52.h,
              leading: Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  iconSize: 24.h,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
              actions: [
                InkWell(
                  borderRadius: BorderRadius.circular(38),
                  onTap: () async {
                    try {
                      setState(() {
                        isLoading = true;
                      });
                      if (photoData == null) {
                        await getScreenShotData();
                      }
                      final Uint8List arr = photoData!;

                      if (arr.isNotEmpty) {
                        final tempDir = await getTemporaryDirectory();
                        final file =
                            await File('${tempDir.path}/screenshot.png')
                                .create();
                        await file.writeAsBytes(arr);

                        XFile xFile = XFile(file.path, mimeType: 'image/png');
                        final shareResponse = await ShareService().share(
                            pageId: InboxQuestionView.id,
                            resourceId: widget.data.id,
                            files: [xFile],
                            link: Constants.yapAppDeeplink,
                            text: Constants.yapAppDeeplink);
                        if (shareResponse.inventoryUpdate?.isNotEmpty == true &&
                            mounted) {
                          BlocCache.getBloc<InventoryBloc>().add(
                              InventoryEventUpdate(
                                  data: shareResponse.inventoryUpdate!,
                                  toAdd: true));
                        }

                        Globals.mixpannel
                            ?.track('share action taken', properties: {
                          'inbox_top_share_btn': true,
                          'medium': shareResponse.shareServiceResponse.raw,
                          'status': shareResponse.shareServiceResponse.status
                              .toString(),
                        });
                      }
                      setState(() {
                        isLoading = false;
                      });
                    } catch (e, s) {
                      setState(() {
                        isLoading = false;
                      });
                    }
                  },
                  child: Ink(
                    width: 97.w,
                    height: 38.h,
                    // padding: EdgeInsets.symmetric(horizontal: 16.w)
                    //     .copyWith(top: 8.h, bottom: 10.h),
                    decoration: BoxDecoration(
                        color: Color(0xFF161616),
                        borderRadius: BorderRadius.circular(38),
                        backgroundBlendMode: BlendMode.clear),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/share.png',
                          height: 16.h,
                          width: 16.w,
                        ),
                        SizedBox(
                          width: 6.w,
                        ),
                        Text(
                          'share',
                          style: context.textTheme.labelLarge
                              ?.copyWith(color: const Color(0xFFFFFFFF)),
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 20.w,
                )
              ],
            ),
            body: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20.w,
              ).copyWith(
                top: 0,
              ),
              child: Column(
                children: [
                  SizedBox(height: 36.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 28.h,
                        width: 28.w,
                        child: Image.asset(
                            widget.data.attempterGender.inboxAssetPath),
                      ),
                      SizedBox(
                        width: 8.w,
                      ),
                      Text(
                        widget.data.title!,
                        style: context.textTheme.paragraphLarge
                            ?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  // Container(
                  //   height: 120,
                  //   width: 120,
                  //   color: Colors.black,
                  // ),
                  // EmojiBuilder(
                  //   emoji: question.emoji!,
                  //   height: (Platform.isIOS ? 120 : 100).r,
                  // ),
                  // CustomCachedNetworkImage(url: url)
                  // CustomCachedNetworkImage(
                  //   url: widget.data.imageUrl,
                  //   width: 120.w,
                  //   height: 120.h,
                  // ),
                  // CustomImageHandler(
                  //   fontSizeFor: 120,
                  //   width: 120,
                  //   height: 120,
                  //   shape: BoxShape.rectangle,
                  //   imageUrl: widget.data.imageUrl,
                  // ),

                  if (widget.data.emoji != null)
                    Text(
                      widget.data.emoji!,
                      style: const TextStyle(fontSize: 94),
                    ),

                  // CustomCachedNetworkImage(url: url)
                  if (widget.data.imageUrl != null)
                    CustomImageHandler(
                      fontSizeFor: 114,
                      imageUrl: widget.data.imageUrl,
                      width: 114,
                      height: 114,
                      shape: BoxShape.rectangle,
                    ),
                  SizedBox(height: 32.h),
                  SizedBox(
                    height: 125.h,
                    child: Text(
                      widget.data.prompt,
                      textAlign: TextAlign.center,
                      style: context.textTheme.headlineLarge?.copyWith(
                        color: context.tokens.staticWhite,
                      ),
                    ),
                  ),

                  // add padding until 420 px diff current screen size
                  // SizedBox(height: question.text.length > 32 ? 36.h : 68.h),
                  // SizedBox(
                  //   height: (420 - MediaQuery.of(context).size.height.h)
                  //       .clamp(0, 100), // Adjust 100 to your needs
                  // ),

                  Row(
                    children: [
                      Expanded(
                        child: _buildOption(context,
                            option: widget.data.options[0],
                            selectedOpt: widget.data.selectedIdx == 0),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildOption(context,
                            option: widget.data.options[1],
                            selectedOpt: widget.data.selectedIdx == 1),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildOption(context,
                            option: widget.data.options[2],
                            selectedOpt: widget.data.selectedIdx == 2),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildOption(context,
                            option: widget.data.options[3],
                            selectedOpt: widget.data.selectedIdx == 3),
                      ),
                    ],
                  ),

                  if (true) ...[
                    SizedBox(
                      height: 50.h,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                            onTap: () async {
                              final authBloc = BlocCache.getBloc<AuthBloc>();
                              if (authBloc.state is! AuthAuthenticated) {
                                await authBloc.stream
                                    .firstWhere((ele) => ele is! AuthLoading);
                              }

                              if (authBloc.state is AuthAuthenticated) {
                                final user =
                                    (authBloc.state as AuthAuthenticated).user;
                                final shareMedium =
                                    isSnapchatInstalledBool == true
                                        ? ShareMedium.snapchat
                                        : Constants.instagramInstalled
                                            ? ShareMedium.instagram
                                            : null;
                                if ((user.shareCountInbox ?? 0) <
                                        Constants.inboxShareCount &&
                                    shareMedium != null) {
                                  shareButtomSheet(
                                      Globals.getContext() ?? context,
                                      id: widget.data.id,
                                      medium: shareMedium,
                                      toggle: false);

                                  return;
                                }
                              }

                              try {
                                if (photoData == null) {
                                  setState(() {
                                    isLoading = true;
                                  });
                                  await getScreenShotData();
                                }
                                final Uint8List arr = photoData!;

                                if (arr.isNotEmpty) {
                                  setState(() {
                                    isLoading = true;
                                  });
                                  final tempDir = await getTemporaryDirectory();
                                  final file = await File(
                                          '${tempDir.path}/screenshot.png')
                                      .create();

                                  await Future.wait([
                                    file.writeAsBytes(arr),
                                    isSnapchatInstalled()
                                  ]);

                                  XFile xFile =
                                      XFile(file.path, mimeType: 'image/png');
                                  final shareResponse = await ShareService()
                                      .share(
                                          pageId: InboxQuestionView.id,
                                          resourceId: widget.data.id,
                                          files: [xFile],
                                          filePath:
                                              '${tempDir.path}/screenshot.png',
                                          shareOnInstagram:
                                              isSnapchatInstalledBool ==
                                                      true
                                                  ? false
                                                  : Constants
                                                      .instagramInstalled,
                                          shareOnSnapchat:
                                              isSnapchatInstalledBool == true
                                                  ? true
                                                  : false);

                                  if (shareResponse
                                              .shareServiceResponse.status ==
                                          ShareResultStatus.success &&
                                      authBloc.state is AuthAuthenticated) {
                                    authBloc.add(AuthRefetchUser());
                                  }

                                  if (shareResponse
                                              .inventoryUpdate?.isNotEmpty ==
                                          true &&
                                      mounted) {
                                    BlocCache.getBloc<InventoryBloc>().add(
                                        InventoryEventUpdate(
                                            data:
                                                shareResponse.inventoryUpdate!,
                                            toAdd: true));
                                  }

                                  Globals.mixpannel?.track('share action taken',
                                      properties: {
                                        'inbox_top_share_btn': false,
                                        'medium': shareResponse
                                            .shareServiceResponse.raw,
                                        'status': shareResponse
                                            .shareServiceResponse.status
                                            .toString(),
                                      });
                                }
                                setState(() {
                                  isLoading = false;
                                });
                              } catch (e) {
                                setState(() {
                                  isLoading = false;
                                });
                              }
                            },
                            child: Container(
                              width: 270.w,
                              height: 52.h,
                              padding: const EdgeInsets.only(
                                  top: 6, left: 16, right: 6, bottom: 6),
                              decoration: ShapeDecoration(
                                color: Colors.white
                                    .withOpacity(0.2800000011920929),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 1,
                                    color: Colors.white
                                        .withOpacity(0.07000000029802322),
                                  ),
                                  borderRadius: BorderRadius.circular(200),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'reply on...',
                                    style: context.textTheme.labelMedium
                                        ?.copyWith(
                                            color: context.tokens.staticWhite),
                                  ),
                                  FutureBuilder<bool>(
                                    future: isSnapchatInstalled(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const SizedBox.shrink();
                                      }

                                      if (snapshot.hasData &&
                                          snapshot.data == true) {
                                        return CustomImageHandler(
                                          fontSizeFor: 31,
                                          height: 40.h,
                                          width: 80.h,
                                          imagePath:
                                              'assets/images/snapchat_reply_on.png',
                                        );
                                      } else {
                                        return const SizedBox.shrink();
                                      }
                                    },
                                  )
                                ],
                              ),
                            )),
                        SizedBox(
                          width: 4.w,
                        ),
                        if (Constants.instagramInstalled)
                          InkWell(
                              onTap: () async {
                                final authBloc = BlocCache.getBloc<AuthBloc>();
                                if (authBloc.state is! AuthAuthenticated) {
                                  await authBloc.stream
                                      .firstWhere((ele) => ele is! AuthLoading);
                                }

                                if (authBloc.state is AuthAuthenticated) {
                                  final user =
                                      (authBloc.state as AuthAuthenticated)
                                          .user;
                                  final shareMedium =
                                      Constants.instagramInstalled
                                          ? ShareMedium.instagram
                                          : null;
                                  if ((user.shareCountInbox ?? 0) <
                                          Constants.inboxShareCount &&
                                      shareMedium != null) {
                                    shareButtomSheet(
                                        Globals.getContext() ?? context,
                                        id: widget.data.id,
                                        medium: shareMedium,
                                        toggle: false);

                                    return;
                                  }
                                }
                                try {
                                  if (photoData == null) {
                                    setState(() {
                                      isLoading = true;
                                    });
                                    await getScreenShotData();
                                  }
                                  final Uint8List arr = photoData!;

                                  if (arr.isNotEmpty) {
                                    setState(() {
                                      isLoading = true;
                                    });
                                    final tempDir =
                                        await getTemporaryDirectory();
                                    final file = await File(
                                            '${tempDir.path}/screenshot.png')
                                        .create();

                                    await Future.wait([
                                      file.writeAsBytes(arr),
                                      isSnapchatInstalled()
                                    ]);

                                    XFile xFile =
                                        XFile(file.path, mimeType: 'image/png');
                                    final shareResponse = await ShareService()
                                        .share(
                                            pageId: InboxQuestionView.id,
                                            files: [xFile],
                                            resourceId: widget.data.id,
                                            filePath:
                                                '${tempDir.path}/screenshot.png',
                                            shareOnInstagram: true);

                                    if (shareResponse
                                                .inventoryUpdate?.isNotEmpty ==
                                            true &&
                                        mounted) {
                                      BlocCache.getBloc<InventoryBloc>().add(
                                          InventoryEventUpdate(
                                              data: shareResponse
                                                  .inventoryUpdate!,
                                              toAdd: true));
                                    }
                                    Globals.mixpannel?.track(
                                        'share action taken',
                                        properties: {
                                          'inbox_top_share_btn': false,
                                          'medium': shareResponse
                                              .shareServiceResponse.raw,
                                          'status': shareResponse
                                              .shareServiceResponse.status
                                              .toString(),
                                        });
                                  }
                                  setState(() {
                                    isLoading = false;
                                  });
                                } catch (e) {
                                  setState(() {
                                    isLoading = false;
                                  });
                                }
                              },
                              child: Image.asset(
                                'assets/images/instaLogo.png',
                                width: 44.h,
                                height: 44.w,
                              ))
                      ],
                    )
                  ]

                  // if (selectedOpt == null) ...[
                  //   Padding(
                  //     padding: EdgeInsets.symmetric(horizontal: 20.w),
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         GestureDetector(
                  //           onTap: () => {shuffleOptions(activityId: question.id)},
                  //           child: SizedBox(
                  //             height: 41.h,
                  //             width: 97.w,
                  //             child: Image.asset('assets/images/shuffle_img.png'),
                  //           ),
                  //         ),
                  //         SizedBox(width: 48.w),
                  //         GestureDetector(
                  //           onTap: () => {
                  //             questionAttempted(
                  //                 activityId: question.id,
                  //                 callNextQuestion: true,
                  //                 optionId: null)
                  //           },
                  //           child: SizedBox(
                  //             height: 41.h,
                  //             width: 97.w,
                  //             child: Image.asset('assets/images/yapRewind.png'),
                  //           ),
                  //         )
                  //       ],
                  //     ),
                  //   )
                  // ],
                  // if (selectedOpt != null && !isLastQuestion) ...[
                  //   Padding(
                  //     padding: EdgeInsets.symmetric(horizontal: 20.w),
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         Opacity(
                  //             opacity: 0.80,
                  //             child: Column(
                  //               children: [
                  //                 CustomSvgIcon(
                  //                   'assets/icons/chevron-up-double.svg',
                  //                   width: 20.w,
                  //                   height: 20.h,
                  //                 ),
                  //                 Text(
                  //                   'swipe up to continue',
                  //                   style: context.textTheme.labelMedium
                  //                       ?.copyWith(color: context.tokens.staticWhite),
                  //                 ),
                  //               ],
                  //             ))
                  //       ],
                  //     ),
                  //   )
                  // ],
                  // if (selectedOpt != null && isLastQuestion) ...[
                  //   Padding(
                  //     padding: EdgeInsets.symmetric(horizontal: 20.w),
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         GestureDetector(
                  //             onTap: () {
                  //               nextQuestion();
                  //             },
                  //             child: Image.asset(
                  //               'assets/images/tap_to_continue.png',
                  //               width: 130.w,
                  //               height: 41.h,
                  //             ))
                  //       ],
                  //     ),
                  //   )
                  // ]
                ],
              ),
            ),
            bottomNavigationBar: Material(
              color: Colors.black,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: BlocBuilder<InventoryBloc, InventoryState>(
                  builder: (context, state) {
                    return InkWell(
                      onTap: () async {
                        if (state is InventoryStateLoaded) {
                          if (widget.data.nameRevealed == null) {
                            Globals.mixpannel?.track('inbox reveal/hint action',
                                properties: {
                                  'already_name_revealed': false,
                                  'already_hint_revealed':
                                      widget.data.nameRevealed,
                                  'is_hint_reveal':
                                      state.data[ProductMainFeaturesEnum.hint]
                                                  ?.isValid ==
                                              true
                                          ? true
                                          : false
                                });
                            doReveal(
                                doHintReveal: state
                                            .data[ProductMainFeaturesEnum.hint]
                                            ?.isValid ==
                                        true
                                    ? true
                                    : false,
                                userOpened: true);
                          } else {
                            Globals.mixpannel?.track('inbox reveal/hint action',
                                properties: {
                                  'already_name_revealed': true,
                                  'already_hint_revealed':
                                      widget.data.hintRevealed,
                                });
                            Navigator.pushNamed(context, ProfileScreen.id,
                                arguments: {
                                  'userId': widget.data.nameRevealed
                                });
                          }
                        }
                      },
                      borderRadius: BorderRadius.circular(200.r),
                      child: Ink(
                        width: 320.w,
                        height: 54.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF333333),
                          borderRadius: BorderRadius.circular(200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              widget.data.hintRevealed == null
                                  ? 'assets/images/inboxLock.png'
                                  : 'assets/images/unlockedDrip.png',
                              height: 32.h,
                              width: 32.w,
                            ),
                            SizedBox(
                              width: 12.w,
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'see who sent it',
                                  style: context.textTheme.labelLarge?.copyWith(
                                      color: context.tokens.staticWhite),
                                ),
                                if (widget.data.hintRevealed == null)
                                  BlocBuilder<InventoryBloc, InventoryState>(
                                      builder: (context, state) {
                                    if (state is! InventoryStateLoaded ||
                                        state.data[ProductMainFeaturesEnum.hint]
                                                ?.isValid !=
                                            true) {
                                      return const SizedBox.shrink();
                                    } else {
                                      return Text(
                                        '${state.data[ProductMainFeaturesEnum.hint]?.getExpiryString} hints remaining',
                                        style: context.textTheme.paragraphSmall
                                            ?.copyWith(
                                                color: context
                                                    .tokens.staticWhite
                                                    .withOpacity(0.60)),
                                      );
                                    }
                                  })
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            )));
  }

  void loaderbottomSheet(VoidCallback onComplete) {
    Globals.mixpannel?.track('reveal/hint loading bottom sheet');
    CustomBottomSheet.show(
        context: context,
        whenComplete: onComplete,
        builder: (builder) {
          return SizedBox(
            height: 390.h,
            child: const Center(
              child: CustomLoader(),
            ),
          );
        });
  }

  void questionbottomSheet(
      BuildContext context,
      InboxQuestion question,
      void Function({required bool doHintReveal}) doReveal,
      bool userOpened,
      VoidCallback onComplete,
      VoidCallback onBuyClick,
      {required Function(
        BuildContext context, {
        bool toggle,
        ShareMedium? medium,
        required int id,
      }) shareButtomSheet}) async {
    Globals.mixpannel?.track('hint/reveal bottom sheet opened');
    context = context;

    final ProductDetailsState productState =
        (BlocCache.getBloc<ProductDetailsBloc>().state);

    if (productState is! ProductDetailsStateLoaded) {
      BlocCache.getBloc<ProductDetailsBloc>().add(ProductDetailsEventInit());

      final productBloc = BlocCache.getBloc<ProductDetailsBloc>();

      await productBloc.stream
          .firstWhere((e) => e is ProductDetailsStateLoaded);
    }

    final Product? singleReveal = (productState as ProductDetailsStateLoaded)
        .products
        .cast<Product?>()
        .firstWhere(
          (ele) => ele?.id == 13,
          orElse: () => null,
        );

    final Product? fiveHints =
        productState.products.cast<Product?>().firstWhere(
              (ele) => ele?.id == 14,
              orElse: () => null,
            );

    final Product? premium = productState.products.cast<Product?>().firstWhere(
          (ele) => ele?.productMainCategory == ProductMainFeaturesEnum.premium,
          orElse: () => null,
        );

    Future<void> buyProduct(Product product) async {
      // onBuyClick();

      await PurchaseService.instance.buyProduct(
          PurchaseService.instance.productMap[product.refProductId]!,
          product.productMainCategory);
      userOpened = false;
    }

    final User user =
        // ignore: use_build_context_synchronously
        (BlocCache.getBloc<AuthBloc>().state as AuthAuthenticated).user;
    bool shouldInvite =
        (user.inviteCount ?? 0) < Constants.lateInitTotalContactsInvite &&
            question.toInvite == true &&
            question.hintRevealed != null;

    bool shouldShare =
        (user.shareCountInbox ?? 0) < Constants.inboxShareCount &&
            question.toShare == true &&
            question.hintRevealed != null;

    if (Constants.instagramInstalled != true &&
        isSnapchatInstalledBool != true) {
      shouldShare = false;
    }

    CustomBottomSheet.show(
        whenComplete: onComplete,
        context: Globals.getContext() ?? context,
        builder: (context) {
          return BlocBuilder<InventoryBloc, InventoryState>(
              builder: (context, state) {
            if (state is! InventoryStateLoaded) {
              return const CustomLoader();
            }

            if (state.data[ProductMainFeaturesEnum.reveal]?.isLoadingOrFailed ==
                    true ||
                state.data[ProductMainFeaturesEnum.hint]?.isLoadingOrFailed ==
                    true ||
                state.data[ProductMainFeaturesEnum.premium]
                        ?.isLoadingOrFailed ==
                    true) {
              return SizedBox(
                height: 390.h,
                child: const Center(
                  child: CustomLoader(),
                ),
              );
            }

            if (state.data[ProductMainFeaturesEnum.hint]?.isValid == true &&
                question.hintRevealed == null) {
              Navigator.pop(context);
              doReveal(doHintReveal: true);
            } else if (state.data[ProductMainFeaturesEnum.reveal]?.isValid ==
                    true &&
                question.nameRevealed == null &&
                !userOpened) {
              Navigator.pop(context);
              doReveal(doHintReveal: false);
            }

            return Column(
              children: [
                if (question.hintRevealed == null) ...[
                  if (state.data[ProductMainFeaturesEnum.hint]?.isValid !=
                      true) ...[
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h)
                              .copyWith(bottom: 0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'get hints',
                            style: context.textTheme.labelLarge?.copyWith(
                                color: context.tokens.contentPrimaryColor),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          BlocBuilder<InventoryBloc, InventoryState>(
                              builder: (context, invState) {
                            String text = 'hint is a premium feature';
                            if (invState is InventoryStateLoaded &&
                                invState.data[ProductMainFeaturesEnum.premium]
                                        ?.isValid ==
                                    true) {
                              text =
                                  'you\'ve used all your hints for this week';
                            }
                            return Text(
                              text,
                              style: context.textTheme.paragraphMedium
                                  ?.copyWith(
                                      color:
                                          context.tokens.contentTertiaryColor),
                            );
                          }),
                          SizedBox(
                            height: 12.h,
                          ),
                          if (fiveHints != null)
                            CustomButton(
                              width: 320.w,
                              height: 48.h,
                              child: Text(
                                fiveHints.title!,
                                style: context.textTheme.labelLarge?.copyWith(
                                    color: context.tokens.staticWhite),
                              ),
                              ontap: () async {
                                await buyProduct(fiveHints);
                              },
                            )
                        ],
                      ),
                    )
                  ]
                ],
                if (question.hintRevealed != null) ...[
                  SizedBox(height: 12.h),
                  Container(
                      width: 84.w,
                      height: 84.h,
                      padding: const EdgeInsets.all(14),
                      decoration: ShapeDecoration(
                        color: const Color(0xFFF5F5F5),
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(
                              width: 1, color: Color(0xFFE3E3E3)),
                          borderRadius: BorderRadius.circular(200),
                        ),
                      ),
                      child: Image.asset('assets/images/reveal_emoji.png')),
                  SizedBox(height: 20.h),
                  Text(
                    'the first letter in their name is...',
                    style: TextStyle(
                        fontFamily: 'Visby Round CF',
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w500,
                        height: 0.66.h),
                  ),
                  SizedBox(
                    height: 12.h,
                  ),
                  Text(
                    question.hintRevealed!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF007BFF),
                      fontSize: 70.sp,
                      fontFamily: 'Visby Round CF',
                      fontWeight: FontWeight.w700,
                      height: 1.h,
                    ),
                  ),
                  if (state.data[ProductMainFeaturesEnum.reveal]?.isValid !=
                          true &&
                      (!shouldInvite && !shouldShare)) ...[
                    SizedBox(
                      height: 22.h,
                    ),
                    BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
                        builder: (productContext, productState) {
                      if (productState is! ProductDetailsStateLoaded) {
                        return const CustomLoader();
                      }

                      final revealProduct =
                          productState.products.cast<Product?>().firstWhere(
                                (ele) => ele?.id == 13,
                                orElse: () => null,
                              );
                      if (revealProduct == null) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Column(
                            children: [
                              InkWell(
                                  onTap: () {
                                    buyProduct(revealProduct);
                                  },
                                  child: Container(
                                      width: 320.w,
                                      height: 48.h,
                                      padding: const EdgeInsets.only(
                                          top: 6,
                                          left: 43,
                                          right: 43,
                                          bottom: 8),
                                      decoration: ShapeDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment(0.00, -1.00),
                                          end: Alignment(0, 1),
                                          colors: [
                                            Color(0xFF427DFF),
                                            Color(0xFF2F1EF3)
                                          ],
                                        ),
                                        shape: RoundedRectangleBorder(
                                          side: const BorderSide(
                                              width: 1,
                                              color: Color(0xFF2A5FDF)),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: Center(
                                        child: priceBuilder(
                                            context,
                                            revealProduct.prefixPriceText,
                                            revealProduct.price,
                                            revealProduct.discountedPrice,
                                            revealProduct.sufficPriceText,
                                            TextStyle(
                                                fontFamily: 'Visby Round CF',
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w600,
                                                height: 0.8333,
                                                color: Colors.white)),
                                      ))),
                              if (state is InventoryStateLoaded &&
                                  state.data[ProductMainFeaturesEnum.premium]
                                          ?.isValid ==
                                      true) ...[
                                SizedBox(
                                  height: 8.h,
                                ),
                                Text(
                                  'you\'ve used all your free reveals for this week',
                                  style: TextStyle(
                                    fontFamily: 'Visby Round CF',
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                )
                              ]
                            ],
                          ));
                    })
                  ],
                  if (state.data[ProductMainFeaturesEnum.reveal]?.isValid ==
                          true &&
                      (!shouldInvite && !shouldShare)) ...[
                    SizedBox(
                      height: 20.h,
                    ),
                    Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: 8.h, horizontal: 20.w),
                        child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              doReveal(doHintReveal: false);
                            },
                            child: Column(
                              children: [
                                Container(
                                    width: 320.w,
                                    height: 48.h,
                                    padding: const EdgeInsets.only(
                                        top: 6, left: 43, right: 43, bottom: 8),
                                    decoration: ShapeDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment(0.00, -1.00),
                                        end: Alignment(0, 1),
                                        colors: [
                                          Color(0xFF427DFF),
                                          Color(0xFF2F1EF3)
                                        ],
                                      ),
                                      shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                            width: 1, color: Color(0xFF2A5FDF)),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Center(
                                        child: Text(
                                      'reveal full name',
                                      style: context.textTheme.labelLarge
                                          ?.copyWith(
                                              color:
                                                  context.tokens.staticWhite),
                                    )))
                              ],
                            ))),
                  ]
                ],
                if (state.data[ProductMainFeaturesEnum.reveal]?.isValid ==
                        true &&
                    (!shouldInvite && !shouldShare)) ...[
                  SizedBox(
                    height: 20.h,
                  ),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'you have ${(state.data[ProductMainFeaturesEnum.reveal]?.count ?? 0)} ${(state.data[ProductMainFeaturesEnum.reveal]?.count ?? 0) > 1 ? 'reveals' : 'reveal'} left',
                          style: TextStyle(
                              fontFamily: 'Visby Round CF',
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                              height: 0.84.h,
                              color: const Color(0xff545454)),
                        ),
                        SizedBox(
                          width: 12.w,
                        ),
                        if (state.data[ProductMainFeaturesEnum.premium]
                                ?.isValid !=
                            true)
                          // InkWell(
                          //     onTap: () {
                          //       buyProduct(premium!);
                          //     },
                          //     child: Container(
                          //       width: 93.w,
                          //       height: 32.h,
                          //       padding: const EdgeInsets.symmetric(
                          //           horizontal: 10, vertical: 8),
                          //       decoration: ShapeDecoration(
                          //         color: Colors.black,
                          //         shape: RoundedRectangleBorder(
                          //           side: BorderSide(width: 0.40),
                          //           borderRadius: BorderRadius.circular(52),
                          //         ),
                          //       ),
                          //       child: Center(
                          //           child: GradientText(
                          //         'get premium',
                          //         gradient: const LinearGradient(colors: [
                          //           Color(0xFFF4D35E),
                          //           Color(0xFFD68814)
                          //         ]),
                          //       )),
                          //     ))

                          CustomButton(
                              ontap: () {
                                // buyProduct(premium!);
                                premiumExplanerPopup(context, premium!, false,
                                    func: () async {
                                  buyProduct(premium);
                                });
                              },
                              width: 97.w,
                              height: 30.h,
                              padding: EdgeInsets.symmetric(
                                  vertical: 0.h, horizontal: 10.w),
                              // padding: null,
                              borderRadius: 52,
                              gradientColors: const [
                                Color(0xff222222),
                                Color(0xff000000)
                              ],
                              child: GradientText(
                                'get premium',
                                gradient: const LinearGradient(colors: [
                                  Color(0xFFF4D35E),
                                  Color(0xFFD68814)
                                ]),
                                style: context.textTheme.labelXLarge?.copyWith(
                                    fontSize: 11.sp,
                                    height: 1.2,
                                    fontWeight: FontWeight.w500),
                              )),
                      ],
                    ),
                  )
                ],
                if (state.data[ProductMainFeaturesEnum.reveal]?.isValid !=
                        true &&
                    state.data[ProductMainFeaturesEnum.premium]?.isValid !=
                        true &&
                    (!shouldInvite && !shouldShare)) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 16.h,
                        ),
                        Image.asset(
                          'assets/images/decorative_bar.png',
                          height: 16.h,
                        ),
                        SizedBox(
                          height: 16.h,
                        ),
                        // InkWell(
                        //     onTap: () async {
                        //       await buyProduct(premium!);
                        //     },
                        //     child: Container(
                        //         width: 320.w,
                        //         height: 48.h,
                        //         decoration: ShapeDecoration(
                        //           gradient: const LinearGradient(
                        //             begin: Alignment(0.00, -1.00),
                        //             end: Alignment(0, 1),
                        //             colors: [Color(0xFF222222), Colors.black],
                        //           ),
                        //           shape: RoundedRectangleBorder(
                        //             side: const BorderSide(
                        //                 width: 1, color: Color(0xFF484848)),
                        //             borderRadius: BorderRadius.circular(8),
                        //           ),
                        //         ),
                        //         child: Center(
                        //             child: GradientText(
                        //           'get premium',
                        //           gradient: const LinearGradient(colors: [
                        //             Color(0xFFF4D35E),
                        //             Color(0xFFD68814)
                        //           ]),
                        //           style: TextStyle(
                        //             fontFamily: 'Visby Round CF',
                        //             fontSize: 16.sp,
                        //             fontWeight: FontWeight.w600,
                        //           ),
                        //         )))),
                        CustomButton(
                            ontap: () {
                              premiumExplanerPopup(context, premium!, false,
                                  func: () async {
                                buyProduct(premium);
                              });
                            },
                            width: 320.w,
                            height: 48.h,
                            gradientColors: const [
                              Color(0xff222222),
                              Color(0xff000000)
                            ],
                            child: GradientText(
                              'get premium',
                              gradient: const LinearGradient(colors: [
                                Color(0xFFF4D35E),
                                Color(0xFFD68814)
                              ]),
                              style: context.textTheme.labelXLarge,
                            )),
                      ],
                    ),
                  )
                ],
                if (shouldInvite && question.hintRevealed != null) ...[
                  const SizedBox(
                    height: 20,
                  ),
                  InkWell(
                    onTap: () async {
                      userOpened = false;
                      Navigator.of(context).pop();
                      Navigator.of(context)
                          .pushNamed(InviteScreen.id, arguments: {
                        'fromScreenId': InboxQuestionView.id,
                        'functionOnSumbit': () {
                          RouteObserverService.instance
                              .onRouteChanged(InboxQuestionView.id, () {
                            onComplete();
                          });
                        },
                        'finalBtnStr': Constants.inboxScreenInviteFinalStrBtnTxt
                      });
                    },
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      child: Container(
                        width: 320.w,
                        height: 48.h,
                        padding: EdgeInsets.only(
                            top: 6.h, left: 20.w, right: 20.w, bottom: 8.h),
                        decoration: ShapeDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment(0.00, -1.00),
                            end: Alignment(0, 1),
                            colors: [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                          ),
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(
                                width: 1, color: Color(0xFF394BF9)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/iMessage.png',
                              height: 20.h,
                              width: 20.w,
                            ),
                            SizedBox(
                              width: 8.w,
                            ),
                            Text(
                              'invite friends to reveal name',
                              style: context.textTheme.labelLarge
                                  ?.copyWith(color: context.tokens.staticWhite),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 16.h,
                  )
                ],
                if (shouldShare && question.hintRevealed != null) ...[
                  const SizedBox(
                    height: 20,
                  ),
                  InkWell(
                    onTap: () async {
                      Navigator.pop(context);
                      shareButtomSheet(Globals.getContext() ?? context,
                          medium: ShareMedium.instagram,
                          id: question.id,
                          toggle: true);
                    },
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      child: Container(
                        width: 320.w,
                        height: 48.h,
                        padding: EdgeInsets.only(
                            top: 6.h, left: 20.w, right: 20.w, bottom: 8.h),
                        decoration: ShapeDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment(0.00, -1.00),
                            end: Alignment(0, 1),
                            colors: [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                          ),
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(
                                width: 1, color: Color(0xFF394BF9)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              Constants.shareBtnTxtReveal,
                              style: context.textTheme.labelLarge
                                  ?.copyWith(color: context.tokens.staticWhite),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 16.h,
                  )
                ],
                SizedBox(
                  height: 24.h,
                )
              ],
            );
          });
        });
  }

  Widget screenshotOptionsWidget(
    BuildContext context,
  ) {
    return Center(
      child: Container(
        width: 360,
        decoration: BoxDecoration(
          color: Constants.lateInitShareDripColors[
              Random().nextInt(Constants.lateInitShareDripColors.length)],
          borderRadius: BorderRadius.circular(24),
        ),
        constraints: const BoxConstraints(
          minHeight: 454,
          maxWidth: 360,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 320,
                height: 48,
                clipBehavior: Clip.antiAlias,
                decoration: ShapeDecoration(
                  color: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(88),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      widget.data.attempterGender.inboxAssetPath,
                      height: 30,
                      width: 30,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.data.title!,
                        style: const TextStyle(
                          fontFamily: 'Visby Round CF',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 0.777777,
                          color: Color(0xffFFFFFF),
                          decoration: TextDecoration.none,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // CustomCachedNetworkImage(
              //   url: widget.data.imageUrl,
              //   width: 80,
              //   height: 80,
              // ),
              // CustomImageHandler(
              //   fontSizeFor: 80,
              //   width: 80,
              //   height: 80,
              //   imageUrl: widget.data.imageUrl,
              // ),
              if (widget.data.emoji != null)
                Text(
                  widget.data.emoji!,
                  style: const TextStyle(fontSize: 54),
                ),

              // CustomCachedNetworkImage(url: url)
              if (widget.data.imageUrl != null)
                CustomImageHandler(
                  fontSizeFor: 74,
                  imageUrl: widget.data.imageUrl,
                  width: 74,
                  height: 74,
                  shape: BoxShape.rectangle,
                ),
              const SizedBox(height: 20),
              Text(
                widget.data.prompt,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Color(0xffFFFFFF),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                      decoration: TextDecoration.none,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: _buildOptionWithoutScale(
                      context,
                      option: widget.data.options[0],
                      selectedOpt: widget.data.selectedIdx == 0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildOptionWithoutScale(
                      context,
                      option: widget.data.options[1],
                      selectedOpt: widget.data.selectedIdx == 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildOptionWithoutScale(
                      context,
                      option: widget.data.options[2],
                      selectedOpt: widget.data.selectedIdx == 2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildOptionWithoutScale(
                      context,
                      option: widget.data.options[3],
                      selectedOpt: widget.data.selectedIdx == 3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'portfolio.example.invalid',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: const Color(0xffFFFFFF),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.287,
                      letterSpacing: 0,
                    ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
