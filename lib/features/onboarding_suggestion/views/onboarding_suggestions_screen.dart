import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/onboarding_suggestion/bloc/onboarding_suggestions_bloc.dart';
import 'package:yap/features/onboarding_suggestion/model/onBoarding_user_model.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/loading_overlay.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';

class OnboardingFriendsSuggestion extends StatefulWidget {
  const OnboardingFriendsSuggestion({super.key});

  static const id = 'OnboardingFriendsSuggestion';

  @override
  State<OnboardingFriendsSuggestion> createState() =>
      _OnboardingFriendsSuggestionState();
}

class _OnboardingFriendsSuggestionState
    extends State<OnboardingFriendsSuggestion> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  final ScrollController _scrollController = ScrollController();

  bool isOverlayLoading = true;

  Map<int, int> addFriendsMap = {};

  Map<String, OnBoardingUserResponse>? suggestions;

  void updateAddFriendsList(int userId) {
    setState(() {
      if (addFriendsMap[userId] != null) {
        addFriendsMap.remove(userId);
      } else {
        addFriendsMap[userId] = 1;
      }
    });
  }

  void _onSuccessInitState(Map<String, OnBoardingUserResponse> newSuggestions) {
    if (newSuggestions.isEmpty) {
      onSubmit(context);
    }
    setState(() => suggestions = newSuggestions);
    suggestions!.entries
        .expand((entry) =>
            entry.value.results.map((nested) => addFriendsMap[nested.id] = 1))
        .toList();
  }

  void onSubmit(context) async {
    FriendsRepository.instance.sendBunchRequest(
      ids: addFriendsMap.keys.map((r) => r).cast<int>().toList(),
    );

    BlocCache.getBloc<AuthBloc>().add(AuthRefetchUser());

    await BlocCache.getBloc<AuthBloc>()
        .stream
        .firstWhere((e) => e is! AuthLoading);

    Navigator.pushNamedAndRemoveUntil(context, SplashScreen.id, (_) => false,
        arguments: {
          'toLoadIntermidiateData': true,
          'isSignupReload': true,
          'doNotLoadOnboarding': true
        });
  }

  Future<void> refetchContactsAndUpdateOnBoardingBloc(User user) async {
    final Map<String, OnBoardingUserResponse>? suggestions =
        await ContactsService.computeDifferenceAndUpdate(
            currentUserId: user.id,
            currentUserPhoneNumber: user.phoneNumber!.number,
            forceUpdateOverride: true);

    if (suggestions != null && mounted) {
      BlocProvider.of<OnboardingSuggestionsBloc>(context)
          .add(OnboardingSuggestionLoaded(data: suggestions));

      setState(() {
        isOverlayLoading = false;
        _onSuccessInitState(suggestions);
      });
    } else if (suggestions == null) {
      onSubmit(Globals.getContext() ?? context);
    }
  }

  void _init() async {
    final onBoardingScreenState =
        BlocProvider.of<OnboardingSuggestionsBloc>(context).state;
    final User user =
        (BlocCache.getBloc<AuthBloc>().state as AuthAuthenticated).user;

    if (onBoardingScreenState is! OnboardingSuggestionsLoaded) {
      try {
        await refetchContactsAndUpdateOnBoardingBloc(user);
      } catch (e) {
        // onSubmit(context);
      }
    } else {
      setState(() {
        isOverlayLoading = false;
        _onSuccessInitState(onBoardingScreenState.data);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });

    Globals.mixpannel?.track('onboarding suggestion page landed');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingSuggestionsBloc, OnboardingSuggestionsState>(
      listener: (context, state) {
        if (state is! OnboardingSuggestionsLoaded) {
          setState(() {
            isOverlayLoading = true;
          });
        } else {
          setState(() {
            isOverlayLoading = false;
            _onSuccessInitState(state.data);
          });
        }
      },
      child: LoadingOverlay(
          isLoading: isOverlayLoading,
          child: Scaffold(
            appBar: AppBar(toolbarHeight: 0),
            body: isOverlayLoading
                ? const CustomLoader()
                : Column(
                    children: [
                      SizedBox(
                        height: 40.h,
                      ),
                      Text(
                        'add friends',
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineLarge!.copyWith(
                            color: context.tokens.contentPrimaryColor),
                      ),
                      SizedBox(height: 24.h),
                      Expanded(
                        child: CustomScrollView(
                            controller: _scrollController,
                            slivers: [
                              SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (BuildContext context, int index) {
                                    final entry =
                                        suggestions!.entries.toList()[index];
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 12.h, horizontal: 20.w),
                                          child: Text(entry.key,
                                              style: context
                                                  .textTheme.headlineSmall!
                                                  .copyWith(
                                                      color: context.tokens
                                                          .contentPrimaryColor)),
                                        ),
                                        for (var user in entry.value.results)
                                          UserCard(
                                            suggestedUser: user,
                                            isSelected:
                                                addFriendsMap[user.id] != null
                                                    ? true
                                                    : false,
                                            onTap: () =>
                                                updateAddFriendsList(user.id),
                                          )
                                      ],
                                    );
                                  },
                                  childCount: suggestions != null
                                      ? suggestions!.values.length
                                      : 0,
                                ),
                              )
                            ]),
                      )
                    ],
                  ),
            bottomNavigationBar: ListenableBuilder(
              listenable: _scrollController,
              builder: (context, child) => Opacity(
                opacity: 1,
                child: child,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h)
                    .copyWith(),
                // child: GradientButton(
                //   text: 'continue',
                //   onTap: () {
                //     onSubmit(context);
                //   },
                // ),
                child: CustomButton(
                  width: 320.w,
                  height: 48.h,
                  ontap: () {
                    onSubmit(context);
                  },
                  child: Text('continue',
                      style: context.textTheme.labelLarge
                          ?.copyWith(color: context.tokens.staticWhite)),
                ),
              ),
            ),
          )),
    );
  }
}

