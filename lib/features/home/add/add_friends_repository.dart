import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/paginated_model.dart';

class AddFriendsRepository with BaseRepository {
  AddFriendsRepository._internal();

  /// Singleton instance of [AddFriendsRepository].
  static AddFriendsRepository get instance => _instance;

  static final _instance = AddFriendsRepository._internal();

  Future<Map<String, AddFriendResponse>> fetchFriends({
    String? query,
  }) async {
    // final res = await dio.post(
    //   '/suggestions/add_friends',
    //   data: {
    //     if (query != null) 'query': query,
    //   },
    //   options: CustomDioOptions(showErrorSnackBar: true),
    // );

    await Future.delayed(Duration(seconds: 2));

    Response<dynamic> res = Response(
      requestOptions: RequestOptions(),
      data: {
        "friends of friends": {
          "max_results": 5,
          "pagination_result": 10,
          "type": "add",
          "result": List.generate(
            10,
            (index) => {
              "id": index,
              "first_name": "Michael",
              "last_name": "John",
              "subtitle": "2 mutual friends",
            },
          ),
        },
        "from contact": {
          "max_results": 5,
          "pagination_result": 10,
          "type": "invite",
          "result": List.generate(
            10,
            (index) => {
              "id": index,
              "first_name": "Michael",
              "last_name": "John",
              "subtitle": "2 mutual friends",
            },
          ),
        },
        // "contacts to invite": {
        //   "max_results": 5,
        //   "pagination_result": 10,
        //   "continuous": true,
        //   "type": "invite",
        //   "result": List.generate(
        //     10,
        //     (index) => {
        //       "id": index,
        //       "number": 9999999999,
        //       "subtitle": "2 mutual friends",
        //       "hint_name": "ash",
        //     },
        //   ),
        // },
      },
    );

    return (res.data as Map<String, dynamic>).map(
      (key, value) {
        final data = value['result'] == null
            ? <SuggestedUser>[]
            : (value['result'] as List)
                .map((e) => SuggestedUser.fromJson(e))
                .toList()
                .cast<SuggestedUser>();

        final hasMoreOverride = value['pagination_result'] == null
            ? null
            : data.length < value['pagination_result']
                ? false
                : true;

        return MapEntry(
          key,
          AddFriendResponse(
            maxResults: value['max_results'],
            paginationResults: value['pagination_result'],
            type: AddFriendResponseButtonType.fromJson(value['type']),
            results: PaginationModel(
              data: data,
              itemsPerPage: data.length,
              paginationKeyGetter: (e) => e.id,
              idGetter: (e) => e.id,
              hasMoreOverride: hasMoreOverride,
            ),
          ),
        );
      },
    );
  }
}
