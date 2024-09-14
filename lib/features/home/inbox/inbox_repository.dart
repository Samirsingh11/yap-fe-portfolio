import 'package:yap/features/home/inbox/model/drip_count.dart';
import 'package:yap/features/home/inbox/model/inbox_activity.dart';
import 'package:yap/features/home/inbox/model/inbox_notification.dart';
import 'package:yap/features/home/inbox/model/inbox_question.dart';
import 'package:yap/features/home/inbox/model/inbox_response.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/utils/routeObserver.dart';

abstract class InboxRepository {
  Future<InboxResponse> getInboxActivity({
    String? paginationKey,
  });

  Future<void> markReadActivity(int id);

  Future<InboxResponse> getInboxNotification({
    String? paginationKey,
  });

  Future<void> markReadNotification(int id);

  Future<InboxQuestion> getInboxData({required int activityId});
}

class InboxRepositoryImpl extends InboxRepository with BaseRepository {
  InboxRepositoryImpl._internal();

  static InboxRepositoryImpl get instance => _instance;

  static final _instance = InboxRepositoryImpl._internal();

  @override
  Future<InboxResponse> getInboxActivity({String? paginationKey}) async {
    // await Future.delayed(const Duration(seconds: 2));

    // final data = List<InboxActivity>.generate(
    //   20,
    //   (index) => InboxActivity(
    //     id: index,
    //     gender: index.isOdd ? Gender.girl : Gender.boy,
    //     creationDatetime: DateTime.now().toIso8601String(),
    //     title: 'From a ${index.isOdd ? 'girl' : 'boy'} in 10th grade',
    //   ),
    // );

    final response = await dio.post(
      '/inbox/you',
      data: {'pagination_key': paginationKey},
      options: CustomDioOptions(showErrorSnackBar: true),
    );

    final resultData = response.data['results']
        .map((e) => InboxActivity.fromJson(e))
        .toList()
        .cast<InboxActivity>();

    return InboxResponse(
        activityData: PaginationModel<InboxActivity>(
            data: resultData,
            idGetter: (e) => e.id,
            itemsPerPage: response.data['total_results'] as int,
            paginationKeyGetter: (e) => e.creationDatetime,
            allowMultipleItemsWithSameId: false),
        count: response.data['count']);
  }

  @override
  Future<InboxQuestion> getInboxData({required int activityId}) async {
    final response =
        await dio.post('/inbox/p_data', data: {'activity_id': activityId});

    return InboxQuestion.fromJson(response.data);
  }

  @override
  Future<void> markReadActivity(int id) async {}

  @override
  Future<InboxResponse> getInboxNotification({String? paginationKey}) async {
    // await Future.delayed(const Duration(seconds: 2));

    // final activityData = List<InboxNotification>.generate(
    //   10,
    //   (index) => InboxNotification.activity(
    //     id: 2 * index,
    //     hintTextGender: index.isOdd ? Gender.girl : Gender.boy,
    //     creationDatetime: DateTime.now().toIso8601String(),
    //     title: '{0} received',
    //     subTitle: 'always wanted to be friends with them',
    //     hintText: 'From a girl in 10th grade',
    //     userIds: ['1'],
    //     names: ['Michael John'],
    //     initials: ['MJ'],
    //   ),
    // );

    // final notifData = List<InboxNotification>.generate(
    //   10,
    //   (index) => InboxNotification.notif(
    //     id: 2 * index + 1,
    //     creationDatetime: DateTime.now().toIso8601String(),
    //     title: '{0}, {1} and 13 others joined your school',
    //     subTitle: 'got a ',
    //     userIds: ['1', '2'],
    //     names: ['Emily John', 'Peter'],
    //   ),
    // );

    // final List<InboxNotification> data = [];
    // for (int i = 0; i < 10; i++) {
    //   data.add(activityData[i]);
    //   data.add(notifData[i]);
    // }

    final response = await dio.post(
      '/inbox/friends',
      data: {
        'pagination_key': paginationKey,
        'on_screen':
            RouteObserverService.instance.currentRoute == 'homeScreen11'
      },
      options: CustomDioOptions(showErrorSnackBar: true),
    );

    try {
      final resultData = response.data['results']
          .map((e) => InboxNotification.fromJson(e))
          .toList()
          .cast<InboxNotification>();

      return InboxResponse(
          notifData: PaginationModel<InboxNotification>(
              data: resultData,
              idGetter: (e) => e.id,
              itemsPerPage: response.data['total_results'] as int,
              paginationKeyGetter: (e) => e.creationDatetime,
              allowMultipleItemsWithSameId: false),
          count: response.data['count']);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> markReadNotification(int id) async {}

  Future<String> hintReveal({required int questionId}) async {
    try {
      final response = await dio.post('/inbox/p_user',
          data: {'type': 'hint_reveal', 'activity_id': questionId});

      return response.data['intials'];
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }

  Future<int> nameReveal({required int questionId}) async {
    try {
      final response = await dio.post('/inbox/p_user',
          data: {'type': 'name_reveal', 'activity_id': questionId});

      return response.data['user_id'];
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }

  Future<DripCount> dripCount() async {
    final response = await dio.post('/inbox/has_inbox');

    return DripCount.fromJson(response.data);
  }
}


// class InboxRepositoryImpl extends InboxRepository with BaseRepository {
//   InboxRepositoryImpl._internal();

//   static InboxRepositoryImpl get instance => _instance;

//   static final _instance = InboxRepositoryImpl._internal();

//   @override
//   Future<PaginationModel<InboxActivity>> getInboxActivity({
//     int? paginationKey,
//   }) async {
//     final res = await dio.get(
//       '/activities/inbox',
//       queryParameters: {'pagination_key': paginationKey},
//     );

//     final data = res.data['activity']
//         .map((e) => InboxActivity.fromJson(e))
//         .toList()
//         .cast<InboxActivity>();

//     return PaginationModel<InboxActivity>(
//       data: data,
//       idGetter: (e) => e.id,
//       itemsPerPage: data.length,
//       paginationKeyGetter: (e) => e.id,
//     );
//   }

//   @override
//   Future<void> markReadActivity(int id) async {
//     await dio.patch(
//       '/activities/seen',
//       queryParameters: {'id': id},
//     );
//   }

//   @override
//   Future<PaginationModel<InboxNotification>> getInboxNotification({
//     int? paginationKey,
//   }) async {
//     final res = await dio.get(
//       '/notifications/inbox',
//       queryParameters: {'pagination_key': paginationKey},
//     );

//     final data = res.data['notification']
//         .map((e) => InboxNotification.fromJson(e))
//         .toList()
//         .cast<InboxNotification>();

//     return PaginationModel<InboxNotification>(
//       data: data,
//       idGetter: (e) => e.id,
//       itemsPerPage: data.length,
//       paginationKeyGetter: (e) => e.id,
//     );
//   }

//   @override
//   Future<void> markReadNotification(int id) async {
//     await dio.patch(
//       '/notifications/seen',
//       queryParameters: {'id': id},
//     );
//   }
// }
