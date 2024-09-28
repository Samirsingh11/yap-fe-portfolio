import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/home/shop/models/product_suggested_users.dart';
import 'package:yap/features/home/shop/models/shop_screen_product_data_page.dart';
import 'package:yap/features/home/shop/shop_repository.dart';
import 'package:yap/features/home/shop/view/shop_screen.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/debouncer.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/loading_overlay.dart';
import 'package:yap/widgets/search_field.dart';

class SendYapUserScreen extends StatefulWidget {
  static const id = 'SendYapUserScreen';
  final int questionId;
  final String productType;
  final Product product;
  final ShopScreenProductDataPage? furtherScreensData;

  const SendYapUserScreen(
      {super.key,
      required this.questionId,
      required this.productType,
      required this.product,
      required this.furtherScreensData});

  @override
  State<SendYapUserScreen> createState() => _SendYapUserScreenState();
}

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
  bool _isLoading = true;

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

  PaginationModel<SuggestedUser> users =
      PaginationModel.empty(idGetter: (e) => e.id);

  void _init(String? query, bool requiredPaginationKey) async {
    late ProductSuggestedUsers response;

    response = await ShopRepository.instance.getProductSuggestedUser(
        widget.productType,
        query: query,
        paginationKey: requiredPaginationKey ? users.paginationKey : null);

    if (requiredPaginationKey) {
      users.update(response.suggestedUsers);
    } else {
      users = response.suggestedUsers;
    }

    setState(() {
      users = users;
      _isLoading = false;
    });
  }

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
  @override
  void initState() {
    _registerListener();
    _init(null, false);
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
        isLoading: _isLoading,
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
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                  child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 269.w,
                      child: Text(
                        widget.furtherScreensData!.friendsPage!.title!,
                        style: context.textTheme.headlineLarge?.copyWith(
                          color: context.tokens.contentPrimaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.furtherScreensData!.friendsPage!.subtitle!,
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
                      padding:
                          EdgeInsets.symmetric(vertical: 0.h, horizontal: 20.w),
                      child: SearchField(
                        hintText: widget
                            .furtherScreensData!.friendsPage!.searchFieldPage,
                        controller: _searchController,
                        onChanged: (v) async {
                          debouncer
                              .run(() => _init(_searchController.text, false));
                        },
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if ((users.hasMore &&
                          index == users.data.length &&
                          !_loadMoreError)) {
                        _init(_searchController.text, true);
                        return const CustomLoader();
                      }
                      final user = users.data[index];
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
                                style:
                                    context.textTheme.paragraphMedium?.copyWith(
                                  color: context.tokens.contentTertiaryColor,
                                ),
                              )
                            : null,
                        onChanged: (_) {
                          setState(
                            () {
                              _selectedUserId = user.id;
                            },
                          );
                        },
                      );
                    },
                    childCount: users.length,
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Padding(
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
                            setState(() {
                              _isLoading = true;
                            });
                            try {
                              await ShopRepository.instance.buyCoinTransaction(
                                  amt: widget.product.price,
                                  productId: widget.product.id,
                                  questionId: widget.questionId,
                                  userId: _selectedUserId!);

                              BlocCache.getBloc<InventoryBloc>().add(
                                  InventoryEventConsumer(
                                      data: ProductMainFeaturesEnum.coins,
                                      consumed: widget.product.price.round()));

                              Navigator.pop(Globals.getContext() ?? context);
                              Navigator.pop(Globals.getContext() ?? context);
                            } catch (e) {
                              setState(() {
                                _isLoading = false;
                              });
                            }
                          }
                        : () {},
                    child: Text(
                      widget.furtherScreensData!.friendsPage!.btnText!,
                      style: context.textTheme.labelLarge
                          ?.copyWith(color: context.tokens.staticWhite),
                    ),
                  ))),
        ));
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
