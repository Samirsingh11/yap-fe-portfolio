import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/share_service.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class FriendsButton extends StatefulWidget {
  const FriendsButton(
      {super.key,
      this.status,
      required this.id,
      this.coverFullSpace,
      this.isInvite,
      required this.pageId,
      this.alignment});

  final int id;
  final String pageId;
  final bool? isInvite;
  final RelationsStatusEnum? status;
  final bool? coverFullSpace;
  final MainAxisAlignment? alignment;

  @override
  _FriendsButtonState createState() => _FriendsButtonState();
}

class _FriendsButtonState extends State<FriendsButton> {
  late RelationsStatusEnum _status;
  late bool _applyGradient;

  @override
  void initState() {
    super.initState();
    _status = widget.status ??
        (BlocProvider.of<RelationsBloc>(context).state as RelationLoaded)
            .data[widget.id] ??
        RelationsStatusEnum.none;
    _applyGradient = [RelationsStatusEnum.approved, RelationsStatusEnum.sent]
            .contains(widget.status)
        ? false
        : true;
  }

  void _onUpdateStatus(RelationsStatusEnum newStatus) {
    if (widget.isInvite == true) {
      return;
    }
    setState(() {
      _status = newStatus;
      _applyGradient = [RelationsStatusEnum.approved, RelationsStatusEnum.sent]
              .contains(newStatus)
          ? false
          : true;
    });
  }

  void _onAction(
      int id, RelationsStatusEnum newStatus, RelationActionTypeEnum action) {
    BlocProvider.of<RelationsBloc>(context)
        .add(RelationUpdateEvent(id: id, action: action, newStatus: newStatus));
  }

  @override
  Widget build(BuildContext context) {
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
            child: GradientButton.compactAndRounded(
                textColor: _applyGradient == false
                    ? context.tokens.contentPrimaryColor
                    : null,
                applyGradient: _applyGradient,
                text: widget.isInvite == true
                    ? 'invite'
                    : relationActionButtonData[_status]!
                        .values
                        .first['title_name']!,
                prefixIcon: widget.isInvite == true
                    ? CustomSvgIcon(
                        'assets/icons/invite.svg',
                        height: 14.h,
                        width: 14.w,
                      )
                    : relationActionButtonData[_status]!.values.first['icon'] !=
                            null
                        ? CustomSvgIcon(
                            relationActionButtonData[_status]!
                                .values
                                .first['icon']!,
                            height: 14.h,
                            width: 14.w,
                          )
                        : null,
                edgeInsets: EdgeInsets.only(
                  top: 8.h,
                  left: 12.w,
                  right: 12.w,
                  bottom: 10.h,
                ),
                onTap: () async {
                  if (widget.isInvite == true) {
                    ShareService().share(
                      pageId: widget.pageId,
                      resourceId: widget.id,
                      text: 'Hey, check out this yap profile!',
                    );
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
                  }
                }),
          ),
        ],
      ),
    );
  }
}
