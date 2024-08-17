import 'dart:convert';

import 'package:fast_contacts/fast_contacts.dart' as fast_contacts;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_isolate/flutter_isolate.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/onboarding_suggestion/model/onBoarding_user_model.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/services/local_storage.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/logger.dart';
import 'package:yap/utils/paginated_model.dart';

class YapContact {
  final String? contactId;
  final String? contactJsonString;
  final List<String> phones;

  final List<String> emails;
  final String displayName;
  final Uint8List? photo;

  String get id => '$displayName${phones.join()}$photo';

  YapContact({
    this.contactId,
    this.contactJsonString,
    required this.displayName,
    required this.phones,
    required this.emails,
    this.photo,
  });

  YapContact copyWith({
    String? contactId,
    String? contactJsonString,
    String? displayName,
    List<String>? phones,
    List<String>? emails,
    Uint8List? photo,
  }) {
    return YapContact(
      contactId: contactId ?? this.contactId,
      contactJsonString: contactJsonString ?? this.contactJsonString,
      displayName: displayName ?? this.displayName,
      phones: phones ?? this.phones,
      emails: emails ?? this.emails,
      photo: photo ?? this.photo,
    );
  }

  factory YapContact.fromJson(Map json) {
    String parsePhone(dynamic phone) {
      if (phone is String) {
        return phone;
      } else if (phone is Map) {
        return phone['number'];
      }

      return phone.toString();
    }

    String parseEmail(dynamic email) {
      if (email is String) {
        return email;
      } else if (email is Map) {
        return email['address'];
      }

      return email.toString();
    }

    Uint8List? parsePhoto(dynamic photo) {
      if (photo is Uint8List) {
        return photo;
      } else if (photo is String) {
        final intList = jsonDecode(photo).cast<int>();
        return Uint8List.fromList(intList);
      }

      return null;
    }

    return YapContact(
      contactId: json['contactId'],
      contactJsonString: json['contactJsonString'],
      displayName: json['displayName'],
      phones: json['phones'].map(parsePhone).cast<String>().toList(),
      emails: json['emails'].map(parseEmail).cast<String>().toList(),
      photo: parsePhoto(json['photo']),
    );
  }

  Map<String, dynamic> toJson({
    bool excludeContactObj = false,
  }) {
    final json = {
      'contactId': contactId,
      if (!excludeContactObj) 'contactJsonString': contactJsonString,
      'displayName': displayName,
      'phones': phones,
      'emails': emails,
      'photo': photo,
    };

    if (json['photo'] is List) {
      json['photo'] = jsonEncode(json['photo']);
    }

    return json;
  }
}

class ContactsService {
  static const _id = 'ContactsService';

  ContactsService._();

  static final ContactsService _singleton = ContactsService._();

  static ContactsService getInstance() {
    return ContactsService._singleton;
  }

  static const _permission = Permission.contacts;
  static const hiveStorageKey = 'contacts';

  static Future<bool> isContactsPermissionGranted() async {
    return await _permission.status.isGranted;
  }

  Future<bool> hasContactsPermissionGranted() async {
    return await _permission.status.isGranted;
  }

  Future<bool> isContactsPermissionPermanentlyDenined() async {
    return await _permission.status.isPermanentlyDenied;
  }

  static Future<bool> requestPermission({
    bool openAppSettingsIfRequired = true,
  }) async {
    return handlePermission(_permission);
  }

  static Map<String, YapContact>? _contactsRaw;

