import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'package:yap/features/home/profile/model/product.dart';
import 'package:yap/features/home/settings/enums/transaction_status.dart';
import 'package:yap/utils/generics.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

@freezed
class TransactionRecipt with _$TransactionRecipt {
  const TransactionRecipt._();

  factory TransactionRecipt(
      {required String id,
      required TransactionStatus status,
      required String title,
      required String subtitle,
      @JsonKey(fromJson: getDatetime) required DateTime time,
      String? invoice}) = _TransactionRecipt;

  factory TransactionRecipt.fromJson(Map<String, dynamic> json) =>
      _$TransactionReciptFromJson(json);
}
