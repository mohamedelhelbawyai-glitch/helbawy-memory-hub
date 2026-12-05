# Quickstart
```sh
flutter pub get && flutter gen-l10n && dart format lib test && flutter analyze && flutter test
flutter run --flavor staging
```
1. Fresh install: welcome follows device language and theme; finish with a PIN → Home.
2. Settings: switch theme and language, restart: kept.
3. Lock now → wrong PIN ×5 → 30 s countdown; kill and reopen: continues.
4. Background longer than "Lock after" → lock screen; app switcher shows no content.
5. Turn on biometrics (enrolled device); lock; prompt opens; cancel; PIN works.
6. Forgot PIN → reset → welcome.
7. Repeat the screens in Arabic and dark.
