import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/add_friends_repository.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/widgets/suggested_user_tile.dart';
import 'package:yap/features/home/profile/widgets/detailed_suggested_user.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/widgets/custom_loader.dart';

class DetailedAddFriendsScreen extends StatefulWidget {
  const DetailedAddFriendsScreen(
      {super.key, required this.pageTitle, required this.response});

  final String pageTitle;
  final AddFriendResponse response;

  static const id = 'DetailedAddFriendsScreen';

  @override
  State<DetailedAddFriendsScreen> createState() => _DetailedAddFriendsScreen();
}

class _DetailedAddFriendsScreen extends State<DetailedAddFriendsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _loadMoreError = false;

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

  void _loadMore(int type, bool isInvite) async {
    final state = BlocCache.getBloc<AuthBloc>().state;
    if (state is! AuthAuthenticated) {
      return;
    }
    final User user = state.user;
    final result = await AddFriendsRepository.instance.fetchFriendsPagination(
        type: type,
        pagination_key: widget.response.results.paginationKey,
        userId: user.id,
        isInvite: isInvite);

    final paginationModelData = PaginationModel(
        data: result,
        itemsPerPage: widget.response.results.length,
        paginationKeyGetter: (e) => e.id,
        idGetter: (e) => e.id);

    // final List<SuggestedUser> suggestedUsers =
    // response!.values.expand((r) => r.results.data).toList();
    if (mounted) {
      BlocCache.getBloc<UsersBloc>().add(UserAddEvent(data: result));
    }

    widget.response.results.update(paginationModelData);
    setState(() {});
  }

  @override
  void initState() {
    _registerListener();
    super.initState();

    Globals.mixpannel?.track('detailed add friend page landed');
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            widget.pageTitle,
            style: context.textTheme.headlineSmall!
                .copyWith(color: context.tokens.contentPrimaryColor),
          ),
        ),
        bottom: appBarbottomBorder(context),
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverList(
              delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (widget.response.results.hasMore &&
                  index == widget.response.results.length &&
                  !_loadMoreError) {
                _loadMore(widget.response.pageType,
                    widget.response.type == AddFriendResponseButtonType.invite);
                return const CustomLoader();
              }
              return SuggestedUserTile(
                user: widget.response.results[index],
                fromPageId: DetailedAddFriendsScreen.id,
                isInvite: widget.response.results[index].number != null,
              );
            },
            childCount: widget.response.results.length +
                (widget.response.results.hasMore && !_loadMoreError ? 1 : 0),
          ))
        ],
      ),
    );
  }
}
