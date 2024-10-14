import 'dart:collection';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class CustomBottomSheet {
  static final Queue<_BottomSheetItem> _bottomSheetQueue =
      Queue<_BottomSheetItem>();
  static bool _isBottomSheetOpen = false;

  static void show(
      {required BuildContext context,
      required WidgetBuilder builder,
      Color backgroundColor = Colors.white,
      bool showCrossButton = false,
      bool showSheetGlobalLoader = false,
      VoidCallback? whenComplete,
      bool wrapWithBottomSheet = false,
      bool isScrollControlled = false,
      bool enableDrag = true,
      bool isDismissible = true,
      bool shouldInvokeDismissCallbackOnInternalDismiss = true,
      Widget? headHoveringWidgets,
      int headHoveringWidgetsDistance = 20}) {
    _bottomSheetQueue.addLast(_BottomSheetItem(
        context: context,
        builder: builder,
        backgroundColor: backgroundColor,
        showCrossButton: showCrossButton,
        showSheetGlobalLoader: showSheetGlobalLoader,
        whenComplete: whenComplete,
        wrapWithBottomSheet: wrapWithBottomSheet,
        isScrollControlled: isScrollControlled,
        enableDrag: enableDrag,
        isDismissible: isDismissible,
        headHoveringWidgetsDistance: headHoveringWidgetsDistance,
        shouldInvokeDismissCallbackOnInternalDismiss:
            shouldInvokeDismissCallbackOnInternalDismiss,
        headHoveringWidgets: headHoveringWidgets ?? const SizedBox.shrink()));

    if (!_isBottomSheetOpen) {
      _showNextBottomSheet();
    }
  }

  static void _showNextBottomSheet() {
    if (_bottomSheetQueue.isNotEmpty) {
      final item = _bottomSheetQueue.removeFirst();
      _isBottomSheetOpen = true;

      showModalBottomSheet(
        context: item.context,
        isScrollControlled: true,
        enableDrag: item.enableDrag,
        isDismissible: item.isDismissible,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      if (item.isDismissible) {
                        Navigator.of(context).pop();
                        item.shouldInvokeDismissCallbackOnInternalDismiss =
                            true;
                      }
                    },
                    child: BackdropFilter(
                      filter: ImageFilter.compose(
                        outer: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                        inner: ColorFilter.mode(
                          Colors.black.withOpacity(0.6),
                          BlendMode.srcATop,
                        ),
                      ),
                      child: Container(
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (item.headHoveringWidgets != null) ...[
                        item.headHoveringWidgets!,
                        SizedBox(height: item.headHoveringWidgetsDistance * 1.h)
                      ],
                      Container(
                        width: MediaQuery.of(context).size.width,
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.9,
                        ),
                        decoration: BoxDecoration(
                          color: item.backgroundColor,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (item.showCrossButton)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.close),
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                  ),
                                ],
                              ),
                            SizedBox(
                              height: 24.h,
                              child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomSvgIcon(
                                      'assets/icons/bottom_nav_bar_top.svg',
                                      width: 36.w,
                                      height: 4.h,
                                    ),
                                  ]),
                            ),
                            Flexible(
                              child: SingleChildScrollView(
                                child: item.builder(context),
                              ),
                            ),
                            if (item.showSheetGlobalLoader) ...[
                              Divider(),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(),
                              ),
                            ],
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ).whenComplete(() {
        _isBottomSheetOpen = false;
        if (item.shouldInvokeDismissCallbackOnInternalDismiss)
          item.whenComplete?.call();
        _showNextBottomSheet();
      });
    }
  }
}

class _BottomSheetItem {
  final BuildContext context;
  final WidgetBuilder builder;
  final Color backgroundColor;
  final bool showCrossButton;
  final bool showSheetGlobalLoader;
  final VoidCallback? whenComplete;
  final bool wrapWithBottomSheet;
  final bool isScrollControlled;
  final bool enableDrag;
  final bool isDismissible;
  bool shouldInvokeDismissCallbackOnInternalDismiss;
  final Widget? headHoveringWidgets;
  final int headHoveringWidgetsDistance;

  _BottomSheetItem(
      {required this.context,
      required this.builder,
      required this.backgroundColor,
      required this.showCrossButton,
      required this.showSheetGlobalLoader,
      required this.whenComplete,
      required this.wrapWithBottomSheet,
      required this.isScrollControlled,
      required this.enableDrag,
      required this.isDismissible,
      required this.shouldInvokeDismissCallbackOnInternalDismiss,
      required this.headHoveringWidgetsDistance,
      this.headHoveringWidgets});
}
