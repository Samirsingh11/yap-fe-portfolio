import 'package:flutter/material.dart';

class ExpandableWidget extends StatefulWidget {
  final Widget child;
  final bool isExpanded;
  final Duration duration;
  final Curve curve;

  const ExpandableWidget({
    Key? key,
    required this.child,
    required this.isExpanded,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeInOut,
  }) : super(key: key);

  @override
  _ExpandableWidgetState createState() => _ExpandableWidgetState();
}

class _ExpandableWidgetState extends State<ExpandableWidget>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: widget.duration,
      curve: widget.curve,
      child: ConstrainedBox(
        constraints:
            widget.isExpanded ? BoxConstraints() : BoxConstraints(maxHeight: 0),
        child: widget.child,
      ),
    );
  }
}
