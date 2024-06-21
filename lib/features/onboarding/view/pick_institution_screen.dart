import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/model/institution.dart';
import 'package:yap/features/onboarding/view/grant_contacts_permission_screen.dart';
import 'package:yap/features/sign_up/view/sign_up_phone_number_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/paginated_model.dart';
import 'package:yap/widgets/search_field.dart';

class PickInstitutionScreen extends StatefulWidget {
  static const id = 'PickInstitutionScreen';

  const PickInstitutionScreen({super.key});

  @override
  State<PickInstitutionScreen> createState() => _PickInstitutionScreenState();
}

class _PickInstitutionScreenState extends State<PickInstitutionScreen> {
  final PaginationModel<Institution> _institutions = PaginationModel.fromList(
    data: List.generate(
      10,
      (index) => Institution(
        id: index,
        name: 'King Martin Luther High School',
        address: 'Queens Village, New York',
        members: 8888,
      ),
    ),
    idGetter: (institution) => institution.id,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Text(
              'pick your school',
              textAlign: TextAlign.center,
              style: context.textTheme.headlineLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 48),
            const SearchField(
              hintText: 'search institution',
            ),
            const SizedBox(height: 16),
            Expanded(
              child: CustomScrollView(
                slivers: List.generate(
                  _institutions.length,
                  (index) => SliverToBoxAdapter(
                    child: InstitutionCard(
                      institution: _institutions[index],
                      onTap: () {
                        final institution = _institutions[index];

                        BlocProvider.of<OnboardingBloc>(
                          context,
                          listen: false,
                        ).add(OnboardingUpdate(institution: institution));

                        Navigator.pushNamed(
                          context,
                          GrantContactsPermissionScreen.id,
                          arguments: {
                            'onPermissionGrant': (context) {
                              Navigator.pushReplacementNamed(
                                context,
                                SignUpPhoneNumberScreen.id,
                              );
                            },
                          },
                        );
                      },
                    ),
                  ),
                ),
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
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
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
                  const SizedBox(height: 2),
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
            const SizedBox(width: 12),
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
                const SizedBox(height: 2),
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
