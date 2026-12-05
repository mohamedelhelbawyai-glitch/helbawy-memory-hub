# Tasks: Certificates

**Input**: [spec.md](spec.md), [plan.md](plan.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [quickstart.md](quickstart.md) · **Work item**: `WI-0003`

**Format**: `- [ ] T### [P?] [US#] description — paths (needs: IDs)`. `[P]` = may run alongside neighbouring `[P]` tasks: different files, and every task in "needs" is done.

**Rules**
- Test tasks come first: write them, see them fail, then implement.
- Tests are hand-written fakes (`test/support/`) and mirror the source path; flows through the whole app live in `test/app/`.
- Never hand-edit `lib/l10n/generated/`, lockfiles or generated plugin files. No commit unless the user asks.
- US1 Add, US2 List, US3 View, US4 Edit, US5 Delete, US6 Home. All P1. Order follows the plan's two slices.
- `C/` = `lib/features/certificates/`, `TC/` = `test/features/certificates/`.

---

# SLICE A: data, Home, list, add, view (code review 1)

Slice A alone is not releasable: Reset does not yet erase certificates.

## A0. Gate: dependencies, native config, platform builds

No other task starts until T008 passes. If a build or check fails after 3 fix attempts, or needs a change the plan does not list, stop and ask the user.

- [X] T001 Add the approved packages with `flutter pub add`: `sqflite_common_ffi` ^2.4.7, `path_provider` ^2.1.6, `path` ^1.9.1, `file_picker` ^13.4.1, `image_picker` ^1.2.4, `pdfx` ^2.11.1, `share_plus` ^13.3.1, `url_launcher` ^6.3.3 — `pubspec.yaml`, `pubspec.lock` (needs: none)
- [X] T002 [P] Add `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` with the approved English and Arabic text (FR-010) — `ios/Runner/Info.plist`, `ios/Runner/en.lproj/InfoPlist.strings`, `ios/Runner/ar.lproj/InfoPlist.strings` (needs: none)
- [X] T003 [P] Exclude `hub/staging/` (domain `file`) from backup, in both sections of the extraction rules; lock data stays excluded (FR-006) — `android/app/src/main/res/xml/backup_rules.xml`, `android/app/src/main/res/xml/data_extraction_rules.xml` (needs: none)
- [X] T004 [P] Install-marker channel `com.helbawy.my_hub/device` (`hasInstallMarker`, `createInstallMarker`, errors propagate), file in `noBackupFilesDir` — `android/app/src/main/kotlin/com/helbawy/my_hub/MainActivity.kt` (needs: none)
- [X] T005 [P] Same channel on iOS, file in Application Support with `isExcludedFromBackup` — `ios/Runner/AppDelegate.swift` (needs: none)
- [X] T006 GATE Android: `flutter build apk --debug --flavor staging` passes; merged manifest gains no permission (no `CAMERA`) and `allowBackup` is confirmed — `build/` output only (needs: T001, T003, T004)
- [X] T007 GATE iOS: `flutter build ios --debug --no-codesign --flavor staging` passes (Swift Package Manager, minimum iOS 15.0) — `build/` output only (needs: T001, T002, T005, T006)
- [X] T008 GATE 16 KB: every bundled SQLite `.so` in the T006 APK has LOAD alignment `0x4000` or more (`llvm-readelf -l`) and `zipalign -c -P 16 -v 4 <apk>` passes — APK from T006 (needs: T006, T007)

**Gate checkpoint**: both platforms build with the new dependencies and native changes.

## A1. Foundation: shared code, database, files, backup marker

- [X] T009 Add `FailureKind` values `storageFull`, `permissionDenied`, `notFound`, `actionFailed` (additive) — `lib/core/result.dart` (needs: T008)
- [X] T010 [P] Add slice A strings from the contracts table and the spec's new-copy table, including plurals `expiresInDays`, `expiredDaysAgo`, `itemCount`, with `@key` descriptions; reuse the listed existing keys; run `flutter gen-l10n` (FR-009) — `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` (needs: T008)
- [X] T011 [P] Add `AppSizes` for file tile and preview height — `lib/utils/style/app_dimensions.dart` (needs: T008)
- [X] T012 [P] Database tests on ffi in a temp dir: schema v1 create and reopen, populated data survives reopen, downgrade refused, failed migration gives no destructive fallback, failed open not cached, damaged file kept byte for byte and `storageUnreadable`, sidecar with missing or empty database refused, new database refused when sidecar or attachments exist, sidecar added to a valid database lacking it — `test/handlers/database/app_database_test.dart` (needs: T009)
- [X] T013 Implement the database and ordered migrations (migration 1 per data-model.md: `file_cleanup`, `certificates`, index, tags, files; pragmas; `databaseFactoryFfi`) — `lib/handlers/database/app_database.dart`, `lib/handlers/database/app_schema.dart` (needs: T012)
- [X] T014 [P] File store tests: staging token and safe file name, rename to attachments and back, relative paths under `hub/`, delete staged, clear staging and injected transient directory, erase and idempotent retry — `test/handlers/file_store_handler_test.dart` (needs: T009)
- [X] T015 Implement the file store with injected support and transient directories (Android `cacheDir`, iOS `tmp/`) — `lib/handlers/file_store_handler.dart` (needs: T014)
- [X] T016 Local data tests: once-per-process startup cleanup (staging, transient contents, listed `file_cleanup` paths only; nothing swept with a missing or fresh database); `eraseAll` order (attachments, staging, transient incl. `share_plus` and picker copies, sidecar, database and journals), works on a corrupt database, resets once-per-process state, transient failure fails erase, retry succeeds — `test/shared/local_data/local_data_test.dart` (needs: T013, T015)
- [X] T017 Implement `LocalData` (no certificate imports) and startup cleanup, run before the first read or write — `lib/shared/local_data/domain/repositories/local_data.dart`, `lib/shared/local_data/data/repositories/local_data_repository_impl.dart`, `lib/shared/local_data/data/repositories/startup_cleanup.dart` (needs: T016)
- [X] T018 [P] Add the `CertificateCount` interface — `lib/shared/certificate_count/domain/certificate_count.dart` (needs: T009)
- [X] T019 [P] Restore-check tests: matrix of marker, lock flag, PIN and read errors (restored settings remove `lockEnabled` and `lockAfterMinutes`; marker present with PIN missing and any read error fail closed; existing install gains the marker; upgrade case per plan); seed the marker in existing missing-PIN cases and add a fake marker — `test/shared/security/lock_security_test.dart`, `test/support/fakes.dart` (needs: T008)
- [X] T020 Add `InstallMarker`, its handler-backed gateway and the check in `LockRepositoryImpl.load` — `lib/shared/security/domain/repositories/install_marker.dart`, `lib/handlers/device_marker_handler.dart`, `lib/shared/security/data/repositories/device_gateways.dart`, `lib/shared/security/data/repositories/lock_repository_impl.dart` (needs: T004, T005, T019)
- [X] T021 [P] Test `StoredDataError`: title and body, "Try again", "Reset app" asks for confirmation then sends the existing erase event (CE-02.E2) — `test/shared/widgets/stored_data_error_test.dart` (needs: T010)
- [X] T022 Move `StorageErrorActions` into `StoredDataError` with title and body; update the startup error page; remove the old file — `lib/shared/widgets/stored_data_error.dart`, `lib/app/pages/storage_error_page.dart`, `lib/app/widgets/storage_error_actions.dart` (needs: T021)

## A2. Foundation: certificate domain, data, wiring

- [X] T023 Domain tests: required fields, spaces-only, trimming and blank optionals, title 80, equal and earlier expiry, link rule, tag rules (ninth, repeat, empty, `#`), status boundaries (yesterday, today, +30, +31, no expiry), UTC day differences across daylight saving — `TC/domain/validate_certificate_test.dart`, `TC/domain/certificate_status_test.dart` (needs: T009)
- [X] T024 Add entities (`Certificate`, `CertificateFile`, `CertificateDraft`, `CertificateStatus`, `FileCondition`, `AttachOutcome`, `ShareOrigin`) and interfaces (`CertificateRepository` with `changes`, `list`, `count`, `find`, `create`; `AttachmentRepository`; `CertificateSharing`; `LinkOpener`), free of frameworks and packages — `C/domain/entities/`, `C/domain/repositories/` (needs: T023)
- [X] T025 Add use cases `LoadCertificates`, `GetCertificate`, `WatchCertificates`, `ValidateCertificate`, `AttachFile`, `DiscardAttachment`, `SaveNewCertificate`, `ShareCertificateFile`, `OpenVerificationLink` — `C/domain/usecases/` (needs: T024)
- [X] T026 Repository tests on ffi: create with tags and file, persists after reopen, order and ties (D3), visible-only list and count, `find` with each `FileCondition` and `notFound`, every save-protocol step failing (file back to staging, nothing stored), old-file cleanup failure does not fail save (create has no old file: covered by T062), `ENOSPC`/`SQLITE_FULL` to `storageFull`, damaged or lost database never lists as empty, `CertificateCount` emits current then after each change — `TC/data/certificate_repository_test.dart` (needs: T017, T018, T025)
- [X] T027 Implement row models, datasource, repository (create, read, count, save protocol) and `CertificateCount` — `C/data/models/`, `C/data/datasources/`, `C/data/repositories/certificate_repository_impl.dart`, `C/data/repositories/certificate_count_impl.dart` (needs: T026)
- [X] T028 Attachment tests: exactly 20,971,520 bytes accepted and +1 refused, extension and signature check, `.jpeg` as JPG, original and fallback names (`scan-`, `photo-` incl. picker-generated names), copy to staging and picker copy deleted, source change does not affect copy, cancelled, camera denial to `permissionDenied`, read or copy failure, discard — `TC/data/attachment_repository_test.dart` (needs: T015, T025)
- [X] T029 Implement the attachment repository and picker gateway (`file_picker`; `image_picker` with `requestFullMetadata: false`, no resize or quality options) — `C/data/repositories/attachment_repository_impl.dart`, `C/data/datasources/attachment_picker_gateway.dart` (needs: T028)
- [X] T030 [P] Share and link tests: file only, origin passed, external browser, `false` or throw gives `actionFailed` — `TC/data/share_and_link_test.dart` (needs: T025)
- [X] T031 Implement share and link gateways — `C/data/datasources/certificate_sharing_gateway.dart`, `C/data/datasources/link_opener_gateway.dart` (needs: T030)
- [X] T032 Register handlers, repositories, count, gateways and use cases in the contract's DI order; `registerDependencies` gains optional replacements (certificate repository, attachment repository, certificate count, sharing, link opener, local data, install marker); add route constants `certificates`, `certificateNew`, `certificate(id)`, `certificateFile(id)` — `lib/app/di/service_locator.dart`, `lib/navigation/app_routes.dart` (needs: T017, T020, T027, T029, T031)
- [X] T033 Add certificate fakes and register them in the harness; existing tests stay green — `test/support/fakes.dart`, `test/support/app_harness.dart` (needs: T032)

**Foundation checkpoint**: `dart format lib test`, `flutter analyze`, `flutter test` clean.

## A3. US6 Certificates on Home

**Independent test**: row and count with none, one and several certificates; loading and error. Deletion cases are in B3.

- [X] T034 [P] [US6] `HomeCertificatesCubit` tests: Initial, Loading, Empty, Loaded(count), Error, retry by listening again, subscription cancelled — `test/features/home/home_certificates_cubit_test.dart` (needs: T033)
- [X] T035 [P] [US6] Home widget tests: row texts (plurals en/ar), mirrored chevron, empty state only at 0 and above the row, shimmer, `StoredDataError`, header and "Lock now" unchanged, tap opens list; update existing Home tests — `test/features/home/home_page_test.dart`, `test/app/acceptance_test.dart` (needs: T022, T033)
- [X] T036 [US6] Implement cubit, row and Home states; Home imports only `CertificateCount`; register the holder — `lib/features/home/presentation/bloc/home_certificates_cubit.dart`, `lib/features/home/presentation/widgets/home_certificates_row.dart`, `lib/features/home/presentation/pages/home_page.dart`, `lib/navigation/app_router.dart` (needs: T034, T035)

## A4. US2 Certificate list

**Independent test**: certificates with different dates show correct order, rows and badges; none shows the empty state.

- [X] T037 [P] [US2] `CertificatesListCubit` tests: Initial, Loading, Empty, Loaded, Error, retry, reload on `changes` keeps rows, subscription cancelled — `TC/presentation/certificates_list_cubit_test.dart` (needs: T033)
- [X] T038 [P] [US2] List widget tests: header, tagline, add button, row content, newest first, file-type tile or none, three badges, ellipsis and two tags "+N", skeleton without add button, empty, error never shown as empty, `d MMM y` dates with Arabic month names and Western digits, status refresh on resume and route return, tabs shown — `TC/presentation/certificates_list_page_test.dart` (needs: T022, T033)
- [X] T039 [US2] Implement the cubit and shared feature widgets: status badge, file tile, `TodayBuilder` with injected clock, date formatting — `C/presentation/bloc/certificates_list_cubit.dart`, `C/presentation/widgets/certificate_status_badge.dart`, `C/presentation/widgets/certificate_file_tile.dart`, `C/presentation/widgets/today_builder.dart`, `C/presentation/widgets/certificate_date_format.dart` (needs: T011, T037, T038)
- [X] T040 [US2] Implement list page, row, skeleton, empty and error; route `/certificates` under the Home branch — `C/presentation/pages/certificates_list_page.dart`, `C/presentation/widgets/`, `lib/navigation/app_router.dart` (needs: T036, T039)

**Checkpoint**: US6 and US2 tests pass independently with fake data.

## A5. US1 Add a certificate

**Independent test**: add with required fields and one file; it is in the list and still there after restart.

- [X] T041 [P] [US1] `CertificateFormBloc` tests (new mode): today pre-filled, field and tag events, errors on first Save then live, attach outcomes, refused replacement keeps earlier file, camera denied, attach failure, storage-full vs other save failure keeping entries and staged file, double save and save during attach ignored, `isDirty` ignores uncommitted tag, close discards staged files incl. late attach — `TC/presentation/certificate_form_bloc_test.dart` (needs: T033)
- [X] T042 [P] [US1] Form widget tests: all fields in order, hints, "n / 80", date pick and clear, Western digits in the Arabic date picker, tag editor, attach sheet and Cancel, attachment panel with type, name, size, Replace and Remove file, inline errors and scroll to first, banner "Try again", discard dialog on back arrow, Cancel and system back (clean form closes at once), save disabled while busy, forced LTR for link, file name, credential ID, typed text direction, no tabs — `TC/presentation/certificate_form_page_test.dart` (needs: T010, T033)
- [X] T043 [P] [US1] Router test: lock route pushed over a nested root-navigator route survives refresh with form state — `test/navigation/pushed_route_survives_refresh_test.dart` (needs: T032)
- [X] T044 [US1] Implement the form bloc — `C/presentation/bloc/certificate_form_bloc.dart`, `C/presentation/bloc/certificate_form_event.dart`, `C/presentation/bloc/certificate_form_state.dart` (needs: T041)
- [X] T045 [US1] Implement form page and widgets (banner, fields, date fields, tag editor, attachment panel, attach sheet, discard dialog with `PopScope`, Save, Cancel) — `C/presentation/pages/certificate_form_page.dart`, `C/presentation/widgets/` (needs: T039, T042, T044)
- [X] T046 [US1] Add route `/certificates/new` on the root navigator, declared before `:id`; register the bloc; Save goes to the list with the "Saved" snackbar (`clearSnackBars` before show) — `lib/navigation/app_router.dart` (needs: T040, T043, T045)
- [X] T047 [US1] App flow tests: add to list with "Saved"; app locks during attach, under the discard dialog and under the snackbar, then returns with entries and file (CE-01.E8, FR-007) — `test/app/certificates_flow_test.dart` (needs: T046)

**Checkpoint**: US1 works end to end.

## A6. US3 View details and file

**Independent test**: open a certificate with a PDF and a link; read fields, view full screen, share, open the link.

- [X] T048 [P] [US3] Detail and viewer cubit tests: every state, NotFound, Error and retry, reload on `changes`, `share` and `openLink` failures counted, `reportUnreadable` removes Share for a same-size damaged file, subscriptions cancelled — `TC/presentation/certificate_detail_cubit_test.dart`, `TC/presentation/certificate_viewer_cubit_test.dart` (needs: T033)
- [X] T049 [P] [US3] Detail widget tests: badge, title, all tags, facts card, optional parts hidden, "No expiry", expiry-line plurals, preview ready, none and unavailable, no Share without usable file, link shown without prefix and LTR, share and link failure messages, loading, error, gone with "Back to list", unparsable id, tabs shown, no colour filter in dark theme — `TC/presentation/certificate_detail_page_test.dart` (needs: T022, T033)
- [X] T050 [P] [US3] Viewer widget tests: Close, file name, image in `InteractiveViewer`, PDF "Page n of N" viewer wiring, loading, unreadable, gone, system back, covers tabs, original colours and white PDF page in dark theme; real PDF rendering is device QA — `TC/presentation/certificate_viewer_page_test.dart` (needs: T010, T033)
- [X] T051 [US3] Implement detail cubit, page and widgets (facts card, preview of image or PDF page 1 decoded at display size, Share with iPad origin, link, description, gone) — `C/presentation/bloc/certificate_detail_cubit.dart`, `C/presentation/pages/certificate_detail_page.dart`, `C/presentation/widgets/` (needs: T039, T048, T049)
- [X] T052 [P] [US3] Implement viewer cubit and page (`InteractiveViewer`, `PdfViewPinch`) — `C/presentation/bloc/certificate_viewer_cubit.dart`, `C/presentation/pages/certificate_viewer_page.dart` (needs: T048, T050)
- [X] T053 [US3] Add routes `/certificates/:id` (Home branch) and `/certificates/:id/file` (root navigator); rows open detail with `go`; register holders — `lib/navigation/app_router.dart`, `C/presentation/pages/certificates_list_page.dart` (needs: T046, T051, T052)
- [X] T054 [US3] App flow tests: Home to full-screen file in 3 taps (SC-004); lock over viewer, share and browser returns to the same screen and hides content (CE-03.E8, FR-007) — `test/app/certificates_flow_test.dart` (needs: T047, T053)

## A7. Slice A checkpoint

- [X] T055 [P] Extend the matrix to Home, list, form, detail, viewer: light/dark x en/ar, small width, large text, no clipping (SC-006) — `test/app/ui_matrix_test.dart` (needs: T053)
- [X] T056 [P] Docs: new feature context file; Home row and states; restore check and marker; storage, packages and structure — `lib/features/certificates/certificates.md`, `lib/features/home/home.md`, `lib/features/app_lock/app_lock.md`, `README.md` (needs: T053)
- [X] T057 Run `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` (report counts) — whole project (needs: T022, T054, T055, T056)
- [X] T058 Rebuild staging: Android debug APK and iOS no-codesign; recheck merged permissions — `build/` output only (needs: T057)
- [X] T059 `code-reviewer` on the slice A diff; fix CRITICAL/HIGH (R14, at most 2 rounds); rerun T057 after fixes — slice A diff (needs: T058)

**Checkpoint A**: format, analyze, tests and both builds clean; code review has no open CRITICAL/HIGH. Slice B does not start before this.

---

# SLICE B: edit, delete, swipe, Undo, reset erase (code review 2)

## B1. Foundation

- [X] T060 [P] Add slice B strings (`certEditTitle`, `saveChanges`, `editAction`, `deleteAction`, `swipeDelete`, `deleteTitle`, `deleteConfirm`, `deleteBody`, `deletedMessage`, `undo`, and any contract key not yet added); run `flutter gen-l10n` — `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` (needs: T059)
- [X] T061 [P] Add `AppSizes` swipe action width and undo line height; `AppMotion` undo duration — `lib/utils/style/app_dimensions.dart`, `lib/utils/style/app_motion.dart` (needs: T059)

## B2. US4 Edit

**Independent test**: change fields and file, save, reopen after restart; change again and discard.

- [X] T062 [P] [US4] Update tests: fields, tags and `updatedAt`; file replaced or removed deletes the old file after save; every save step failing keeps the old file and row; missing or damaged file can be replaced or removed; deleted or absent gives `notFound` — `TC/data/certificate_update_test.dart` (needs: T059)
- [X] T063 [US4] Add `update` and `UpdateCertificate`; register — `C/domain/repositories/certificate_repository.dart`, `C/domain/usecases/update_certificate.dart`, `C/data/repositories/certificate_repository_impl.dart`, `C/data/datasources/`, `lib/app/di/service_locator.dart`, `test/support/fakes.dart` (needs: T062)
- [X] T064 [P] [US4] Edit-mode bloc tests: Loading, pre-filled, NotFound, LoadError, validation as new, dirty comparison, discard and failed save keep the stored file, only staged files deleted — `TC/presentation/certificate_form_bloc_edit_test.dart` (needs: T063)
- [X] T065 [P] [US4] Edit widget tests: Edit opens pre-filled form, titles and "Save changes", Keep editing, Discard returns to detail unchanged, return to detail with "Saved" — `TC/presentation/certificate_edit_page_test.dart` (needs: T060, T063)
- [X] T066 [US4] Implement edit mode, the Edit action on detail and route `/certificates/:id/edit` (root navigator); add `certificateEdit(id)` — `C/presentation/bloc/certificate_form_bloc.dart`, `C/presentation/pages/certificate_form_page.dart`, `C/presentation/pages/certificate_detail_page.dart`, `lib/navigation/app_routes.dart`, `lib/navigation/app_router.dart` (needs: T064, T065)

**Checkpoint**: US4 works end to end.

## B3. US5 Delete and Undo (incl. HOME-CE.3)

**Independent test**: delete from detail and by swipe; undo one; let another pass 5 seconds; restart.

- [X] T067 [P] [US5] Soft delete and restore tests: leaves list and count, `find` gives `notFound`, row and file kept, `updatedAt` unchanged, still deleted after reopen, failures leave state unchanged — `TC/data/certificate_delete_test.dart` (needs: T063)
- [X] T068 [US5] Add `delete`, `restore`, `DeleteCertificate`, `RestoreCertificate`; register — `C/domain/repositories/certificate_repository.dart`, `C/domain/usecases/delete_certificate.dart`, `C/domain/usecases/restore_certificate.dart`, `C/data/repositories/certificate_repository_impl.dart`, `C/data/datasources/`, `lib/app/di/service_locator.dart`, `test/support/fakes.dart` (needs: T067)
- [X] T069 [P] [US5] `CertificateDeletionCubit` tests with injected clock: Idle, Pending, Restored, expiry at 5 s, newer delete replaces, failed delete, failed Undo offers a fresh 5 s, `clear`, timers cancelled — `TC/presentation/certificate_deletion_cubit_test.dart` (needs: T068)
- [X] T070 [P] [US5] Dialog and swipe tests: copy, Cancel and dismiss change nothing; swipe toward start in LTR and RTL reveals only "Delete", swipe back or outside tap closes, one open row; screen-reader delete action; delete from detail lands on list, last one shows empty state — `TC/presentation/certificate_delete_ui_test.dart` (needs: T060, T068)
- [X] T071 [US5] Implement the deletion cubit — `C/presentation/bloc/certificate_deletion_cubit.dart` (needs: T069)
- [X] T072 [US5] Implement `SwipeToDelete`, delete dialog (`showDestructiveConfirm`), row and detail delete actions — `C/presentation/widgets/swipe_to_delete.dart`, `C/presentation/widgets/certificate_delete_dialog.dart`, `C/presentation/pages/certificates_list_page.dart`, `C/presentation/pages/certificate_detail_page.dart` (needs: T061, T070, T071)
- [X] T073 [US5] App flow tests: 5 s snackbar then gone; running-out line mirrored; latest delete only; Undo opens detail from Home, Settings, list, detail and only restores on form, viewer, PIN screens (approved deviation, OQ4); "Saved" or failure replaces Undo which returns for the time left; time runs while locked and nothing shows on the lock screen; failed delete and Undo messages; Home and list count after delete and Undo (HOME-CE.3) — `test/app/certificate_delete_flow_test.dart` (needs: T066, T072)
- [X] T074 [US5] Provide the cubit app-wide, add the Undo listener (`persist: false`, only while unlocked, remaining time, snackbar order) and clear snackbars in `AppGate` on lock — `lib/app/app.dart`, `lib/app/certificate_undo_listener.dart`, `lib/app/widgets/app_gate.dart`, `lib/app/di/service_locator.dart` (needs: T073)

**Checkpoint**: US5 and HOME-CE.3 work end to end.

## B4. Reset erases certificates (FR-005)

- [X] T075 [P] `EraseAppData` tests: `LocalData.eraseAll` first, then lock, then preferences; erase failure keeps the lock; retry succeeds — `test/shared/security/erase_app_data_test.dart` (needs: T059)
- [X] T076 [P] App flow tests: Reset from forgot-PIN and the certificate load error erases certificates incl. deleted ones and files, and clears a pending Undo — `test/app/certificate_reset_flow_test.dart` (needs: T074)
- [X] T077 Extend `EraseAppData` with `LocalData` and clear the pending Undo on reset — `lib/shared/security/domain/usecases/erase_app_data.dart`, `lib/app/di/service_locator.dart`, `lib/app/widgets/app_gate.dart`, `test/support/app_harness.dart` (needs: T074, T075, T076)

## B5. Slice B checkpoint

- [X] T078 [P] Extend the matrix to edit form, delete dialog, open swipe row and Undo snackbar (SC-006) — `test/app/ui_matrix_test.dart` (needs: T077)
- [X] T079 [P] Update docs for edit, delete, Undo and reset erase — `lib/features/certificates/certificates.md`, `lib/features/home/home.md`, `lib/features/app_lock/app_lock.md`, `README.md` (needs: T077)
- [X] T080 Run `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test` (report counts) — whole project (needs: T078, T079)
- [X] T081 Staging builds for Android and iOS; repeat the 16 KB checks of T008; recheck merged permissions — `build/` output only (needs: T080)
- [X] T082 `code-reviewer` on the slice B diff; fix CRITICAL/HIGH (R14, at most 2 rounds); rerun T080 after fixes — slice B diff (needs: T081)

**Checkpoint B**: format, analyze, tests and builds clean; code review has no open CRITICAL/HIGH.

---

## C. DoD, verification and registry

- [ ] T083 DoD project-rule sweep: layer direction, no cross-feature imports, `shared` imports no feature, strings and tokens not inline, no new network call or secret (FR-008), resources disposed, no debug prints or temp files — `lib/`, `test/` (needs: T082) — **deferred: pending device QA, user approved** (only the import, `print`/`debugPrint`/`TODO` sweep is evidenced in `verification.md`; the rest of the sweep is not recorded)
- [ ] T084 Run the quickstart device and backup checks where devices exist (incl. SC-001, SC-002, SC-007, offline); record evidence and list every unexercised item as **pending device QA** (pickers, camera denial, share sheet, PDF rendering, backup/restore, Quick Start, lock during pickers). If Quick Start shows the storage error, ask the user before the keychain-marker fallback (OQ3) — `specs/002-certificates/verification.md` (needs: T083) — **deferred: pending device QA, user approved** (Android emulator run and the pending list are in `verification.md`; the device and backup checks are not complete)
- [ ] T085 Profile refresh: ask the user to run Project Discovery in refresh mode; do not hand-edit — `specs/project_profile.md` (needs: T082) — **deferred: the user is to run the Project Discovery refresh**
- [X] T086 `context-registrar`: add the certificates entry and write the feature context (links, acceptance criteria to task IDs); no API catalog entry — `specs/feature_catalog.json`, `specs/002-certificates/feature_context.md` (needs: T084)
- [X] T087 `context-registrar`: record coverage matrix, deviations (CE-05.3, OQ4) and progress; confirm all tasks checked or deferred with user approval — `specs/work_ledger/work_items/WI-0003-certificates.md`, `specs/work_ledger/summary.md`, `specs/002-certificates/tasks.md` (needs: T086)

---

## Dependencies

A0 gate -> A1 -> A2 -> A3 -> A4 -> A5 -> A6 -> Checkpoint A -> B1 -> B2 -> B3 -> B4 -> Checkpoint B -> C. No cycles. Tasks sharing `app_router.dart`, `service_locator.dart`, `test/support/`, the `.arb` files or a flow test run in the order their "needs" give, never in parallel.

## Coverage matrix

| ID | Tasks |
|---|---|
| CE-01.1 | T038, T040, T042, T045, T046 |
| CE-01.2 | T028, T029, T042, T045 |
| CE-01.3 | T028, T029, T041 |
| CE-01.4, CE-01.5 | T023, T025, T041, T042 |
| CE-01.6 | T026, T027, T046, T047 |
| CE-01.E1 | T023, T042 |
| CE-01.E2, E3 | T028, T041, T042 |
| CE-01.E4 | T002, T028, T041, T084 |
| CE-01.E5 | T028, T041 |
| CE-01.E6 | T009, T026, T041, T042 |
| CE-01.E7 | T041, T042, T045 |
| CE-01.E8 | T043, T047, T084 |
| CE-02.1, E3 | T026, T038, T039, T040 |
| CE-02.2, E4 | T023, T038, T039 |
| CE-02.3, E1, E5 | T037, T038, T040 |
| CE-02.E2 | T012, T021, T022, T026, T038 |
| CE-03.1, E1-E3 | T048, T049, T051, T053 |
| CE-03.2 | T050, T052, T054, T084 |
| CE-03.3, CE-03.4 | T030, T031, T049, T051 |
| CE-03.E4, E5 | T048, T049, T051 |
| CE-03.E6 | T026, T048-T052, T062 |
| CE-03.E7 | T030, T048, T049 |
| CE-03.E8 | T054, T084 |
| CE-03.E9 | T049, T050, T084 |
| CE-04.1 | T064-T066 |
| CE-04.2, CE-04.3 | T062, T063, T065, T066 |
| CE-04.4, E2, E3 | T064-T066 |
| CE-04.E1 | T062, T064 (with CE-01 tasks), T047 |
| CE-05.1, E1 | T070, T072 |
| CE-05.2, E2, E3 | T067-T074 |
| CE-05.3 (deviation OQ4) | T067, T073, T074 |
| CE-05.E4, E5 | T069, T071, T073, T074 |
| HOME-CE.1, CE.2, CE.4 | T034-T036 |
| HOME-CE.3 | T067, T073 |
| FR-001 | T023-T027, T042 |
| FR-002 | T012, T013, T026, T084 |
| FR-003 | T014-T017, T026, T028, T062, T064 |
| FR-004 | T067, T068 |
| FR-005 | T016, T017, T075-T077 |
| FR-006 | T003-T006, T019, T020, T084 |
| FR-007 | T047, T054, T073, T074, T084 |
| FR-008 | T030, T031, T083 |
| FR-009 | T010, T038, T042, T060 |
| FR-010 | T002 |
| SC-001 | T084 (manual only) |
| SC-002 | T012, T026, T084 |
| SC-003 | T023, T038 |
| SC-004 | T054 |
| SC-005 | T026, T028, T041, T062 |
| SC-006 / UI matrix | T055, T078, T084 |
| SC-007 | T083, T084 (device only) |
