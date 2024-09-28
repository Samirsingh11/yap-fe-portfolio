import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/services/custom_invite_card_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generate_name.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_shimmer.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/image_handler.dart';

abstract class Recipient {
  const Recipient._();

  factory Recipient.user(User user) = UserRecipient;
  factory Recipient.suggestedUser(SuggestedUser suggestedUser) =
      SuggestedUserRecipient;
}

class UserRecipient extends Recipient {
  final User user;
  const UserRecipient(this.user) : super._();
}

class SuggestedUserRecipient extends Recipient {
  final SuggestedUser suggestedUser;
  const SuggestedUserRecipient(this.suggestedUser) : super._();
}

class FriendsButton extends StatefulWidget {
  const FriendsButton(
      {super.key,
      this.status,
      required this.id,
      this.coverFullSpace,
      this.isInvite,
      required this.pageId,
      required this.recipient,
      this.number,
      this.alignment});

  final int id;
  final String pageId;
  final bool? isInvite;
  final Recipient recipient;
  final String? number;
  final RelationsStatusEnum? status;
  final bool? coverFullSpace;
  final MainAxisAlignment? alignment;

  @override
  _FriendsButtonState createState() => _FriendsButtonState();
}

class _FriendsButtonState extends State<FriendsButton> {
  late RelationsStatusEnum _status;
  late bool _applyGradient;

  int? UserId;
  User? user;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _status = widget.status ??
        (BlocCache.getBloc<RelationsBloc>().state as RelationLoaded)
            .data[widget.id] ??
        RelationsStatusEnum.none;
    _applyGradient = [
      RelationsStatusEnum.approved,
      RelationsStatusEnum.sent,
      RelationsStatusEnum.hasBlocked
    ].contains(_status)
        ? false
        : true;

