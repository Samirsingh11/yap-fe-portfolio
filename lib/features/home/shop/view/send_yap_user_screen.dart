import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/add/add_friends_repository.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/home/questions/view/questions_screen.dart';
import 'package:yap/features/home/shop/models/product_suggested_users.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_page.dart';
import 'package:yap/features/home/shop/shop_repository.dart';
import 'package:yap/features/home/shop/view/shop_screen.dart';
import 'package:yap/features/home/shop/widgets/not_enough_coins.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/services/custom_invite_card_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/debouncer.dart';
import 'package:yap/utils/generate_name.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/loading_overlay.dart';
import 'package:yap/widgets/search_field.dart';
import 'package:yap/widgets/version_func_wrapper.dart';

class SendYapUserScreen extends StatefulWidget {
  static const id = 'SendYapUserScreen';
  final int? questionId;
  final int? activityId;
  final String productType;
  final Product product;
  final ShopScreenProductDataPage? furtherScreensData;
  final String fromPage;
  final Function? funcToExec;
  final String? prompt;
  final bool? showPrice;

  const SendYapUserScreen(
      {super.key,
      this.questionId,
      this.activityId,
      this.funcToExec,
      this.prompt,
      this.showPrice,
      required this.fromPage,
      required this.productType,
      required this.product,
      required this.furtherScreensData});

  @override
  State<SendYapUserScreen> createState() => _SendYapUserScreenState();
}

final VersionedFunctionWrapper<Map<String, AddFriendResponse>> _initWrapper =
    VersionedFunctionWrapper();

