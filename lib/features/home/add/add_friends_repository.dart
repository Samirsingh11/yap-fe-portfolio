import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';

class AddFriendsRepository with BaseRepository {
  AddFriendsRepository._internal();

  /// Singleton instance of [AddFriendsRepository].
  static AddFriendsRepository get instance => _instance;

  static final _instance = AddFriendsRepository._internal();

  Future<Map<String, AddFriendResponse>> fetchFriends({
    int? type,
    int? pagination_key,
    bool? fromYapScreen,
    required int userId,
  }) async {
    Map<String, dynamic> data = {};
    if (fromYapScreen == true) {
      data['from_yap_screen'] = fromYapScreen;
    }

    final res = await dio.post(
      '/suggestions/add_friends',
      data: data,
      options: CustomDioOptions(showErrorSnackBar: true),
    );

    final Map<String, dynamic> responseData = res.data as Map<String, dynamic>;

    if (responseData['is_red_dot'] != null) {
      BlocCache.getBloc<RedDotInboxBloc>().add(RedDotInboxEventUpdate(
          addFriendScreenRedDot: responseData['is_red_dot']));
    }

    List<String> inviteNumbers = responseData.values
        .where((value) => value['type'] == 'invite' && value['results'] != null)
        .expand((value) =>
            (value['results'] as List).map((e) => e['number'] as String))
        .toList();

    Map<String, dynamic> contactsData = {};
    if (inviteNumbers.isNotEmpty) {
      ContactsService contactsService = ContactsService.getInstance();
      contactsData = await contactsService.getContactsDetails(
        numbers: inviteNumbers,
        userId: userId,
      );
    }

    Map<String, AddFriendResponse> processedResponse = {};

    for (var entry in responseData.entries) {
      String key = entry.key;
      Map<String, dynamic> value = entry.value;

      List<SuggestedUser> processedResults = [];

      if (value['type'] == 'invite' && value['results'] != null) {
        for (var result in value['results'] as List) {
          String phoneNumber = ContactsService.normalizePhoneNumber(
                  result['number'],
                  from: 'add friend')
              .phoneNumber;
          if (contactsData.containsKey(phoneNumber)) {
            result['photoBuff'] = contactsData[phoneNumber]['photo'];
            result['first_name'] =
                contactsData[phoneNumber]['names'].first.split(' ').first;
            result['last_name'] = contactsData[phoneNumber]['names']
                .last
                .split(' ')
                .skip(1)
                .join(' ');
            result['initials'] =
                '${contactsData[phoneNumber]['names'].first[0]}${contactsData[phoneNumber]['names'].last[0]}';
            processedResults.add(SuggestedUser.fromJson(result));
          }
        }
      } else if (value['results'] != null) {
        processedResults = (value['results'] as List)
            .map((e) => SuggestedUser.fromJson(e))
            .toList();
      }

      final hasMoreOverride = value['pagination_result'] == null
          ? null
          : processedResults.length < value['pagination_result']
              ? false
              : true;

      processedResponse[key] = AddFriendResponse(
        maxResults: value['max_results'],
        mainTitleSubtitle: value['main_title_subtitle'],
        pageType: value['page_type'],
        continious: value['continuous'] ?? false,
        paginationResults: value['pagination_result'],
        type: AddFriendResponseButtonType.fromJson(value['type']),
        results: PaginationModel(
          data: processedResults,
          itemsPerPage: processedResults.length,
          paginationKeyGetter: (e) => e.id,
          idGetter: (e) => e.id,
          hasMoreOverride: hasMoreOverride,
        ),
      );
    }

    return processedResponse;
  }

  Future<List<Map<String, String>>> numberSearch(List<String> numbers,
      {bool? fromSendYapScreen}) async {
    try {
      final response = await dio.post('/search/p_data', data: {
        'numbers': numbers,
        'from_send_yap_screen': fromSendYapScreen
      });

      final List<Map<String, String>> result = [];

      (response.data as List).forEach((ele) {
        result.add({'mutuals': ele['mutuals'], 'number': ele['number']});
      });

      return result;
    } catch (e, s) {
      handleError(e, stackTrace: s);
      rethrow;
    }
  }

  Future<List<SuggestedUser>> fetchFriendsPagination(
      {required int type,
      required int pagination_key,
      required int userId,
      required bool isInvite,
      bool? fromSendYap}) async {
    Map<String, dynamic> data = {
      'type': type,
      'pagination_key': pagination_key,
      'from_send_yap_screen': fromSendYap
    };

    final res = await dio.post(
      '/suggestions/add_friends/pagination',
      data: data,
      options: CustomDioOptions(showErrorSnackBar: true),
    );

    Map<String, dynamic> contactsData = {};
    if (isInvite) {
      final inviteNumbers =
          (res.data as List).map((ele) => ele['number'] as String).toList();

      if (inviteNumbers.isNotEmpty) {
        ContactsService contactsService = ContactsService.getInstance();
        contactsData = await contactsService.getContactsDetails(
          numbers: inviteNumbers,
          userId: userId,
        );
      }
    }
    final resultData = res.data
        .map((e) {
          if (isInvite) {
            String normalizedNumber = ContactsService.normalizePhoneNumber(
                    e['number'],
                    from: 'add friend')
                .phoneNumber;

            if (contactsData.containsKey(normalizedNumber)) {
              var names = contactsData[normalizedNumber]['names'];
              if (names != null && names.isNotEmpty) {
                e['photoBuff'] = contactsData[normalizedNumber]['photo'];
                e['first_name'] = names.first.split(' ').first;
                e['last_name'] = names.last.split(' ').skip(1).join(' ');

                var firstNameInitial =
                    names.first.isNotEmpty ? names.first[0] : '';
                var lastNameInitial =
                    names.last.isNotEmpty ? names.last[0] : '';
                e['initials'] = '$firstNameInitial$lastNameInitial';

                return SuggestedUser.fromJson(e);
              }
            }
          } else {
            return SuggestedUser.fromJson(e);
          }
          return null;
        })
        .where((e) => e != null)
        .toList()
        .cast<SuggestedUser>();

    return resultData;
  }

  Future<Map<String, AddFriendResponse>> searchFriends(
      {String? query, bool? fromSendYapScreen}) async {
    final res = await dio.post(
      '/search/users',
      data: {
        if (query != null) 'query': query,
        'from_send_yap_screen': fromSendYapScreen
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
