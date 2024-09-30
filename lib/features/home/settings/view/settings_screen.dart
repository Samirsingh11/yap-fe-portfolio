import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/invite/invite_screen.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/model/update_user.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/features/home/profile/widgets/product_card_builder.dart';
import 'package:yap/features/home/settings/view/manage_account_screen.dart';
import 'package:yap/features/home/settings/widgets/transaction_users.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/loading_overlay.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const id = 'SettingsScreen';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  User? user;

  bool isLoading = false;
  bool bottomSheetOpen = false;

  @override
  Widget build(BuildContext context) {
    final authState = BlocCache.getBloc<AuthBloc>().state;

    if (authState is AuthAuthenticated) {
      setState(() {
        user ??= authState.user;
      });
    }

    return BlocBuilder<InventoryBloc, InventoryState>(
        builder: (context, state) {
      final isLoadingProduct = state is! InventoryStateLoaded
          ? true
          : state.data[ProductMainFeaturesEnum.premium]?.isLoadingOrFailed ==
              true;
      return LoadingOverlay(
          isLoading: isLoading || isLoadingProduct,
          child: Scaffold(
              body: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  children: [
                    const SizedBox(width: 20),
                    Expanded(
                      child: Material(
                        color: context.tokens.surfaceSecondaryColor,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => Navigator.pushNamed(
                            context,
                            ManageAccountScreen.id,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // CircleAvatar(
                                //   backgroundColor: Colors.black.withOpacity(0.05),
                                //   radius: 18,
                                // ),
                                Image.asset(
                                  'assets/images/settingsManageAcc.png',
                                  width: 36.w,
                                  height: 36.h,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'manage your\naccount',
                                  style: context.textTheme.labelLarge?.copyWith(
                                    color: context.tokens.contentPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Material(
                        color: context.tokens.surfaceSecondaryColor,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            Navigator.pushNamed(context, InviteScreen.id,
                                arguments: {
                                  'fromScreenId': SettingsScreen.id,
                                  'functionOnSumbit': () {}
                                });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image.asset(
                                  'assets/images/inviteFriends.png',
                                  width: 36.w,
                                  height: 36.h,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'invite your\nfriends',
                                  style: context.textTheme.labelLarge?.copyWith(
                                    color: context.tokens.contentPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                  ],
                ),
                BlocBuilder<InventoryBloc, InventoryState>(
                    builder: (context, state) {
                  return Column(
                    children: [
                      dividerWithTitle(context, 'top YAPs'),
                      buildSettingTile(context,
                          user: user,
                          iconPath: 'assets/icons/hide_yaps.svg',
                          text: 'hide top YAPs',
                          isSwitch: true, onSwitch: (change) async {
                        if (state is! InventoryStateLoaded) {
                          bottomSheetOpen = true;
                          return CustomBottomSheet.show(
                            whenComplete: () {
                              bottomSheetOpen = false;
                            },
                            context: context,
                            builder: (builder) {
                              return Container(
                                height: 320.h,
                                child: const Center(
                                  child: CustomLoader(),
                                ),
                              );
                            },
                          );
                        }
                        if (bottomSheetOpen) {
                          Navigator.pop(context);
                        }
                        if (state.data[ProductMainFeaturesEnum.premium]
                                ?.isValid ==
                            true) {
                          setState(() {
                            isLoading = true;
                          });
                          try {
                            final UpdateUser updtUser =
                                UpdateUser(topYaps: change);

                            await ProfileRepositoryImpl.instance
                                .updateUser(updtUser);
                            setState(() {
                              user = user!.copyWith(hideTopyaps: change);
                              isLoading = false;
                            });
                            Globals.mixpannel?.track('hide top yaps toggle',
                                properties: {'value': change});
                          } catch (e) {
                            setState(() {
                              isLoading = false;
                            });
                          }
                        } else {
                          hideTopYapsBuyPremium(context);
                        }
                      }, onTap: () {
                        final state = BlocCache.getBloc<InventoryBloc>().state;
                        if (state is InventoryStateLoaded) {
                          if (state.data[ProductMainFeaturesEnum.premium]
                                  ?.isValid !=
                              true) {
                            hideTopYapsBuyPremium(context);
                          }
                        }
                      }),
                      dividerWithTitle(context, 'your orders'),
                      buildSettingTile(context, onTap: () {
                        Navigator.pushNamed(context, TransactionHistory.id);
                      },
                          text: 'purchase history',
                          imgPath: 'assets/images/transaction.png'),
                    ],
                  );
                }),
                const SizedBox(height: 16),
                Divider(
                  thickness: 4,
                  height: 0,
                  color: context.theme.dividerTheme.color,
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Text(
                    'others',
                    style: context.textTheme.paragraphMedium?.copyWith(
                      color: context.tokens.contentPrimaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                buildSettingTile(
                  user: user,
                  context,
                  iconPath: 'assets/icons/share-01.svg',
                  text: 'share the app',
                  onTap: () async {
                    final shareResponse = await ShareService().share(
                        pageId: SettingsScreen.id,
                        resourceId: 0,
                        text: Constants.lateInitShareAppCopy);
                    if (shareResponse.inventoryUpdate?.isNotEmpty == true &&
                        mounted) {
                      BlocCache.getBloc<InventoryBloc>().add(
                          InventoryEventUpdate(
                              data: shareResponse.inventoryUpdate!,
                              toAdd: true));
                    }

                    Globals.mixpannel?.track('share app clicked', properties: {
                      'medium': shareResponse.shareServiceResponse.raw,
                      'status':
                          shareResponse.shareServiceResponse.status.toString()
                    });
                  },
                ),
                buildSettingTile(
                  context,
                  user: user,
                  iconPath: 'assets/icons/star.svg',
                  text: 'rate Yap on appstore',
                  onTap: () {
                    launchUrl(Uri.parse(Constants.lateInitRateAppLink));

                    Globals.mixpannel
                        ?.track('rate on appstore clicked', properties: {});
                  },
                ),
                if (Constants.showCanDonate)
                  buildSettingTile(
                    context,
                    user: user,
                    imgPath: 'assets/images/Buy-Me-a-Coffee1.png',
                    text: 'buy me a coffee',
                    subtitle: Constants.donationSubtitle,
                    onTap: () {
                      launchUrl(
                        Uri.parse(Constants.lateInitBuyMeACoffeeLink),
                        mode: Constants.inAppWebView
                            ? LaunchMode.platformDefault
                            : LaunchMode.externalApplication,
                      );
                      Globals.mixpannel
                          ?.track('buy me a coffee clicked', properties: {});
                    },
                  ),
                SizedBox(height: 8.h),
                Divider(
                  thickness: 4,
                  height: 0,
                  color: context.theme.dividerTheme.color,
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Text(
                    'more info and support',
                    style: context.textTheme.paragraphMedium?.copyWith(
                      color: context.tokens.contentPrimaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                buildSettingTile(
                  context,
                  iconPath: 'assets/icons/faq.svg',
                  text: 'faq\'s',
                  onTap: () async {
                    await launchUrl(
                      Uri.parse(Constants.faqLink),
                      mode: Constants.inAppWebView
                          ? LaunchMode.platformDefault
                          : Constants.inAppWebView
                              ? LaunchMode.platformDefault
                              : LaunchMode.externalApplication,
                    );

                    Globals.mixpannel?.track('faq clicked', properties: {});
                  },
                  user: user,
                ),
                buildSettingTile(
                  context,
                  user: user,
                  iconPath: 'assets/icons/help support.svg',
                  text: 'help and support',
                  onTap: () async {
                    try {
                      launchUrl(
                        Uri.parse(Constants.helpAndSupportLink),
                        mode: Constants.inAppWebView
                            ? LaunchMode.platformDefault
                            : LaunchMode.externalApplication,
                      );
                      await Clipboard.setData(
                          const ClipboardData(text: 'team@portfolio.example.invalid'));

                      Globals.mixpannel
                          ?.track('help and support clicked', properties: {});
                    } catch (_) {}
                  },
                ),
                buildSettingTile(
                  context,
                  user: user,
                  iconPath: 'assets/icons/terms.svg',
                  text: 'terms of use',
                  onTap: () {
                    launchUrl(
                      Uri.parse(Constants.tncLink),
                      mode: Constants.inAppWebView
                          ? LaunchMode.platformDefault
                          : LaunchMode.externalApplication,
                    );
                    Globals.mixpannel
                        ?.track('terms of use clicked', properties: {});
                  },
                ),
                buildSettingTile(
                  context,
                  user: user,
                  iconPath: 'assets/icons/privacy.svg',
                  text: 'privacy policy',
                  onTap: () {
                    launchUrl(
                      Uri.parse(Constants.privacyPolicyLink),
                      mode: Constants.inAppWebView
                          ? LaunchMode.platformDefault
                          : LaunchMode.externalApplication,
                    );

                    Globals.mixpannel
                        ?.track('privacy policy clicked', properties: {});
                  },
                ),
                buildSettingTile(
                  context,
                  user: user,
                  iconPath: 'assets/icons/about.svg',
                  text: 'about us',
                  onTap: () {
                    launchUrl(
                      Uri.parse(Constants.aboutUsLink),
                      mode: Constants.inAppWebView
                          ? LaunchMode.platformDefault
                          : LaunchMode.externalApplication,
                    );

                    Globals.mixpannel
                        ?.track('about us clicked', properties: {});
                  },
                ),
                const SizedBox(height: 18),
                Divider(
                  thickness: 4,
                  height: 0,
                  color: context.theme.dividerTheme.color,
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h)
                          .copyWith(top: 8.h),
                  // child: ElevatedButton(
                  //   onPressed: () {
                  //     BlocCache.getBloc<AuthBloc>().add(AuthLogout());
                  //     Navigator.pushReplacementNamed(context, SplashScreen.id);
                  //   },
                  //   style: ElevatedButton.styleFrom(
                  //     padding: const EdgeInsets.only(top: 13, bottom: 15),
                  //     backgroundColor: const Color(0xFFDC2626),
                  //     shape: RoundedRectangleBorder(
                  //       side: const BorderSide(
                  //         width: 1,
                  //         color: Color(0xFFC21212),
                  //       ),
                  //       borderRadius: BorderRadius.circular(8),
                  //     ),
                  //   ),
                  //   child: Center(
                  //     child: Text(
                  //       'logout',
                  //       style: context.textTheme.labelLarge?.copyWith(
                  //         color: context.tokens.staticWhite,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  child: CustomButtonDanger(
                    ontap: () {
                      BlocCache.getBloc<AuthBloc>().add(AuthLogout());
                      Navigator.pushReplacementNamed(context, SplashScreen.id,
                          arguments: {'hardLogout': true});
                      Globals.mixpannel
                          ?.track('logout clicked', properties: {});
                    },
                    width: 320.w,
                    height: 48.h,
                    gradient: LinearGradient(
                      begin: Alignment(0.00, -1.00),
                      end: Alignment(0, 1),
                      colors: [Color(0xffDC2626), Color(0xffDC2626)],
                    ),
                    borderColor: Color(0xffC21212),
                    child: Text(
                      'logout',
                      style: context.textTheme.labelLarge
                          ?.copyWith(color: context.tokens.staticWhite),
                    ),
                  ),
                )
              ],
            ),
          )));
    });
  }
}

Widget buildSettingTile(
  BuildContext context, {
  User? user,
  String? iconPath,
  String? imgPath,
  required String text,
  String? subtitle,
  required VoidCallback onTap,
  bool? isSwitch,
  Function(bool change)? onSwitch,
}) {
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      child: Row(
        children: [
          if (iconPath != null)
            CustomSvgIcon(
              iconPath,
              height: 24.h,
              width: 24.w,
              color: context.tokens.contentPrimaryColor,
            )
          else if (imgPath != null)
            Image.asset(
              imgPath,
              height: 24.h,
              width: 24.w,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: context.tokens.contentPrimaryColor,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: context.textTheme.labelSmall
                        ?.copyWith(color: context.tokens.contentTertiaryColor),
                  )
              ],
            ),
          ),
          if (isSwitch == true && user != null)
            Switch(
              value: user!.hideTopyaps == true,
              onChanged: onSwitch,
              thumbColor: WidgetStateProperty.resolveWith<Color>(
                  (Set<WidgetState> states) {
                if (states.contains(WidgetState.disabled)) {
                  return const Color(0xffF7F7F7);
                }
                return const Color(0xffF7F7F7);
              }),
              trackOutlineColor: WidgetStateProperty.resolveWith(
                (final Set<WidgetState> states) {
                  if (states.contains(WidgetState.selected)) {
                    return null;
                  }

                  return const Color(0xffD4D4D4);
                },
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              activeTrackColor: context.tokens.surfacePrimaryInvertedColor,
              inactiveTrackColor: const Color(0xffD4D4D4),
            )
          else
            const CustomSvgIcon(
              'assets/icons/chevron-right.svg',
              height: 16,
              width: 16,
            ),
        ],
      ),
    ),
  );
}

Widget dividerWithTitle(BuildContext context, String? title,
    {bool? topTile = true}) {
  return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (topTile == true) ...[
            const SizedBox(height: 18),
            Divider(
              thickness: 4,
              height: 0,
              color: context.theme.dividerTheme.color,
            ),
            const SizedBox(height: 12),
          ],
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Text(
                title,
                style: context.textTheme.paragraphMedium?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
                textAlign: TextAlign.start,
              ),
            ),
          const SizedBox(height: 8),
        ],
      ));
}

