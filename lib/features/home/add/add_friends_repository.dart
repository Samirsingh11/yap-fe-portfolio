import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/paginated_model.dart';

class AddFriendsRepository with BaseRepository {
  AddFriendsRepository._internal();

  /// Singleton instance of [AddFriendsRepository].
  static AddFriendsRepository get instance => _instance;

  static final _instance = AddFriendsRepository._internal();

  Future<Map<String, AddFriendResponse>> fetchFriends(
      {int? type, int? pagination_key, required int userId}) async {
    Map<String, int> data = {};

    final res = await dio.post(
      '/suggestions/add_friends',
      data: data,
      options: CustomDioOptions(showErrorSnackBar: true),
    );

    bool hasContacts = false;
    ContactsService contactsService = ContactsService.getInstance();

    List<String> inviteNumbers = [];

    (res.data as Map<String, dynamic>).forEach((key, value) {
      if (value['type'] == 'invite') {
        final results = value['results'];
        if (results != null && results is List) {
          results.map((e) {
            hasContacts = true;
            inviteNumbers.add(e['number']);
          }).toList();
        }
      }
    });

    Map<String, dynamic> contactsData = {};
    if (hasContacts) {
      contactsData = await contactsService.getContactsDetails(
          numbers: inviteNumbers, userId: userId);
    }

    (res.data as Map<String, dynamic>).forEach((key, value) {
      if (value['type'] == 'invite') {
        if (value['results'] != null) {
          value['results'].removeWhere((e) {
            String phoneNumber =
                ContactsService.normalizePhoneNumber(e['number']).phoneNumber;
            if (contactsData.containsKey(phoneNumber)) {
              e['profile_pic'] = contactsData[phoneNumber]['photo'];
              e['first_name'] =
                  contactsData[phoneNumber]['names'].first.split(' ').first;
              e['last_name'] = contactsData[phoneNumber]['names']
                  .last
                  .split(' ')
                  .skip(1)
                  .join(' ');
              e['initials'] =
                  '${contactsData[phoneNumber]['names'].first[0]}${contactsData[phoneNumber]['names'].last[0]}';
              return false;
            } else {
              return true;
            }
          });
        }
      }
    });

    final response = (res.data as Map<String, dynamic>).map(
      (key, value) {
        final data = value['results'] == null
            ? <SuggestedUser>[]
            : (value['results'] as List)
                .map((e) {
                  return SuggestedUser.fromJson(e);
                })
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
            pageType: value['page_type'],
            continious: value['continuous'] ?? false,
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

    return response;
  }

  Future<List<SuggestedUser>> fetchFriendsPagination(
      {required int type, required int pagination_key}) async {
    Map<String, int> data = {'type': type, 'pagination_key': pagination_key};

    final res = await dio.post(
      '/suggestions/add_friends/pagination',
      data: data,
      options: CustomDioOptions(showErrorSnackBar: true),
    );

    final resultData = res.data
        .map((e) => SuggestedUser.fromJson(e))
        .toList()
        .cast<SuggestedUser>();

    return resultData;
  }

  Future<Map<String, AddFriendResponse>> searchFriends({
    String? query,
  }) async {
    final res = await dio.post(
      '/search/users',
      data: {
        if (query != null) 'query': query,
      },
      options: CustomDioOptions(showErrorSnackBar: true),
    );

    // Response<dynamic> res = Response(
    //   requestOptions: RequestOptions(),
    //   data: {
    //     "friends of friends": {
    //       "max_results": 5,
    //       "pagination_result": 10,
    //       "type": "add",
    //       "result": List.generate(
    //         10,
    //         (index) => {
    //           "id": index,
    //           "first_name": "Michael",
    //           "last_name": "John",
    //           "subtitle": "2 mutual friends",
    //         },
    //       ),
    //     },
    //     "from contact": {
    //       "max_results": 5,
    //       "pagination_result": 10,
    //       "continuous": true,
    //       "type": "invite",
    //       "result": List.generate(
    //         10,
    //         (index) => {
    //           "id": index,
    //           "first_name": "Michael",
    //           "last_name": "John",
    //           "subtitle": "2 mutual friends",
    //         },
    //       ),
    //     },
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
    // },
    // );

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
            pageType: value['page_type'],
            continious: value['continuous'] ?? false,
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
