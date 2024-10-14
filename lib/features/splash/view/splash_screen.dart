import 'dart:ffi';

import 'package:country_codes/country_codes.dart';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:firebase_notifications_handler/firebase_notifications_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:snapkit/snapkit.dart';
import 'package:social_share/social_share.dart';
import 'package:uuid/uuid.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/enum/question_flow.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/invite/invite_screen.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/home/waitlist/view/waitlist_view.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/view/enter_age_screen.dart';
import 'package:yap/features/sign_up/view/add_name_screen.dart';
import 'package:yap/main.dart';
import 'package:yap/services/constants_service.dart';
import 'package:yap/services/encryption_service.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/services/token_storage.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/routeObserver.dart';
import 'package:yap/widgets/custom_loader.dart';

class SplashScreen extends StatefulWidget {
  static const id = 'SplashScreen';

  const SplashScreen(
      {super.key,
      this.toLoadIntermidiateData,
      this.hardLogout,
      this.isSignupReload,
      this.callback,
      this.doNotLoadOnboarding});

  final bool? toLoadIntermidiateData;
  final bool? doNotLoadOnboarding;
  final bool? hardLogout;
  final bool? isSignupReload;
  final VoidCallback? callback;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool isLoading = true;

  Future<void> _refresh() async {
    try {
      await _initState();
    } catch (e) {
      handleError(e);
    }
  }

  Future<void> _initState() async {
    isLoading = true;
    setState(() {});
    try {
      if (Globals.countryDetails == null) {
        await CountryCodes.init();
        Globals.countryDetails = CountryCodes.detailsForLocale();
      }
      String? deviceId = HiveStorage.read<String>('device_id');
      if (deviceId == null) {
        deviceId = (const Uuid()).v4();
        HiveStorage.write('device_id', deviceId);
      }
      Globals.deviceId = deviceId;

      await AESEncryptor.instance.refetchKeys();

      FirebaseMessaging.onMessage.listen(showFlutterNotification);

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        notificationDataHandler(message.data, notifClicked: true);
        if (message.data['type'] != null) {
          Globals.mixpannel?.track('notification_clicked',
              properties: {'type': message.data['type']});
          BlocCache.getBloc<DataEventsBloc>().add(DataEventsEventSendEvent(
              meta: {'activated_from_type': message.data['type']},
              currentPageKey: RouteObserverService.instance.currentRoute,
              eventOriginatedAt: getUtcCurrTime()));
        }

        // print('A new onMessageOpenedApp event was published! : ${message}');
      });

      if (mounted) {
        await allPermissionHandler(context, functionToExec: () {
          Navigator.pushNamed(context, SplashScreen.id,
              arguments: {'toLoadIntermidiateData': true});
        }, runIfPermissionPage: true);
      }

      // basic init
      LocalEvents.instance.callRouteEveryMinute();
      final socialData = await SocialShare.checkInstalledAppsForShare();
      Constants.socialShareData = socialData;
      if (socialData?['instagram'] == true) {
        Constants.instagramInstalled = true;
      }

