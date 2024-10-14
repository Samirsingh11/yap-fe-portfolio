import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/shop/models/product_questions.dart';
import 'package:yap/features/home/shop/models/product_suggested_users.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/paginated_model.dart';

import 'models/shop_screen_data.dart';

class ShopRepository with BaseRepository {
  ShopRepository._internal();

  static ShopRepository get instance => _instance;

  static final _instance = ShopRepository._internal();

  @override
  Future<ShopScreenData> getShopScreenData() async {
    final response = await dio.get('/transaction_plans/coin_page_data');
    try {
      final data = ShopScreenData.fromJson(response.data['result']);

      return data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ProductQuestions> getQuestions(String type) async {
    final response =
        await dio.post('/polls/coin_question', data: {'type': type});
    try {
      return ProductQuestions.fromJson(response.data);
    } catch (e) {
      handleError(e, showSnackBar: true);
      rethrow;
    }
  }

  @override
  Future<void> buyCoinTransaction(
      {required int productId,
      int? questionId,
      int? activityId,
      bool? selectecContact,
      int? userId,
      bool? fromQuestionScreen,
      required double amt}) async {
    try {
      await dio.post('/transactions/pay', data: {
        'transaction_plan_id': productId,
        'amount': amt,
        'from_question_screen': fromQuestionScreen,
        'selected_contact': selectecContact,
        'target_user_id': userId,
        'question_id': questionId,
        'activity_id': activityId
      });
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }

  @override
  Future<ProductSuggestedUsers> getProductSuggestedUser(String type,
      {String? query, int? paginationKey}) async {
    final response = await dio.post('/suggestions/product_suggestion',
        data: {'type': type, 'query': query, 'pagination_key': paginationKey});

    final int paginationResult = response.data['pagination_result'];
    final List<SuggestedUser> suggestedUserData = response.data['results']
        .map<SuggestedUser>((element) => SuggestedUser.fromJson(element))
        .toList();

    final PaginationModel<SuggestedUser> paginateData = PaginationModel(
        data: suggestedUserData,
        itemsPerPage: paginationResult,
        paginationKeyGetter: (e) => e.id,
        idGetter: (e) => e.id,
        hasMoreOverride: suggestedUserData.length < paginationResult);

    try {
      return ProductSuggestedUsers(
          suggestedUsers: paginateData, paginationResult: paginationResult);
    } catch (e) {
      handleError(e, showSnackBar: true);
      rethrow;
    }
  }
}
