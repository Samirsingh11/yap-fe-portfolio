import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'package:yap/utils/generics.dart';

part 'inventory.freezed.dart';
part 'inventory.g.dart';

@freezed
class Inventory with _$Inventory {
  const Inventory._();

  factory Inventory(
      {int? count,
      @JsonKey(fromJson: _dateTimeFromJson) DateTime? expiry,
      @Default(false) bool? isFailed,
      @Default(false) bool? isLoading}) = _Inventory;

  bool get isLoadingOrFailed => isFailed == true || isLoading == true;

  bool get isValid {
    if (expiry != null) {
      if (DateTime.now().isBefore(expiry!)) {
        if (count != null) {
          return count! > 0;
        } else {
          return true;
        }
      }
    } else if (count != null && count! > 0) {
      return true;
    }

    return false;
  }

  String? get getExpiryString {
    return count != null && count! > 0
        ? count.toString() + ' left'
        : expiry != null
            ? DateFormat('d MMM').format(expiry!)
            : null;
  }

  factory Inventory.fromJson(Map<String, dynamic> json) =>
      _$InventoryFromJson(json);
}

DateTime? _dateTimeFromJson(int? millisecondsSinceEpoch) {
  return millisecondsSinceEpoch != null
      ? getDatetime(millisecondsSinceEpoch)
      : null;
}