class _SendYapUserScreenState extends State<SendYapUserScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final debouncer = Debouncer(duration: const Duration(milliseconds: 250));

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool _loadMoreError = false;
  int? _selectedUserId;
  bool? selectedContact;

  void _registerListener() {
    _scrollController.addListener(() {
      final pos = _scrollController.position;

      if (pos.userScrollDirection == ScrollDirection.reverse &&
          pos.pixels > pos.maxScrollExtent &&
          _loadMoreError) {
        setState(() => _loadMoreError = false);
      }
    });
  }

  // PaginationModel<SuggestedUser> users =
  // PaginationModel.empty(idGetter: (e) => e.id);

  // void _init(String? query, bool requiredPaginationKey) async {
  //   late ProductSuggestedUsers response;

  //   response = await ShopRepository.instance.getProductSuggestedUser(
  //       widget.productType,
  //       query: query,
  //       paginationKey: requiredPaginationKey ? users.paginationKey : null);

  //   if (requiredPaginationKey) {
  //     users.update(response.suggestedUsers);
  //   } else {
  //     users = response.suggestedUsers;
  //   }

  //   setState(() {
  //     users = users;
  //     isLoading = false;
  //   });
  // }

  // Map<int, SuggestedUser> suggestedUsers = Map.fromEntries(
  //   Iterable.generate(
  //     10,
  //     (index) => MapEntry<int, SuggestedUser>(
  //       index,
  //       SuggestedUser(
  //         id: index,
  //         firstName: 'Michael',
  //         lastName: 'John',
  //         subtitle: 'King Martin Luther High School',
  //       ),
  //     ),
  //   ),
  // );

  // Map<int, bool> selectedUsers = Map.fromEntries(
  //   Iterable.generate(
  //     10,
  //     (index) => MapEntry<int, bool>(
  //       index,
  //       false,
  //     ),
  //   ),
  // );

  SuggestedUser? selectedSuggestedProfileData;

  late Map<String, String>? contactsMap = null;

  bool isError = false;

  String contactTitle = 'contacts';
  String mainTitleSubtitle = 'they will receive yap once they are on app';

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

  bool isLoading = true;
  Map<String, AddFriendResponse>? response = {};

  Future<void> loadMore(int currentId, AddFriendResponseButtonType type,
      String title, int itemsPerPage,
      {required int pageType}) async {
    try {
      final authBlocState = BlocCache.getBloc<AuthBloc>().state;
      if (authBlocState is AuthAuthenticated) {
        final result = await AddFriendsRepository.instance
            .fetchFriendsPagination(
                type: pageType,
                pagination_key: currentId,
                userId: authBlocState.user.id,
                isInvite: type == AddFriendResponseButtonType.invite,
                fromSendYap: true);

        final paginationModelData = PaginationModel(
          data: result,
          itemsPerPage: itemsPerPage!,
          paginationKeyGetter: (e) => e.id,
          idGetter: (e) => e.id,
        );

        response?[title]?.results.update(paginationModelData);

        setState(() {});
      }
    } catch (_) {}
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
          resp = await AddFriendsRepository.instance
              .fetchFriends(userId: userId, fromYapScreen: true);

          resp.forEach((key, value) {
            if (value.pageType == 4) {
              contactTitle = key;
              mainTitleSubtitle = value.mainTitleSubtitle ?? mainTitleSubtitle;
              return;
            }
          });
        } catch (e, s) {
          setState(() {
            isError = true;
            isLoading = false;
          });
          handleError(
            e,
            stackTrace: s,
            id: SendYapUserScreen.id,
            showSnackBar: false,
          );
          rethrow;
        }
      } else {
        List<Future<dynamic>> futures = [];

        try {
          List<Future<dynamic>> futures = [];

          futures.add(AddFriendsRepository.instance
              .searchFriends(query: query, fromSendYapScreen: true));

          final numbers = searchableContacts(query);

          futures.add(AddFriendsRepository.instance
              .numberSearch(numbers, fromSendYapScreen: true));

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
                      id: int.tryParse(number) ??
                          0, // TODO fix me real id should be here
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
                contactTitle: AddFriendResponse(
                  continious: true,
                  pageType: 4,
                  mainTitleSubtitle: mainTitleSubtitle,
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
              stackTrace: s, id: SendYapUserScreen.id, showSnackBar: false);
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

  @override
  void initState() {
    _registerListener();
    _init(initialLoading: true);
    super.initState();

    Globals.mixpannel?.track('send yap/poll user select screen',
        properties: {'product_id': widget.product.id});
  }

  @override
  void dispose() {
    debouncer.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
        isLoading: isLoading,
        child: Scaffold(
            appBar: AppBar(
              centerTitle: false,
              shape: UnderlineInputBorder(
                borderSide: BorderSide(
                  width: 1,
                  color: context.tokens.borderSecondary,
                ),
              ),
            ),
            body: BlocBuilder<InventoryBloc, InventoryState>(
              builder: (context, state) {
                isLoading = false;
                if (state is! InventoryStateLoaded) {
                  isLoading = true;
                }
                if (state is InventoryStateLoaded &&
                    (state.data[ProductMainFeaturesEnum.coins]
                                ?.isLoadingOrFailed ==
                            true ||
                        state.data[ProductMainFeaturesEnum.premium]
                                ?.isLoadingOrFailed ==
                            true)) {
                  isLoading = true;
                }

                return LoadingOverlay(
                    isLoading: isLoading,
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                            child: Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: 24.h, horizontal: 20.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: widget.prompt != null ? 340.w : 269.w,
                                child: Text(
                                  widget.prompt != null
                                      ? '“${widget.prompt}”'
                                      : widget.furtherScreensData!.friendsPage!
                                          .title!,
                                  style:
                                      context.textTheme.headlineLarge?.copyWith(
                                    color: context.tokens.contentPrimaryColor,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget
                                    .furtherScreensData!.friendsPage!.subtitle!,
                                style: context.textTheme.labelLarge?.copyWith(
                                  color: context.tokens.contentPrimaryColor,
                                ),
                              ),
                            ],
                          ),
                        )),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _SliverAppBarDelegate(
                            minHeight: 60,
                            maxHeight: 60,
                            child: Container(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    vertical: 0.h, horizontal: 20.w),
                                child: SearchField(
                                  hintText: widget.furtherScreensData!
                                      .friendsPage!.searchFieldPage,
                                  controller: _searchController,
                                  onChanged: (v) async {
                                    debouncer.run(() =>
                                        _init(query: _searchController.text));
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                int currentIndex = 0;
                                String? currentHeader;
                                AddFriendResponse? currentResponse;

                                for (var entry in response!.entries) {
                                  if (index <
                                      currentIndex +
                                          entry.value.resultsLength) {
                                    currentHeader = entry.key;
                                    currentResponse = entry.value;
                                    break;
                                  }
                                  currentIndex += entry.value.resultsLength;
                                }

                                if (currentHeader == null ||
                                    currentResponse == null) {
                                  return null;
                                }

                                if (index == currentIndex) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        currentHeader,
                                        style: context.textTheme.headingSmall
                                            ?.copyWith(
                                          color: context
                                              .tokens.contentPrimaryColor,
                                        ),
                                      ),
                                      if (currentResponse.mainTitleSubtitle !=
                                          null) ...[
                                        SizedBox(height: 3.h),
                                        Text(
                                          currentResponse.mainTitleSubtitle!,
                                          style: context.textTheme.labelMedium
                                              ?.copyWith(
                                                  color:
                                                      const Color(0xff404040)),
                                        )
                                      ],
                                      SizedBox(height: 8.h),
                                      _buildUserTile(
                                          currentResponse.results.data[0]),
                                    ],
                                  );
                                }
                                if (currentResponse.results.hasMore &&
                                    index - currentIndex ==
                                        currentResponse.results.length - 1) {
                                  if (_searchController.text == null ||
                                      _searchController.text == '') {
                                    loadMore(
                                        currentResponse.results
                                            .data[index - currentIndex].id,
                                        currentResponse.type,
                                        currentHeader,
                                        currentResponse.paginationResults ?? 0,
                                        pageType: currentResponse.pageType);
                                  } else {
                                    _init(query: _searchController.text);
                                  }
                                  return Column(
                                    children: [
                                      _buildUserTile(currentResponse
                                          .results.data[index - currentIndex]),
                                      const SizedBox(height: 8),
                                      const CustomLoader(),
                                    ],
                                  );
                                }

                                return _buildUserTile(currentResponse
                                    .results.data[index - currentIndex]);
                              },
                            ),
                          ),
                        )
                      ],
                    ));
              },
            ),
            bottomNavigationBar:
                BlocBuilder<AuthBloc, AuthState>(builder: (context, state) {
              return BlocBuilder<InventoryBloc, InventoryState>(
                  builder: (contextInvetory, stateInvetory) {
                bool isLoadingBtn = (state is AuthLoading) ||
                    (stateInvetory is InventoryEventLoading) ||
                    (stateInvetory is InventoryStateFailed) ||
                    (stateInvetory is InventoryStateLoaded
                        ? stateInvetory.data[ProductMainFeaturesEnum.coins]
                                ?.isLoadingOrFailed ==
                            true
                        : false);

                double sendYapDirectlyPrice = Constants.SendYapDirectlyPrice;

                final productDetailsBloc =
                    BlocCache.getBloc<ProductDetailsBloc>();

                if (productDetailsBloc.state is! ProductDetailsStateLoaded) {
                  (() async {
                    await productDetailsBloc.stream
                        .firstWhere((r) => r is ProductDetailsStateLoaded);
                  })();
                } else {
                  final sendYapDirectlyProduct = (productDetailsBloc.state
                          as ProductDetailsStateLoaded)
                      .products
                      .cast<Product?>()
                      .firstWhere(
                        (ele) => ele?.id == Constants.sendYapToUserProductId,
                        orElse: () => null,
                      );
                  sendYapDirectlyPrice = sendYapDirectlyProduct?.price ??
                      Constants.SendYapDirectlyPrice;
                }

                int? sendCounts = 0;
                int countData = 0;
                if (state is AuthAuthenticated &&
                    stateInvetory is InventoryStateLoaded &&
                    stateInvetory.data[ProductMainFeaturesEnum.coins]
                            ?.isLoadingOrFailed ==
                        false) {
                  sendCounts = state.user.freeSendYapDirectlyCount;
                  countData = (state.user.getTotalInviteCount(
                      (stateInvetory
                              .data[ProductMainFeaturesEnum.coins]?.count ??
                          0),
                      sendYapDirectlyPrice));
                }

                return Padding(
                    padding: const EdgeInsets.all(20).copyWith(
                      bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
                    ),
                    child: Opacity(
                        opacity: _selectedUserId != null ? 1 : 0.5,
                        child: CustomButton(
                            width: 320.w,
                            height: 48.h,
                            ontap: _selectedUserId != null
                                ? () async {
                                    if (isLoadingBtn) {
                                      return;
                                    }
                                    setState(() {
                                      isLoading = true;
                                    });

                                    try {
                                      if (widget.fromPage !=
                                          QuestionsScreen.id) {
                                        await ShopRepository.instance
                                            .buyCoinTransaction(
                                                amt: widget.product.price,
                                                productId: widget.product.id,
                                                questionId: widget.questionId,
                                                userId: _selectedUserId!);

                                        BlocCache.getBloc<InventoryBloc>().add(
                                            InventoryEventConsumer(
                                                data: ProductMainFeaturesEnum
                                                    .coins,
                                                consumed: widget.product.price
                                                    .round()));

                                        Navigator.pop(
                                            Globals.getContext() ?? context);
                                        Navigator.pop(
                                            Globals.getContext() ?? context);
                                      } else {
                                        final inventoryBloc =
                                            BlocCache.getBloc<InventoryBloc>();

                                        if (inventoryBloc.state
                                            is! InventoryStateLoaded) {
                                          await inventoryBloc.stream.firstWhere(
                                              (ele) =>
                                                  ele is InventoryStateLoaded);
                                        }

                                        if (inventoryBloc.state
                                            is InventoryStateLoaded) {
                                          final coins = (inventoryBloc.state
                                                      as InventoryStateLoaded)
                                                  .data[ProductMainFeaturesEnum
                                                      .coins]
                                                  ?.count ??
                                              0;

                                          if (countData > 0) {
                                            await ShopRepository.instance
                                                .buyCoinTransaction(
                                                    amt: widget.product.price,
                                                    selectecContact:
                                                        selectedContact,
                                                    productId:
                                                        widget.product.id,
                                                    fromQuestionScreen: true,
                                                    questionId:
                                                        widget.questionId,
                                                    activityId:
                                                        widget.activityId,
                                                    userId: _selectedUserId!);

                                            BlocCache.getBloc<AuthBloc>()
                                                .add(AuthRefetchUser());

                                            BlocCache.getBloc<InventoryBloc>()
                                                .add(InventoryEventConsumer(
                                                    data:
                                                        ProductMainFeaturesEnum
                                                            .coins,
                                                    consumed: widget
                                                        .product.price
                                                        .round()));

                                            // show popup
                                            if (selectedSuggestedProfileData
                                                    ?.number !=
                                                null) {
                                              if (Constants
                                                      .invitePopupOnSendYapToAnyone ==
                                                  true) {
                                                showInviteButtomSheet(
                                                    Globals.getContext() ??
                                                        context,
                                                    receiversName:
                                                        selectedSuggestedProfileData!
                                                            .name,
                                                    numberToSend: int.parse(
                                                        selectedSuggestedProfileData!
                                                            .number!),
                                                    resourceId:
                                                        selectedSuggestedProfileData!
                                                            .id,
                                                    sendInvite: sendInvite,
                                                    onTap: () {
                                                  Navigator.pop(context);
                                                  widget.funcToExec?.call();
                                                });
                                                return;
                                              } else if (Constants
                                                      .inviteImessageSendYapToAnyone ==
                                                  true) {
                                                await sendInvite();
                                                Navigator.pop(
                                                    Globals.getContext() ??
                                                        context);
                                                widget.funcToExec?.call();
                                              }
                                            } else {
                                              widget.funcToExec?.call();
                                              Navigator.pop(
                                                  Globals.getContext() ??
                                                      context);
                                            }
                                          } else {
                                            final productBloc = BlocCache
                                                .getBloc<ProductDetailsBloc>();

                                            if (productBloc.state
                                                is! ProductDetailsStateLoaded) {
                                              await productBloc.stream
                                                  .firstWhere((ele) => ele
                                                      is ProductDetailsStateLoaded);
                                            }
                                            final Product? premiumProduct =
                                                (productBloc.state
                                                        as ProductDetailsStateLoaded)
                                                    .products
                                                    .cast<Product?>()
                                                    .firstWhere(
                                                      (ele) =>
                                                          ele?.productMainCategory ==
                                                          ProductMainFeaturesEnum
                                                              .premium,
                                                      orElse: () => null,
                                                    );

                                            final Product? coinProduct =
                                                (productBloc.state
                                                        as ProductDetailsStateLoaded)
                                                    .products
                                                    .cast<Product?>()
                                                    .firstWhere(
                                                      (ele) => ele?.id == 3,
                                                      orElse: () => null,
                                                    );

                                            NotEnoughCoinsbottomSheet(
                                                Globals.getContext() ?? context,
                                                premiumProduct!,
                                                coinProduct!,
                                                () {});
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }
                                        }
                                      }
                                    } catch (e) {
                                      setState(() {
                                        isLoading = false;
                                      });
                                    }
                                  }
                                : () {},
                            child: isLoadingBtn
                                ? const CustomLoader()
                                : Text(
                                    '${widget.furtherScreensData!.friendsPage!.btnText!} ${(sendCounts ?? 0) == 0 ? 'for $sendYapDirectlyPrice' : ''}',
                                    style: context.textTheme.labelLarge
                                        ?.copyWith(
                                            color: context.tokens.staticWhite),
                                  ))));
              });
            })));
  }

  Future<void> sendInvite({bool? prepare}) async {
    final authBloc = BlocCache.getBloc<AuthBloc>();
    if (authBloc.state is! AuthAuthenticated) {
      authBloc.stream.firstWhere((ele) => ele is AuthAuthenticated);
    }
    final user = (authBloc.state as AuthAuthenticated).user;
    final UserId = (authBloc.state as AuthAuthenticated).user.id;
    String? inviteLink = selectedSuggestedProfileData?.defaultInviteLink ??
        Constants.inviteLinkData[selectedSuggestedProfileData?.id];
    final contact = await ContactsService.getInstance().getContactsDetails(
        numbers: [selectedSuggestedProfileData!.number!], userId: UserId);

    final String contactDisplayName =
        (contact[selectedSuggestedProfileData!.number]?['names']?.first) ??
            'yap user';

    final int inviteType = selectedSuggestedProfileData?.inviteType ?? 1;

    final shareText = shareTextHandler(inviteType,
        user.phaseOfLife?.institution?.name ?? Constants.yapInstiName);

    final inviteLinkCreated = inviteLink == null
        ? await getInviteCardLink(Globals.getContext() ?? context,
            toUserShareName: contactDisplayName,
            userSharingName: user.name,
            shareText: Constants.embeddedTitleDeeplink,
            forNumberId: selectedSuggestedProfileData!.number!,
            cardType: inviteType,
            initials: InitialsGenerator.generateInitials(
                user.firstName!, user.lastName),
            gradientNum: user.gradientNum,
            firstUserImage: contact[selectedSuggestedProfileData!.number]
                ?['photo'],
            secondUsrImageUrl: user.profilePic)
        : null;

    if (inviteLinkCreated != null) {
      inviteLink = inviteLinkCreated;
    }

    Constants.inviteLinkData[selectedSuggestedProfileData!.id] = inviteLink!;

    if (prepare == true) {
      return;
    }

    final shareResponse = await ShareService().share(
        pageId: SendYapUserScreen.id,
        resourceId: selectedSuggestedProfileData!.id,
        text: '$shareText\n$inviteLink',
        toNumber: selectedSuggestedProfileData!.number,
        onlyImessage: true);
    if (shareResponse.shareServiceResponse.status ==
        ShareResultStatus.success) {
      final shareState = BlocCache.getBloc<InviteBloc>().state;

      if (shareState is! InviteStateLoaded &&
          selectedSuggestedProfileData!.number != null) {
        () async {
          BlocCache.getBloc<InviteBloc>().add(InviteEventInitialize(
              inviteScreenData: null,
              toInviteScreenData: null,
              contact: [
                YapContact(
                    displayName: contact[selectedSuggestedProfileData!.number!]
                                ?['names']
                            ?.first ??
                        'Yap User',
                    phones: [selectedSuggestedProfileData!.number!],
                    emails: [])
              ],
              numberId: {
                selectedSuggestedProfileData!.id: 1
              }));
        }();
      }

      if (shareState is InviteStateLoaded) {
        final contact = await ContactsService.getInstance().getContactsDetails(
            numbers: [selectedSuggestedProfileData!.number!], userId: UserId);
        if (contact[selectedSuggestedProfileData!.number!] != null) {
          BlocCache.getBloc<InviteBloc>().add(InviteEventUpdateInvite(
              contact: YapContact(
                  displayName: contact[selectedSuggestedProfileData!.number!]
                              ?['names']
                          ?.first ??
                      'Yap User',
                  phones: [selectedSuggestedProfileData!.number!],
                  emails: []),
              numberId: selectedSuggestedProfileData!.id));
        }
      }
    }
    if (shareResponse.inventoryUpdate?.isNotEmpty == true && mounted) {
      BlocCache.getBloc<InventoryBloc>().add(InventoryEventUpdate(
          data: shareResponse.inventoryUpdate!, toAdd: true));
    }

    final eventSubtitle = selectedSuggestedProfileData?.subtitle;

    Globals.mixpannel?.track('invite action taken', properties: {
      'from_screen': SendYapUserScreen.id,
      'medium': shareResponse.shareServiceResponse.raw,
      'status': shareResponse.shareServiceResponse.status.toString(),
      'sub_title': eventSubtitle
    });
  }

  Widget _buildUserTile(SuggestedUser user) {
    return CheckboxListTile(
      value: _selectedUserId == user.id,
      selected: _selectedUserId == user.id,
      checkboxShape: const CircleBorder(),
      fillColor: WidgetStateProperty.resolveWith(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return context.tokens.contentPrimaryColor;
          }
          return null;
        },
      ),
      secondary: SizedBox(
        width: 40.w,
        height: 40.h,
        child: CustomCachedNetworkImage(
          url: user.profilePic,
          initials: user.initials,
          name: user.name,
          isCircle: true,
          padding: 2,
        ),
      ),
      contentPadding: EdgeInsets.zero,
      title: Text(
        user.name,
        style: context.textTheme.labelLarge?.copyWith(
          color: context.tokens.contentPrimaryColor,
        ),
      ),
      subtitle: user.subtitle != null
          ? Text(
              user.subtitle!,
              style: context.textTheme.paragraphMedium?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
            )
          : null,
      onChanged: (_) {
        setState(() {
          selectedSuggestedProfileData = user;
          _selectedUserId = user.id;
          selectedContact = user.number != null;
        });
      },
    );
  }
}

