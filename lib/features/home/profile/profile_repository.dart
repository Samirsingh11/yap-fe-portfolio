import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/inventory.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/profile/enums/profile_enum.dart';
import 'package:yap/features/home/profile/model/drip.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/profile/model/profile_suggestion.dart';
import 'package:yap/features/home/profile/model/update_user.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/paginated_model.dart';

abstract class ProfileRepository {
  Future<List<Drip>> fetchDrips({int? userId});

  Future<(int, PaginationModel<SuggestedUser>)> fetchSuggestedUsers({
    int? userId,
    String? paginationKey,
  });
}

class FakeProfileRepositoryImpl extends ProfileRepository with BaseRepository {
  FakeProfileRepositoryImpl._internal();

  static FakeProfileRepositoryImpl get instance => _instance;

  static final _instance = FakeProfileRepositoryImpl._internal();

  @override
  Future<List<Drip>> fetchDrips({int? userId}) async {
    await Future.delayed(const Duration(seconds: 2));

    return <Drip>[];
  }

  @override
  Future<(int, PaginationModel<SuggestedUser>)> fetchSuggestedUsers({
    int? userId,
    String? paginationKey,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    final data = List.generate(
      10,
      (index) => SuggestedUser(
        id: index,
        firstName: 'Michael',
        lastName: 'John',
        subtitle: 'King Martin Luther High School',
      ),
    );

    return (
      5,
      PaginationModel(
        data: data,
        itemsPerPage: data.length,
        paginationKeyGetter: (user) => user.id,
        idGetter: (user) => user.id,
      ),
    );
  }
}

class ProfileRepositoryImpl extends ProfileRepository with BaseRepository {
  ProfileRepositoryImpl._internal();

  static ProfileRepositoryImpl get instance => _instance;

  static final _instance = ProfileRepositoryImpl._internal();

  @override
  Future<List<Drip>> fetchDrips({int? userId}) async {
    final res = await dio.post(
      '/user/yaps',
      data: {
        if (userId != null) 'user_id': userId,
      },
    );

    return res.data.map((e) => Drip.fromJson(e)).toList().cast<Drip>();
  }

  @override
  Future<void> updateUser(UpdateUser updt) async {
    Map<String, dynamic> userDetailsData = {};
    if (updt.first_name != null) {
      userDetailsData['first_name'] = updt.first_name;
    }
    if (updt.last_name != null) {
      userDetailsData['last_name'] = updt.last_name;
    }
    if (updt.gender != null) {
      userDetailsData['gender'] = updt.gender;
    }
    if (updt.topYaps != null) {
      userDetailsData['top_yaps'] = updt.topYaps;
    }

    if (updt.snapchat != null) {
      userDetailsData['snapchat'] = updt.snapchat;
    }

    if (updt.profile_pic != null) {
      userDetailsData['profile_pic'] =
          updt.profile_pic == 'null' ? null : updt.profile_pic;
    }

    Map<String, dynamic> institutionData = {};
    if (updt.grade_status != null || updt.insti_id != null) {
      institutionData['institution_id'] = updt.insti_id;
      institutionData['grade_status'] = updt.grade_status!.name;
    }

    List<Future> futures = [];

    if (userDetailsData.isNotEmpty) {
      futures.add(dio.post('/user/details/update', data: userDetailsData));
    }

    if (institutionData.isNotEmpty) {
      futures.add(dio.post('/user/details/insti', data: institutionData));
    }

    if (futures.isNotEmpty) {
      await Future.wait(futures);
    }
  }

  @override
  Future<(int, PaginationModel<SuggestedUser>)> fetchSuggestedUsers({
    int? userId,
    String? paginationKey,
  }) async {
    final res = await dio.post(
      '/suggestions/profile',
      queryParameters: {
        if (userId != null) 'user_id': userId,
        if (paginationKey != null) 'pagination_key': paginationKey,
      },
    );

    final data = (res.data['results'] as List)
        .map((e) => SuggestedUser.fromJson(e))
        .toList()
        .cast<SuggestedUser>();

    final hasMoreOverride = res.data['pagination_result'] == null
        ? null
        : data.length < res.data['pagination_result']
            ? false
            : true;

    return (
      res.data['max_result_without_see_all'] as int,
      PaginationModel(
        data: data,
        itemsPerPage: data.length,
        paginationKeyGetter: (user) => user.id,
        idGetter: (user) => user.id,
        hasMoreOverride: hasMoreOverride,
      ),
    );
  }
}

class ProductRepository with BaseRepository {
  ProductRepository._internal();

