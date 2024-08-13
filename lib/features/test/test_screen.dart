import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/widgets/custom_invite_card.dart';
import 'package:yap/widgets/custom_popup_widget.dart';
import 'package:yap/widgets/image_handler.dart';

class TestScreen extends StatelessWidget {
  static const id = 'TestScreen';
  const TestScreen({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return InviteProfileQeCard(context, title: 'Samir singh');
  }
}