  static List<Map<String, dynamic>> parseContacts(
    List<YapContact> contacts, {
    String? currentUserPhoneNumber,
    bool updateContactsRaw = true,
  }) {
    final dataMap = <String, dynamic>{};
    final phonesToRemove = <String>[];

    if (updateContactsRaw) _contactsRaw ??= {};
    for (final contact in contacts) {
      final phones = contact.phones;

      if (phones.isEmpty) continue;

      for (final phone in phones) {
        if (isNullOrBlank(phone)) continue;

        final normalizePhoneRes = normalizePhoneNumber(phone);

        final normalizedPhone = normalizePhoneRes.phoneNumber;
        if (updateContactsRaw) {
          _contactsRaw?[normalizedPhone] = contact;
        }

        dataMap[normalizedPhone] ??= {};
        dataMap[normalizedPhone]['originalNum'] = phone;
        dataMap[normalizedPhone]['isValid'] = normalizePhoneRes.isValid;

        dataMap[normalizedPhone]['photo'] = contact.photo;

        if (dataMap[normalizedPhone].containsKey('names')) {
          dataMap[normalizedPhone]['names']!.add(contact.displayName);
        } else {
          dataMap[normalizedPhone]['names'] = [contact.displayName];
        }

        if (contact.emails.isNotEmpty) {
          if (dataMap[normalizedPhone].containsKey('emails')) {
            dataMap[normalizedPhone]['emails'] = [
              ...dataMap[normalizedPhone]['emails']!,
              ...contact.emails,
            ];
          } else {
            dataMap[normalizedPhone]['emails'] =
                List<String>.from(contact.emails);
          }
        }
      }
    }

    if (currentUserPhoneNumber != null) {
      final normalizedCurrentUserPhone =
          normalizePhoneNumber(currentUserPhoneNumber).phoneNumber;
      phonesToRemove.add(normalizedCurrentUserPhone);
    }

    for (final phoneToRemove in phonesToRemove) {
      dataMap.remove(phoneToRemove);
    }

    final dataList = <Map<String, dynamic>>[];

    dataMap.forEach((phoneNumber, data) {
      dataList.add({
        'names': (data['names'] as List<dynamic>).toSet().toList(),
        'phone': phoneNumber,
        'photo': data['photo'],
        'is_valid': data['isValid'],
        'emails': (data['emails'] as List<dynamic>?)?.toSet().toList() ?? [],
      });
    });
    return dataList;
  }

  static Map<String, dynamic> parseContactsReturnMap(
    List<YapContact> contacts, {
    String? currentUserPhoneNumber,
    bool updateContactsRaw = true,
  }) {
    final dataMap = <String, dynamic>{};

    if (updateContactsRaw) {
      _contactsRaw ??= {};
    }

    for (final contact in contacts) {
      for (final phone in contact.phones) {
        if (phone == null || phone.isEmpty) continue;

        final normalizePhoneRes = normalizePhoneNumber(phone);
        final normalizedPhone = normalizePhoneRes.phoneNumber;

        if (updateContactsRaw) {
          _contactsRaw![normalizedPhone] = contact;
        }

        dataMap.putIfAbsent(
            normalizedPhone,
            () => {
                  'isValid': normalizePhoneRes.isValid,
                  'photo': contact.photo,
                  'names': <String>{},
                  'emails': <String>{},
                });

        dataMap[normalizedPhone]['names'].add(contact.displayName);
        dataMap[normalizedPhone]['emails'].addAll(contact.emails);
      }
    }

    if (currentUserPhoneNumber != null) {
      final normalizedCurrentUserPhone =
          normalizePhoneNumber(currentUserPhoneNumber).phoneNumber;
      dataMap.remove(normalizedCurrentUserPhone);
    }

    for (var data in dataMap.values) {
      data['names'] = (data['names'] as Set).toList();
      data['emails'] = (data['emails'] as Set).toList();
    }

    return dataMap;
  }

  static List<YapContact>? _getContactsFromLocalStorage({
    required int? currentUserId,
  }) {
    final lastAuthenticatedUserId =
        LocalStorage.read<int>('lastAuthenticatedUserId');

    if (lastAuthenticatedUserId == currentUserId) {
      final list = HiveStorage.read<List>(hiveStorageKey);
      return list?.map<YapContact>((e) => YapContact.fromJson(e)).toList();
    }

    LocalStorage.write(
      'lastAuthenticatedUserId',
      currentUserId,
    );

    return null;
  }

  static void _saveContactsToLocalStorage(List<YapContact> contacts) {
    HiveStorage.write(
      hiveStorageKey,
      contacts.map((e) => e.toJson(excludeContactObj: true)).toList(),
    );
  }

  // static Future<List?> _getContactsFromBackend() =>
  //     _ContactsRepository.instance.getContactsFromBackend();

