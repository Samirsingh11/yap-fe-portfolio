import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/add/add_friends_repository.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/view/detailed_add_friends_screen.dart';
import 'package:yap/features/home/add/widgets/suggested_user_tile.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/custom_refresh_indicator.dart';
import 'package:yap/utils/debouncer.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/search_field.dart';

class AddFriendScreen extends StatefulWidget {
  const AddFriendScreen({super.key});

  static const id = 'AddFriendScreen';

  @override
  State<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends State<AddFriendScreen>
    with AutomaticKeepAliveClientMixin<AddFriendScreen> {
  Map<String, AddFriendResponse>? response;
  bool isLoading = true;

  bool _hasContactsPermission = false;

  final TextEditingController _searchController = TextEditingController();
  final debouncer = Debouncer(duration: const Duration(milliseconds: 250));

  void _init({String? query}) async {
    setState(() => isLoading = true);
    final userId =
        (BlocProvider.of<AuthBloc>(context).state as AuthAuthenticated).user.id;
    if (query == null || query == '') {
      try {
        response =
            await AddFriendsRepository.instance.fetchFriends(userId: userId);
      } catch (e, s) {
        handleError(
          e,
          stackTrace: s,
          id: AddFriendScreen.id,
          showSnackBar: false,
        );
      }
    } else {
      try {
        response =
            await AddFriendsRepository.instance.searchFriends(query: query);
      } catch (e, s) {
        handleError(e,
            stackTrace: s, id: AddFriendScreen.id, showSnackBar: false);
      }
    }

    if (response != null && mounted) {
      final List<SuggestedUser> suggestedUsers =
          response!.values.expand((r) => r.results.data).toList();

      BlocProvider.of<UsersBloc>(context)
          .add(UserAddEvent(data: suggestedUsers));
    }
    if (mounted) setState(() => isLoading = false);
  }

  //   void _loadMore(int type) async {
  //   final AddFriendResponse? inviteData =
  //       response?.values.firstWhere((value) => value.pageType == 3);

  //   if (inviteData != null) {
  //     final result = await AddFriendsRepository.instance.fetchFriendsPagination(
  //       type: 3,
  //       pagination_key: inviteData.results.paginationKey ?? '',
  //     );

  //     final paginationModelData = PaginationModel(
  //         data: result,
  //         itemsPerPage: inviteData.results.length,
  //         paginationKeyGetter: (e) => e.id,
  //         idGetter: (e) => e.id);

  //     // final List<SuggestedUser> suggestedUsers =
  //     // response!.values.expand((r) => r.results.data).toList();
  //     if (mounted) {
  //       BlocProvider.of<UsersBloc>(context).add(UserAddEvent(data: result));
  //     }

  //     inviteData.results.update(paginationModelData);
  //     setState(() {});
  //   }
  // }

  void _onSeeAllClick(
      BuildContext context, String title, AddFriendResponse response) {
    Navigator.pushNamed(context, DetailedAddFriendsScreen.id, arguments: {
      'pageTitle': title,
      'response': response,
    });
  }

  @override
  void initState() {
    _init();
    super.initState();
  }

  @override
  void dispose() {
    debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _updateContacts(
    BuildContext context, {
    bool? isPermissionGranted,
  }) async {
    late bool isGranted;
    if (isPermissionGranted == null) {
      isGranted = await ContactsService.isContactsPermissionGranted();
    } else {
      isGranted = isPermissionGranted;
    }

    if (!context.mounted) return;

    final authBloc = BlocProvider.of<AuthBloc>(context);
    AuthState authBlocState = authBloc.state;

    if (_hasContactsPermission != isGranted) {
      setState(() => _hasContactsPermission = isGranted);
    }

    User? loggedInUser =
        authBlocState is AuthAuthenticated ? authBlocState.user : null;

    if (!_hasContactsPermission) return;

    final didInit = ContactsService.initializeFromLocalStorage(
      currentUserId: loggedInUser?.id,
    );
    if (didInit && mounted) setState(() {});

    try {
      final suggestions = await ContactsService.computeDifferenceAndUpdate(
        currentUserId: loggedInUser?.id,
        currentUserPhoneNumber: loggedInUser?.phoneNumber?.number,
        // forceUpdateOverride: loggedInUser?.contactsSyncFailed,
      );

      // if (suggestions != null) {
      //   if (!context.mounted) return;
      //
      //   BlocProvider.of<FriendsBloc>(
      //     context,
      //     listen: false,
      //   ).add(FriendsSuggestionsSet(suggestions));
      // }

      if (mounted) setState(() {});
    } catch (e, s) {
      handleError(
        e,
        stackTrace: s,
        id: '${AddFriendScreen.id}._updateContacts',
        showSnackBar: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
            child: SearchField(
              hintText: 'search friends on yap',
              controller: _searchController,
              onChanged: (v) async {
                debouncer.run(() => _init(query: _searchController.text));
              },
            ),
          ),
          if (response != null && response!.entries.isNotEmpty)
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (isLoading)
                      SizedBox(
                        height: MediaQuery.of(context).size.height -
                            MediaQuery.of(context).size.height * 0.21,
                        child: const Center(
                          child: CustomLoader(),
                        ),
                      ),
                    if (!isLoading && response!.entries.isNotEmpty)
                      for (final entry in response!.entries)
                        buildSuggestedUsers(context,
                            title: entry.key,
                            response: entry.value,
                            pageType: entry.value.pageType),
                  ],
                ),
              ),
            ),
          // Expanded(
          //   child: CustomRefreshIndicator(
          //     customLoader: CustomLoader(),
          //     onRefresh: () async {
          //       print('hehehehe refresh');
          //       await Future.delayed(const Duration(seconds: 2));
          //       // Your refresh logic here
          //     },
          //     child: SingleChildScrollView(
          //       physics:
          //           AlwaysScrollableScrollPhysics(), // Ensure scrolling is always enabled
          //       child: Column(
          //         children: [
          //           if (isLoading)
          //             SizedBox(
          //               height: MediaQuery.of(context).size.height -
          //                   MediaQuery.of(context).size.height * 0.21,
          //               child: const Center(
          //                 child: CustomLoader(),
          //               ),
          //             ),
          //           if (!isLoading && response!.entries.isNotEmpty)
          //             for (final entry in response!.entries)
          //               buildSuggestedUsers(
          //                 context,
          //                 title: entry.key,
          //                 response: entry.value,
          //                 pageType: entry.value.pageType,
          //               ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ),
          if (response != null && response!.entries.isEmpty)
            Expanded(
                child: EmptyStateScreen(
                    title: _searchController.text != '' ||
                            _searchController.text != null
                        ? 'no such user found'
                        : 'no activity',
                    subtitle: ''))
        ],
      ),
    );
  }

  Column buildSuggestedUsers(
    BuildContext context, {
    required String title,
    required int pageType,
    required AddFriendResponse response,
  }) {
    return Column(
      children: [
        Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w),
              child: Row(children: [
                Text(
                  title,
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: context.tokens.contentPrimaryColor,
                  ),
                ),
                const Spacer(),
                if (response.results.length > response.maxResults &&
                    !response.continious)
                  GestureDetector(
                      onTap: () {
                        _onSeeAllClick(context, title, response);
                      },
                      child: Row(
                        children: [
                          Text(
                            'see all',
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.tokens.contentPrimaryColor,
                            ),
                          ),
                          CustomSvgIcon(
                            'assets/icons/chevron-right.svg',
                            height: 14.h,
                            width: 14.w,
                          ),
                        ],
                      ))
              ]),
            ),
            for (int i = 0; i < response.resultsLength; i++) ...[
              InkWell(
                onTap: () {
                  if (response.type != AddFriendResponseButtonType.invite) {
                    Navigator.pushNamed(context, ProfileScreen.id,
                        arguments: {'userId': response.results.data[i].id});
                  }
                },
                child: SuggestedUserTile(
                    user: response.results.data[i],
                    fromPageId: AddFriendScreen.id,
                    isInvite:
                        response.type == AddFriendResponseButtonType.invite),
              ),
              if (response.resultsLength - 1 != i) SizedBox(height: 12.h),
            ]
          ],
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
