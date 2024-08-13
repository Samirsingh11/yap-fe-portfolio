import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/inbox/model/inbox_activity.dart';
import 'package:yap/features/home/inbox/model/inbox_notification.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/utils/paginated_model.dart';

part 'inbox_response.freezed.dart';
part 'inbox_response.g.dart';

@freezed
class InboxResponse with _$InboxResponse {
  const InboxResponse._();

  factory InboxResponse({
    PaginationModel<InboxNotification>? notifData,
    PaginationModel<InboxActivity>? activityData,
    int? count,
  }) = _InboxResponse;

  factory InboxResponse.fromJson(Map<String, dynamic> json) =>
      _$InboxResponseFromJson(json);
}
