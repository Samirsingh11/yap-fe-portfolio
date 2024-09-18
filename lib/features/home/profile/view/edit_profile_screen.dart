import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/profile/bloc/other_user_map_bloc.dart';
import 'package:yap/features/home/profile/model/update_user.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/features/home/profile/widgets/edit_screen_input_text.dart';
import 'package:yap/features/onboarding/model/institution.dart';
import 'package:yap/features/onboarding/view/enter_grade_screen.dart';
import 'package:yap/features/onboarding/view/pick_institution_screen.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/services/location_service.dart';
import 'package:yap/services/s3_upload_handler.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/generate_name.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/edit_profile_avatar.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/loading_overlay.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;
  final Future<void> Function({bool? forceRefresh}) refreshFunc;

  const EditProfileScreen(
      {super.key, required this.user, required this.refreshFunc});

  static const id = 'EditProfileScreen';

  @override
  State<EditProfileScreen> createState() => _EditProfileScreen();
}

class _EditProfileScreen extends State<EditProfileScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  final FocusNode firstNameFN = FocusNode();
  final FocusNode lastNameFN = FocusNode();

  File? selectedImage;
  User? _user;
  User updatedUser = User(id: 1);

  bool showSave = false;
  bool screenLoading = false;

  File? profilePic;

  Map<String, bool> showedWarning = {};
  // Future<void> _updateImage(File? file) async {
  //   setState(() => selectedImage = file);
  //   String? path;
  //   if (file != null) {
  //     path = await storeFileInTempDirectory(file);
  //   }
  //   // ignore: use_build_context_synchronously
  //   // final user = AuthBloc.getCurrentUser(context);
  //   final user = BlocCache.getBloc<AuthBloc>().getCurrentUser(context);
  //   (BlocCache.getBloc<AuthBloc>().state as AuthAuthenticated)
  //       .user
  //       .copyWith(profilePic: path);
  // }

  Future<void> _updateImage(File? file) async {
    String? path = 'null';
    if (file != null) {
      path = await storeFileInTempDirectory(file);
    }
    updatedUser = updatedUser.copyWith(profilePic: path);
    bool? saveBtn = _saveButtonActive(updatedUser);
    setState(() {
      showSave = saveBtn ?? showSave;
      updatedUser = updatedUser;
      selectedImage = file;
    });
  }

  bool? _saveButtonActive(User _updatedUser) {
    bool setStateBool = false;
    if (_updatedUser.firstName != null &&
        _updatedUser.firstName != _user!.firstName) {
      setStateBool = true;
    }
    if (_updatedUser.lastName != null &&
        _updatedUser.lastName != _user!.lastName) {
      setStateBool = true;
    }

    if (_updatedUser.snapId != null && _updatedUser.snapId != _user!.snapId) {
      setStateBool = true;
    }

    if (_updatedUser.gender != null && _updatedUser.gender != _user!.gender) {
      setStateBool = true;
    }

    if (_updatedUser.phaseOfLife?.gradeStatus != null &&
        _updatedUser.phaseOfLife!.gradeStatus !=
            _user!.phaseOfLife!.gradeStatus) {
      setStateBool = true;
    }

    if (_updatedUser.phaseOfLife?.institution?.id != null &&
        _updatedUser.phaseOfLife!.institution!.id !=
            _user!.phaseOfLife!.institution!.id) {
      setStateBool = true;
    }

    if (_updatedUser.profilePic != null &&
        _updatedUser.profilePic != _user!.profilePic) {
      setStateBool = true;
    }

    if (_updatedUser.firstName != null &&
        _updatedUser.firstName?.isEmpty == true) {
      setStateBool = false;
    }

    if (showSave != setStateBool) {
      return setStateBool;
    }
  }

  bool _checkCanChange(String fieldName,
      {VoidCallback? onGotItCall, VoidCallback? onDismissCall}) {
    bool canChange = false;

    int diff = 1;
    String? customText;

    switch (fieldName) {
      case 'first name':
        diff = (_user!.firstNameChangeCount ?? 0) -
            Constants.lateInitFirstNameChangeCount;
        canChange = (_user!.firstNameChangeCount ?? 0) >=
                Constants.lateInitFirstNameChangeCount
            ? false
            : true;
        break;
      case 'last name':
        diff = (_user!.lastNameChangeCount ?? 0) -
            Constants.lateInitLastNameChangeCount;
        canChange = (_user!.lastNameChangeCount ?? 0) >=
                Constants.lateInitLastNameChangeCount
            ? false
            : true;
        break;
      case 'gender':
        diff = (_user!.genderChangeCount ?? 0) -
            Constants.lateInitGenderChangeCount;
        canChange = (_user!.genderChangeCount ?? 0) >=
                Constants.lateInitGenderChangeCount
            ? false
            : true;
        break;

      case 'grade':
        diff =
            (_user!.gradeChangeCount ?? 0) - Constants.lateInitGradeChangeCount;
        canChange =
            (_user!.gradeChangeCount ?? 0) >= Constants.lateInitGradeChangeCount
                ? false
                : true;
        break;
      case 'institution':
        diff =
            (_user!.instiChangeCount ?? 0) - Constants.lateInitInstiChangeCount;
        canChange =
            (_user!.instiChangeCount ?? 0) >= Constants.lateInitInstiChangeCount
                ? false
                : true;
        break;
      case 'instiGrade':
        int gradeDiff =
            Constants.lateInitGradeChangeCount - (_user!.gradeChangeCount ?? 0);
        int instiDiff =
            Constants.lateInitInstiChangeCount - (_user!.instiChangeCount ?? 0);

        canChange = ((_user!.instiChangeCount ?? 0) >=
                    Constants.lateInitInstiChangeCount
                ? false
                : true) ||
            ((_user!.instiChangeCount ?? 0) >=
                    Constants.lateInitInstiChangeCount
                ? false
                : true);

        customText = 'you can ';
        bool hasGrade = false;

        // instiDiff = 1;
        gradeDiff = 1;

        if (instiDiff == 1 && gradeDiff == 1) {
          customText += 'only change your grade and institution 1 time';
        } else {
          if (gradeDiff > 0) {
            hasGrade = true;
            customText +=
                '${gradeDiff == 1 ? 'only ' : ''}change your grade ${gradeDiff} ${gradeDiff > 1 ? 'times' : 'time'}';
          }
          if (instiDiff > 0) {
            if (hasGrade) {
              customText +=
                  ' and your institution ${instiDiff == 1 ? 'only ' : ''}${instiDiff} ${instiDiff > 1 ? 'times' : 'time'}';
            } else {
              customText +=
                  '${instiDiff == 1 ? 'only ' : ''}change your institution ${instiDiff} ${instiDiff > 1 ? 'times' : 'time'}';
            }
          }
        }
        // customText = 'you can ${diff }'
        break;
      default:
        canChange = true;
        showedWarning[fieldName] = true;
    }

    diff = max(1, (diff * -1));

    if (canChange) {
      if (showedWarning[fieldName] == null) {
        //   showSnackBar(
        //       'you can ${diff == 1 ? 'only ' : ''}edit ${fieldName} ${diff} ${diff > 1 ? 'times' : 'time'}',
        //       snackBarType: SnackBarType.info);
        // }
        // onDismiss?.call();
        CustomBottomSheet.show(
            context: context,
            shouldInvokeDismissCallbackOnInternalDismiss: false,
            builder: (context) {
              return Container(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 12.h, horizontal: 20.w),
                      child: Column(
                        children: [
                          Text(
                            customText ??
                                'you can ${diff == 1 ? 'only ' : ''}edit ${fieldName} ${diff} ${diff > 1 ? 'times' : 'time'}',
                            style: context.textTheme.labelLarge?.copyWith(
                                color: context.tokens.contentPrimaryColor),
                            textAlign: TextAlign.center,
                          ),
                          // SizedBox(
                          //   height: 2.h,
                          // ),
                          // Text(
                          //   'do you want to continue?',
                          //   style: context.textTheme.paragraphMedium?.copyWith(
                          //       color: context.tokens.contentTertiaryColor),
                          // ),
                        ],
                      ),
                    ),
                    Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 8.h, horizontal: 20.w),
                      child: Column(
                        children: [
                          // GradientButton.compactAndRounded(
                          //     text: 'got it',
                          //     applyGradient: true,
                          //     defRadius: 8,
                          //     onTap: () {
                          //
                          //     }),
                          CustomButton(
                              width: 320.w,
                              height: 48.h,
                              ontap: () {
                                Navigator.pop(context);
                                onGotItCall?.call();
                              },
                              child: Text('got it',
                                  style: context.textTheme.labelXLarge
                                      ?.copyWith(
                                          color: context.tokens.staticWhite))),
                          SizedBox(
                            height: 25.h,
                          ),
                          // GradientButton.compactAndRounded(
                          //     text: 'cancel',
                          //     defRadius: 8,
                          //     applyGradient: false,
                          //     onTap: () {
                          //       Navigator.pop(context);
                          //     }),
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
            whenComplete: () {
              onDismissCall?.call();
            });
      } else {
        onGotItCall?.call();
      }

      if (showedWarning[fieldName] == null)
        setState(() {
          showedWarning[fieldName] = true;
        });
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
      showErrorSnackBar(
        'you have exhausted your change count',
      );
    }

    return canChange;
  }

  String? emptyToNull(String? value) {
    return (value == null || value.trim().isEmpty) ? null : value;
  }

  void _onChange(String fieldName, dynamic value) {
    switch (fieldName) {
      case 'first name':
        updatedUser = updatedUser.copyWith(firstName: value);
        break;
      case 'last name':
        if (value == '' && _user?.lastName == null) {
          value = null;
        }
        updatedUser = updatedUser.copyWith(lastName: value);
        break;
      case 'phone number':
        updatedUser = updatedUser.copyWith(
            phoneNumber: PhoneNumber(id: 1, number: value));
        break;
      case 'gender':
        updatedUser = updatedUser.copyWith(gender: value);
        break;

      case 'snapId':
        if (value == '' && _user?.snapId == null) {
          value = null;
        }
        updatedUser = updatedUser.copyWith(snapId: value);
        break;

      case 'grade':
        final User fromUsr =
            updatedUser.phaseOfLife != null ? updatedUser : _user!;
        updatedUser = updatedUser.copyWith(
            gradeStatus: value,
            phaseOfLife: fromUsr.phaseOfLife!.copyWith(gradeStatus: value));
        break;
      case 'institution':
        final User fromUsr =
            updatedUser.phaseOfLife != null ? updatedUser : _user!;
        updatedUser = updatedUser.copyWith(
            phaseOfLife: fromUsr.phaseOfLife!.copyWith(
                institution: Institution(id: value.id, name: value.name)));

        break;
    }

    final bool? updateStatus = _saveButtonActive(updatedUser);

    setState(() {
      showSave = updateStatus != null ? updateStatus : showSave;
      updatedUser = updatedUser;
    });
  }

  Future<void> _onSave() async {
    setState(() {
      screenLoading = true;
    });

    if (updatedUser.profilePic != null) {
      if (updatedUser.profilePic != 'null') {
        final profilePicUrl =
            await S3UploadHandler.instance.uploadFile(selectedImage!);
        updatedUser = updatedUser.copyWith(profilePic: profilePicUrl);
      } else {
        updatedUser = updatedUser.copyWith(profilePic: 'null');
      }
    }
    final UpdateUser updtUser = UpdateUser(
        first_name: updatedUser.firstName,
        gender: updatedUser.gender,
        grade_status: updatedUser.phaseOfLife?.gradeStatus,
        snapchat: updatedUser.snapId,
        insti_id: updatedUser.phaseOfLife?.institution?.id,
        last_name: updatedUser.lastName,
        profile_pic: updatedUser.profilePic);

    await ProfileRepositoryImpl.instance.updateUser(updtUser);

    if (mounted) {
      BlocCache.getBloc<AuthBloc>().add(AuthRefetchUser());
      widget.refreshFunc(forceRefresh: true);

      Navigator.pop(context);
    }
  }

  void _init() {
    _user = widget.user;
  }

  @override
  void initState() {
    _init();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final genders = [Gender.boy, Gender.girl, Gender.nonbinary];

    return BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            setState(() {
              _user = state.user;
            });
          }
        },
        child: Scaffold(
            appBar: AppBar(
              toolbarHeight: 52.h,
              leading: Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  iconSize: 24.h,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
              titleSpacing: 8.w,
              title: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'edit profile',
                    style: context.textTheme.labelXLarge
                        ?.copyWith(color: context.tokens.contentPrimaryColor),
                  )),
              actions: [
                Padding(
                    padding: EdgeInsets.only(right: 20.w),
                    child: Opacity(
                      opacity: showSave ? 1 : 0.5,
                      // child: GradientButton.compactAndRounded(
                      //   text: 'save',
                      //   onTap: () async {
                      //     if (showSave) {
                      //       await _onSave();
                      //     }
                      //   },
                      //   size: Size(86.w, 36.h),
                      // )
                      child: CustomButton(
                        width: 86.w,
                        height: 36.h,
                        borderRadius: 100,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        ontap: () async {
                          if (showSave) {
                            await _onSave();
                          }
                        },
                        child: Text(
                          'save',
                          style: context.textTheme.labelMedium
                              ?.copyWith(color: context.tokens.staticWhite),
                        ),
                      ),
                    )),
              ],
            ),
            body: LoadingOverlay(
              isLoading: screenLoading,
              child: SingleChildScrollView(
                  child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                    child: Center(
                        child: GestureDetector(
                      onTap: () {
                        selecteImage(context);
                      },
                      // child: selectedImage == null
                      //     ? CustomEditProfileAvatar(
                      //         iconSize: 16.r,
                      //         circularAvatar: SizedBox(
                      //             height: 104.h,
                      //             width: 104.h,
                      //             child: CustomCachedNetworkImage(
                      //               url: _user?.profilePic,
                      //               zoomToFit: false,
                      //               notApplyGradientToInitials: true,
                      //               name: NameGenerator.formatEditUpdate(
                      //                   _user!.firstName!,
                      //                   _user?.lastName),
                      //               isCircle: true,
                      //             )))
                      //     : CustomEditProfileAvatar(
                      //         iconSize: 16.r,
                      //         circularAvatar: CircleAvatar(
                      //           radius: 52.r,
                      //           backgroundColor: selectedImage != null
                      //               ? null
                      //               : context
                      //                   .tokens.surfaceSecondaryColor,
                      //           backgroundImage: selectedImage != null
                      //               ? FileImage(selectedImage!)
                      //               : null,
                      //         ),
                      //       )

                      child: CustomEditProfileAvatar(
                          iconSize: 16.r,
                          circularAvatar: CustomImageHandler(
                            fontSizeFor: 104,
                            width: 104,
                            height: 104,
                            imageUrl:
                                updatedUser.profilePic ?? _user?.profilePic,
                            fullName: _user?.name,
                            imageBuffer: selectedImage?.readAsBytesSync(),
                            initialsBackgroundColor:
                                context.tokens.surfaceSecondaryColor,
                          )),
                    )),
                  ),
                  editBuilder(
                      context,
                      'YOUR NAME',
                      [_user!.firstName, _user!.lastName],
                      ['first name', 'last name'],
                      null,
                      null,
                      focusNodes: [firstNameFN, lastNameFN]),
                  Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PHONE NUMBER',
                                style: context.textTheme.labelSmall?.copyWith(
                                    color:
                                        context.tokens.contentTertiaryColor)),
                            SizedBox(
                              height: 8.h,
                            ),
                            GestureDetector(
                              onTap: () {},
                              child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.all(12),
                                  decoration: ShapeDecoration(
                                    color: const Color(0xFFF7F7F7),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12.w, vertical: 0.w),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Expanded(
                                            child: Text(
                                          _user!.phoneNumber!.number,
                                          style: context.textTheme.labelMedium
                                              ?.copyWith(
                                                  color: context.tokens
                                                      .contentPrimaryColor),
                                        )),
                                        // Image.asset(
                                        //   'assets/images/edit.png',
                                        //   height: 18.h,
                                        //   width: 41.w,
                                        // ),
                                      ],
                                    ),
                                  )),
                            ),
                          ])),
                  Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('GENDER',
                                style: context.textTheme.labelSmall?.copyWith(
                                    color:
                                        context.tokens.contentTertiaryColor)),
                            SizedBox(
                              height: 8.h,
                            ),
                            Row(
                              children: [
                                for (int i = 0; i < genders.length; i++) ...[
                                  genderCard(
                                      Gender.fromJson(updatedUser.gender ??
                                                  _user!.gender!)
                                              .name ==
                                          genders[i].name,
                                      genders[i].name,
                                      genders[i].apiString),
                                  SizedBox(
                                    width: 8.w,
                                  ),
                                ]
                              ],
                            )
                          ])),
                  editBuilder(context, 'SNAPCHAT', [_user!.snapId], ['snapId'],
                      ['enter snapchat id'], Constants.snapchatLimit),
                  Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('INSTITUTE',
                                style: context.textTheme.labelSmall?.copyWith(
                                    color:
                                        context.tokens.contentTertiaryColor)),
                            SizedBox(
                              height: 8.h,
                            ),
                            GestureDetector(
                              onTap: () async {
                                try {
                                  setState(() {
                                    screenLoading = true;
                                  });

                                  await allPermissionHandler(context,
                                      locationStrict: true,
                                      functionToExec: () async {
                                    await LocationService.updateCurrentLocation(
                                        updateLocation: (location) {
                                      setState(() {
                                        screenLoading = false;
                                      });
                                      _checkCanChange('instiGrade',
                                          onGotItCall: () {
                                        Navigator.pushNamed(
                                            Globals.getContext() ?? context,
                                            EnterGradeScreen.id,
                                            arguments: {
                                              'onChange': _onChange,
                                              'fromEditScreen': true,
                                              'latitude': location.latitude,
                                              'longitude': location.longitude
                                            });
                                      });
                                    });
                                  });
                                } catch (e) {
                                  setState(() {
                                    screenLoading = false;
                                  });
                                }
                              },
                              child: Container(
                                  width: 320.h,
                                  padding: const EdgeInsets.all(12),
                                  decoration: ShapeDecoration(
                                    color: const Color(0xFFF7F7F7),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12.w, vertical: 0.w),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Image.asset(
                                                'assets/images/grahatTinted.png',
                                                width: 16.w,
                                                height: 16.h,
                                              ),
                                              SizedBox(
                                                width: 8.w,
                                              ),
                                              Flexible(
                                                child: Text(
                                                  (updatedUser
                                                          ?.phaseOfLife
                                                          ?.institution
                                                          ?.fullName ??
                                                      _user!
                                                          .phaseOfLife!
                                                          .institution!
                                                          .fullName),
                                                  style: context
                                                      .textTheme.labelMedium
                                                      ?.copyWith(
                                                          color: context.tokens
                                                              .contentPrimaryColor),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Divider(
                                            color: Color(0xFFEDEDED),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Image.asset(
                                                'assets/images/usergradTinted.png',
                                                width: 16.w,
                                                height: 16.h,
                                              ),
                                              SizedBox(
                                                width: 8.w,
                                              ),
                                              Expanded(
                                                  child: Text(
                                                updatedUser
                                                        ?.phaseOfLife
                                                        ?.gradeStatus!
                                                        .displayName ??
                                                    _user!
                                                        .phaseOfLife!
                                                        .gradeStatus!
                                                        .displayName,
                                                style: context
                                                    .textTheme.labelMedium
                                                    ?.copyWith(
                                                        color: context.tokens
                                                            .contentPrimaryColor),
                                              )),
                                            ],
                                          ),
                                        ],
                                      ))),
                            ),
                          ])),
                  // Padding(
                  //     padding:
                  //         EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
                  //     child: Column(
                  //         mainAxisAlignment: MainAxisAlignment.start,
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           Text(
                  //               _user!.isCollege == true ? 'COLLEGE' : 'SCHOOL',
                  //               style: context.textTheme.labelSmall?.copyWith(
                  //                   color:
                  //                       context.tokens.contentTertiaryColor)),
                  //           SizedBox(
                  //             height: 8.h,
                  //           ),
                  //           GestureDetector(
                  //             onTap: () {
                  //               _checkCanChange('institution', () {
                  //                 setState(() {
                  //                   screenLoading = true;
                  //                 });
                  //                 try {
                  //                   LocationService.requestPermission();
                  //                   LocationService.updateCurrentLocation(
                  //                       updateLocation: (location) {
                  //                     setState(() {
                  //                       screenLoading = false;
                  //                     });
                  //                     Navigator.pushNamed(
                  //                         context, PickInstitutionScreen.id,
                  //                         arguments: {
                  //                           'latitude': location.latitude,
                  //                           'longitude': location.longitude,
                  //                           'gradeStatus': _user!
                  //                               .phaseOfLife!.gradeStatus!,
                  //                           'inCollege':
                  //                               _user!.isCollege == true,
                  //                           'fromEditScreen': true,
                  //                           'onChange': _onChange,
                  //                         });
                  //                   });
                  //                 } catch (e) {
                  //                   setState(() {
                  //                     screenLoading = false;
                  //                   });
                  //                 }
                  //               });
                  //             },
                  //             child: Container(
                  //                 padding: const EdgeInsets.all(12),
                  //                 decoration: ShapeDecoration(
                  //                   color: const Color(0xFFF7F7F7),
                  //                   shape: RoundedRectangleBorder(
                  //                       borderRadius: BorderRadius.circular(8)),
                  //                 ),
                  //                 child: Padding(
                  //                   padding: EdgeInsets.symmetric(
                  //                       horizontal: 12.w, vertical: 0.w),
                  //                   child: Row(
                  //                     mainAxisAlignment:
                  //                         MainAxisAlignment.start,
                  //                     children: [
                  //                       Expanded(
                  //                           child: Text(
                  //                         (updatedUser?.phaseOfLife?.institution
                  //                                 ?.name ??
                  //                             _user!.phaseOfLife!.institution!
                  //                                 .name),
                  //                         style: context.textTheme.labelMedium
                  //                             ?.copyWith(
                  //                                 color: context.tokens
                  //                                     .contentPrimaryColor),
                  //                       )),
                  //                     ],
                  //                   ),
                  //                 )),
                  //           ),
                  //         ]))
                ],
              )),
            )));
  }

  void selecteImage(BuildContext context) {
    CustomBottomSheet.show(
        context: context,
        builder: (context) {
          return Padding(
              padding: EdgeInsets.only(bottom: 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                      onTap: () async {
                        setState(() => screenLoading = true);

                        try {
                          final hasPermission =
                              await handlePermission(Permission.camera);
                          if (hasPermission) {
                            final imgFile = await pickImage(ImageSource.camera);
                            if (imgFile != null) _updateImage(imgFile);
                            Navigator.pop(Globals.getContext() ?? context);
                          }
                        } catch (e, s) {
                          handleError(
                            e,
                            stackTrace: s,
                            id: '${EditProfileScreen.id}.camera',
                            showSnackBar: false,
                          );
                        }
                        setState(() => screenLoading = false);
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: 16.h, horizontal: 20.w),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/camera.png',
                              width: 20.w,
                              height: 20.h,
                            ),
                            SizedBox(
                              width: 12.w,
                            ),
                            Text(
                              'camera',
                              style: context.textTheme.paragraphLarge?.copyWith(
                                  color: context.tokens.contentPrimaryColor),
                            )
                          ],
                        ),
                      )),
                  Divider(
                    thickness: 2,
                    height: 0,
                    color: context.theme.dividerTheme.color,
                  ),
                  InkWell(
                    onTap: () async {
                      setState(() => screenLoading = true);

                      try {
                        final hasPermission = await requestPhotosPermission();
                        if (hasPermission) {
                          final imgFile = await pickImage(ImageSource.gallery);
                          if (imgFile != null) _updateImage(imgFile);
                          Navigator.pop(Globals.getContext() ?? context);
                        }
                      } catch (e, s) {
                        handleError(
                          e,
                          stackTrace: s,
                          id: '${EditProfileScreen.id}.gallery',
                          showSnackBar: false,
                        );
                      }
                      setState(() => screenLoading = false);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 16.h, horizontal: 20.w),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/gallery.png',
                            width: 20.w,
                            height: 20.h,
                          ),
                          SizedBox(
                            width: 12.w,
                          ),
                          Text(
                            'gallery',
                            style: context.textTheme.paragraphLarge?.copyWith(
                                color: context.tokens.contentPrimaryColor),
                          )
                        ],
                      ),
                    ),
                  ),
                  if ((updatedUser.profilePic != null
                          ? updatedUser.profilePic == 'null'
                              ? null
                              : updatedUser.profilePic
                          : _user!.profilePic) !=
                      null) ...[
                    Divider(
                      thickness: 2,
                      height: 0,
                      color: context.theme.dividerTheme.color,
                    ),
                    InkWell(
                      onTap: () async {
                        await _updateImage(null);
                        Navigator.pop(Globals.getContext() ?? context);
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: 16.h, horizontal: 20.w),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/delete.png',
                              width: 20.w,
                              height: 20.h,
                            ),
                            SizedBox(
                              width: 12.w,
                            ),
                            Text(
                              'delete profile picture',
                              style: context.textTheme.paragraphLarge?.copyWith(
                                  color: context.tokens.contentDangerColor),
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ],
              ));
        });
  }

  Widget genderCard(bool selected, String name, int id) {
    return GestureDetector(
        onTap: () {
          _checkCanChange('gender', onGotItCall: () {
            _onChange('gender', id);
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h)
              .copyWith(bottom: 10.h),
          decoration: ShapeDecoration(
            color: selected ? null : const Color(0xFFF7F7F7),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment(0.00, -1.00),
                    end: Alignment(0, 1),
                    colors: [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                  )
                : null,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r)),
          ),
          child: Text(
            name,
            style: context.textTheme.labelMedium?.copyWith(
                color: selected
                    ? context.tokens.staticWhite
                    : context.tokens.contentPrimaryColor),
          ),
        ));
  }

  Widget editBuilder(
      BuildContext context,
      String title,
      List<dynamic> initialValues,
      List<String> fieldName,
      List<String>? hintTexts,
      int? limit,
      {List<FocusNode>? focusNodes}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: context.textTheme.labelSmall
                  ?.copyWith(color: context.tokens.contentTertiaryColor)),
          SizedBox(
            height: 8.h,
          ),
          Row(children: [
            for (int i = 0; i < initialValues.length; i++) ...[
              Expanded(
                  child: EditScreenTextField(
                limit: limit,
                fieldName: fieldName[i],
                hintTexts: hintTexts != null ? hintTexts[i] : null,
                initialValue: initialValues[i],
                focusNode: focusNodes?[i],
                onChange: _onChange,
                onTap: (change) {
                  _checkCanChange(fieldName[i], onGotItCall: () {
                    focusNodes?[i].requestFocus();
                  }, onDismissCall: () {
                    focusNodes?[i].unfocus();
                  });
                },
              )),
              SizedBox(
                width: 8.w,
              )
            ]
          ]),
        ],
      ),
    );
  }
}