class UserCard extends StatelessWidget {
  const UserCard(
      {super.key,
      required this.suggestedUser,
      required this.isSelected,
      required this.onTap});

  final SuggestedUser suggestedUser;
  final bool isSelected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            profilePicBuilder(context, suggestedUser),
            SizedBox(
              width: 12.w,
            ),
            Expanded(
                child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestedUser.title == null
                      ? '${suggestedUser.firstName} ${suggestedUser.lastName}'
                      : suggestedUser.title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelLarge!
                      .copyWith(color: context.tokens.contentPrimaryColor),
                ),
                // const SizedBox(
                //   height: 2,
                // ),
                if (suggestedUser.subtitle != null)
                  Text(
                    suggestedUser.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.paragraphMedium!
                        .copyWith(color: context.tokens.contentTertiaryColor),
                  )
              ],
            )),
            SizedBox(width: 12.h),
            GestureDetector(
              onTap: () {
                onTap();
              },
              child: SizedBox(
                  height: 48.h,
                  width: 48.h,
                  child: Checkbox(
                      value: isSelected,
                      activeColor: context.tokens.contentPrimaryColor,
                      onChanged: (val) {
                        onTap();
                      })),
            ),
          ],
        ),
      ),
    );
  }

  Widget profilePicBuilder(BuildContext context, SuggestedUser suggestedUser) {
    String? url;
    if (suggestedUser.profilePic != null) {
      url = suggestedUser.profilePic;
    }
    return SizedBox(
      width: 40.w,
      height: 40.h,
      child: CustomImageHandler(
        width: 40.w,
        height: 40.w,
        imageUrl: url,
        initials: suggestedUser.initials,
        fullName: suggestedUser.firstName,
        initialsTextStyle: context.textTheme.kalamNormal
            ?.copyWith(color: context.tokens.staticWhite),
        gradientNum: suggestedUser.gradientNum ?? 1,
        fontSizeFor: 40,
      ),
    );
  }
}