    setState(() {
      _applyGradient = _applyGradient;
      _status = _status;
    });
  }

  void _onUpdateStatus(RelationsStatusEnum newStatus) {
    if (widget.isInvite == true) {
      return;
    }
    setState(() {
      _status = newStatus;
      _applyGradient = [
        RelationsStatusEnum.approved,
        RelationsStatusEnum.sent,
        RelationsStatusEnum.hasBlocked
      ].contains(newStatus)
          ? false
          : true;
    });
  }

  void _onAction(
      int id, RelationsStatusEnum newStatus, RelationActionTypeEnum action) {
    BlocCache.getBloc<RelationsBloc>()
        .add(RelationUpdateEvent(id: id, action: action, newStatus: newStatus));
  }

  @override
  Widget build(BuildContext context) {
    final authBloc = BlocCache.getBloc<AuthBloc>();
    if (authBloc.state is! AuthAuthenticated) {
      () async {
        await authBloc.stream.firstWhere((ele) => ele is AuthAuthenticated);
        UserId = (authBloc.state as AuthAuthenticated).user.id;
        user = (authBloc.state as AuthAuthenticated).user;
      }();
    } else {
      UserId = (authBloc.state as AuthAuthenticated).user.id;
      user = (authBloc.state as AuthAuthenticated).user;
    }

    return BlocListener<RelationsBloc, RelationsState>(
      listenWhen: (previous, current) {
        if (current is RelationLoaded && previous is RelationLoaded) {
          return previous.data[widget.id] != current.data[widget.id];
        }
        return false;
      },
      listener: (context, state) {
        if (state is RelationLoaded) {
          _onUpdateStatus(state.data[widget.id] ?? RelationsStatusEnum.none);
        }
      },
      child: Row(
        mainAxisAlignment: widget.alignment ?? MainAxisAlignment.end,
        children: [
          Flexible(
              flex: widget.coverFullSpace == true ? 1 : 0,
              child: CustomShimmer(
                  isLoading: isLoading,
                  child: CustomButton(
                    ontap: () async {
                      try {
                        if (widget.isInvite == true) {
                          setState(() {
                            isLoading = true;
                          });
                          String? inviteLink =
                              (widget.recipient as SuggestedUserRecipient)
                                      .suggestedUser
                                      .defaultInviteLink ??
                                  Constants.inviteLinkData[widget.id];
                          final contact = await ContactsService.getInstance()
                              .getContactsDetails(
                                  numbers: [widget.number!], userId: UserId!);

                          final String contactDisplayName =
                              (contact[widget.number]?['names']?.first) ??
                                  'yap user';

                          final int inviteType =
                              (widget.recipient as SuggestedUserRecipient)
                                      ?.suggestedUser
                                      ?.inviteType ??
                                  1;

                          final shareText = shareTextHandler(
                              inviteType,
                              user!.phaseOfLife?.institution?.name ??
                                  Constants.yapInstiName);

                          final inviteLinkCreated = inviteLink == null
                              ? await getInviteCardLink(
                                  Globals.getContext() ?? context,
                                  toUserShareName: contactDisplayName,
                                  userSharingName: user!.name,
                                  shareText: Constants.embeddedTitleDeeplink,
                                  forNumberId: widget.number!,
                                  cardType: inviteType,
                                  initials: InitialsGenerator.generateInitials(
                                      user!.firstName!, user!.lastName),
                                  gradientNum: user!.gradientNum,
                                  firstUserImage: contact[widget.number]
                                      ?['photo'],
                                  secondUsrImageUrl: user!.profilePic)
                              : null;

                          if (inviteLinkCreated != null) {
                            inviteLink = inviteLinkCreated;
                          }

                          Constants.inviteLinkData[widget.id] = inviteLink!;

                          final shareResponse = await ShareService().share(
                              pageId: widget.pageId,
                              resourceId: widget.id,
                              text: '$shareText\n$inviteLink',
                              toNumber: widget.number,
                              onlyImessage: true);
                          if (shareResponse.shareServiceResponse.status ==
                              ShareResultStatus.success) {
                            final shareState =
                                BlocCache.getBloc<InviteBloc>().state;

                            if (shareState is! InviteStateLoaded &&
                                UserId != null &&
                                widget.number != null) {
                              () async {
                                BlocCache.getBloc<InviteBloc>().add(
                                    InviteEventInitialize(
                                        inviteScreenData: null,
                                        toInviteScreenData: null,
                                        contact: [
                                      YapContact(
                                          displayName: contact[widget.number!]
                                                      ?['names']
                                                  ?.first ??
                                              'Yap User',
                                          phones: [widget.number!],
                                          emails: [])
                                    ],
                                        numberId: {
                                      widget.id: 1
                                    }));
                              }();
                            }

                            if (shareState is InviteStateLoaded &&
                                UserId != null) {
                              final contact =
                                  await ContactsService.getInstance()
                                      .getContactsDetails(
                                          numbers: [widget.number!],
                                          userId: UserId!);
                              if (contact[widget.number!] != null) {
                                BlocCache.getBloc<InviteBloc>().add(
                                    InviteEventUpdateInvite(
                                        contact: YapContact(
                                            displayName: contact[widget.number!]
                                                        ?['names']
                                                    ?.first ??
                                                'Yap User',
                                            phones: [widget.number!],
                                            emails: []),
                                        numberId: widget.id));
                              }
                            }
                          }
                          if (shareResponse.inventoryUpdate?.isNotEmpty ==
                                  true &&
                              mounted) {
                            BlocCache.getBloc<InventoryBloc>().add(
                                InventoryEventUpdate(
                                    data: shareResponse.inventoryUpdate!,
                                    toAdd: true));
                          }

                          final eventSubtitle =
                              (widget.recipient is SuggestedUserRecipient)
                                  ? (widget.recipient as SuggestedUserRecipient)
                                      .suggestedUser
                                      .subtitle
                                  : null;

                          Globals.mixpannel
                              ?.track('invite action taken', properties: {
                            'from_screen': widget.pageId,
                            'medium': shareResponse.shareServiceResponse.raw,
                            'status': shareResponse.shareServiceResponse.status
                                .toString(),
                            'sub_title': eventSubtitle
                          });
                        } else {
                          _onAction(
                            widget.id,
                            RelationsStatusEnum.fromString(
                              relationActionButtonData[_status]!
                                  .values
                                  .first['new_status'],
                            ),
                            relationActionButtonData[_status]!.keys.first,
                          );

                          SuggestedUser? optSuggUser =
                              (widget.recipient is SuggestedUserRecipient)
                                  ? (widget.recipient as SuggestedUserRecipient)
                                      .suggestedUser
                                  : null;
                          User? optUser = (widget.recipient is UserRecipient)
                              ? (widget.recipient as UserRecipient).user
                              : null;

                          final newStatus = RelationsStatusEnum.fromString(
                              relationActionButtonData[_status]!
                                  .values
                                  .first['new_status']);

                          Globals.mixpannel
                              ?.track('friend action taken', properties: {
                            'from_screen': widget.pageId,
                            'original_status': _status?.toString(),
                            'new_status': newStatus?.toString(),
                            'user_gender': optUser?.gender,
                            'user_grade_status':
                                optUser?.gradeStatus.toString(),
                            'insti': optUser?.phaseOfLife?.institution?.name,
                            'sub_title': optSuggUser?.subtitle
                          });
                        }
                      } catch (e) {
                        setState(() {
                          isLoading = false;
                        });
                        rethrow;
                      }
                      setState(() {
                        isLoading = false;
                      });
                    },
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h)
                            .copyWith(bottom: 10),
                    borderRadius: 120.r,
                    useGradient: _applyGradient,
                    solidColor: !_applyGradient
                        ? context.tokens.surfaceSecondaryColor
                        : null,
                    borderColor:
                        !_applyGradient ? const Color(0xffEDEDED) : null,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.isInvite == true) ...[
                          CustomImageHandler(
                            fontSizeFor: 14,
                            width: 14.w,
                            height: 14.h,
                            imagePath: 'assets/icons/invite.svg',
                          )
                        ],
                        if (widget.isInvite != true &&
                            relationActionButtonData[_status]!
                                    .values
                                    .first['icon'] !=
                                null) ...[
                          CustomImageHandler(
                            fontSizeFor: 14,
                            width: 14.w,
                            height: 14.h,
                            imagePath: relationActionButtonData[_status]!
                                .values
                                .first['icon']!,
                          )
                        ],
                        if (relationActionButtonData[_status]!
                                    .values
                                    .first['icon'] !=
                                null ||
                            widget.isInvite == true) ...[
                          SizedBox(
                            width: 4.w,
                          )
                        ],
                        Text(
                          widget.isInvite == true
                              ? 'invite'
                              : relationActionButtonData[_status]!
                                  .values
                                  .first['title_name']!,
                          style: context.textTheme.labelMedium?.copyWith(
                              color: _applyGradient
                                  ? context.tokens.staticWhite
                                  : context.tokens.contentPrimaryColor),
                        )
                      ],
                    ),
                  ))
              // child: GradientButton.compactAndRounded(
              //     textColor: _applyGradient == false
              //         ? context.tokens.contentPrimaryColor
              //         : null,
              //     applyGradient: _applyGradient,
              //     text: widget.isInvite == true
              //         ? 'invite'
              //         : relationActionButtonData[_status]!
              //             .values
              //             .first['title_name']!,
              //     prefixIcon: widget.isInvite == true
              //         ? CustomSvgIcon(
              //             'assets/icons/invite.svg',
              //             height: 14.h,
              //             width: 14.w,
              //           )
              //         : relationActionButtonData[_status]!.values.first['icon'] !=
              //                 null
              //             ? CustomSvgIcon(
              //                 relationActionButtonData[_status]!
              //                     .values
              //                     .first['icon']!,
              //                 height: 14.h,
              //                 width: 14.w,
              //               )
              //             : null,
              //     edgeInsets: EdgeInsets.only(
              //       top: 8.h,
              //       left: 12.w,
              //       right: 12.w,
              //       bottom: 10.h,
              //     ),
              //     onTap: () async {
              //       try {
              //         if (widget.isInvite == true) {
              //           final shareResponse = await ShareService().share(
              //             pageId: widget.pageId,
              //             resourceId: widget.id,
              //             text: Constants.friendsTileShareTextFunc,
              //           );
              //           if (shareResponse.shareServiceResponse.status ==
              //               ShareResultStatus.success) {
              //             final shareState =
              //                 BlocCache.getBloc<InviteBloc>().state;

              //             if (shareState is! InviteStateLoaded &&
              //                 UserId != null &&
              //                 widget.number != null) {
              //               () async {
              //                 final contact = await ContactsService.getInstance()
              //                     .getContactsDetails(
              //                         numbers: [widget.number!], userId: UserId!);

              //                 BlocCache.getBloc<InviteBloc>().add(
              //                     InviteEventInitialize(
              //                         inviteScreenData: null,
              //                         toInviteScreenData: null,
              //                         contact: [
              //                       YapContact(
              //                           displayName: contact[widget.number!]
              //                                   ?['names']
              //                               ?.first,
              //                           phones: [
              //                             widget.number!
              //                           ],
              //                           emails: [
              //                             contact[widget.number!]?['emails']
              //                                 ?.first
              //                           ])
              //                     ],
              //                         numberId: {
              //                       widget.id: 1
              //                     }));
              //               }();
              //             }

              //             if (shareState is InviteStateLoaded && UserId != null) {
              //               final contact = await ContactsService.getInstance()
              //                   .getContactsDetails(
              //                       numbers: [widget.number!], userId: UserId!);
              //               if (contact[widget.number!] != null) {
              //                 BlocCache.getBloc<InviteBloc>().add(
              //                     InviteEventUpdateInvite(
              //                         contact: YapContact(
              //                             displayName: contact[widget.number!]
              //                                     ?['names']
              //                                 ?.first,
              //                             phones: [
              //                               widget.number!
              //                             ],
              //                             emails: [
              //                               contact[widget.number!]?['emails']
              //                                   ?.first
              //                             ]),
              //                         numberId: widget.id));
              //               }
              //             }
              //           }
              //           if (shareResponse.inventoryUpdate?.isNotEmpty == true &&
              //               mounted) {
              //             BlocCache.getBloc<InventoryBloc>().add(
              //                 InventoryEventUpdate(
              //                     data: shareResponse.inventoryUpdate!,
              //                     toAdd: true));
              //           }
              //         } else {
              //           _onAction(
              //             widget.id,
              //             RelationsStatusEnum.fromString(
              //               relationActionButtonData[_status]!
              //                   .values
              //                   .first['new_status'],
              //             ),
              //             relationActionButtonData[_status]!.keys.first,
              //           );
              //         }
              //       } catch (e) {
              //         rethrow;
              //       }
              //     }),
              ),
        ],
      ),
    );
  }
}
