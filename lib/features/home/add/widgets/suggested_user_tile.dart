import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/widgets/friends_button.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/home/profile/bloc/profile_recommendations_bloc.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/home/profile/widgets/detailed_suggested_user.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/image_handler.dart';

class SuggestedUserTile extends StatefulWidget {
  const SuggestedUserTile({
    Key? key,
    required this.user,
    required this.isInvite,
    required this.fromPageId,
  }) : super(key: key);

  final SuggestedUser user;
  final String fromPageId;
  final bool isInvite;

  @override
  _SuggestedUserTileState createState() => _SuggestedUserTileState();
}

class _SuggestedUserTileState extends State<SuggestedUserTile> {
  SuggestedUser? _user;

  @override
  void initState() {
    _user = _user == null ? widget.user : _user;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersBloc, UsersState>(
      listenWhen: (previous, current) {
        if (current is UserLoadedState && previous is UserLoadedState) {
          return previous.data[widget.user.id] == current.data[widget.user.id];
        }
        return false;
      },
      listener: (context, state) {
        if (state is UserLoadedState) {
          setState(() {
            _user = state.data[widget.user.id];
          });
        }
      },
      child: Column(
        children: [
          SizedBox(
            height: 8.h,
          ),
          InkWell(
              onTap: () async {
                if (widget.user.number == null) {
                  Globals.mixpannel?.track('clicked on suggested profile');
                  Navigator.pushNamed(context, ProfileScreen.id,
                      arguments: {'userId': widget.user.id});
                } else {
                  Globals.mixpannel?.track('clicked on suggested number',
                      properties: {'no_use': true});
                  return;
                  // try {
                  //   if (true) {
                  //     final shareResponse = await ShareService().share(
                  //       pageId: widget.fromPageId,
                  //       resourceId: widget.user.id,
                  //       // text: Constants.friendsTileShareTextFunc(),
                  //     );
                  //     if (shareResponse.shareServiceResponse.status ==
                  //         ShareResultStatus.success) {
                  //       final shareState =
                  //           BlocCache.getBloc<InviteBloc>().state;

                  //       if (shareState is! InviteStateLoaded) {
                  //         () async {
                  //           final contact = await ContactsService.getInstance()
                  //               .getContactsDetails(
                  //                   numbers: [widget.user.number!],
                  //                   userId: Constants.AuthUserId!);

                  //           BlocCache.getBloc<InviteBloc>().add(
                  //               InviteEventInitialize(
                  //                   inviteScreenData: null,
                  //                   toInviteScreenData: null,
                  //                   contact: [
                  //                 YapContact(
                  //                     displayName: contact[widget.user.number!]
                  //                             ?['names']
                  //                         ?.first,
                  //                     phones: [
                  //                       widget.user.number!
                  //                     ],
                  //                     emails: [
                  //                       contact[widget.user.number!]?['emails']
                  //                           ?.first
                  //                     ])
                  //               ],
                  //                   numberId: {
                  //                 widget.user.id: 1
                  //               }));
                  //         }();
                  //       }

                  //       if (shareState is InviteStateLoaded) {
                  //         final contact = await ContactsService.getInstance()
                  //             .getContactsDetails(
                  //                 numbers: [widget.user.number!],
                  //                 userId: Constants.AuthUserId!);
                  //         if (contact[widget.user.number!] != null) {
                  //           BlocCache.getBloc<InviteBloc>().add(
                  //               InviteEventUpdateInvite(
                  //                   contact: YapContact(
                  //                       displayName:
                  //                           contact[widget.user.number!]
                  //                                   ?['names']
                  //                               ?.first,
                  //                       phones: [
                  //                         widget.user.number!
                  //                       ],
                  //                       emails: [
                  //                         contact[widget.user.number!]
                  //                                 ?['emails']
                  //                             ?.first
                  //                       ]),
                  //                   numberId: widget.user.id));
                  //         }
                  //       }
                  //     }
                  //     if (shareResponse.inventoryUpdate?.isNotEmpty == true) {
                  //       BlocCache.getBloc<InventoryBloc>().add(
                  //           InventoryEventUpdate(
                  //               data: shareResponse.inventoryUpdate!,
                  //               toAdd: true));
                  //     }
                  //   }
                  // } catch (e) {
                  //   rethrow;
                  // }
                }
              },
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 8.h,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _user == null
                        ? const CircularProgressIndicator()
                        : CustomImageHandler(
                            fontSizeFor: 40,
                            width: 40.w,
                            height: 40.h,
                            imageUrl: _user!.profilePic,
                            initials: _user!.initials,
                            fullName: _user!.name,
                            imageBuffer: _user!.photoBuff,
                          ),
                    SizedBox(width: 12.w),
                    Expanded(
                        child: _user == null
                            ? Text(
                                'Loading...',
                                style: context.textTheme.labelLarge?.copyWith(
                                  color: context.tokens.contentPrimaryColor,
                                ),
                                textAlign: TextAlign.center,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _user!.name,
                                    style:
                                        context.textTheme.labelLarge?.copyWith(
                                      color: context.tokens.contentPrimaryColor,
                                    ),
                                  ),
                                  if (_user!.subtitle != 'null' &&
                                      _user!.subtitle != null) ...[
                                    SizedBox(height: 2.h),
                                    Text(
                                      _user!.subtitle!,
                                      style: context.textTheme.paragraphMedium
                                          ?.copyWith(
                                        color:
                                            context.tokens.contentTertiaryColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ]
                                ],
                              )),
                    SizedBox(width: 12.w),
                    SizedBox(
                      width: 120.w,
                      child: FriendsButton(
                          coverFullSpace: false,
                          recipient: Recipient.suggestedUser(_user!),
                          number: _user?.number,
                          status: _user!.status,
                          pageId: widget.fromPageId,
                          id: _user!.id,
                          isInvite: widget.isInvite),
                    ),
                  ],
                ),
              ))
        ],
      ),
    );
  }
}
