import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/widgets/suggested_user_tile.dart';
import 'package:yap/features/home/profile/bloc/profile_recommendations_bloc.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/widgets/custom_loader.dart';

class DetailedSuggestedUser extends StatefulWidget {
  const DetailedSuggestedUser({
    Key? key,
    required this.pageTitle,
    required this.bloc,
    required this.userId,
  }) : super(key: key);

  final String pageTitle;
  final ProfileRecommendationsBloc bloc;
  final int userId;

  static const String id = 'DetailedSuggestedUser';

  @override
  State<DetailedSuggestedUser> createState() => _DetailedSuggestedUserState();
}

class _DetailedSuggestedUserState extends State<DetailedSuggestedUser> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    Globals.mixpannel?.track(
      'profile screen suggested user detailed page landed',
    );
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadMore() {
    if (!_isLoading) {
      widget.bloc.add(ProfileRecommendationsEventLoad(userId: widget.userId));
    }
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
            style: context.textTheme.headlineSmall?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
        ),
        bottom: appBarButtomBorder(context),
      ),
      body:
          BlocConsumer<ProfileRecommendationsBloc, ProfileRecommendationsState>(
        bloc: widget.bloc,
        listener: (context, state) {
          if (state is ProfileRecommendationsStateLoaded) {
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          if (state is ProfileRecommendationsStateLoaded) {
            final paginationModel = state.data[widget.userId];
            if (paginationModel == null || paginationModel.results.isEmpty) {
              return const Center(child: Text('No data available'));
            }

            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(top: 0.h),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index < paginationModel.results.length) {
                          return SuggestedUserTile(
                            user: paginationModel.results[index],
                            fromPageId: DetailedSuggestedUser.id,
                            isInvite:
                                paginationModel.results[index].number != null,
                          );
                        } else if (paginationModel.results.hasMore &&
                            !_isLoading) {
                          _loadMore();
                          _isLoading = true;
                          return const CustomLoader();
                        }
                        return null;
                      },
                      childCount: paginationModel.results.length +
                          (paginationModel.results.hasMore ? 1 : 0),
                    ),
                  ),
                )
              ],
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

PreferredSizeWidget appBarButtomBorder(BuildContext context) {
  return PreferredSize(
    preferredSize: Size.fromHeight(1.h),
    child: Container(
      color: context.tokens.surfaceSecondaryColor,
      height: 2.h,
    ),
  );
}
