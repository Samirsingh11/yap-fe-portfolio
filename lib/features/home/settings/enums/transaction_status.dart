import 'package:flutter/material.dart';

enum TransactionStatus {
  success,
  pending,
  failed,
  gift;

  String get displayName => switch (this) {
        gift => 'gift',
        success => 'payment successful',
        failed => 'payment failed',
        pending => 'processing payment',
      };

  String get iconPath => switch (this) {
        gift => 'assets/images/success.png',
        success => 'assets/images/success.png',
        failed => 'assets/images/failed.png',
        pending => 'assets/images/pending.png',
      };

  Color get bgColor => switch (this) {
        gift => const Color(0xffDCFCE7),
        success => const Color(0xffDCFCE7),
        failed => const Color(0xffFEF2F2),
        pending => const Color(0xffFEFAE8),
      };

  Color get textColor => switch (this) {
        gift => const Color(0xff16A34A),
        success => const Color(0xff16A34A),
        failed => const Color(0xffDC2626),
        pending => const Color(0xffCC7802),
      };
}
