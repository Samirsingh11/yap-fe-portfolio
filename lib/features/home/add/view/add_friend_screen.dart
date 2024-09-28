import 'dart:collection';

import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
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
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/custom_refresh_indicator.dart';
import 'package:yap/utils/debouncer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/utils/routeObserver.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/loading_overlay.dart';
import 'package:yap/widgets/search_field.dart';
import 'package:yap/widgets/version_func_wrapper.dart';

class AddFriendScreen extends StatefulWidget {
  static final GlobalKey<_AddFriendScreenState> globalKey =
      GlobalKey<_AddFriendScreenState>();

  AddFriendScreen({Key? key}) : super(key: globalKey);

  static const id = 'AddFriendScreen';

  @override
  State<AddFriendScreen> createState() => _AddFriendScreenState();
}

final debouncer =
    Debouncer(duration: Duration(milliseconds: Constants.searchDebouncerMilis));

final VersionedFunctionWrapper<Map<String, AddFriendResponse>> _initWrapper =
    VersionedFunctionWrapper();

class _AddFriendScreenState extends State<AddFriendScreen>
    with AutomaticKeepAliveClientMixin<AddFriendScreen> {
  Map<String, AddFriendResponse>? response = {};
  bool isLoading = true;
  bool isError = false;

  late Map<String, String>? contactsMap = null;

  bool _hasContactsPermission = false;

  final TextEditingController _searchController = TextEditingController();

  void loadSearchableContacts() async {
    final state = BlocCache.getBloc<AuthBloc>().state;
    if (state is AuthAuthenticated) {
      contactsMap ??= {};
      final contacts = await ContactsService.getValidContacts(
          currentUserPhoneNumber: state.user.phoneNumber?.number);

      if (contacts != null) {
        for (var ele in contacts) {
          contactsMap![ele.displayName.toLowerCase()] = ele.phones.first;
        }
      }

      setState(() {
        contactsMap = contactsMap;
      });
    }
  }

  List<String> searchableContacts(String query) {
    query = query.trim();
    if (query == '') {
      return [];
    }
    if (contactsMap != null) {
      final List<String> data = [];

      contactsMap!.keys.map((key) {
        if (key.contains(_searchController.text.toLowerCase())) {
          data.add(contactsMap![key] as String);
        }
      }).toList();

      return data;
    }
    return [];
  }

  Future<void> toRefreshAddFriendScreenPage({bool? force}) async {
    if (force == true) {
      if (_searchController.text.isNotEmpty) {
        _searchController.text = '';
        await _init();
      }
    }

    if (RouteObserverService.instance.currentRoute == 'homeScreen0') {
      if (_searchController.text.isEmpty &&
          compareDates(
              Globals.svLastActivityFetchUtc, Globals.lastActivityFetchUtc)) {
        await _init();
      }
    } else {
      if (compareDates(
          Globals.svLastActivityFetchUtc, Globals.lastActivityFetchUtc)) {
        await _init();
      }
    }
  }

  Future<void> _init({String? query, bool? initialLoading}) async {
    setState(() => isLoading = true);
    Map<String, AddFriendResponse> resp = {};
    _initWrapper.run(() async {
      if (contactsMap == null) {
        loadSearchableContacts();
      }
      final userId =
          (BlocCache.getBloc<AuthBloc>().state as AuthAuthenticated).user.id;
      if (query == null || query == '') {
        Globals.lastActivityFetchUtc = getUtcCurrTime();
        try {
          resp =
              await AddFriendsRepository.instance.fetchFriends(userId: userId);
        } catch (e, s) {
          setState(() {
            isError = true;
            isLoading = false;
          });
          handleError(
            e,
            stackTrace: s,
            id: AddFriendScreen.id,
            showSnackBar: false,
          );
          rethrow;
        }
      } else {
        List<Future<dynamic>> futures = [];

        try {
          List<Future<dynamic>> futures = [];

          futures
              .add(AddFriendsRepository.instance.searchFriends(query: query));

          final numbers = searchableContacts(query);

          futures.add(AddFriendsRepository.instance.numberSearch(numbers));

          final List<dynamic> promisesResolved = await Future.wait(futures);

          resp = promisesResolved[0];

          final List<Map<String, String>> numbersData =
              promisesResolved[1] as List<Map<String, String>>;

          final Map<String, String> numbersTomutualMap = {};

          for (var ele in numbersData) {
            if (ele.containsKey('number') && ele.containsKey('mutuals')) {
              String number = ele['number'] as String;
              String mutuals = ele['mutuals'] as String;
              numbersTomutualMap[number] = mutuals;
            }
          }

          final numbersResponse = await ContactsService.getInstance()
              .getContactsDetails(
                  numbers: numbersData.map((ele) => ele['number']!).toList(),
                  userId: userId);

          final List<SuggestedUser> invites = [];
          if (numbersResponse.isNotEmpty) {
            for (var ele in numbersData) {
              final number = ele['number'];
              if (number != null && numbersResponse.containsKey(number)) {
                final contactData = numbersResponse[number];
                if (contactData != null) {
                  final names = contactData['names'] as List<String>? ?? [];
                  if (names.isNotEmpty) {
                    SuggestedUser suggUser = SuggestedUser(
                      id: int.tryParse(number) ?? 0,
                      photoBuff: contactData['photo'],
                      firstName: names.first.split(' ').first,
                      lastName: names.last.split(' ').skip(1).join(' '),
                      initials: '${names.first[0]}${names.last[0]}',
                      subtitle: numbersTomutualMap[number],
                      number: number,
                    );
                    invites.add(suggUser);
                  }
                }
              }
            }

            if (invites.isNotEmpty) {
              resp = {
                ...?resp,
                'Invite Friends': AddFriendResponse(
                  continious: true,
                  pageType: 4,
                  paginationResults: numbersResponse.length,
                  results: PaginationModel(
                    data: invites,
                    idGetter: (e) => e.id,
                    itemsPerPage: 1000000,
                    paginationKeyGetter: (e) => e.id,
                    allowMultipleItemsWithSameId: false,
                    defaultPaginationKey: null,
                    hasMoreOverride: false,
                  ),
                  maxResults: 100,
                  type: AddFriendResponseButtonType.invite,
                )
              };
            }
          }
        } catch (e, s) {
          setState(() {
            isError = true;
            isLoading = false;
          });
          handleError(e,
              stackTrace: s, id: AddFriendScreen.id, showSnackBar: false);
          rethrow;
        }

        Globals.mixpannel?.track('search user event');
      }

      return resp!;
    }, (result) async {
      if (mounted) {
        final List<SuggestedUser> suggestedUsers =
            result.values.expand((r) => r.results.data).toList();

        BlocCache.getBloc<UsersBloc>().add(UserAddEvent(data: suggestedUsers));
        for (var ele in suggestedUsers) {
          if (ele.number == null) {
            BlocCache.getBloc<RelationsBloc>()
                .add(RelationUpdateOnlyStatus(id: ele.id, status: ele.status!));
          }
        }
      }

      if (initialLoading == true) {
        if (mounted) {
          setState(() {
            isLoading = false;
            response = result;
          });
        }
      } else {
        setState(() {
          isError = false;
          isLoading = false;
          response = result;
        });
      }
    }, (error, s) async {
      setState(() {
        isError = true;
        isLoading = false;
      });
      handleError(error, stackTrace: s);
      throw error;
    });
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
  //       BlocCache.getBloc<UsersBloc>().add(UserAddEvent(data: result));
  //     }

  //     inviteData.results.update(paginationModelData);
  //     setState(() {});
  //   }
  // }

  // void _loadMore(int type) async {
  //   final result = await AddFriendsRepository.instance.fetchFriendsPagination(
  //       type: type, pagination_key: response[].paginationKey);

  //   final paginationModelData = PaginationModel(
  //       data: result,
  //       itemsPerPage: response.,
  //       paginationKeyGetter: (e) => e.id,
  //       idGetter: (e) => e.id);

  //   // final List<SuggestedUser> suggestedUsers =
  //   // response!.values.expand((r) => r.results.data).toList();
  //   if (mounted) {
  //     BlocCache.getBloc<UsersBloc>().add(UserAddEvent(data: result));
  //   }

  //   widget.response.results.update(paginationModelData);
  //   setState(() {});
  // }

  void fetchSearchableContacts() {}

  void _loadMore(AddFriendResponse response) async {
    final state = BlocCache.getBloc<AuthBloc>().state;
    if (state is! AuthAuthenticated) {
      return;
    }
    final User user = state.user;
    final result = await AddFriendsRepository.instance.fetchFriendsPagination(
        type: response.pageType,
        pagination_key: response.results.paginationKey,
        userId: user.id,
        isInvite: response.type == AddFriendResponseButtonType.invite);

    final paginationModelData = PaginationModel(
      data: result,
      itemsPerPage: response.paginationResults!,
      paginationKeyGetter: (e) => e.id,
      idGetter: (e) => e.id,
    );

    // final List<SuggestedUser> suggestedUsers =
    // response!.values.expand((r) => r.results.data).toList();
    if (mounted) {
      BlocCache.getBloc<UsersBloc>().add(UserAddEvent(data: result));
    }

    response.results.update(paginationModelData);
    setState(() {});
  }

  void _onSeeAllClick(
      BuildContext context, String title, AddFriendResponse response) {
    Navigator.pushNamed(context, DetailedAddFriendsScreen.id, arguments: {
      'pageTitle': title,
      'response': response,
    });
  }

  @override
  void initState() {
    super.initState();
    _init(initialLoading: true);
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

    final authBloc = BlocCache.getBloc<AuthBloc>();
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
    // super.build(context);

    return LoadingOverlay(
      isLoading: isLoading,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
            child: SearchField(
              hintText: 'search friends on yap',
              controller: _searchController,
              onChanged: (v) async {
                debouncer.run(() {
                  _init(query: _searchController.text);
                });
              },
            ),
          ),
          if (response != null && response!.entries.isNotEmpty)
            isError
                ? Flexible(
                    child: EmptyStateScreen(
                    title: 'uh oh! looks like something broke',
                    subtitle: 'try again shortly',
                    type: 'error',
                    refPageId: AddFriendScreen.id,
                    onRefresh: () {
                      _init(initialLoading: true);
                    },
                  ))
                : Expanded(
                    child: CustomRefreshIndicator(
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
                                top: 50.0 * controller.value,
                                child: SizedBox(
                                    height: 30.h,
                                    width: 30.w,
                                    child: CustomLoader()),
                              ),
                            Transform.translate(
                              offset: Offset(0, 100.0 * controller.value),
                              child: child,
                            ),
                          ],
                        );
                      },
                      onRefresh: () async {
                        await _init(query: _searchController.text);
                      },
                      child: isLoading
                          ? SizedBox.shrink()
                          : ListView.builder(
                              padding: const EdgeInsets.all(0),
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: _calculateTotalItemCount(),
                              itemBuilder: (context, index) {
                                return _buildItem(context, index);
                              },
                            ),
                    ),
                  ),
          if (response != null && response!.entries.isEmpty && isError)
            EmptyStateScreen(
              title: 'uh oh! looks like something broke',
              subtitle: 'try again shortly',
              refPageId: AddFriendScreen.id,
              type: 'error',
              onRefresh: () {
                _init(initialLoading: true);
              },
            )
        ],
      ),
    );
  }

  int _calculateTotalItemCount() {
    int count = 0;
    for (var entry in response!.entries) {
      count += 1;
      count += entry.value.resultsLength;
    }
    return count;
  }

  Widget _buildItem(BuildContext context, int index) {
    int currentIndex = 0;
    for (var entry in response!.entries) {
      if (index == currentIndex) {
        return _buildSectionHeader(context, entry.key, entry.value);
      }
      currentIndex++;

      if (index < currentIndex + entry.value.resultsLength) {
        int userIndex = index - currentIndex;
        return _buildUserItem(context, userIndex, entry.value);
      }
      currentIndex += entry.value.resultsLength;
    }
    return SizedBox();
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, AddFriendResponse response) {
    return Padding(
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
    );
  }

  Widget _buildUserItem(
      BuildContext context, int index, AddFriendResponse response) {
    final isLastItem = index + 1 == response.resultsLength;
    return Column(
      children: [
        InkWell(
          onTap: () {
            if (response.type != AddFriendResponseButtonType.invite) {
              Navigator.pushNamed(context, ProfileScreen.id,
                  arguments: {'userId': response.results.data[index].id});
            }
          },
          child: SuggestedUserTile(
            user: response.results.data[index],
            fromPageId: AddFriendScreen.id,
            isInvite: response.type == AddFriendResponseButtonType.invite,
          ),
        ),
        if (isLastItem &&
            response.type == AddFriendResponseButtonType.invite &&
            response.results.hasMore)
          isLoadingInvite(response),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;

  Widget isLoadingInvite(AddFriendResponse response) {
    _loadMore(response);
    return const CustomLoader();
  }
}
