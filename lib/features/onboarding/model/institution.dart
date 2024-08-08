import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/enum/grade_status.dart';

part 'institution.freezed.dart';
part 'institution.g.dart';

@freezed
class Institution with _$Institution {
  const Institution._();

  const factory Institution({
    required int id,
    required String name,
    InstitutionTypeEnum? type,
    String? address,
    int? members,
  }) = _Institution;

  String get fullName => '$name${address != null ? ', $address' : ''}';

  factory Institution.fromJson(Map<String, dynamic> json) =>
      _$InstitutionFromJson(json);
}
