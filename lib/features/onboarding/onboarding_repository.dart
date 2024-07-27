import 'dart:convert';

import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/onboarding/model/institution.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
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
    try {
      final res = await dio.post(
        '/search/insti',
        data: {
          'latitude': latitude,
          'longitude': longitude,
          'grade_status': gradeStatus.name,
          if (query != null) 'query': query,
          if (paginationKey != null) 'pagination_key': paginationKey
        },
      );

      final data = res.data['result']
          .map((e) => Institution.fromJson(e as Map<String, dynamic>))
          .toList()
          .cast<Institution>();

      return PaginationModel<Institution>(
        data: data as dynamic,
        itemsPerPage: res.data['total_result'],
        hasMoreOverride: (data as List).length >= res.data['total_result'],
        paginationKeyGetter: (e) => e.id,
        idGetter: (e) => e.id,
      );
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: false);
      rethrow;
    }
  }
}