class MyHeader extends SliverPersistentHeaderDelegate {
  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    // TODO: implement build
    throw UnimplementedError();
  }

  @override
  double get maxExtent => 264;

  @override
  double get minExtent => 84;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  final double minHeight;
  final double maxHeight;
  final Widget child;

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => max(maxHeight, minHeight);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

void showInviteButtomSheet(BuildContext context,
    {required String receiversName,
    required int numberToSend,
    required int resourceId,
    required Function onTap,
    required Function({bool? prepare}) sendInvite}) {
  sendInvite(prepare: true);
  CustomBottomSheet.show(
      context: context,
      whenComplete: () {
        onTap?.call();
      },
      shouldInvokeDismissCallbackOnInternalDismiss: false,
      builder: (builder) {
        return SizedBox(
          height: 156.h,
          width: 360.w,
          child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Column(
                children: [
                  Text(
                    Constants.invitePopupOnSendYapToAnyoneTitle.replaceAll(
                        '<Contact Name>',
                        receiversName
                            .substring(
                                0,
                                receiversName.length > 10
                                    ? 10
                                    : receiversName.length)
                            .trim()),
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.tokens.contentPrimaryColor),
                  ),
                  SizedBox(
                    height: 4.h,
                  ),
                  Text(
                    Constants.invitePopupOnSendYapToAnyoneSubTitle,
                    style: context.textTheme.paragraphMedium
                        ?.copyWith(color: context.tokens.contentTertiaryColor),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(
                    height: 24.h,
                  ),
                  CustomButton(
                      width: 320.w,
                      height: 48.h,
                      ontap: () async {
                        Navigator.pop(context);
                        await sendInvite?.call();
                        onTap?.call();
                        // await ShareService().share(
                        //     pageId: SendYapUserScreen.id, resourceId: resourceId);
                      },
                      child: Text(
                        Constants.invitePopupOnSendYapToAnyoneBtnTitle,
                        style: context.textTheme.labelLarge
                            ?.copyWith(color: context.tokens.staticWhite),
                      ))
                ],
              )),
        );
      });
}
