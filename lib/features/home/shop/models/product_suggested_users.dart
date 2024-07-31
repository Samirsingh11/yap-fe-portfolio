import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/utils/paginated_model.dart';

part 'product_suggested_users.freezed.dart';
part 'product_suggested_users.g.dart';

@freezed
class ProductSuggestedUsers with _$ProductSuggestedUsers {
  const factory ProductSuggestedUsers(
          {int? paginationResult,
          required PaginationModel<SuggestedUser> suggestedUsers}) =
      _ProductSuggestedUsers;

  factory ProductSuggestedUsers.fromJson(Map<String, dynamic> json) =>
      _$ProductSuggestedUsersFromJson(json);
}
