import 'dart:ui';

import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class CustomBottomSheet {
  static void show({
    required BuildContext context,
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
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Always set to true to handle keyboard
      enableDrag: enableDrag,
      isDismissible: isDismissible,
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
                    Navigator.of(context).pop();
                    shouldInvokeDismissCallbackOnInternalDismiss = true;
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
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                  ),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showCrossButton)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: Icon(Icons.close),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      SizedBox(
                        height: 24.h,
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomSvgIcon(
                                'assets/icons/buttom_nav_bar_top.svg',
                                width: 36.w,
                                height: 4.h,
                              ),
                            ]),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          child: builder(context),
                        ),
                      ),
                      if (showSheetGlobalLoader) ...[
                        Divider(),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      if (shouldInvokeDismissCallbackOnInternalDismiss) whenComplete?.call();
    });
  }
}
