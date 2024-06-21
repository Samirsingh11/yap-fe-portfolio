import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/onboarding/model/institution.dart';

part 'phase_of_life.freezed.dart';
part 'phase_of_life.g.dart';

@freezed
class PhaseOfLife with _$PhaseOfLife {
  const factory PhaseOfLife({
    required int id,
    GradeStatus? gradeStatus,
    Institution? institution,
  }) = _PhaseOfLife;

  factory PhaseOfLife.fromJson(Map<String, dynamic> json) =>
      _$PhaseOfLifeFromJson(json);
}
