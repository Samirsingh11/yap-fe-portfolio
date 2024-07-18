import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/bottom_sheet/bloc/bottom_sheet_bloc.dart';
import 'package:yap/widgets/loading_overlay.dart';

bool getCustomBottomSheetLoadingStatus(
  BuildContext context, {
  bool listen = true,
}) {
  return BlocProvider.of<BottomSheetBloc>(
    context,
    listen: listen,
  ).state is BottomSheetLoading;
}

void startCustomBottomSheetLoading(BuildContext context) {
  BlocProvider.of<BottomSheetBloc>(
    context,
    listen: false,
  ).add(const BottomSheetStartLoading());
}

void stopCustomBottomSheetLoading(BuildContext context) {
  BlocProvider.of<BottomSheetBloc>(
    context,
    listen: false,
  ).add(const BottomSheetStopLoading());
}

Future<T?> showCustomBottomSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext) builder,
  Color? backgroundColor,
  bool showCrossButton = true,
  bool showSheetGlobalLoader = true,
  bool wrapWithBottomSheet = true,
  bool isScrollControlled = true,
  bool enableDrag = true,
  bool isDismissible = true,
  Widget Function(BuildContext)? sheetHeaderBuilder,
}) async {
  return await showModalBottomSheet<T>(
    context: context,
    elevation: 0,
    enableDrag: enableDrag,
    isDismissible: isDismissible,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
    ),
    builder: (context) => wrapWithBottomSheet
        ? CustomBottomSheet(
            isDismissible: isDismissible,
            showCrossButton: showCrossButton,
            showSheetGlobalLoader: showSheetGlobalLoader,
            backgroundColor: backgroundColor,
            builder: builder,
            sheetHeaderBuilder: sheetHeaderBuilder,
          )
        : builder(context),
  );
}

Future<T?> showFullScreenDraggableSheet<T>({
  required BuildContext context,
  required Widget Function(ScrollController) child,
  double minChildRatio = 0.8,
  bool showGlobalSheetLoader = true,
}) async {
  return await showModalBottomSheet<T>(
    context: context,
    enableDrag: true,
    isScrollControlled: true,
    useSafeArea: true,
    elevation: 0,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(),
    builder: (context) => _FullScreenBottomSheet(
      context: context,
      child: child,
      minChildRatio: minChildRatio,
      showGlobalSheetLoader: showGlobalSheetLoader,
    ),
  );
}

class _FullScreenBottomSheet extends StatelessWidget {
  final BuildContext context;
  final Widget Function(ScrollController) child;
  final double minChildRatio;
  final bool showGlobalSheetLoader;

  const _FullScreenBottomSheet({
    required this.context,
    required this.child,
    required this.minChildRatio,
    required this.showGlobalSheetLoader,
  });

  @override
  Widget build(BuildContext context) {
    final double keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => {Navigator.pop(context)},
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: DraggableScrollableSheet(
          minChildSize: minChildRatio,
          maxChildSize: keyboardHeight > 0 ? 0.95 : minChildRatio,
          initialChildSize: keyboardHeight > 0 ? 0.95 : minChildRatio,
          builder: (context, scrollController) => ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Scaffold(
              backgroundColor:
                  Theme.of(context).bottomSheetTheme.backgroundColor,
              body: Padding(
                padding: EdgeInsets.only(
                  bottom: (!kIsWeb && Platform.isIOS)
                      ? MediaQuery.paddingOf(context).bottom
                      : 0,
                ),
                child: child(scrollController),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomBottomSheet extends StatelessWidget {
  const CustomBottomSheet({
    super.key,
    required this.builder,
    this.showSheetGlobalLoader = true,
    this.showCrossButton = true,
    this.backgroundColor,
    this.sheetHeaderBuilder,
    this.isDismissible = true,
  });

  final Widget Function(BuildContext) builder;
  final bool showSheetGlobalLoader;
  final bool showCrossButton;
  final Color? backgroundColor;
  final Widget Function(BuildContext)? sheetHeaderBuilder;
  final bool isDismissible;

  @override
  Widget build(BuildContext context) {
    return _BottomSheet(
      isDismissible: isDismissible,
      backgroundColor: backgroundColor,
      showCrossButton: showCrossButton,
      showSheetGlobalLoader: showSheetGlobalLoader,
      sheetHeader:
          sheetHeaderBuilder == null ? null : sheetHeaderBuilder!(context),
      child: builder(context),
    );
  }
}

class _BottomSheet extends StatefulWidget {
  final Widget child;
  final bool showCrossButton;
  final bool showSheetGlobalLoader;
  final Color? backgroundColor;
  final Widget? sheetHeader;
  final bool isDismissible;

  const _BottomSheet({
    this.backgroundColor,
    required this.child,
    required this.showCrossButton,
    required this.showSheetGlobalLoader,
    this.sheetHeader,
    this.isDismissible = true,
  });

  @override
  State<_BottomSheet> createState() => _BottomSheetState();
}

class _BottomSheetState extends State<_BottomSheet> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void initState() {
    if (getCustomBottomSheetLoadingStatus(context, listen: false)) {
      stopCustomBottomSheetLoading(context);
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BottomSheetBloc, BottomSheetState>(
      builder: (context, state) {
        return LoadingOverlay(
          isLoading: state is BottomSheetLoading,
          showCircularLoader: widget.showSheetGlobalLoader,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Dialog(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    alignment: Alignment.bottomCenter,
                    clipBehavior: Clip.hardEdge,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    insetPadding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        if (widget.showCrossButton) ...{
                          CircleAvatar(
                            radius: 17.5,
                            backgroundColor: Theme.of(
                              context,
                            ).bottomSheetTheme.backgroundColor,
                            child: IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(
                                Icons.close,
                                size: 12.5,
                                color: context.tokens.contentPrimaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        },
                        if (widget.sheetHeader != null) widget.sheetHeader!,
                        Container(
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            color: widget.backgroundColor ??
                                Theme.of(context)
                                    .bottomSheetTheme
                                    .backgroundColor,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                          child: widget.child,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