  static List resolveContactsForBackend(
    List contacts, {
    Set<String> otherFieldsToRemove = const {},
  }) {
    final fieldsToRemove = {
      'photo',
      ...otherFieldsToRemove,
    };

    return contacts.map((e) {
      return e..removeWhere((key, _) => fieldsToRemove.contains(key));
    }).toList();
  }

  static Future<Map<String, OnBoardingUserResponse>?> _updateContactsInBackend(
    List contacts, {
    bool forceUpdate = false,
  }) {
    final backendContacts = resolveContactsForBackend(contacts);

    return _ContactsRepository.instance.updateContactsInBackend(
      backendContacts,
      forceUpdate: forceUpdate,
    );
  }

  static bool initializeFromLocalStorage({
    required int? currentUserId,
  }) {
    try {
      final contacts = _getContactsFromLocalStorage(
        currentUserId: currentUserId,
      );
      if (contacts != null) parseContacts(contacts);
      return true;
    } catch (e, s) {
      handleError(e, stackTrace: s, id: _id, showSnackBar: false);
      return false;
    }
  }

  static Map<String, dynamic> _contactToJson(fast_contacts.Contact contact) => {
        'id': contact.id,
        'phones': contact.phones
            .map((e) => {'number': e.number, 'label': e.label})
            .toList(),
        'emails': contact.emails
            .map((e) => {'address': e.address, 'label': e.label})
            .toList(),
      };

  @pragma('vm:entry-point')
  static Future<Map<String, List<int>>> _fastContactsImagesGetterIsolate(
    List<String> contactIds,
  ) async {
    final contactPhotosMap = <String, List<int>>{};

    for (int i = 0; i < contactIds.length; i++) {
      final contactId = contactIds[i];
      final photo = await fast_contacts.FastContacts.getContactImage(contactId);

      if (photo != null) {
        contactPhotosMap[contactId] = photo.toList();
      }

      if (i % 50 == 0) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }

    return contactPhotosMap;
  }

  static Future<Map<String, List<int>>>? _fastContactsImagesFuture;

  static void _fastContactsImagesGetter(
    List<YapContact> yapContacts, {
    void Function(List<YapContact>)? onLoadPhotos,
  }) async {
    final contactsMap = <String, fast_contacts.Contact>{};

    yapContacts.forEach((yapContact) {
      if (yapContact.contactId == null ||
          yapContact.contactJsonString == null) {
        return;
      }

      contactsMap[yapContact.contactId!] = fast_contacts.Contact.fromMap(
          jsonDecode(yapContact.contactJsonString!));
    });

    _fastContactsImagesFuture ??= flutterCompute(
      _fastContactsImagesGetterIsolate,
      contactsMap.keys.toList(),
    );

    try {
      final res = await _fastContactsImagesFuture!;

      bool didChange = false;

      res.forEach((contactId, newPhoto) {
        final contact = contactsMap[contactId];
        if (contact == null) return;

        for (final phoneNumber in contact.phones) {
          final normalizedPhone =
              normalizePhoneNumber(phoneNumber.number).phoneNumber;

          if (_contactsRaw?[normalizedPhone] != null) {
            final oldPhoto = _contactsRaw![normalizedPhone]!.photo ?? [];
            if (!checkListEquals(oldPhoto, newPhoto)) {
              didChange = true;

              _contactsRaw![normalizedPhone] =
                  _contactsRaw![normalizedPhone]!.copyWith(
                photo: Uint8List.fromList(newPhoto),
              );
            }
          }
        }
      });

      if (didChange) {
        final newyapContacts = yapContacts.map((e) {
          if (e.phones.isEmpty) return e;

          final normalizedPhoneNumber =
              normalizePhoneNumber(e.phones.first).phoneNumber;

          return _contactsRaw?[normalizedPhoneNumber] ?? e;
        }).toList();

        onLoadPhotos?.call(newyapContacts);
        _saveContactsToLocalStorage(newyapContacts);
      }
    } catch (_) {}

    _fastContactsImagesFuture = null;
  }

