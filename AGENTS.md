# Aero Messenger contributor guide

## Architecture
Keep features under `lib/features/<feature>/{domain,data,presentation}`. Repository contracts belong to domain; Firebase implementations belong to data. Inject dependencies through Riverpod or constructors—never global service locators.

## Conventions and security
- Run `dart format .`, `flutter analyze`, and `flutter test` before committing.
- Add visible copy to both ARB files; do not hardcode user-facing text.
- Never add Firebase credentials, service accounts, provisioning profiles, or production App Check debug tokens.
- Public profiles must never contain email addresses. Username reservations and exact email search remain callable Functions.
- New chat/media features must enforce membership in Firestore and Storage rules and include emulator tests.
- Generated `*.g.dart`, `*.freezed.dart`, and `app_localizations.dart` files must not be manually edited (the current localization compatibility file is temporary until `flutter gen-l10n` is run).
