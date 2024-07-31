// import 'package:flutter/material.dart';

// class CustomRefreshIndicator extends StatefulWidget {
//   final Widget child;
//   final Future<void> Function() onRefresh;
//   final Widget customLoader;
//   final double refreshTriggerPullDistance;
//   final double loaderHeight;

//   const CustomRefreshIndicator({
//     required this.child,
//     required this.onRefresh,
//     required this.customLoader,
//     this.refreshTriggerPullDistance = 100.0,
//     this.loaderHeight = 60.0,
//     Key? key,
//   }) : super(key: key);

//   @override
//   _CustomRefreshIndicatorState createState() => _CustomRefreshIndicatorState();
// }

// class _CustomRefreshIndicatorState extends State<CustomRefreshIndicator> {
//   final ScrollController _scrollController = ScrollController();
//   bool _isRefreshing = false;
//   double _pullDistance = 0.0;

//   @override
//   void initState() {
//     super.initState();
//     _scrollController.addListener(_scrollListener);
//   }

//   @override
//   void dispose() {
//     _scrollController.removeListener(_scrollListener);
//     _scrollController.dispose();
//     super.dispose();
//   }

//   void _scrollListener() {
//     if (_scrollController.position.pixels == 0 && !_isRefreshing) {
//       setState(() {});
//     }
//   }

//   Future<void> _refresh() async {
//     setState(() {
//       _isRefreshing = true;
//     });

//     await widget.onRefresh();

//     setState(() {
//       _isRefreshing = false;
//       _pullDistance = 0.0;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return NotificationListener<ScrollNotification>(
//       onNotification: (scrollNotification) {
//         if (_scrollController.position.pixels == 0 && !_isRefreshing) {
//           if (scrollNotification is ScrollUpdateNotification) {
//             print(scrollNotification.scrollDelta);
//             setState(() {
//               _pullDistance -= scrollNotification.scrollDelta ?? 0;
//             });
//             if (_pullDistance >= widget.refreshTriggerPullDistance) {
//               _refresh();
//             }
//           }

//           if (scrollNotification is ScrollEndNotification && !_isRefreshing) {
//             setState(() {
//               _pullDistance = 0.0;
//             });
//           }
//         }
//         return false;
//       },
//       child: Stack(
//         children: [
//           SingleChildScrollView(
//             controller: _scrollController,
//             physics: const AlwaysScrollableScrollPhysics(),
//             child: Column(
//               children: [
//                 SizedBox(
//                     height:
//                         _isRefreshing ? widget.loaderHeight : _pullDistance),
//                 widget.child,
//               ],
//             ),
//           ),
//           if (_pullDistance > 0 || _isRefreshing)
//             Positioned(
//               top: 0,
//               left: 0,
//               right: 0,
//               height: _isRefreshing ? widget.loaderHeight : _pullDistance,
//               child: Container(
//                 alignment: Alignment.center,
//                 child: _isRefreshing ? widget.customLoader : const SizedBox(),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
