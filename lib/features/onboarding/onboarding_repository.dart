import 'dart:convert';

import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/onboarding/model/institution.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/paginated_model.dart';

class OnboardingRepository with BaseRepository {
  OnboardingRepository._internal();

  /// Singleton instance of [OnboardingRepository].
  static OnboardingRepository get instance => _instance;

  static final _instance = OnboardingRepository._internal();

  Future<PaginationModel<Institution>> getInstitutions({
    required double latitude,
    required double longitude,
    required GradeStatus gradeStatus,
    String? query,
    int? paginationKey,
  }) async {
    // final res = await dio.get(
    //   '/search/insti',
    //   queryParameters: {
    //     'latitude': latitude,
    //     'longitude': longitude,
    //     'grade_status': gradeStatus.name,
    //     if (query != null) 'query': query,
    //     if (paginationKey != null) 'pagination_key': paginationKey
    //   },
    // );

    // final data = res.data
    //     .map((e) => Institution.fromJson(e))
    //     .toList()
    //     .cast<Institution>();

    await Future.delayed(Duration(seconds: 2));

    final data = List.generate(
      20,
      (index) => Institution(
        id: index + (paginationKey ?? 0),
        name: 'King Martin Luther High School',
        address: 'Queens Village, New York',
        members: 8888,
      ),
    );

    return PaginationModel<Institution>(
      data: data,
      itemsPerPage: data.length,
      paginationKeyGetter: (e) => e.id,
      idGetter: (e) => e.id,
    );
  }
}
