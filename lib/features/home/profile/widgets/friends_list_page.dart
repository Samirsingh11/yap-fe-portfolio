import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/widgets/suggested_user_tile.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/features/home/profile/widgets/detailed_suggested_user.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/debouncer.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/search_field.dart';

class FriendsListProfilePage extends StatefulWidget {
  const FriendsListProfilePage({super.key, required this.userId});

  static const id = 'FriendsListProfilePage';

  final int userId;

  @override
  State<FriendsListProfilePage> createState() => _FriendsListProfilePageState();
}

class _FriendsListProfilePageState extends State<FriendsListProfilePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final debouncer = Debouncer(
      duration: Duration(milliseconds: Constants.searchDebouncerMilis));

  PaginationModel<SuggestedUser> _data =
      PaginationModel.empty(idGetter: (e) => e.id);
  bool _isLoading = true;
  bool _isFailed = false;

  @override
  void initState() {
    super.initState();
    Globals.mixpannel?.track('profile friends page landed');
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _init({String? query, bool paginationCall = false}) async {
    if (!paginationCall) {
      setState(() {
        _isLoading = true;
        _isFailed = false;
      });
    }

    try {
      final result = await ProfileSuggestionRepository.instance.friendsList(
        id: widget.userId,
        paginationKey: paginationCall ? _data.paginationKey : null,
        query: query,
      );

      setState(() {
        if ((query != null || query == '') && !paginationCall) {
          _data = result;
        } else {
          _data.update(result);
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isFailed = true;
      });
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
            Constants.friendsPageTitle,
            style: context.textTheme.headlineSmall?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
        ),
        bottom: appBarbottomBorder(context),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _data.data.isEmpty) {
      return const CustomLoader();
    } else if (_isFailed) {
      return EmptyStateScreen(
        title: 'uh oh! looks like something broke',
        subtitle: 'try again shortly',
        type: 'error',
        refPageId: FriendsListProfilePage.id,
        onRefresh: () => _init(query: _searchController.text),
      );
    } else if (_data.data.isEmpty) {
      return EmptyStateScreen(
        title: Constants.friendsPageEmptyStateTitle,
        subtitle: Constants.friendsPageEmptyStateSubtitle,
        type: 'empty',
        refPageId: FriendsListProfilePage.id,
        onRefresh: () => _init(),
      );
    } else {
      return CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (Constants.friendsSearch)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
                child: SearchField(
                  hintText: 'search friends',
                  controller: _searchController,
                  onChanged: (v) => debouncer.run(() => _init(query: v)),
                ),
              ),
            ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index < _data.data.length) {
                  return SuggestedUserTile(
                    user: _data.data[index],
                    fromPageId: FriendsListProfilePage.id,
                    isInvite: _data.data[index].number != null,
                  );
                } else if (_data.hasMore && !_isLoading) {
                  _init(paginationCall: true, query: _searchController.text);
                  return const CustomLoader();
                }
                return null;
              },
              childCount: _data.data.length + (_data.hasMore ? 1 : 0),
            ),
          ),
        ],
      );
    }
  }
}
