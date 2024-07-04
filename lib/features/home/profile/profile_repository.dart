import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/profile/model/drip.dart';
import 'package:yap/utils/base_repository.dart';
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

    return <Drip>[
      Drip(
        emoji: '\u1F921',
        prompt: 'always wanted to be friends with them Cannot keep a secret',
      ),
      Drip(
        emoji: '\u1F435',
        prompt: 'Cannot keep a secret',
      ),
      Drip(
        emoji: '\u1F600',
        prompt: 'always wanted to be friends with them',
      ),
    ];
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
      '/user/drips',
      queryParameters: {
        if (userId != null) 'user_id': userId,
      },
    );

    return res.data['drips'].map((e) => Drip.fromJson(e)).toList().cast<Drip>();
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
