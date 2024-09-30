import 'dart:math';

import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/utils/paginated_model.dart';

enum AddFriendResponseButtonType {
  add,
  invite;

  static AddFriendResponseButtonType fromJson(String? json) =>
      json == null ? AddFriendResponseButtonType.add : values.byName(json);
}

class AddFriendResponse {
  AddFriendResponse(
      {required this.maxResults,
      this.paginationResults,
      required this.results,
      this.type = AddFriendResponseButtonType.add,
      this.continious = false,
      this.mainTitleSubtitle,
      required this.pageType});

  final int maxResults;
  final int? paginationResults;
  final String? mainTitleSubtitle;
  final int pageType;
  final PaginationModel<SuggestedUser> results;
  final AddFriendResponseButtonType type;
  final bool continious;

  int get resultsLength =>
      continious ? results.length : min(results.length, maxResults);
}