      if (mounted) {
        TokensStorage.initializeTokens();
        final authBloc = BlocCache.getBloc<AuthBloc>();
        authBloc.add(const AuthInitialize());
        final onBoardingBloc = BlocProvider.of<OnboardingBloc>(context);
        await authBloc.stream.firstWhere((e) => e is! AuthLoading);
        onBoardingBloc.add(OnboardingInitialize());
        await onBoardingBloc.stream
            .firstWhere((e) => e is! OnBoardingDataLoading);
        final onBoardingBlocState = onBoardingBloc.state;
        if (mounted) {
          await ConstantsService.initialize();
          if (Constants.InitializeMixPannel &&
              Constants.mixPannelToken != null) {
            if (Globals.mixpannel == null) {
              Future(() async {
                Globals.mixpannel = await Mixpanel.init(
                  Constants.mixPannelToken!,
                  trackAutomaticEvents: true,
                );
              });
            }
          }

          if (Constants.initializeFacebookAppevents &&
              Globals.facebookAppEventsClient != null) {
            Globals.facebookAppEventsClient = FacebookAppEvents();
            Globals.facebookAppEventsClient?.setAdvertiserTracking(
                enabled: Globals.appTrackingTransparency ?? false);
          }

          if (!mounted) return;

          if ((onBoardingBlocState is OnboardingLoaded) &&
              onBoardingBlocState.data.isNotEmpty &&
              widget.isSignupReload != true &&
              widget.doNotLoadOnboarding != true) {
            Navigator.pushReplacementNamed(context, AuthScreen.id);
            Navigator.pushNamed(context, EnterAgeScreen.id,
                arguments: {'fromInit': true});
            return;
          }

          final authState = authBloc.state;

          if (!mounted) return;

          if (widget.toLoadIntermidiateData != true &&
              widget.isSignupReload != true &&
              widget.hardLogout != true) {
            final initialMessage =
                await FirebaseMessaging.instance.getInitialMessage();
            if (initialMessage != null) {
              notificationDataHandler(initialMessage.data, notifClicked: true);
              if (initialMessage.data['type'] != null) {
                Globals.mixpannel?.track('notification_clicked', properties: {
                  'type': initialMessage.data['type'],
                  'opened_app': true
                });
                BlocCache.getBloc<DataEventsBloc>().add(
                    DataEventsEventSendEvent(
                        meta: {
                      'activated_from_type_app_opened':
                          initialMessage.data['type']
                    },
                        currentPageKey:
                            RouteObserverService.instance.currentRoute,
                        eventOriginatedAt: getUtcCurrTime()));
              }
            }
          }

          await AESEncryptor.instance.refetchKeys();
          if (authState is AuthAuthenticated && widget.hardLogout != true) {
            await PurchaseService.instance.initialize();
            Constants.AuthUserId = authState.user.id;
            if (mounted) {
              final data =
                  await allPermissionHandler(context, functionToExec: () {
                Navigator.pushNamed(context, SplashScreen.id,
                    arguments: {'toLoadIntermidiateData': true});
              }, runIfPermissionPage: true);
              if (!data) {
                return;
              }
            }
            final user = authState.user;

            if (mounted) {
              BlocCache.getBloc<InventoryBloc>().add(InventoryEventInit());
            }
            if ((user.firstName == null ||
                    user.gender == null ||
                    (user.profilePic == null &&
                        user.hasNotSeenOnboardingScreen)) &&
                widget.doNotLoadOnboarding != true) {
              if (mounted) {
                Navigator.pushReplacementNamed(context, AddNameScreen.id);
              }
              return;
            } else if (user.fromWaitlist == true) {
              Navigator.pushNamedAndRemoveUntil(Globals.getContext() ?? context,
                  WaitlistScreen.id, (_) => false);
            } else if (user.userFlows != UserFlow.normalFlow &&
                (user.inviteCount ?? 0) <
                    Constants.lateInitTotalContactsInvite) {
              if (mounted) {
                Navigator.pushReplacementNamed(
                  context,
                  InviteScreen.id,
                  arguments: {
                    'functionOnSumbit': () => Future.delayed(
                            Duration(
                                milliseconds: Constants
                                    .inviteScreenFinalInviteFirstAfter), () {
                          Navigator.pushReplacementNamed(
                              Globals.getContext() ?? context, HomeScreen.id);
                        }),
                    'showBtn': false,
                    'fromScreenId': '(signup/login)_flow'
                  },
                );
              }
              return;
            } else {
              if (mounted) {
                Navigator.pushReplacementNamed(context, HomeScreen.id);
              }
              return;
            }
          } else if (authState is AuthNotAuthenticated ||
              widget.hardLogout == true) {
            if (mounted) {
              Navigator.pushReplacementNamed(context, AuthScreen.id);
            }
            return;
          } else if (authState is AuthFailure) {
            if (mounted) {
              BlocCache.getBloc<AuthBloc>().add(AuthLogout());
            }
          }
        }
        widget.callback?.call();
      }
    } catch (_) {}
    isLoading = false;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarBrightness: Brightness.dark,
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: Color(0xFF2F1EF3),
            systemNavigationBarIconBrightness: Brightness.dark,
            systemNavigationBarDividerColor: Colors.transparent,
          ),
        ),
        extendBodyBehindAppBar: true,
        body: widget.toLoadIntermidiateData == true
            ? const CustomLoader()
            : CustomRefreshIndicator(
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context)
                        .size
                        .height, // Ensure the container takes full height for refresh to work
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/duck_mobile.png',
                            height: 160.h,
                            width: 127.83.w,
                          ),
                          SizedBox(
                            height: 10.h,
                          ),
                          if (isLoading) const CustomLoader()
                        ],
                      ),
                    ),
                  ),
                ),
                builder: (
                  BuildContext context,
                  Widget child,
                  IndicatorController controller,
                ) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: <Widget>[
                      if (!controller.isIdle)
                        Positioned(
                          top: 100.0 * controller.value,
                          child: SizedBox(
                              height: 30.h, width: 30.w, child: CustomLoader()),
                        ),
                      Transform.translate(
                        offset: Offset(0, 100.0 * controller.value),
                        child: child,
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
