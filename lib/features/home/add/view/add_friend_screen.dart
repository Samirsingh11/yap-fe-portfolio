import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/home/add/add_friends_repository.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/widgets/suggested_user_tile.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/debouncer.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/search_field.dart';

class AddFriendScreen extends StatefulWidget {
  const AddFriendScreen({super.key});

  static const id = 'AddFriendScreen';

  @override
  State<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends State<AddFriendScreen>
    with AutomaticKeepAliveClientMixin<AddFriendScreen> {
  Map<String, AddFriendResponse>? response;
  bool isLoading = false;

  bool _hasContactsPermission = false;

  final TextEditingController _searchController = TextEditingController();
  final debouncer = Debouncer(duration: const Duration(milliseconds: 250));

  void _init({String? query}) async {
    setState(() => isLoading = true);
    try {
      response = await AddFriendsRepository.instance.fetchFriends();
    } catch (e, s) {
      handleError(
        e,
        stackTrace: s,
        id: AddFriendScreen.id,
        showSnackBar: false,
      );
    }
    setState(() => isLoading = false);
  }

  @override
  void initState() {
    _init();
    super.initState();
  }

  @override
  void dispose() {
    debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _updateContacts(
    BuildContext context, {
    bool? isPermissionGranted,
  }) async {
    late bool isGranted;
    if (isPermissionGranted == null) {
      isGranted = await ContactsService.isContactsPermissionGranted();
    } else {
      isGranted = isPermissionGranted;
    }

    if (!context.mounted) return;

    final authBloc = BlocProvider.of<AuthBloc>(context);
    AuthState authBlocState = authBloc.state;

    if (_hasContactsPermission != isGranted) {
      setState(() => _hasContactsPermission = isGranted);
    }

    User? loggedInUser =
        authBlocState is AuthSuccess ? authBlocState.user : null;

    if (!_hasContactsPermission) return;

    final didInit = ContactsService.initializeFromLocalStorage(
      currentUserId: loggedInUser?.id.toString(),
    );
    if (didInit && mounted) setState(() {});

    try {
      final suggestions = await ContactsService.computeDifferenceAndUpdate(
        currentUserId: loggedInUser?.id.toString(),
        currentUserPhoneNumber: loggedInUser?.phoneNumber?.number,
        // forceUpdateOverride: loggedInUser?.contactsSyncFailed,
      );

      // if (suggestions != null) {
      //   if (!context.mounted) return;
      //
      //   BlocProvider.of<FriendsBloc>(
      //     context,
      //     listen: false,
      //   ).add(FriendsSuggestionsSet(suggestions));
      // }

      if (mounted) setState(() {});
    } catch (e, s) {
      handleError(
        e,
        stackTrace: s,
        id: '${AddFriendScreen.id}._updateContacts',
        showSnackBar: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      body: isLoading
          ? const Center(child: CustomLoader())
          : ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  child: SearchField(
                    hintText: 'search friends on yap',
                    controller: _searchController,
                    onChanged: (v) async {
                      // TODO: search
                      // debouncer.run(() => _init(query: _searchController.text));
                    },
                  ),
                ),
                for (final entry in response!.entries)
                  buildSuggestedUsers(
                    context,
                    title: entry.key,
                    response: entry.value,
                  ),
              ],
            ),
    );
  }

  Column buildSuggestedUsers(
    BuildContext context, {
    required String title,
    required AddFriendResponse response,
  }) {
    return Column(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              child: Row(
                children: [
                  Text(
                    title,
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: context.tokens.contentPrimaryColor,
                    ),
                  ),
                  const Spacer(),
                  if (!response.continious)
                    Text(
                      'see all',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                    ),
                  const CustomSvgIcon(
                    'assets/icons/chevron-right.svg',
                    height: 14,
                    width: 14,
                  ),
                ],
              ),
            ),
            for (int i = 0; i < response.resultsLength; i++)
              SuggestedUserTile(user: response.results[i], type: response.type),
          ],
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
