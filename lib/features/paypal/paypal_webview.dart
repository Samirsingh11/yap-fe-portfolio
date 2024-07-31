// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_fgbg/flutter_fgbg.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import 'package:yap/features/paypal/payments_repository.dart';
// import 'package:yap/utils/custom_bloc_observer.dart';
// import 'package:yap/utils/globals.dart';
// import 'package:yap/utils/logger.dart';

// class PayPalPaymentsScreen extends StatefulWidget {
//   static const id = 'PayPalPaymentsScreen';

//   const PayPalPaymentsScreen({
//     super.key,
//     required this.amountInUSD,
//     this.productId,
//     required this.productName,
//     this.onSuccess,
//     this.onFailure,
//     this.productDescription,
//     this.txnDetailsGetter,
//     this.transactionVerifier,
//     this.pendingPaymentsCaller,
//     this.productImage,
//   });

//   final double amountInUSD;
//   final String? productId;
//   final String productName;
//   final String? productDescription;
//   final String? productImage;
//   final Future<Map<String, String>> Function()? txnDetailsGetter;
//   final Future<void> Function(String)? transactionVerifier;
//   final Future<void> Function(BuildContext)? pendingPaymentsCaller;
//   final VoidCallback? onSuccess;
//   final VoidCallback? onFailure;

//   static bool isVisible = false;

//   @override
//   State<PayPalPaymentsScreen> createState() => _PayPalPaymentsScreenState();
// }

// class _PayPalPaymentsScreenState extends State<PayPalPaymentsScreen> {
//   @override
//   void setState(VoidCallback fn) {
//     if (mounted) super.setState(fn);
//   }

//   late final WebViewController _controller;
//   bool isHandled = false;

//   String? webViewUrl;
//   String? txnId;

//   Future<bool> _initialize() async {
//     final detailsGetter = widget.txnDetailsGetter ??
//         () => PaymentsRepository.instance.getPayPalTxnInitDetails(
//               price: widget.amountInUSD,
//               productId: widget.productId!,
//             );

//     try {
//       final details = await detailsGetter();

//       _controller = WebViewController()
//         ..setJavaScriptMode(JavaScriptMode.unrestricted)
//         ..setNavigationDelegate(
//           NavigationDelegate(
//             onPageStarted: (url) => _handleUrl(url),
//             onPageFinished: (url) => _handleUrl(url),
//             onWebResourceError: (e) {
//               handleError(
//                 e,
//                 id: '${PayPalPaymentsScreen.id}.onWebResourceError',
//                 showSnackBar: false,
//               );
//             },
//           ),
//         );

//       txnId = details['id'];
//       webViewUrl = details['url'];

//       log<PayPalPaymentsScreen>(msg: 'Txn ID: $txnId');

//       _controller.loadRequest(Uri.parse(webViewUrl!));
//       setState(() {});

//       return true;
//     } catch (e, s) {
//       handleError(
//         e,
//         stackTrace: s,
//         id: '${PayPalPaymentsScreen.id}._initialize',
//         showSnackBar: false,
//       );
//       if (mounted && Navigator.canPop(context)) {
//         safePop(context);
//       }

//       return false;
//     }
//   }

//   Future<void> _verifyPayment() async {
//     // Globals.skipNextFGBGHandlerExecution = false;

//     try {
//       if (widget.transactionVerifier != null) {
//         await widget.transactionVerifier!(txnId!);
//       } else {
//         final user = await PaymentsRepository.instance.verifyPayPalPayment(
//           payPalTxnId: txnId!,
//         );

//         if (!mounted) return;
//         BlocProvider.of<AuthBloc>(
//           context,
//           listen: false,
//         ).add(AuthSetUser(user));
//       }

//       log<PayPalPaymentsScreen>(msg: 'Payment Success!');

//       if (mounted && Navigator.canPop(context)) {
//         safePop(context, true);
//       }
//       widget.onSuccess?.call();
//     } catch (e, s) {
//       log<PayPalPaymentsScreen>(
//         msg: 'Payment Failed!',
//         error: e,
//         stackTrace: s,
//       );

//       if (mounted) {
//         if (widget.pendingPaymentsCaller != null) {
//           await widget.pendingPaymentsCaller!(context);
//         } else {
//           await callPendingOrderIdsApi(context, force: true);
//         }
//       }

//       if (mounted && Navigator.canPop(context)) {
//         safePop(context, false);
//       }
//       widget.onFailure?.call();
//     }
//   }

//   void _init() async {
//     final success = await _initialize();
//     if (!success) return;
//   }

//   @override
//   void initState() {
//     PayPalPaymentsScreen.isVisible = true;
//     Globals.skipNextFGBGHandlerExecution = true;

//     _init();
//     super.initState();
//   }

//   void _handleUrl(String? url, {bool forceVerify = false}) {
//     if (forceVerify || url == Constants.payPalRedirectUrl) {
//       if (isHandled) return;

//       isHandled = true;
//       Globals.skipNextFGBGHandlerExecution = false;

//       setState(() => webViewUrl = null);
//       _verifyPayment();
//     }
//   }

//   @override
//   void dispose() {
//     PayPalPaymentsScreen.isVisible = false;
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return FGBGNotifier(
//       onEvent: (event) async {
//         if (event == FGBGType.foreground) {
//           Globals.skipNextFGBGHandlerExecution = true;

//           final currentUrl = await _controller.currentUrl();
//           if (currentUrl != null) _handleUrl(currentUrl);
//         }
//       },
//       child: CustomSafeArea(
//         top: webViewUrl != null,
//         bottom: webViewUrl != null,
//         child: webViewUrl == null
//             ? LoadingOverlay(
//                 isLoading: true,
//                 child: Scaffold(
//                   body: const SizedBox.expand(),
//                   bottomNavigationBar: Padding(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: 20.w,
//                     ).copyWith(bottom: 0.075.sh),
//                     child: Text(
//                       'Please do not close the app!',
//                       textAlign: TextAlign.center,
//                       style: Theme.of(context).textTheme.titleSmall,
//                     ),
//                   ),
//                 ),
//               )
//             : Scaffold(
//                 appBar: AppBar(
//                   leading: BackButton(
//                     onPressed: () => _handleUrl(null, forceVerify: true),
//                   ),
//                 ),
//                 body: WillPopScope(
//                   onWillPop: () async {
//                     _handleUrl(null, forceVerify: true);
//                     return false;
//                   },
//                   child: WebViewWidget(controller: _controller),
//                 ),
//               ),
//       ),
//     );
//   }
// }
