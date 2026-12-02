# Yap Flutter client

Historical Android/iOS client for Yap, a social application with onboarding,
contact-based discovery, polls, inbox notifications, profiles, invitations,
and purchases. Published to demonstrate engineering work for portfolio evaluation.

**All rights reserved.** No permission for commercial or noncommercial reuse,
modification, execution, or redistribution is granted beyond applicable law
and GitHub's Terms of Service. See [LICENSE](LICENSE).

## Engineering areas

| Area | Implementation |
| --- | --- |
| Authentication and onboarding | [`lib/features/auth`](lib/features/auth), [`lib/features/onboarding`](lib/features/onboarding) |
| Social discovery and relationships | [`lib/features/home/add`](lib/features/home/add), [`lib/features/relations`](lib/features/relations) |
| Polls, inbox, and profiles | [`lib/features/home`](lib/features/home) |
| State and data flow | Feature repositories, BLoCs, and generated models |
| Network handling | [`lib/utils/base_repository.dart`](lib/utils/base_repository.dart) |
| Notifications and purchases | [`lib/services`](lib/services), [`lib/main.dart`](lib/main.dart) |
| Platform integrations | [`android`](android), [`ios`](ios), [`snapchat_share`](snapchat_share) |

The corresponding NestJS backend is
[`pe-backend-portfolio`](https://github.com/Samirsingh11/pe-backend-portfolio).
Contributor names and historical aliases are credited in [AUTHORS.md](AUTHORS.md).
This is collaborative product work; the repository is not a claim of sole authorship.

## Sanitized public copy

Original Firebase project files, integration keys, signing identities, personal
commit email addresses, and live product service endpoints were removed from
published history. The original private repository remains separate.

The committed Firebase Dart configuration reads private compile-time settings;
`config/portfolio.example.json` documents the names with empty values. Native
Firebase files and signing configuration are deliberately absent. The client
cannot connect to the original service using this repository. Proprietary Visby
font binaries are excluded; affected styles fall back to the platform font.
Kalam retains its SIL Open Font License.

## Validation and limitations

This repository is for source inspection, not deployment. An authorized owner
would need their own backend, Firebase/native app configuration, signing setup,
and generated Dart models. The original manifest specifies Dart >=3.3.0 and
Flutter >=3.19.0; dependency compatibility has not been modernized.

Validation results and limits are recorded in
[RELEASE_VALIDATION.md](RELEASE_VALIDATION.md). No real user data, device access,
notifications, purchases, or live services were exercised.

See [SECURITY.md](SECURITY.md) and
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
