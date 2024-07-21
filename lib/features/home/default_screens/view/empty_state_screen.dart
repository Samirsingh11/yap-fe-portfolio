import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_loader.dart';

class EmptyStateScreen extends StatefulWidget {
  const EmptyStateScreen({
    super.key,
    required this.title,
    required this.subtitle,
    this.enablePullDownToRefresh = true,
    this.onRefresh,
  });

  static const id = 'EmptyStateScreen';

  final String title;
  final String? subtitle;
  final bool enablePullDownToRefresh;
  final Future<void> Function()? onRefresh;

  @override
  State<EmptyStateScreen> createState() => _EmptyStateScreenState();
}

class _EmptyStateScreenState extends State<EmptyStateScreen> {
  bool _isLoading = false;

  Future<void> _handleRefresh() async {
    setState(() {
      _isLoading = true;
    });
    if (widget.onRefresh != null) {
      await widget.onRefresh!();
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/dick_mobile.png',
            width: 127.83.w,
            height: 160.h,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Text(
              widget.title,
              style: context.textTheme.labelLarge
                  ?.copyWith(color: context.tokens.contentPrimaryColor),
            ),
          ),
          if (widget.subtitle != null)
            Text(
              widget.subtitle!,
              style: context.textTheme.labelLarge
                  ?.copyWith(color: context.tokens.contentTertiaryColor),
            ),
        ],
      ),
    );

    return Scaffold(
      body: widget.enablePullDownToRefresh
          ? CustomScrollView(
              slivers: [
                CupertinoSliverRefreshControl(
                  onRefresh: _handleRefresh,
                  builder: (context, refreshState, pulledExtent,
                      refreshTriggerPullDistance, refreshIndicatorExtent) {
                    return const Center(
                      child: CustomLoader(),
                    );
                  },
                ),
                SliverFillRemaining(
                  child: Center(
                    child: _isLoading ? const CustomLoader() : content,
                  ),
                ),
              ],
            )
          : Center(child: content),
    );
  }
}
