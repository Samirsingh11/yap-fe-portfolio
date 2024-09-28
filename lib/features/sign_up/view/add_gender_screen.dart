import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/sign_up/bloc/sign_up_bloc.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/features/sign_up/view/add_profile_pic.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/globals.dart';

class AddGenderScreen extends StatefulWidget {
  const AddGenderScreen({super.key});

  static const id = 'AddGenderScreen';

  @override
  State<AddGenderScreen> createState() => _AddGenderScreenState();
}

class _AddGenderScreenState extends State<AddGenderScreen> {
  Gender? selectedGender;

  void _checkDataAndNavigate() {
    final state = BlocCache.getBloc<AuthBloc>().state;

    if (state is AuthAuthenticated) {
      final gender = state.user.gender;

      if (gender != null) {
        BlocProvider.of<SignUpBloc>(context).add(
          SignUpAddGender(state.user.id, gender: gender),
        );

        selectedGender = Gender.fromJson(gender);
        setState(() {});
        Navigator.pushNamed(context, AddProfilePic.id);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkDataAndNavigate();
    });

    Globals.mixpannel?.track(
      'add gender page landed',
    );
  }

  Widget _buildItem(Gender gender) {
    return Expanded(
      child: Column(
        children: [
          InkWell(
            onTap: () {
              final user =
                  BlocCache.getBloc<AuthBloc>().getCurrentUser(context);
              if (user != null) {
                BlocProvider.of<SignUpBloc>(context).add(
                  SignUpAddGender(user.id, gender: gender.apiString),
                );

                selectedGender = gender;
                setState(() {});

                Navigator.pushNamed(context, AddProfilePic.id);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: selectedGender == gender
                    ? context.tokens.surfaceTertiaryColor
                    : context.tokens.surfaceSecondaryColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(gender.assetPath),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            gender.name,
            style: context.textTheme.labelLarge?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 52.h,
      ),
      body: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          SizedBox(height: 108.h),
          Text(
            'what’s your gender?',
            textAlign: TextAlign.center,
            style: context.textTheme.headlineLarge?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildItem(Gender.boy),
              const SizedBox(width: 12),
              _buildItem(Gender.girl),
              const SizedBox(width: 12),
              _buildItem(Gender.nonbinary),
            ],
          )
        ],
      ),
    );
  }
}
