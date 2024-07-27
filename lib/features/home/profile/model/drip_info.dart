import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/profile/model/drip.dart';

part 'drip_info.freezed.dart';
part 'drip_info.g.dart';

@freezed
class DripInfo with _$DripInfo {
  const DripInfo._();

  factory DripInfo({
    required List<Drip> drips,
    @Default(false) bool isFailed,
    required DateTime fetchedAt,
  }) = _DripInfo;

  factory DripInfo.fromJson(Map<String, dynamic> json) =>
      _$DripInfoFromJson(json);
}