  @pragma('vm:entry-point')
  static Future<String> _fastContactsIsolate(_) async {
    try {
      final contacts = await fast_contacts.FastContacts.getAllContacts(
        fields: [
          fast_contacts.ContactField.displayName,
          fast_contacts.ContactField.phoneNumbers,
          fast_contacts.ContactField.emailAddresses,
        ],
      );

      final yapContactsJson = <Map>[];

      for (int i = 0; i < contacts.length; i++) {
        final contact = contacts[i];

        yapContactsJson.add(
          YapContact(
            contactId: contact.id,
            contactJsonString: jsonEncode(_contactToJson(contact)),
            displayName: contact.displayName,
            phones: contact.phones
                .map((e) => normalizePhoneNumber(e.number).phoneNumber)
                .toList(),
            emails: contact.emails.map((e) => e.address).toList(),
          ).toJson(),
        );
      }

      return jsonEncode(yapContactsJson.toList());
    } catch (e, s) {
      handleError(
        e,
        stackTrace: s,
        id: '_fastContactsIsolate',
      );
      return jsonEncode([]);
    }
  }

  static Future<Map<String, OnBoardingUserResponse>?>
      computeDifferenceAndUpdate({
    required int? currentUserId,
    required String? currentUserPhoneNumber,
    bool? forceUpdateOverride,
    bool onlyIfHasAccess = false,
  }) async {
    if (onlyIfHasAccess) {
      final hasAccess = await isContactsPermissionGranted();
      if (!hasAccess) return null;
    }

    final deviceContactsUnParsed = await _getDeviceContacts(
      onLoadPhotos: (_) {},
    );

    if (deviceContactsUnParsed == null) return null;

    final deviceContacts = parseContacts(
      deviceContactsUnParsed,
      currentUserPhoneNumber: currentUserPhoneNumber,
    );

    List? contactsFromLocalStorage;

    final local = _getContactsFromLocalStorage(currentUserId: currentUserId);
    if (local != null && forceUpdateOverride != true) {
      contactsFromLocalStorage = parseContacts(
        local,
        currentUserPhoneNumber: currentUserPhoneNumber,
        updateContactsRaw: false,
      );
    }

    if (contactsFromLocalStorage == null) {
      try {
        final suggestions = await _updateContactsInBackend(
          deviceContacts,
          forceUpdate: true,
        );
        _saveContactsToLocalStorage(deviceContactsUnParsed);
        return suggestions;
      } catch (e, s) {
        handleError(
          e,
          stackTrace: s,
          id: _id,
          showSnackBar: false,
        );
        return null;
      }
    }

    // compare diff and send to backend
    final localStorageMap = {
      for (int i = 0; i < contactsFromLocalStorage.length; i++)
        contactsFromLocalStorage[i]['phone']: contactsFromLocalStorage[i]
    };

    final deviceContactsMap = {
      for (int i = 0; i < deviceContacts.length; i++)
        deviceContacts[i]['phone']: deviceContacts[i]
    };

    final diffList = [];
    bool hasPhotoDifference = false;

    deviceContactsMap.forEach((key, value) {
      final hasKey = localStorageMap.containsKey(key);

      if (!hasKey) {
        diffList.add(deviceContactsMap[key]);
        return;
      }

      if (!hasPhotoDifference &&
          localStorageMap[key]['photo'] != deviceContactsMap[key]?['photo']) {
        hasPhotoDifference = true;
      }

      if (!checkListEquals(
          localStorageMap[key]['names'], deviceContactsMap[key]?['names'])) {
        diffList.add(deviceContactsMap[key]);
      }

      if (!checkListEquals(
          localStorageMap[key]['emails'], deviceContactsMap[key]?['emails'])) {
        diffList.add(deviceContactsMap[key]);
      }
    });

    for (final contactFromStorage in contactsFromLocalStorage) {
      final hasKey = deviceContactsMap.containsKey(contactFromStorage['phone']);
      if (!hasKey) {
        // removed
        diffList.add({
          ...contactFromStorage,
          'is_active': false,
        });
        _contactsRaw?.remove(contactFromStorage['phone']);
      }
    }

    log<ContactsService>(msg: 'Contacts Difference: $diffList');

    if (hasPhotoDifference && diffList.isEmpty) {
      _saveContactsToLocalStorage(deviceContactsUnParsed);
    }

    if (diffList.isNotEmpty) {
      Map<String, OnBoardingUserResponse>? suggestions;

      try {
        suggestions = await _updateContactsInBackend(diffList);
        _saveContactsToLocalStorage(deviceContactsUnParsed);
      } catch (e, s) {
        handleError(
          e,
          stackTrace: s,
          id: _id,
          showSnackBar: false,
        );
      }

      return suggestions;
    }

    return null;
  }

