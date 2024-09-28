import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/widgets/friends_button.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/image_handler.dart';

class SuggestedUserTile extends StatelessWidget {
  const SuggestedUserTile(
      {super.key,
      required this.user,
      required this.fromPageId,
      required this.selfUserId});

  final SuggestedUser user;
  final String fromPageId;

  final int selfUserId;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () async {
          if (user.number == null) {
            Globals.mixpannel?.track('clicked on suggested profile');
            Navigator.pushNamed(context, ProfileScreen.id,
                arguments: {'userId': user.id});
          } else {
            Globals.mixpannel?.track('clicked on suggested number',
                properties: {'no_use': true});
            // try {
            //   if (true) {
            //     final shareResponse = await ShareService().share(
            //       pageId: fromPageId,
            //       resourceId: user.id,
            //       text: Constants().friendsTileShareTextFunc(),
            //     );
            //     if (shareResponse.shareServiceResponse.status ==
            //         ShareResultStatus.success) {
            //       final shareState = BlocCache.getBloc<InviteBloc>().state;

            //       if (shareState is! InviteStateLoaded) {
            //         () async {
            //           final contact = await ContactsService.getInstance()
            //               .getContactsDetails(
            //                   numbers: [user.number!], userId: selfUserId!);

            //           BlocCache.getBloc<InviteBloc>().add(
            //               InviteEventInitialize(
            //                   inviteScreenData: null,
            //                   toInviteScreenData: null,
            //                   contact: [
            //                 YapContact(
            //                     displayName:
            //                         contact[user.number!]?['names']?.first,
            //                     phones: [
            //                       user.number!
            //                     ],
            //                     emails: [
            //                       contact[user.number!]?['emails']?.first
            //                     ])
            //               ],
            //                   numberId: {
            //                 user.id: 1
            //               }));
            //         }();
            //       }

            //       if (shareState is InviteStateLoaded) {
            //         final contact = await ContactsService.getInstance()
            //             .getContactsDetails(
            //                 numbers: [user.number!], userId: selfUserId!);
            //         if (contact[user.number!] != null) {
            //           BlocCache.getBloc<InviteBloc>().add(
            //               InviteEventUpdateInvite(
            //                   contact: YapContact(
            //                       displayName:
            //                           contact[user.number!]?['names']?.first,
            //                       phones: [
            //                         user.number!
            //                       ],
            //                       emails: [
            //                         contact[user.number!]?['emails']?.first
            //                       ]),
            //                   numberId: user.id));
            //         }
            //       }
            //     }
            //     if (shareResponse.inventoryUpdate?.isNotEmpty == true) {
            //       BlocCache.getBloc<InventoryBloc>().add(
            //           InventoryEventUpdate(
            //               data: shareResponse.inventoryUpdate!, toAdd: true));
            //     }
            //   }
            // } catch (e) {
            //   rethrow;
            // }
          }
        },
        child: Container(
          width: 140.w,
          // height: 165.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: context.tokens.borderPrimary),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomImageHandler(
                  imageUrl: user.profilePic,
                  fullName: user.name,
                  width: 48.w,
                  height: 48.h,
                  fontSizeFor: 48,
                  gradientNum: user.gradientNum ?? 1),
              SizedBox(height: 8.h),
              Text(
                user.title ?? '',
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2.h),
              Text(
                user.subtitle ?? '',
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.tokens.contentTertiaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 8.h),
              // GradientButton.compactAndRounded(
              //   text: 'add',
              //   prefixIcon: const CustomSvgIcon(
              //     'assets/icons/add-user.svg',
              //     height: 14,
              //     width: 14,
              //   ),
              //   onTap: () {},
              // ),
              FriendsButton(
                status: user.status,
                pageId: fromPageId,
                recipient: Recipient.suggestedUser(user),
                id: user.id,
                isInvite: user.number != null,
                number: user.number,
                alignment: MainAxisAlignment.center,
                coverFullSpace: true,
              ),
            ],
          ),
        ));
  }
}
