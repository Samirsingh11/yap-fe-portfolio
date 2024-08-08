import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/add/model/add_friend_response.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/home/add/widgets/friends_button.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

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
            return previous.data[widget.user.id] ==
                current.data[widget.user.id];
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
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 8.h,
          ),
          child: Row(
            children: [
              _user == null
                  ? const CircularProgressIndicator()
                  : _user!.photoBuff != null
                      ? Container(
                          decoration: BoxDecoration(shape: BoxShape.circle),
                          child: Image(
                            image: MemoryImage(_user!.photoBuff!),
                            width: 40.w,
                            height: 40.h,
                            errorBuilder: (context, error, stackTrace) {
                              return CustomCachedNetworkImage(
                                url: _user!.profilePic,
                                name: _user!.name,
                                initials: _user!.initials,
                                isCircle: true,
                                width: 40.w,
                                height: 40.h,
                              );
                            },
                          ),
                        )
                      : CustomCachedNetworkImage(
                          url: _user!.profilePic,
                          name: _user!.name,
                          initials: _user!.initials,
                          isCircle: true,
                          width: 40.w,
                          height: 40.h,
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
                              style: context.textTheme.labelLarge?.copyWith(
                                color: context.tokens.contentPrimaryColor,
                              ),
                            ),
                            if (_user!.subtitle != 'null' &&
                                _user!.subtitle != null) ...[
                              SizedBox(height: 4.h),
                              Text(
                                _user!.subtitle!,
                                style:
                                    context.textTheme.paragraphMedium?.copyWith(
                                  color: context.tokens.contentTertiaryColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ]
                          ],
                        )),
              // SizedBox(width: 12.w), // Gap between text and button
              SizedBox(
                width: 110.w,
                child: FriendsButton(
                    number: _user?.number,
                    status: _user!.status,
                    pageId: widget.fromPageId,
                    id: _user!.id,
                    isInvite: widget.isInvite),
              ),
            ],
          ),
        ));
  }
}
