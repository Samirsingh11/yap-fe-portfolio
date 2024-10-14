import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomToggle extends ChangeNotifier {
  late PageController pageController;
  bool _isFirstOptionSelected;

  CustomToggle({bool initiallyFirstOptionSelected = true})
      : _isFirstOptionSelected = initiallyFirstOptionSelected {
    pageController =
        PageController(initialPage: initiallyFirstOptionSelected ? 0 : 1);
  }

  bool get isFirstOptionSelected => _isFirstOptionSelected;

  void toggleSelection() {
    _isFirstOptionSelected = !_isFirstOptionSelected;
    if (pageController.hasClients) {
      pageController.animateToPage(
        _isFirstOptionSelected ? 0 : 1,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}

class CustomToggleWidget extends StatefulWidget {
  final CustomToggle controller;
  final Widget firstOptionActiveWidget;
  final Widget firstOptionInactiveWidget;
  final Widget secondOptionActiveWidget;
  final Widget secondOptionInactiveWidget;
  final double width;
  final double height;
  final BorderRadius borderRadius;

  CustomToggleWidget({
    Key? key,
    required this.controller,
    required this.firstOptionActiveWidget,
    required this.firstOptionInactiveWidget,
    required this.secondOptionActiveWidget,
    required this.secondOptionInactiveWidget,
    this.width = 200,
    this.height = 40,
    BorderRadius? borderRadius,
  })  : this.borderRadius = borderRadius ?? BorderRadius.circular(height / 2),
        super(key: key);

  @override
  _CustomToggleWidgetState createState() => _CustomToggleWidgetState();
}

class _CustomToggleWidgetState extends State<CustomToggleWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {}); // This will ensure the PageController is attached
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: widget.borderRadius,
      ),
      child: Stack(
        children: [
          // Animated background
          // AnimatedBuilder(
          //   animation: widget.controller.pageController,
          //   builder: (context, child) {
          //     double offset = 0.0;
          //     if (widget.controller.pageController.hasClients) {
          //       offset =
          //           widget.controller.pageController.page! * (widget.width / 2);
          //     }
          //     return Positioned(
          //       left: offset,
          //       child: child!,
          //     );
          //   },
          //   child: Container(
          //     width: widget.width / 2,
          //     height: widget.height,
          //     decoration: BoxDecoration(
          //       color: Colors.white,
          //       borderRadius: widget.borderRadius,
          //       boxShadow: [
          //         BoxShadow(
          //           color: Colors.black.withOpacity(0.1),
          //           blurRadius: 4,
          //           offset: Offset(0, 2),
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
          // Toggle options
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (!widget.controller.isFirstOptionSelected) {
                          widget.controller.toggleSelection();
                        }
                      },
                      child: AnimatedBuilder(
                        animation: widget.controller,
                        builder: (context, child) {
                          return Center(
                            child: widget.controller.isFirstOptionSelected
                                ? widget.firstOptionActiveWidget
                                : widget.firstOptionInactiveWidget,
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (widget.controller.isFirstOptionSelected) {
                          widget.controller.toggleSelection();
                        }
                      },
                      child: AnimatedBuilder(
                        animation: widget.controller,
                        builder: (context, child) {
                          return Center(
                            child: widget.controller.isFirstOptionSelected
                                ? widget.secondOptionInactiveWidget
                                : widget.secondOptionActiveWidget,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              )),
        ],
      ),
    );
  }
}
