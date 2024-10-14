import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/home/invite/invite_repository.dart';
import 'package:yap/features/home/invite/models/individual_invite.dart';
import 'package:yap/features/home/invite/models/invite_screen.dart';
import 'package:yap/features/home/invite/models/to_invite.dart';
import 'package:yap/features/home/invite/widgets/invite_screen_final.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/services/custom_invite_card_service.dart';
import 'package:yap/theme/app_theme.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/debouncer.dart';
import 'package:yap/utils/generate_name.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/gradient_text.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/loading_overlay.dart';
import 'package:yap/widgets/search_field.dart';

class InviteScreen extends StatefulWidget {
  static const id = 'InviteScreen';
  final String fromScreenId;
  final VoidCallback functionOnSumbit;
  final String? finalBtnStr;

  const InviteScreen(
      {super.key,
      required this.fromScreenId,
      required this.functionOnSumbit,
      this.finalBtnStr});

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final debouncer = Debouncer(duration: const Duration(milliseconds: 250));
  bool _loadMoreError = false;

  List<YapContact> alreadyInvited = [];
  Map<int, int> alreadyInvitedMap = {};
  Map<int, int> numberIdToInviteType = {};
  late User _user;

  Map<String, YapContact> allContactsMap = {};
  final PaginationModel<IndividualInviteData> paginationData =
      PaginationModel.empty(idGetter: (e) => e.id);

  InviteScreenData? inviteScreenDataPage;

  bool _inviteLoading = false;

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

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

  @override
  void dispose() {
    debouncer.dispose();
    _scrollController.dispose();
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Theme.of(Globals.getContext()!).tokens.staticWhite,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor:
            Theme.of(Globals.getContext()!).tokens.staticWhite,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    super.dispose();
  }