  static bool hasContact(String phone) => _getContact(phone) != null;

  static YapContact? _getContact(String phone) => _contactsRaw?[phone];

  static Uint8List? getContactPhoto(String phone) =>
      _contactsRaw?[phone]?.photo;

  static String? getContactName(String phone) =>
      _contactsRaw?[phone]?.displayName;

  // static ({
  //   String phoneNumber,
  //   bool isValid,
  // }) normalizePhoneNumber(String phoneNumber) {
  //   bool validateNumberStart(String phone) {
  //     return true;
  //     return ['6', '7', '8', '9'].any(phone.startsWith);
  //   }

  //   phoneNumber = phoneNumber
  //       .replaceAll(' ', '')
  //       .replaceAll('(', '')
  //       .replaceAll(')', '')
  //       .replaceAll('-', '');

  //   print('phoneNumber ${phoneNumber}');
  //   if (phoneNumber.length == 10) {
  //     if (validateNumberStart(phoneNumber)) {
  //       return (phoneNumber: phoneNumber, isValid: true);
  //     }
  //   } else if (phoneNumber.startsWith('+')) {
  //     if (phoneNumber.length == 13 && phoneNumber.startsWith('+91')) {
  //       final substring = phoneNumber.substring(3);

  //       if (validateNumberStart(substring)) {
  //         return (phoneNumber: substring, isValid: true);
  //       }
  //     }
  //   } else if (phoneNumber.startsWith('0')) {
  //     final substring = phoneNumber.substring(1);
  //     // substring[1] non zero
  //     if (!substring.startsWith('0') && substring.length == 10) {
  //       if (validateNumberStart(substring)) {
  //         return (phoneNumber: substring, isValid: true);
  //       }
  //     }
  //   } else if (phoneNumber.startsWith('91')) {
  //     final substring = phoneNumber.substring(2);
  //     if (substring.length == 10) {
  //       if (validateNumberStart(substring)) {
  //         return (phoneNumber: substring, isValid: true);
  //       }
  //     }
  //   }

  //   return (phoneNumber: phoneNumber, isValid: false);
  // }

  static ({
    String phoneNumber,
    bool isValid,
  }) normalizePhoneNumber(String input) {
    RegExp regExp = RegExp(r'(\+?\d[\d\s\-\(\)]*)');

    Iterable<Match> matches = regExp.allMatches(input);

    List<String> potentialNumbers = [];

    for (var match in matches) {
      String matchText = match.group(0)!;
      String cleanedText = matchText.replaceAll(RegExp(r'\D'), '');

      if (cleanedText.length >= 10) {
        String phoneNumber = cleanedText.substring(cleanedText.length - 10);
        potentialNumbers.add(phoneNumber);
      }
    }

    if (potentialNumbers.isNotEmpty) {
      return (phoneNumber: potentialNumbers.last, isValid: true);
    }

    return (phoneNumber: input, isValid: false);
  }

  static Future<List<YapContact>?> getValidContacts({
    int? yapUserId,
    bool checkLocalStorage = true,
    required String? currentUserPhoneNumber,
    void Function(List<YapContact>)? onLoadPhotos,
  }) async {
    currentUserPhoneNumber = currentUserPhoneNumber == null
        ? null
        : normalizePhoneNumber(currentUserPhoneNumber).phoneNumber;

    List<YapContact>? contacts;

    if (checkLocalStorage) {
      contacts = _getContactsFromLocalStorage(currentUserId: yapUserId);
    }

    contacts ??= await _getDeviceContacts(onLoadPhotos: onLoadPhotos);

    if (contacts == null) return null;

    _saveContactsToLocalStorage(contacts);

    final normalizedContacts = <YapContact>[];

    for (final contact in contacts) {
      final phones = contact.phones;

      if (phones.isEmpty) continue;

      final normalizedPhones = <String>[];

      for (final phone in phones) {
        if (isNullOrBlank(phone) || phone == currentUserPhoneNumber) continue;

        final normalizePhoneRes = normalizePhoneNumber(phone);

        if (normalizePhoneRes.isValid) {
          normalizedPhones.add(normalizePhoneRes.phoneNumber);
        }
      }

      if (normalizedPhones.isNotEmpty) {
        normalizedContacts.add(
          YapContact(
              contactId: contact.contactId,
              displayName: contact.displayName,
              phones: normalizedPhones,
              photo: contact.photo,
              emails: contact.emails),
        );
      }
    }

    return normalizedContacts;
  }

