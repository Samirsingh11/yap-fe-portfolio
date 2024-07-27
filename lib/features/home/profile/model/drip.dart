import 'package:freezed_annotation/freezed_annotation.dart';

part 'drip.freezed.dart';
part 'drip.g.dart';

@freezed
class Drip with _$Drip {
  const Drip._();

  factory Drip({
    required int id,
    String? emoji,
    String? imgUrl,
    required String prompt,
  }) = _Drip;

  factory Drip.fromJson(Map<String, dynamic> json) => _$DripFromJson(json);
}
