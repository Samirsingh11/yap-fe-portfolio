import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    this.dense = false,
  }) : super(key: key);

  final SuggestedUser user;
  final bool dense;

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
      child: ListTile(
        dense: widget.dense,
        horizontalTitleGap: 12,
        leading: _user == null
            ? const CircularProgressIndicator()
            : CustomCachedNetworkImage(
                url: null,
                name: _user!.name,
                initials: _user!.initials,
                isCircle: true,
                width: 40,
                height: 40,
              ),
        title: _user == null
            ? Text(
                'Loading...',
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
              )
            : Text(
                _user!.name,
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
              ),
        subtitle: _user!.subtitle == null
            ? null
            : Text(
                _user!.subtitle!,
                style: context.textTheme.paragraphMedium?.copyWith(
                  color: context.tokens.contentTertiaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: SizedBox(
          width: 110, // Adjust the width as per your design
          child: FriendsButton(status: _user!.status, id: _user!.id),
        ),
      ),
    );
  }
}