  static Future<String>? _deviceContactsFuture;

  static Future<List<YapContact>?> _getDeviceContacts({
    required void Function(List<YapContact>)? onLoadPhotos,
  }) async {
    final hasAccess = await requestPermission();
    if (!hasAccess) return null;

    log<ContactsService>(msg: 'Started reading device contacts');

    _deviceContactsFuture ??= flutterCompute(
      _fastContactsIsolate,
      '',
    );

    List<YapContact>? contactsList;

    try {
      final contactsStr = await _deviceContactsFuture!;

      contactsList = jsonDecode(contactsStr)
          .map((e) => YapContact.fromJson(e))
          .cast<YapContact>()
          .toList();

      if (onLoadPhotos != null) {
        _fastContactsImagesGetter(
          contactsList!,
          onLoadPhotos: onLoadPhotos,
        );
      }

      log<ContactsService>(msg: 'Read ${contactsList!.length} contacts..');
    } catch (_) {}

    _deviceContactsFuture = null;

    return contactsList;
  }

  Future<Map<String, dynamic>> getContactsDetails({
    required List<String> numbers,
    required int userId,
  }) async {
    Map<String, dynamic> response = {};
    List<YapContact>? contacts =
        _getContactsFromLocalStorage(currentUserId: userId);

    if (contacts == null) {
      contacts = await _getDeviceContacts(onLoadPhotos: null);
      if (contacts == null) {
        return response;
      }
    }

    final Map<String, dynamic> formatterContacts =
        parseContactsReturnMap(contacts);

    final Map<String, dynamic> normalizedFormatterContacts = Map.fromEntries(
      formatterContacts.entries.map((entry) => MapEntry(
            normalizePhoneNumber(entry.key).phoneNumber,
            entry.value,
          )),
    );

    for (String number in numbers) {
      String normalizedNumber = normalizePhoneNumber(number).phoneNumber;
      if (normalizedFormatterContacts.containsKey(normalizedNumber)) {
        response[normalizedNumber] =
            normalizedFormatterContacts[normalizedNumber];
      }
    }

    return response;
  }

  static Future<List?> readContacts({
    String? currentUserPhoneNumber,
    required void Function(List<YapContact>)? onLoadPhotos,
  }) async {
    final contacts = await _getDeviceContacts(onLoadPhotos: onLoadPhotos);

    if (contacts != null) {
      final parsedContacts = parseContacts(
        contacts,
        currentUserPhoneNumber: currentUserPhoneNumber,
      );

      _saveContactsToLocalStorage(contacts);
      return parsedContacts;
    }

    return null;
  }

  static void clear() {
    _contactsRaw = null;
  }
}

class _ContactsRepository with BaseRepository {
  _ContactsRepository._internal();

  static final _instance = _ContactsRepository._internal();

  static _ContactsRepository get instance => _instance;

  Future<Map<String, OnBoardingUserResponse>?> updateContactsInBackend(
    List contacts, {
    required bool forceUpdate,
  }) async {
    final res = await dio.post(
      '/contacts',
      options: CustomDioOptions(showErrorSnackBar: false),
      data: {'contacts': contacts, 'force': forceUpdate},
    );

    if ((res.data is Map<String, dynamic>) &&
        (res.data as Map<String, dynamic>).isNotEmpty) {
      return (res.data as Map<String, dynamic>).map(
        (key, value) {
          final data = (value as List).isEmpty
              ? <SuggestedUser>[]
              : value.map((e) {
                  return SuggestedUser.fromJson(e);
                }).toList();

          return MapEntry(
            key,
            OnBoardingUserResponse(
              results: data,
            ),
          );
        },
      );
    }
    return null;
  }
}