  void _onInvite(int number_id, String number) async {
    setState(() {
      _inviteLoading = true;
    });
    try {
      final String contactDisplayName = allContactsMap[number]!.displayName;

      final contactInitials = InitialsGenerator.generateInitials(
          allContactsMap[number]!.displayName.split(' ').first,
          allContactsMap[number]!.displayName.split(' ').last);

      String? toNumber;
      try {
        toNumber = (allContactsMap[number]?.countryCodes?[0] ??
                ContactsService.getCurrentCountryDialCode()) +
            number;
      } catch (e) {
        toNumber = number;
      }

      final int inviteType = numberIdToInviteType[number_id] ?? 1;

      final shareText = shareTextHandler(inviteType,
          _user.phaseOfLife?.institution?.name ?? Constants.yapInstiName);

      final inviteLink = Constants.inviteLinkData[number_id] ??
          await getInviteCardLink(context,
              toUserShareName: contactDisplayName,
              userSharingName: _user.name,
              shareText: Constants.embeddedTitleDeeplink,
              forNumberId: number,
              cardType: inviteType,
              initials: InitialsGenerator.generateInitials(
                  _user.firstName!, _user.lastName),
              gradientNum: _user.gradientNum,
              firstUserImage: allContactsMap[number]?.photo,
              secondUsrImageUrl: _user.profilePic);

      Constants.inviteLinkData[number_id] = inviteLink;

      final shareResponse = await ShareService().share(
          pageId: '${InviteScreen.id}_${widget.fromScreenId}',
          resourceId: number_id,
          text: '$shareText\n$inviteLink',
          toNumber: toNumber,
          onlyImessage: true);

      if (shareResponse.inventoryUpdate?.isNotEmpty == true && mounted) {
        BlocCache.getBloc<InventoryBloc>().add(InventoryEventUpdate(
            data: shareResponse.inventoryUpdate!, toAdd: true));
      }

      Globals.mixpannel?.track('invite action taken', properties: {
        'from_screen': 'invite screen',
        'medium': shareResponse.shareServiceResponse.raw,
        'status': shareResponse.shareServiceResponse.status.toString(),
      });

      if (shareResponse.shareServiceResponse.status ==
          ShareResultStatus.success) {
        _user = _user.copyWith(inviteCount: (_user.inviteCount ?? 0) + 1);
        setState(() {
          alreadyInvited.add(allContactsMap[number]!);
          alreadyInvitedMap[number_id] = 1;
          _inviteLoading = false;
          _user = _user;
        });

        if (mounted) {
          BlocCache.getBloc<InviteBloc>().add(InviteEventUpdateInvite(
              contact: allContactsMap[number]!, numberId: number_id));
        }
        if (mounted) BlocCache.getBloc<AuthBloc>().add(AuthSetUser(_user));
        if (alreadyInvited.length == inviteScreenDataPage!.totalInvites &&
            _user.inviteCount! <= inviteScreenDataPage!.totalInvites) {
          Navigator.pushReplacementNamed(
              Globals.getContext() ?? context, InviteScreenFinal.id,
              arguments: {
                'functionOnSumbit': widget.functionOnSumbit,
                'alreadyInvited': alreadyInvited,
                'inviteScreenDataPage': inviteScreenDataPage,
              });
        }
      } else {
        setState(() {
          _inviteLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _inviteLoading = false;
      });
    }
  }

  void _onLoadMore() async {
    final ToInviteData response = await InviteRepository.instance
        .getToInvite(paginationData.paginationKey);

    final PaginationModel<IndividualInviteData> newPaginationData =
        PaginationModel(
            data: response.data!,
            itemsPerPage: response.totalResult,
            paginationKeyGetter: (e) => e.id,
            idGetter: (e) => e.id);

    paginationData.update(newPaginationData);
    if (mounted) setState(() {});
  }

  Future<void> _onSuccess(int? number) async {}

  void _init() async {
    try {
      InviteScreenData? inviteScreenData;
      ToInviteData? toInviteData;
      final state = BlocCache.getBloc<InviteBloc>().state;
      if (state is InviteStateLoaded &&
          state.lastLoadedAt != null &&
          state.lastLoadedAt!.difference(DateTime.now()) <
              Duration(seconds: Constants.inviteScreenCacheTtlSeconds)) {
        inviteScreenData = state.inviteScreenData?[widget.fromScreenId];
        toInviteData = state.toInviteScreenData;
        alreadyInvited = state.alreadyInvited;
        alreadyInvitedMap = state.alreadyInvitedMap;
      }

      if (state is InviteStateLoaded) {
        alreadyInvited = state.alreadyInvited;
        alreadyInvitedMap = state.alreadyInvitedMap;
      }

      final User user =
          (BlocCache.getBloc<AuthBloc>().state as AuthAuthenticated).user;

      List<Future> futures = [
        ContactsService.getValidContacts(
            currentUserPhoneNumber: user.phoneNumber!.number),
      ];

      if (inviteScreenData == null) {
        futures.add(
            InviteRepository.instance.getInviteScreenData(widget.fromScreenId));
      }

      if (toInviteData == null) {
        futures.add(InviteRepository.instance.getToInvite(null));
      }

      final results = await Future.wait(futures, eagerError: true);

      int resultIndex = 0;
      final List<YapContact>? _contacts =
          results[resultIndex++] as List<YapContact>?;

      if (inviteScreenData == null) {
        inviteScreenData ??= results[resultIndex++] as InviteScreenData;

        toInviteData ??= results[resultIndex] as ToInviteData;
        BlocCache.getBloc<InviteBloc>().add(InviteEventInitialize(
          inviteScreenData: {widget.fromScreenId: inviteScreenData},
          toInviteScreenData: toInviteData,
          contact: alreadyInvited,
          numberId: alreadyInvitedMap,
        ));
      }

      toInviteData?.data?.forEach((ele) {
        numberIdToInviteType[ele.id] = ele.inviteType;
        if (ele.inviteLink != null) {
          Constants.inviteLinkData[ele.id] = ele.inviteLink!;
        }
      });

      final PaginationModel<IndividualInviteData> newPaginationData =
          PaginationModel(
              data: toInviteData!.data!,
              itemsPerPage: toInviteData.totalResult,
              paginationKeyGetter: (e) => e.id,
              idGetter: (e) => e.id);

      paginationData.update(newPaginationData);

      final Map<String, int> alreadyInvitedHash = {};

      for (var r in inviteScreenData.results) {
        alreadyInvitedHash[r] = 1;
      }

      if (_contacts == null ||
          (_contacts.length < inviteScreenData.totalInvites)) {
        await _onSuccess(null);
      }

      final List<YapContact> alreadyInvitedLocal = alreadyInvited;
      final Map<String, YapContact> allContacts = {};

      for (int i = 0; i < _contacts!.length; i++) {
        final YapContact contact = _contacts[i];

        for (int j = 0; j < contact.phones.length; j++) {
          final newContact = contact.copyWith(phones: [
            contact.phones[j]
          ], countrCodes: [
            contact.countryCodes?[j] ??
                ContactsService.getCurrentCountryDialCode()
          ]);
          if (alreadyInvitedHash[contact.phones[j]] == null) {
            allContacts[contact.phones[j]] = newContact;
          } else {
            alreadyInvitedLocal.add(newContact);
          }
        }
      }

      final Map<String, YapContact> phoneToContactMap = {};

      for (var contact in alreadyInvitedLocal) {
        for (var phone in contact.phones) {
          if (!phoneToContactMap.containsKey(phone)) {
            phoneToContactMap[phone] = contact;
          }
        }
      }

      final List<YapContact> uniqueAlreadyInvitedLocal =
          phoneToContactMap.values.toList();

      setState(() {
        inviteScreenDataPage = inviteScreenData;
        allContactsMap = allContacts;
        alreadyInvited = uniqueAlreadyInvitedLocal;
        _user = user;
      });
    } catch (e, s) {
      handleError(e, stackTrace: s);
      Navigator.pop(Globals.getContext() ?? context);
    }
  }

  @override
  void initState() {
    _init();
    _registerListener();
    super.initState();

    Globals.mixpannel?.track('invite page landed',
        properties: {'from_screen': widget.fromScreenId});
  }

  @override
  Widget build(BuildContext context) {
    List<YapContact>? toRenderContacts = [];

    for (int i = 0; i < paginationData.data.length; i++) {
      if (allContactsMap[paginationData.data[i].number] != null) {
        toRenderContacts.add(allContactsMap[paginationData.data[i].number]!
            .copyWith(contactId: paginationData.data[i].id.toString()));
      }
    }

    // toRenderContacts = toRenderContacts.firstWhere((element) => element.)
    toRenderContacts = toRenderContacts.where((contact) {
      if (isNullOrBlank(_searchController.text)) return true;

      return contact.displayName
          .toLowerCase()
          .contains(_searchController.text.toLowerCase());
    }).toList();

    return inviteScreenDataPage == null
        ? const CustomLoader()
        : Scaffold(
            backgroundColor: context.tokens.staticBlack,
            appBar: AppBar(
              systemOverlayStyle: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarBrightness: Brightness.dark,
                statusBarIconBrightness: Brightness.light,
                systemNavigationBarColor: context.tokens.staticBlack,
                systemNavigationBarIconBrightness: Brightness.light,
              ),
              centerTitle: false,
              title: Text(
                inviteScreenDataPage!.pageTitle,
                style: context.textTheme.labelXLarge?.copyWith(
                  color: context.tokens.staticWhite,
                ),
              ),
              leading: BackButton(color: context.tokens.staticWhite),
              shape: const UnderlineInputBorder(
                borderSide: BorderSide(width: 1, color: Color(0xFF333333)),
              ),
              titleSpacing: 0,
            ),
            body: LoadingOverlay(
                isLoading: _inviteLoading,
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: 28.h),
                            GradientText(
                              inviteScreenDataPage!.title1,
                              style: GoogleFonts.instrumentSerif().copyWith(
                                  fontSize: 36.sp,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: -0.50,
                                  height: 1.h),
                              alignCenter: true,
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFF4D35E),
                                  Color(0xFFFF7B07),
                                ],
                              ),
                            ),
                            if (inviteScreenDataPage!.title2 != null)
                              GradientText(
                                inviteScreenDataPage!.title2!,
                                style: GoogleFonts.instrumentSerif().copyWith(
                                  fontSize: 36.sp,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: -0.50,
                                ),
                                alignCenter: true,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF7B07),
                                    Color(0xFFF4D35E)
                                  ],
                                ),
                              ),
                            const SizedBox(height: 20),
                            if ((_user.inviteCount ?? 0) <
                                inviteScreenDataPage!.totalInvites) ...[
                              if (inviteScreenDataPage!.subtitle != null)
                                CustomButton(
                                    width: 123.w,
                                    height: 32.h,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 12.w),
                                    borderRadius: 200,
                                    ontap: () {},
                                    child: Text(
                                      inviteScreenDataPage!.subtitle!,
                                      style: context.textTheme.labelMedium
                                          ?.copyWith(
                                              color:
                                                  context.tokens.staticWhite),
                                    )),
                              const SizedBox(height: 28),
                              SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: List.generate(
                                        inviteScreenDataPage!.totalInvites,
                                        (index) {
                                      return Row(
                                        children: [
                                          SizedBox(
                                            width: 12.w,
                                          ),
                                          SizedBox(
                                              width: 76.w,
                                              height: 119.h,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  if (index <
                                                      alreadyInvited
                                                          .length) ...[
                                                    CustomImageHandler(
                                                      fontSizeFor: 76,
                                                      height: 76.h,
                                                      width: 76.w,
                                                      fullName:
                                                          alreadyInvited[index]
                                                              .displayName,
                                                      imageBuffer:
                                                          alreadyInvited[index]
                                                              .photo,
                                                    ),
                                                  ] else ...[
                                                    // Handle the case when index is out of bounds
                                                    const CustomSvgIcon(
                                                      'assets/icons/invite_friends.svg',
                                                      height: 76,
                                                      width: 76,
                                                    )
                                                  ],
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    index <
                                                            alreadyInvited
                                                                .length
                                                        ? alreadyInvited[index]
                                                            .displayName
                                                        : 'no friends\ninvited yet',
                                                    style: context.textTheme
                                                        .paragraphSmall
                                                        ?.copyWith(
                                                      color: const Color(
                                                          0xFFD4D4D4),
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  )
                                                ],
                                              ))
                                        ],
                                      );
                                    }),
                                  ))
                            ],
                          ]),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _SliverAppBarDelegate(
                        minHeight: 80,
                        maxHeight: 80,
                        child: Container(
                          color: context.tokens.staticBlack,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 12.h, horizontal: 20.w),
                            child: SearchField(
                              hintText: inviteScreenDataPage!.searchText,
                              onTap: () {
                                // if (_scrollController.offset < 380) {
                                //   _scrollController.animateTo(
                                //     380,
                                //     duration: Duration(milliseconds: 300),
                                //     curve: Curves.easeOut,
                                //   );
                                // }
                              },
                              controller: _searchController,
                              fillColor: const Color(0xFF222222),
                              fontColor: context.tokens.staticWhite,
                              onChanged: (v) async {
                                debouncer.run(() => setState(() {}));
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (allContactsMap.isNotEmpty)
                      SliverPadding(
                        padding: EdgeInsets.only(top: 12.h),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (((index + 1 == toRenderContacts!.length &&
                                          paginationData.hasMore) ||
                                      toRenderContacts.isEmpty &&
                                          paginationData.hasMore) &&
                                  !_loadMoreError) {
                                _onLoadMore();
                                return const CustomLoader();
                              }
                              if (toRenderContacts[index] != null) {
                                return Theme(
                                  data: AppTheme.darkTheme,
                                  child: isNullOrBlank(toRenderContacts[index]
                                              .displayName) !=
                                          true
                                      ? inviteUserTile(
                                          SuggestedUser(
                                            id: int.parse(
                                                toRenderContacts[index]
                                                    .contactId!),
                                            title: toRenderContacts[index]
                                                .displayName,
                                            photoBuff:
                                                toRenderContacts[index].photo,
                                            number: toRenderContacts[index]
                                                .phones
                                                .first,
                                          ),
                                          alreadyInvitedMap[int.parse(
                                                  toRenderContacts[index]
                                                      .contactId!)] !=
                                              null)
                                      : const SizedBox.shrink(),
                                );
                              } else {
                                return const SizedBox.shrink();
                              }
                            },
                            childCount: toRenderContacts.length,
                          ),
                        ),
                      ),
                    if (allContactsMap.isEmpty)
                      const SliverToBoxAdapter(
                        child: CustomLoader(),
                      )
                  ],
                )));
  }

  Widget inviteUserTile(SuggestedUser user, bool selected) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h)
          .copyWith(bottom: 14.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          CustomImageHandler(
            fontSizeFor: 40,
            width: 40.w,
            height: 40.h,
            imageUrl: user.profilePic,
            imageBuffer: user.photoBuff,
            fullName: user.name,
          ),
          SizedBox(
            width: 12.w,
          ),
          Expanded(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.title!,
                style:
                    context.textTheme.labelLarge?.copyWith(color: Colors.white),
              ),
              if (user.subtitle != null)
                Text(
                  user.subtitle!,
                  style: context.textTheme.paragraphMedium
                      ?.copyWith(color: context.tokens.neutral400),
                )
            ],
          )),
          SizedBox(
            width: 12.w,
          ),
          Container(
              width: 86.w,
              height: 36.h,
              decoration: selected
                  ? ShapeDecoration(
                      color: const Color(0xFF222222),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(120),
                      ),
                    )
                  : ShapeDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment(0.00, -1.00),
                        end: Alignment(0, 1),
                        colors: [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                      ),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(
                            width: 1, color: Color(0xFF394BF9)),
                        borderRadius: BorderRadius.circular(120),
                      )),
              child: selected
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/tick.png',
                          height: 14.h,
                          width: 14.w,
                        ),
                        SizedBox(
                          width: 4.h,
                        ),
                        Text(
                          'invited',
                          style: context.textTheme.labelMedium
                              ?.copyWith(color: context.tokens.staticWhite),
                        )
                      ],
                    )
                  : CustomButton(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      borderRadius: 30,
                      ontap: () {
                        _onInvite(user.id, user.number!);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomImageHandler(
                            fontSizeFor: 14,
                            width: 14.w,
                            height: 14.h,
                            imagePath: 'assets/icons/invite.svg',
                          ),
                          SizedBox(
                            width: 2.h,
                          ),
                          Text(
                            'invite',
                            style: context.textTheme.labelMedium
                                ?.copyWith(color: context.tokens.staticWhite),
                          )
                        ],
                      )))
        ],
      ),
    );
  }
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
