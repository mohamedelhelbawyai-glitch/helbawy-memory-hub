# Tasks: Welcome, Home and App Lock
Tests are written with their target. `[x]` = done with evidence.

## Setup
- [x] T001 Add `shared_preferences`, `flutter_secure_storage`, `local_auth`, `cryptography`, `get_it` — `pubspec.yaml`
- [x] T002 Router check: redirect refresh keeps screens under a pushed route (FR AL-04.4) — `test/navigation/pushed_route_survives_refresh_test.dart`
- [x] T003 [P] Strings en + ar (FR-003, D2, D7) — `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`

## Foundational
- [x] T004 Result/Failure and clock — `lib/core/`
- [x] T005 Handlers: preferences, secure storage, biometric, privacy screen — `lib/handlers/`
- [x] T006 Preferences domain + data + tests (FR-001) — `lib/shared/preferences/`
- [x] T007 Security domain + data (hasher, repository, fail closed, first-run wipe) + tests (AL-02.3) — `lib/shared/security/`
- [x] T008 Security use cases + tests (AL-04.1, AL-05, AL-06.2, FR-004) — `lib/shared/security/domain/usecases/`
- [x] T009 `SettingsCubit` replaces `SettingsBloc` + tests (TH-01, LO-01) — `lib/shared/blocs/settings/`
- [x] T010 `AppLockBloc` + tests (AL-03..AL-06) — `lib/shared/blocs/app_lock/`
- [x] T011 DI, app root, router, gate, loading and storage-error pages (HOME, edge cases) — `lib/app/`, `lib/navigation/`

## Stories
- [x] T012 [US1] Welcome (AL-01.1, AL-01.2) + tests — `lib/features/welcome/`
- [x] T013 [US4,US5,US7,US8] PIN setup, verify, lock pages, forgot dialog + tests (AL-02, AL-04, AL-05, AL-06) — `lib/features/app_lock/`
- [x] T014 [US9] Home + shell tabs + tests (HOME.1, HOME.2) — `lib/features/home/`, `lib/navigation/pages/shell_page.dart`
- [x] T015 [US2,US3,US6] Settings + tests (TH-01.2, LO-01.2, AL-03, HOME.3) — `lib/features/settings/`
- [x] T016 Android: permission, activity + privacy channel, theme, backup rules (AL-04.5) — `android/app/src/main/`
- [x] T017 iOS: Face ID text en/ar, privacy channel and cover (AL-04.5) — `ios/Runner/`

## Polish
- [x] T018 Matrix test en/ar × light/dark, 320×568, text scale 2 (TH-03.1, LO-02) — `test/app/ui_matrix_test.dart`
- [x] T019 Contrast test (TH-02.1, TH-02.3) — `test/utils/style/contrast_test.dart`
- [x] T020 Docs: README, feature context files — `README.md`, `lib/features/*/*.md`
- [x] T021 Format, analyze, test, Android and iOS builds
- [x] T022 `code-reviewer`, fix CRITICAL/HIGH (fixed; re-review awaits user decision)
- [x] T023 `verification.md`, `final-auditor`, user checkpoint (round 1 FAIL, fixed; round 2 skipped by the user; user approved 2026-12-05)

Story tests live together in `test/app/` (flows through the whole app) rather than per feature folder.
