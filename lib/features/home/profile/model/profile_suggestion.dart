import 'dart:math';

import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/utils/paginated_model.dart';

class ProfileSuggestionResponse {
  ProfileSuggestionResponse(
      {required this.maxResults,
      this.paginationResults,
      required this.results,
      this.continious = false,
      this.notShowingUntil});

  final int maxResults;
  final int? paginationResults;
  final DateTime? notShowingUntil;
  final PaginationModel<SuggestedUser> results;
  final bool continious;

  int get resultsLength =>
      continious ? results.length : min(results.length, maxResults);
}
