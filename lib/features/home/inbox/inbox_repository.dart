import 'package:yap/features/home/inbox/model/inbox_activity.dart';
import 'package:yap/features/home/inbox/model/inbox_notification.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/paginated_model.dart';

abstract class InboxRepository {
  Future<PaginationModel<InboxActivity>> getInboxActivity({
    String? paginationKey,
  });

  Future<void> markReadActivity(String id);

  Future<PaginationModel<InboxNotification>> getInboxNotification({
    String? paginationKey,
  });

  Future<void> markReadNotification(String id);
}

class FakeInboxRepositoryImpl extends InboxRepository with BaseRepository {
  FakeInboxRepositoryImpl._internal();

  static FakeInboxRepositoryImpl get instance => _instance;

  static final _instance = FakeInboxRepositoryImpl._internal();

  @override
  Future<PaginationModel<InboxActivity>> getInboxActivity(
      {String? paginationKey}) async {
    await Future.delayed(const Duration(seconds: 2));

    final data = List<InboxActivity>.generate(
      20,
      (index) => InboxActivity(
        id: index,
        gender: index.isOdd ? Gender.girl : Gender.boy,
        creationDatetime: DateTime.now().toIso8601String(),
        title: 'From a ${index.isOdd ? 'girl' : 'boy'} in 10th grade',
      ),
    );

    return PaginationModel<InboxActivity>(
      data: data,
      idGetter: (e) => e.id,
      itemsPerPage: data.length,
      paginationKeyGetter: (e) => e.id,
      hasMoreOverride: false,
    );
  }

  @override
  Future<void> markReadActivity(String id) async {}

  @override
  Future<PaginationModel<InboxNotification>> getInboxNotification(
      {String? paginationKey}) async {
    await Future.delayed(const Duration(seconds: 2));

    final activityData = List<InboxNotification>.generate(
      10,
      (index) => InboxNotification.activity(
        id: index,
        hintTextGender: index.isOdd ? Gender.girl : Gender.boy,
        creationDatetime: DateTime.now().toIso8601String(),
        title: '{0} received',
        subTitle: 'always wanted to be friends with them',
        hintText: 'From a girl in 10th grade',
        userIds: ['1'],
        names: ['Michael John'],
        initials: ['MJ'],
      ),
    );

    final notifData = List<InboxNotification>.generate(
      10,
      (index) => InboxNotification.notif(
        id: index,
        creationDatetime: DateTime.now().toIso8601String(),
        title: '{0}, {1} and 13 others joined your school',
        subTitle: '',
        userIds: ['1', '2'],
        names: ['Emily John', 'Peter'],
      ),
    );

    final List<InboxNotification> data = [];
    for (int i = 0; i < 10; i++) {
      data.add(activityData[i]);
      data.add(notifData[i]);
    }

    return PaginationModel<InboxNotification>(
      data: data,
      idGetter: (e) => e.id,
      itemsPerPage: data.length,
      paginationKeyGetter: (e) => e.id,
      hasMoreOverride: false,
    );
  }

  @override
  Future<void> markReadNotification(String id) async {}
}

class InboxRepositoryImpl extends InboxRepository with BaseRepository {
  InboxRepositoryImpl._internal();

  static InboxRepositoryImpl get instance => _instance;

  static final _instance = InboxRepositoryImpl._internal();

  @override
  Future<PaginationModel<InboxActivity>> getInboxActivity({
    String? paginationKey,
  }) async {
    final res = await dio.get(
      '/activities/inbox',
      queryParameters: {'pagination_key': paginationKey},
    );

    final data = res.data['activity']
        .map((e) => InboxActivity.fromJson(e))
        .toList()
        .cast<InboxActivity>();

    return PaginationModel<InboxActivity>(
      data: data,
      idGetter: (e) => e.id,
      itemsPerPage: data.length,
      paginationKeyGetter: (e) => e.id,
    );
  }

  @override
  Future<void> markReadActivity(String id) async {
    await dio.patch(
      '/activities/seen',
      queryParameters: {'id': id},
    );
  }

  @override
  Future<PaginationModel<InboxNotification>> getInboxNotification({
    String? paginationKey,
  }) async {
    final res = await dio.get(
      '/notifications/inbox',
      queryParameters: {'pagination_key': paginationKey},
    );

    final data = res.data['notification']
        .map((e) => InboxNotification.fromJson(e))
        .toList()
        .cast<InboxNotification>();

    return PaginationModel<InboxNotification>(
      data: data,
      idGetter: (e) => e.id,
      itemsPerPage: data.length,
      paginationKeyGetter: (e) => e.id,
    );
  }

  @override
  Future<void> markReadNotification(String id) async {
    await dio.patch(
      '/notifications/seen',
      queryParameters: {'id': id},
    );
  }
}
