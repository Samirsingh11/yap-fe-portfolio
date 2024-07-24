// import 'package:yap/features/relations/models/people_you_may_know.dart';
// import 'package:yap/services/contacts_service.dart';
// import 'package:yap/utils/custom_completer.dart';

// class OnBoardingContactsService {
//   const OnBoardingContactsService._();

//   static CustomCompleter<List>? _contactsReadCompleter;

//   static CustomCompleter<List>? get contactsReadCompleter =>
//       _contactsReadCompleter;

//   static CustomCompleter<List<PeopleYouMayKnow>>? _peopleYouMayKnowCompleter;

//   static CustomCompleter<List<PeopleYouMayKnow>>?
//       get peopleYouMayKnowCompleter => _peopleYouMayKnowCompleter;

//   static Future<List<PeopleYouMayKnow>> getPeopleYouMayKnow() =>
//       _peopleYouMayKnowCompleter!.future;

//   static Future<void> startReadingContacts({
//     String? currUserPhoneNumber,
//     bool fetchPeopleOnDone = false,
//   }) async {
//     final hasPermission = await ContactsService.isContactsPermissionGranted();
//     if (!hasPermission) return;

//     if (_contactsReadCompleter?.isLoading ?? false) {
//       try {
//         await _contactsReadCompleter!.future;
//       } catch (e) {
//         _contactsReadCompleter?.completeError(e);
//         rethrow;
//       }
//     }

//     if (_contactsReadCompleter?.hasData ?? false) {
//       if (fetchPeopleOnDone) {
//         await fetchPeopleYouMayKnow(
//           currentUserPhoneNumber: currUserPhoneNumber,
//         );
//       }
//       return;
//     }

//     _contactsReadCompleter = CustomCompleter();

//     try {
//       final contacts = await ContactsService.readContacts(
//         currentUserPhoneNumber: currUserPhoneNumber,
//         onLoadPhotos: null,
//       );

//       if (contacts != null) {
//         _contactsReadCompleter?.complete(contacts);

//         if (fetchPeopleOnDone) {
//           await fetchPeopleYouMayKnow(
//             currentUserPhoneNumber: currUserPhoneNumber,
//           );
//         }
//       }
//     } catch (e) {
//       _contactsReadCompleter?.completeError(e);
//       rethrow;
//     }
//   }

//   static Future<void> fetchPeopleYouMayKnow({
//     String? currentUserPhoneNumber,
//     bool showErrorSnackBar = true,
//   }) async {
//     if (_peopleYouMayKnowCompleter?.isLoading ?? false) {
//       try {
//         await _peopleYouMayKnowCompleter!.future;
//       } catch (e) {
//         _peopleYouMayKnowCompleter?.completeError(e);
//         rethrow;
//       }
//     }

//     if (_peopleYouMayKnowCompleter?.hasData ?? false) {
//       return;
//     }

//     if (!(_contactsReadCompleter?.hasData ?? false)) {
//       await startReadingContacts(
//         currUserPhoneNumber: currentUserPhoneNumber,
//       );
//     }

//     final contacts = await _contactsReadCompleter!.future;

//     if (currentUserPhoneNumber != null) {
//       contacts.removeWhere(
//         (element) => element['phone'] == currentUserPhoneNumber,
//       );
//     }

//     try {
//       // TODO: handle people you may know
//       // _peopleYouMayKnowCompleter = CustomCompleter();
//       //
//       // final peopleYouMayKnow =
//       //     await FriendsRepository.instance.getPeopleYouMayKnow(
//       //   contacts,
//       //   showErrorSnackBar: showErrorSnackBar,
//       // );
//       //
//       // _peopleYouMayKnowCompleter?.complete(peopleYouMayKnow);
//     } catch (e) {
//       _peopleYouMayKnowCompleter?.completeError(e);
//       rethrow;
//     }
//   }

//   /// Callback to clear completers, if error occurs.
//   ///
//   /// Parameters:
//   /// - [forceClearContacts]: (optional) clears [_contactsReadCompleter].
//   /// - [forceClearPymk]: (optional) clears [_peopleYouMayKnowCompleter].
//   static void clearIfError({bool? forceClearContacts, bool? forceClearPymk}) {
//     if (forceClearContacts ?? contactsReadCompleter?.hasError ?? false) {
//       _contactsReadCompleter = null;
//     }
//     if (forceClearPymk ?? peopleYouMayKnowCompleter?.hasError ?? false) {
//       _peopleYouMayKnowCompleter = null;
//     }
//   }

//   /// Callback to clear [_contactsReadCompleter] & [_peopleYouMayKnowCompleter]
//   /// completers.
//   static void clear() =>
//       clearIfError(forceClearContacts: true, forceClearPymk: true);
// }
