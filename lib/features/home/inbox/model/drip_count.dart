import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/sign_up/enum/gender.dart';

part 'drip_count.freezed.dart';
part 'drip_count.g.dart';

@freezed
class DripCount with _$DripCount {
  const DripCount._();

  factory DripCount({
    required int inbox,
    required int activity,
  }) = _DripCount;

  bool get hasData => inbox > 0 || activity > 0;

  factory DripCount.fromJson(Map<String, dynamic> json) =>
      _$DripCountFromJson(json);
}
