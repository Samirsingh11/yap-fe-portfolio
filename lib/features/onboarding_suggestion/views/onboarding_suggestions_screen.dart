import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/onboarding_suggestion/bloc/onboarding_suggestions_bloc.dart';
import 'package:yap/features/onboarding_suggestion/model/onBoarding_user_model.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/gradient_button.dart';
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

    BlocProvider.of<AuthBloc>(context).add(AuthRefetchUser());

    await BlocProvider.of<AuthBloc>(context)
        .stream
        .firstWhere((e) => e is! AuthLoading);

    Navigator.pushReplacementNamed(context, HomeScreen.id);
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
      onSubmit(context);
    }
  }

  void _init() async {
    final onBoardingScreenState =
        BlocProvider.of<OnboardingSuggestionsBloc>(context).state;
    final User user =
        (BlocProvider.of<AuthBloc>(context).state as AuthAuthenticated).user;

    if (onBoardingScreenState is! OnboardingSuggestionsLoaded) {
      try {
        await refetchContactsAndUpdateOnBoardingBloc(user)
            .timeout(const Duration(seconds: 3));
      } catch (e) {
        onSubmit(context);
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
          child: isOverlayLoading
              ? const CustomLoader()
              : Scaffold(
                  appBar: AppBar(toolbarHeight: 0),
                  body: Column(
                    children: [
                      Text(
                        'add friends',
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineLarge!.copyWith(
                            color: context.tokens.contentPrimaryColor),
                      ),
                      const SizedBox(height: 24),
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
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12, horizontal: 20),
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
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20).copyWith(
                        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
                      ),
                      child: GradientButton(
                        text: 'continue',
                        onTap: () {
                          onSubmit(context);
                        },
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
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            profilePicBuilder(suggestedUser),
            const SizedBox(
              width: 12,
            ),
            Expanded(
                child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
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
                const SizedBox(
                  height: 2,
                ),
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
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                onTap();
              },
              child: Checkbox(
                  value: isSelected,
                  activeColor: context.tokens.contentPrimaryColor,
                  onChanged: (val) {
                    onTap();
                  }),
            ),
          ],
        ),
      ),
    );
  }

  Widget profilePicBuilder(SuggestedUser suggestedUser) {
    String? url;
    if (suggestedUser.profilePic != null) {
      url = suggestedUser.profilePic;
    }
    return SizedBox(
      width: 40,
      height: 40,
      child: CustomCachedNetworkImage(
        url: url,
        initials: suggestedUser.initials,
        isCircle: true,
        padding: 2,
      ),
    );
  }
}
