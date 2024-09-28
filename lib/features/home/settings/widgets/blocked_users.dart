import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/widgets/suggested_user_tile.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/loading_overlay.dart';

class BlockedUsersListView extends StatefulWidget {
  const BlockedUsersListView({super.key});

  static const id = 'BlockedUsersListView';

  @override
  State<BlockedUsersListView> createState() => BlockedUsersListViewState();
}

class BlockedUsersListViewState extends State<BlockedUsersListView> {
  PaginationModel<SuggestedUser> users =
      PaginationModel.empty(idGetter: (e) => e.id);

  bool isLoading = false;
  bool isError = false;

  void _init() async {
    setState(() {
      isLoading = true;
    });
    try {
      final data = await ProfileSuggestionRepository.instance
          .blockedUsers(paginationKey: users.paginationKey);

      users.update(data);

      setState(() {
        users = users;
        isLoading = false;
        isError = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        isError = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _init();
    Globals.mixpannel?.track(
      'blocked user page landed',
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
        isLoading: isLoading,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 52.h,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              iconSize: 24.h,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            title: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'blocked users',
                style: context.textTheme.labelXLarge
                    ?.copyWith(color: context.tokens.contentPrimaryColor),
              ),
            ),
            titleSpacing: 4.w,
          ),
          body: isError
              ? const EmptyStateScreen(
                  title: 'uh oh! looks like something broke',
                  subtitle: 'try again shortly',
                  refPageId: BlockedUsersListView.id,
                  type: 'error',
                )
              : users.length == 0 && !isLoading && !isError
                  ? const EmptyStateScreen(
                      title: 'no activity here',
                      subtitle: null,
                      refPageId: BlockedUsersListView.id,
                      type: 'empty',
                    )
                  : CustomScrollView(
                      slivers: [
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index < users.length) {
                                return SuggestedUserTile(
                                  user: users.data[index],
                                  fromPageId: BlockedUsersListView.id,
                                  isInvite: false,
                                );
                              } else if (users.hasMore) {
                                _init();
                                return const CustomLoader();
                              }
                              return null;
                            },
                            childCount: users.length + (users.hasMore ? 1 : 0),
                          ),
                        ),
                      ],
                    ),
        ));
  }

  Widget userTile() {
    return Row();
  }
}