  static ProductRepository get instance => _instance;

  static final _instance = ProductRepository._internal();

  @override
  Future<List<Product>> fetchProducts() async {
    final res = await dio.get(
      '/transaction_plans/product',
    );

    return res.data['results']
        .map((e) => Product.fromJson(e))
        .toList()
        .cast<Product>();
  }

  @override
  Future<Map<ProductMainFeaturesEnum, Inventory>> fetchInventory() async {
    final res = await dio.get('/product/owned');

    return (res.data['result'] as Map<String, dynamic>).map((key, value) {
      final Inventory inventoryData = Inventory(
          count: value['count'],
          expiry: value['expiry'] != null ? getDatetime(value['expiry']) : null,
          isFailed: false,
          isLoading: false);
      final ProductMainFeaturesEnum productMainFeaturesEnum =
          ProductMainFeaturesEnum.fromName(key);
      return MapEntry(productMainFeaturesEnum, inventoryData);
    });
  }
}

class ProfileSuggestionRepository with BaseRepository {
  ProfileSuggestionRepository._internal();

  static ProfileSuggestionRepository get instance => _instance;

  static final _instance = ProfileSuggestionRepository._internal();

  @override
  Future<int> hideSuggestion() async {
    final result = await dio.get('/suggestions/hide_suggestions');
    return (int.parse(result.data['time']));
  }

  @override
  Future<ProfileSuggestionResponse> getProfileSuggestion(
      {required int userId, int? paginationKey}) async {
    final data = {'other_user_id': userId};

    if (paginationKey != null) {
      data['pagination_key'] = paginationKey;
    }

    final res = await dio.post('/suggestions/profile', data: data);

    final int maxResults = res.data['max_results'] as int;
    final DateTime? notShowingUntil = res.data['not_showing_until'] != null
        ? DateTime.fromMillisecondsSinceEpoch(res.data['not_showing_until'])
        : null;
    final int paginationResult = res.data['pagination_result'] as int;
    final List<SuggestedUser> results = res.data['results'] == null
        ? <SuggestedUser>[]
        : (res.data['results'] as List)
            .map((e) => SuggestedUser.fromJson(e))
            .toList()
            .cast<SuggestedUser>();

    return ProfileSuggestionResponse(
        maxResults: maxResults,
        notShowingUntil: notShowingUntil,
        results: PaginationModel(
          data: results,
          itemsPerPage: results.length,
          paginationKeyGetter: (e) => e.id,
          idGetter: (e) => e.id,
        ),
        paginationResults: paginationResult);
  }

  @override
  Future<PaginationModel<SuggestedUser>> blockedUsers(
      {int? paginationKey}) async {
    try {
      final res = await dio
          .post('/relations/blocked', data: {'pagination_key': paginationKey});

      final int paginationResult = res.data['total_length'];
      final List<SuggestedUser> results = res.data['results'] == null
          ? <SuggestedUser>[]
          : (res.data['results'] as List)
              .map((e) => SuggestedUser.fromJson(e))
              .toList()
              .cast<SuggestedUser>();

      return PaginationModel<SuggestedUser>(
          data: results,
          itemsPerPage: paginationResult,
          paginationKeyGetter: (e) => e.id,
          idGetter: (e) => e.id);
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }

  Future<PaginationModel<SuggestedUser>> friendsList(
      {int? paginationKey, required int id, String? query}) async {
    try {
      final res = await dio.post('/suggestions/friends', data: {
        'pagination_key': paginationKey,
        'user_id': id,
        'query': query
      });

      final int paginationResult = res.data['total_result'];
      final List<SuggestedUser> results = res.data['results'] == null
          ? <SuggestedUser>[]
          : (res.data['results'] as List)
              .map((e) => SuggestedUser.fromJson(e))
              .toList()
              .cast<SuggestedUser>();

      return PaginationModel<SuggestedUser>(
          data: results,
          itemsPerPage: paginationResult,
          paginationKeyGetter: (e) => e.id,
          idGetter: (e) => e.id);
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }
}