void hideTopYapsBuyPremium(BuildContext context) {
  Globals.mixpannel?.track(
    'hide top yaps popup',
  );
  return CustomBottomSheet.show(
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 20.h)
              .copyWith(top: 12.h),
          child: Column(
            children: [
              Text('hide top YAPs',
                  style: context.textTheme.labelLarge
                      ?.copyWith(color: context.tokens.contentPrimaryColor)),
              SizedBox(
                height: 2.h,
              ),
              Text(
                'this is a premium feature get YAP premium to enjoy other benefits too',
                style: context.textTheme.paragraphMedium
                    ?.copyWith(color: context.tokens.contentTertiaryColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 28,
              ),
              BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
                  builder: (context, state) {
                if (state is! ProductDetailsStateLoaded) {
                  return SizedBox.shrink();
                }
                final Product? premiumProduct =
                    state.products.cast<Product?>().firstWhere(
                          (ele) =>
                              ele?.productMainCategory ==
                              ProductMainFeaturesEnum.premium,
                          orElse: () => null,
                        );

                if (premiumProduct != null) {
                  return ProductCardBuilder(
                    product: premiumProduct,
                    onTap: () {
                      Navigator.pop(Globals.getContext() ?? context);
                    },
                  );
                }
                return SizedBox.shrink();
              })
            ],
          ),
        );
      });
}
