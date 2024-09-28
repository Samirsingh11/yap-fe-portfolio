import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/auth/enum/otp_verify.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/model/institution.dart';
import 'package:yap/features/onboarding/onboarding_repository.dart';
import 'package:yap/features/onboarding/view/grant_contacts_permission_screen.dart';
import 'package:yap/features/sign_up/view/sign_up_phone_number_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/debouncer.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/search_field.dart';

class PickInstitutionScreen extends StatefulWidget {
  static const id = 'PickInstitutionScreen';

  const PickInstitutionScreen(
      {super.key,
      required this.latitude,
      required this.longitude,
      required this.gradeStatus,
      required this.inCollege,
      this.onChange,
      this.fromEditScreen,
      this.fromInit});

  final Function(String fieldName, dynamic change)? onChange;
  final bool? fromEditScreen;

  final bool? fromInit;
  final double latitude;
  final double longitude;
  final GradeStatus gradeStatus;
  final bool inCollege;

  @override
  State<PickInstitutionScreen> createState() => _PickInstitutionScreenState();
}

class _PickInstitutionScreenState extends State<PickInstitutionScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  PaginationModel<Institution>? _institutions;
  final ScrollController _scrollController = ScrollController();
  bool _loadMoreError = false;

  final TextEditingController _searchController = TextEditingController();
  final debouncer = Debouncer(duration: const Duration(milliseconds: 250));

  void _registerListener() {
    _scrollController.addListener(() {
      final pos = _scrollController.position;

      if (pos.userScrollDirection == ScrollDirection.reverse &&
          pos.pixels > pos.maxScrollExtent &&
          _loadMoreError) {
        setState(() => _loadMoreError = false);
      }
    });
  }

  void _init({
    bool isLoadMore = false,
    bool isFromInit = false,
    String? query,
  }) async {
    final onBoardingBlocState =
        BlocProvider.of<OnboardingBloc>(context, listen: false).state;

    if (onBoardingBlocState is OnboardingLoaded) {
      final int? initialData = onBoardingBlocState.data['institution_id'];
      if (initialData != null && widget.fromInit == true) {
        Navigator.pushNamed(
          context,
          GrantContactsPermissionScreen.id,
          arguments: {
            'onPermissionGrant': (context, concent) {
              Navigator.pushReplacementNamed(
                  context, SignUpPhoneNumberScreen.id,
                  arguments: {'type': OtpType.SIGNUP, 'concent': concent});
            },
            'instiName': onBoardingBlocState.data['institution_name'] ??
                'your institution'
          },
        );
      }

      if (!(widget.fromInit == true && initialData != null) && query == null) {
        Globals.mixpannel?.track('pick institution page landed');
      }
    }

    if (query != null) {
      Globals.mixpannel
          ?.track('search institution', properties: {query: query});
    }

    try {
      final res = await OnboardingRepository.instance.getInstitutions(
        latitude: widget.latitude,
        longitude: widget.longitude,
        gradeStatus: widget.gradeStatus,
        query: query,
        paginationKey: isLoadMore ? _institutions?.paginationKey : null,
      );

      _institutions = _institutions.update(res, reset: !isLoadMore);
      setState(() {});
    } catch (e, s) {
      if (isLoadMore) {
        _loadMoreError = true;
        setState(() {});
      }

      handleError(
        e,
        stackTrace: s,
        id: PickInstitutionScreen.id,
        showSnackBar: false,
      );
    }
  }

  @override
  void initState() {
    _registerListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init(isFromInit: true);
    });
    super.initState();
  }

  @override
  void dispose() {
    debouncer.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 52.h,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Text(
              widget.inCollege ? 'pick you college' : 'pick your school',
              textAlign: TextAlign.center,
              style: context.textTheme.headlineLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 48),
            SearchField(
              hintText: 'search institution',
              controller: _searchController,
              onChanged: (v) async {
                setState(() => _institutions = null);
                debouncer.run(() => _init(query: _searchController.text));
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _institutions == null
                  ? const CustomLoader()
                  : CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (_institutions!.hasMore &&
                                  index == _institutions!.length &&
                                  !_loadMoreError) {
                                _init(
                                  isLoadMore: true,
                                  query: _searchController.text,
                                );
                                return const CustomLoader();
                              }

                              final item = _institutions![index];
                              return InstitutionCard(
                                institution: item,
                                onTap: () {
                                  final institution = item;

                                  if (widget.fromEditScreen == true) {
                                    widget.onChange!(
                                        'grade', widget.gradeStatus);
                                    widget.onChange!('institution', item);

                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    }
                                    return;
                                  }

                                  BlocProvider.of<OnboardingBloc>(
                                    context,
                                    listen: false,
                                  ).add(
                                    OnboardingUpdate(
                                        institution: institution,
                                        isInitialized: false),
                                  );

                                  Navigator.pushNamed(
                                    context,
                                    GrantContactsPermissionScreen.id,
                                    arguments: {
                                      'onPermissionGrant': (context, concent) {
                                        Navigator.pushReplacementNamed(
                                            context, SignUpPhoneNumberScreen.id,
                                            arguments: {
                                              'type': OtpType.SIGNUP,
                                              'concent': concent
                                            });
                                      },
                                      'instiName': institution.name
                                    },
                                  );
                                },
                              );
                            },
                            childCount: _institutions!.length +
                                (_institutions!.hasMore && !_loadMoreError
                                    ? 1
                                    : 0),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class InstitutionCard extends StatelessWidget {
  const InstitutionCard({super.key, required this.institution, this.onTap});

  final Institution institution;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    institution.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.tokens.contentPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  if (institution.address != null)
                    Text(
                      institution.address!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.paragraphMedium?.copyWith(
                        color: context.tokens.contentTertiaryColor,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  institution.members.toString(),
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: context.tokens.contentAccentColor,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  institution.members == 1 ? 'MEMBER' : 'MEMBERS',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.tokens.contentTertiaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
