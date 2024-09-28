import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:pinput/pinput.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/home/profile/widgets/detailed_suggested_user.dart';
import 'package:yap/features/home/settings/models/transaction_model.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/loading_overlay.dart';

class TransactionHistory extends StatefulWidget {
  const TransactionHistory({super.key});

  static const id = 'TransactionHistory';

  @override
  State<TransactionHistory> createState() => _TransactionHistoryState();
}

class _TransactionHistoryState extends State<TransactionHistory> {
  List<TransactionRecipt> transaction = [];

  bool isLoading = true;

  void _init() async {
    setState(() {
      isLoading = true;
    });
    try {
      final data = await PurchaseRepository.instance.getTransactionHistory();

      setState(() {
        isLoading = false;
        transaction = data;
      });
    } catch (e, s) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });

    Globals.mixpannel?.track(
      'transaction history page landed',
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
        isLoading: isLoading,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 52.h,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              iconSize: 24.h,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            title: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'purchase history',
                style: context.textTheme.labelXLarge
                    ?.copyWith(color: context.tokens.contentPrimaryColor),
              ),
            ),
            titleSpacing: 4.w,
            bottom: appBarButtomBorder(context),
          ),
          body: isLoading
              ? const Center(child: CustomLoader())
              : transaction.isEmpty && !isLoading
                  ? Flexible(
                      child: EmptyStateScreen(
                      title: Constants.transcationScreenEmptyStateTitle,
                      subtitle: Constants.transcationScreenEmptyStateSubTitle,
                      type: 'empty',
                      refPageId: TransactionHistory.id,
                    ))
                  : CustomScrollView(
                      slivers: [
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index < transaction.length) {
                                return Column(children: [
                                  const SizedBox(
                                    height: 12,
                                  ),
                                  singleBox(context, transaction[index])
                                ]);
                              }
                              return null;
                            },
                            childCount: transaction.length,
                          ),
                        ),
                      ],
                    ),
        ));
  }

  Widget singleBox(BuildContext context, TransactionRecipt transaction) {
    return Container(
        height: 164.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      height: 22.h,
                      color: transaction.status.bgColor,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: 4.h, horizontal: 4.w),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              transaction.status.iconPath,
                              width: 14.w,
                              height: 14.h,
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            Text(
                              transaction.status.displayName,
                              style: TextStyle(
                                  fontFamily: 'Visby Round CF',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: transaction.status.textColor),
                            )
                          ],
                        ),
                      )),
                  SizedBox(
                    height: 12.h,
                  ),
                  Text(
                    () {
                      DateFormat formatter = DateFormat("MM-dd-yyyy · h:mma");

                      String formattedDt = formatter.format(transaction.time);

                      return formattedDt;
                    }(),
                    style: context.textTheme.paragraphSmall?.copyWith(
                        color: context.tokens.contentPrimaryColor
                            .withOpacity(0.6)),
                  ),
                  SizedBox(
                    height: 4.h,
                  ),
                  Text(
                    transaction.title,
                    style: context.textTheme.headingMedium?.copyWith(
                        fontSize: 16.sp,
                        color: context.tokens.contentPrimaryColor),
                  ),
                  SizedBox(
                    height: 4.h,
                  ),
                  Text(
                    transaction.subtitle,
                    style: context.textTheme.headingMedium?.copyWith(
                        fontSize: 16.sp,
                        color: context.tokens.contentPrimaryColor),
                  ),
                  SizedBox(
                    height: 16.h,
                  ),
                ],
              ),
            ),
            Divider(
              thickness: 2.h,
              height: 0,
              color: context.theme.dividerTheme.color,
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          'order id:',
                          style: context.textTheme.labelMedium?.copyWith(
                              color: context.tokens.contentTertiaryColor),
                        ),
                        SizedBox(width: 4.w),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(
                                ClipboardData(text: transaction.id));
                            showSuccessSnackBar('content copied to clipboard!');
                          },
                          child: Text(
                            '#${transaction.id}',
                            style: context.textTheme.labelMedium?.copyWith(
                                color: context.tokens.contentTagColor),
                          ),
                        )
                      ],
                    ),
                  ),
                  if (transaction.invoice != null)
                    GestureDetector(
                        onTap: () {
                          launchUrl(
                            Uri.parse(transaction.invoice!),
                            mode: Constants.inAppWebView
                                ? LaunchMode.platformDefault
                                : LaunchMode.externalApplication,
                          );
                        },
                        child: Row(
                          children: [
                            Text(
                              'invoice',
                              style: context.textTheme.labelMedium?.copyWith(
                                  color: context.tokens.contentTertiaryColor),
                            ),
                            SizedBox(
                              width: 4.w,
                            ),
                            Image.asset(
                              'assets/images/download.png',
                              width: 16.w,
                              height: 16.h,
                            )
                          ],
                        ))
                ],
              ),
            ),
            Divider(
              thickness: 4,
              height: 0,
              color: context.theme.dividerTheme.color,
            ),
          ],
        ));
  }
}
