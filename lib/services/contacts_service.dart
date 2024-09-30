import 'dart:convert';

import 'package:country_codes/country_codes.dart';
import 'package:dlibphonenumber/dlibphonenumber.dart' as dlibphonenumber;
import 'package:dlibphonenumber/generated/classes/phone_number/phonenumber.pb.dart';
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
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/logger.dart';
import 'package:yap/utils/paginated_model.dart';

class YapContact {
  final String? contactId;
  final String? contactJsonString;
  final List<String>? countryCodes;
  final List<String> phones;

  final List<String> emails;
  final String displayName;
  final Uint8List? photo;

  String get id => '$displayName${phones.join()}$photo';

  YapContact({
    this.contactId,
    this.countryCodes,
    this.contactJsonString,
    required this.displayName,
    required this.phones,
    required this.emails,
    this.photo,
  });

  YapContact copyWith({
    String? contactId,
    String? contactJsonString,
    List<String>? countrCodes,
    String? displayName,
    List<String>? phones,
    List<String>? emails,
    Uint8List? photo,
  }) {
    return YapContact(
      countryCodes: countrCodes ?? this.countryCodes,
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

    String parseDialCodes(dynamic code) {
      if (code is String) {
        return code;
      } else if (code is Map) {
        return code['countryCodes'];
      }

      return code.toString();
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
      countryCodes:
          json['countryCodes'].map(parseDialCodes).cast<String>().toList(),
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
      'countryCodes': countryCodes,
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
    final response = await handlePermission(_permission);
    return response;
  }

  static Map<String, YapContact>? _contactsRaw;

  static ({String phoneNumber, bool isValid, String countryCode})
      normalizePhoneNumber(String input,
          {String? countryCode, required String from}) {
    try {
      final utilInstance = dlibphonenumber.PhoneNumberUtil.instance;

      String? dialCode;
      String formattedNumber = input;
      bool isValid = false;

      // print('frommm: ${from}');

      String? finalCountryCode =
          Globals.countryDetails?.countryCode?.replaceAll('hi_', '') ?? '';

      try {
        final phoneNumber = utilInstance.parse(
            countryCode != null ? '+$countryCode$input' : input, null);
        formattedNumber = phoneNumber.nationalNumber.toString();
        dialCode = phoneNumber.countryCode.toString();
        isValid = true;
      } catch (e) {
        final phoneNumber = utilInstance.parse(input, finalCountryCode);
        formattedNumber = phoneNumber.nationalNumber.toString();
        dialCode = phoneNumber.countryCode.toString();
        isValid = true;
      }

      return (
        phoneNumber: formattedNumber,
        isValid: isValid,
        countryCode: dialCode,
      );
    } catch (e) {
      return (
        phoneNumber: input,
        isValid: false,
        countryCode: getCurrentCountryDialCode(),
      );
    }
  }

  static String getCurrentCountryDialCode() {
    try {
      final CountryDetails? details = Globals.countryDetails;

      if (details?.dialCode != null) {
        return details!.dialCode!.replaceAll('+', '');
      } else {
        return 'Unknown';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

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

      for (final (index, phone) in phones.indexed) {
        if (isNullOrBlank(phone)) continue;

        final normalizePhoneRes = normalizePhoneNumber(phone,
            countryCode: contact.countryCodes?.elementAtOrNull(index),
            from: 'parse contact');

        final normalizedPhone = normalizePhoneRes.phoneNumber;
        if (updateContactsRaw) {
          _contactsRaw?[normalizedPhone] =
              contact.copyWith(countrCodes: [normalizePhoneRes.countryCode]);
        }

        dataMap[normalizedPhone] ??= {};
        dataMap[normalizedPhone]['originalNum'] = phone;
        dataMap[normalizedPhone]['isValid'] = normalizePhoneRes.isValid;

        dataMap[normalizedPhone]['photo'] = contact.photo;
        dataMap[normalizedPhone]['countryCode'] = normalizePhoneRes.countryCode;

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
          normalizePhoneNumber(currentUserPhoneNumber, from: 'parse contact 2')
              .phoneNumber;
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
        'country_code': data['countryCode'],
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
      for (final (index, phone) in contact.phones.indexed) {
        if (phone == null || phone.isEmpty) continue;

        final normalizePhoneRes = normalizePhoneNumber(phone,
            countryCode: contact.countryCodes?.elementAtOrNull(index),
            from: 'parse contact return map');
        final normalizedPhone = normalizePhoneRes.phoneNumber;

        if (updateContactsRaw) {
          _contactsRaw![normalizedPhone] =
              contact.copyWith(countrCodes: [normalizePhoneRes.countryCode]);
        }

        dataMap.putIfAbsent(
            normalizedPhone,
            () => {
                  'isValid': normalizePhoneRes.isValid,
                  'countryCode': normalizePhoneRes.countryCode,
                  'photo': contact.photo,
                  'names': <String>{},
                  'emails': <String>{},
                });

        dataMap[normalizedPhone]['names'].add(contact.displayName);
        dataMap[normalizedPhone]['emails'].addAll(contact.emails);
      }
    }

    if (currentUserPhoneNumber != null) {
      final normalizedCurrentUserPhone = normalizePhoneNumber(
              currentUserPhoneNumber,
              from: 'parse contact return map 2')
          .phoneNumber;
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
      final list =
          HiveStorage.read<List>('$hiveStorageKey${_permission.status}');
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
      '$hiveStorageKey${_permission.status}',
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
          final normalizedPhone = normalizePhoneNumber(phoneNumber.number,
                  from: 'fact contact image getter')
              .phoneNumber;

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

          final normalizedPhoneNumber = normalizePhoneNumber(e.phones.first,
                  from: 'fact contact image getter 2',
                  countryCode: e.countryCodes?.first)
              .phoneNumber;

          return _contactsRaw?[normalizedPhoneNumber] ?? e;
        }).toList();

        onLoadPhotos?.call(newyapContacts);
        _saveContactsToLocalStorage(newyapContacts);
      }
    } catch (_) {}

    _fastContactsImagesFuture = null;
  }

  @pragma('vm:entry-point')
  static Future<String> _fastContactsIsolate(String? defaultCountryCode) async {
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

        final List<String> countryCodes = [];
        final List<String> phones = [];

        for (var e in contact.phones) {
          final res =
              normalizePhoneNumber(e.number, from: 'fact contact isolate');
          countryCodes.add(res.countryCode);
          phones.add(res.phoneNumber);
        }

        yapContactsJson.add(
          YapContact(
            countryCodes: countryCodes,
            contactId: contact.id,
            contactJsonString: jsonEncode(_contactToJson(contact)),
            displayName: contact.displayName,
            phones: phones,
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

  static Future<List<YapContact>?> getValidContacts({
    int? yapUserId,
    bool checkLocalStorage = true,
    required String? currentUserPhoneNumber,
    void Function(List<YapContact>)? onLoadPhotos,
  }) async {
    currentUserPhoneNumber = currentUserPhoneNumber == null
        ? null
        : normalizePhoneNumber(currentUserPhoneNumber,
                from: 'get valid contact')
            .phoneNumber;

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

      final List<String> normalizedNumbers = [];
      final List<String> normalizedCc = [];

      for (final (i, phone) in phones.indexed) {
        final normalized = normalizePhoneNumber(phone,
            from: 'get valid contacts',
            countryCode: contact.countryCodes?.elementAtOrNull(i));

        normalizedNumbers.add(normalized.phoneNumber);
        normalizedCc.add(normalized.countryCode);
      }

      normalizedContacts.add(
        YapContact(
            countryCodes: normalizedCc,
            contactId: contact.contactId,
            displayName: contact.displayName,
            phones: normalizedNumbers,
            photo: contact.photo,
            emails: contact.emails),
      );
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
      Globals.countryDetails?.countryCode?.replaceAll('hi_', '') ?? '',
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
    } catch (e) {}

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
            entry.key,
            entry.value,
          )),
    );

    for (String number in numbers) {
      String normalizedNumber =
          normalizePhoneNumber(number, from: 'get contact details').phoneNumber;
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
