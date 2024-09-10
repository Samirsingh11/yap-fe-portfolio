import 'package:freezed_annotation/freezed_annotation.dart';

part 'drip_count.freezed.dart';
part 'drip_count.g.dart';

@freezed
class DripCount with _$DripCount {
  const DripCount._();

  factory DripCount({
    required int inbox,
    required int activity,
    @Default(false) bool? addFriendScreenRedDot,
  }) = _DripCount;

  bool get hasData => inbox > 0 || activity > 0;

  factory DripCount.fromJson(Map<String, dynamic> json) =>
      _$DripCountFromJson(json);
}
