import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class FriendsButton extends StatefulWidget {
  const FriendsButton({super.key, required this.status, required this.id});

  final int id;
  final RelationsStatusEnum status;

  @override
  _FriendsButtonState createState() => _FriendsButtonState();
}

class _FriendsButtonState extends State<FriendsButton> {
  late RelationsStatusEnum _status;
  late bool _applyGradient;

  @override
  void initState() {
    super.initState();
    _status = widget.status;
    _applyGradient = [RelationsStatusEnum.approved, RelationsStatusEnum.sent]
            .contains(widget.status)
        ? false
        : true;
  }

  void _onUpdateStatus(RelationsStatusEnum newStatus) {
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
      child: Flex(
        direction:
            Axis.horizontal, // or Axis.vertical depending on your layout needs
        children: [
          Expanded(
            child: OverflowBox(
              maxWidth: double.infinity,
              child: GradientButton.compactAndRounded(
                disabledTextColor: _applyGradient == false
                    ? context.tokens.contentPrimaryColor
                    : null,
                applyGradient: _applyGradient,
                text: relationActionButtonData[_status]!
                    .values
                    .first['title_name']!,
                prefixIcon:
                    relationActionButtonData[_status]!.values.first['icon'] !=
                            null
                        ? CustomSvgIcon(
                            relationActionButtonData[_status]!
                                .values
                                .first['icon']!,
                            height: 14,
                            width: 14,
                          )
                        : null,
                onTap: () async {
                  print('${_status} ${relationActionButtonData[_status]}');
                  _onAction(
                    widget.id,
                    RelationsStatusEnum.fromString(
                      relationActionButtonData[_status]!
                          .values
                          .first['new_status'],
                    ),
                    relationActionButtonData[_status]!.keys.first,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
