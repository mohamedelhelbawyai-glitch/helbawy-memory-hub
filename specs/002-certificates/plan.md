# Implementation Plan: Certificates

**Branch**: `002-certificates` | **Date**: 2026-12-05 | **Spec**: [spec.md](spec.md) | **Work item**: `WI-0003`
Companions: [research.md](research.md), [data-model.md](data-model.md), [contracts/interfaces.md](contracts/interfaces.md), [contracts/ui-and-l10n.md](contracts/ui-and-l10n.md), [quickstart.md](quickstart.md)

## Summary

Certificates are permanent records in an on-device SQLite database (versioned tables, forward-only migrations) with attached files in app private storage. The whole feature (domain, data, screens) lives in `lib/features/certificates/`; Home reads only a small count interface in `lib/shared/certificate_count/`. Existing patterns are kept: `get_it`, `go_router`, `flutter_bloc`, `Result`/`Failure`, `data -> domain <- presentation`. No backend, account or network call.

## Technical Context

- **Language/Version**: Dart 3.13.2, Flutter 3.47.2 (`pubspec.yaml` `sdk: ^3.13.2`).
- **Dependencies**: existing, plus those in *New dependencies* (approved 2026-12-05).
- **Storage**: SQLite file and attachments under the application support directory; existing preferences and secure storage unchanged in content.
- **Testing**: `flutter_test`; hand-written fakes (`test/support/`); real SQL on the host with the same `sqflite_common_ffi` engine the app ships.
- **Platforms**: Android (Flutter default minSdk 24, compile/target 36), iOS 15.0. No Podfile; plugins resolve through Swift Package Manager.
- **Scale**: one owner, tens to hundreds of certificates. The list is read whole; no pagination.
- **Constraints**: offline; 20 MB per file; EN/AR, light/dark.

## Constitution Check

**No constitution**: `.specify/memory/constitution.md` is the unfilled template, so it sets no gate. No mistakes log exists. Checked against the project rules instead:

| Rule | Result |
|---|---|
| Layer direction, domain free of frameworks and packages | Pass |
| No cross-feature imports | Pass: no feature imports another, `shared` never imports a feature; `lib/app` and `lib/navigation` compose |
| Existing state, DI, routing libraries; no second one | Pass |
| Ask before storage choice, new dependency, permission, shared non-additive change (R5) | Pass: approved by the user 2026-12-05 |
| Strings in both `.arb` files; tokens only; EN/AR x light/dark | Pass by design, verified in tests |
| No secrets; network logging unchanged | Pass |

No exceptions; Complexity Tracking is empty. The profile is stale (it predates `get_it`, layering and app lock); code and `specs/001-welcome-home-lock/` were followed. Profile refresh is recommended.

## Structure decision

```text
lib/core/result.dart                      (+ FailureKind values)
lib/handlers/database/                    app_database.dart, app_schema.dart (ordered migrations)
lib/handlers/file_store_handler.dart      app private files: staging, attachments, erase
lib/handlers/device_marker_handler.dart   non-backed-up install marker (platform channel)
lib/shared/local_data/{domain,data}/      LocalData: erase every owner record and file
lib/shared/certificate_count/domain/      CertificateCount: watch the number of non-deleted certificates
lib/shared/widgets/                       stored_data_error.dart
lib/features/certificates/
  certificates.md
  domain/{entities,repositories,usecases}/
  data/{models,repositories,datasources}/ DB rows, repo and count impl, picker/share/link gateways
  presentation/{bloc,pages,widgets}/      list, detail, form, viewer, delete+Undo cubit, status badge, file tile
lib/features/home/presentation/           bloc/home_certificates_cubit.dart, widgets/home_certificates_row.dart
lib/app/                                  composition root: DI, certificate_undo_listener.dart, AppGate change
lib/navigation/                           routes
```

- **Why one shared interface**: Home needs only the count and cannot import the feature. `lib/shared/local_data/` stays generic (no certificate imports). `lib/app` wires DI and the Undo listener and may import the feature.
- **Why database in `handlers/`**: later notes, skills, goals and learning add their own tables through `app_schema.dart` to the same database.
- **Use cases** are kept, matching the existing code.

| Reuse (opened) | For |
|---|---|
| `core/result.dart`, `core/clock.dart` | failures, today, timestamps, testable timers |
| `shared/widgets/confirm_dialog.dart` `showDestructiveConfirm` | delete and reset confirmation |
| `AppPage`, `CommandHeader`, `AppEmptyState` (`action`), `AppBadge` (success, warning, destructive, outline), `ShimmerContainer`, `AppIcon`, `DashedBorder`, `section_caption` | screens and states |
| `app/widgets/storage_error_actions.dart` | moved to `shared/widgets/stored_data_error.dart` with the title/body; used by the startup error page, Home, list, detail |
| `AppLockEraseEvent` and `AppGate` erase listener | "Reset app" from certificate errors |
| Lucide icons already registered (award, file-text, file-image, image, trash-2, share-2, external-link, pencil, plus, x, triangle-alert) | no new assets |
| `showDatePicker` (Flutter), `InteractiveViewer` | dates, image zoom |

## State decision

`flutter_bloc`; Cubit for load/command flows, Bloc for the multi-step form. Single-screen holders are created by the router from `get_it`. Details and states: [contracts/interfaces.md](contracts/interfaces.md).

| Holder | Why |
|---|---|
| `CertificatesListCubit`, `CertificateDetailCubit`, `CertificateViewerCubit` | read and react to repository `changes` |
| `HomeCertificatesCubit` | watches `CertificateCount` only |
| `CertificateFormBloc` | many user events, attach and save in flight, dirty tracking |
| `CertificateDeletionCubit` (in the feature, provided app-wide by `MyHubApp`) | Undo must survive navigation and locking (D27) |

Screens never use the result of `context.push` (dropped on router refresh); they refresh from `CertificateRepository.changes`.

## Routing

New constants in `AppRoutes`; nested under the Home branch so Home stays the base.

| Route | Screen | Navigator |
|---|---|---|
| `/certificates` | list | Home branch (tabs shown, as designed) |
| `/certificates/new` (declared before `:id`) | form | root (no tabs, as designed) |
| `/certificates/:id` | detail | Home branch (tabs shown) |
| `/certificates/:id/edit` | form | root (no tabs, as designed) |
| `/certificates/:id/file` | viewer | root (covers tabs, D17) |

Navigate with `go` to nested paths. An unparsable id shows "This item is gone". `appRedirect` needs no change. Add a test that a pushed lock route over a nested root-navigator route survives refresh with form state.

## Key behaviour

1. **Attach**: pick, check size (<= 20,971,520 bytes) and type (extension jpg/jpeg/png/pdf when present, and file signature), copy into `hub/staging/`, delete the picker's temporary copy (leftovers are covered by transient cleanup, data-model.md). A refusal leaves the earlier attachment.
2. **Save**: crash-safe protocol in [data-model.md](data-model.md#file-and-row-consistency). A failed save keeps the staged file and every entry.
3. **Storage full** (`ENOSPC`, `SQLITE_FULL`) maps to `FailureKind.storageFull` and shows the designed banner; other save failures show "Could not save. Try again." Attach failures of any cause show D21.
4. **App lock**: unchanged. The form bloc stays alive under the pushed lock route, so a picker result arriving while locked is applied behind it. `AppGate` additionally clears snackbars when it locks, because the root `ScaffoldMessenger` would otherwise show them on the lock screen.
5. **Delete/Undo**: soft delete (`deleted_at`). `CertificateDeletionCubit` holds the id and deadline. The app-layer listener shows the snackbar for the remaining time only while unlocked (`persist: false`, since action snackbars otherwise stay). A newer delete replaces it (D27). A failed Undo shows "Could not save. Try again." with Undo for a fresh 5 s (D31). Successful Undo opens the detail screen from Home, Settings, the list or detail; on the form, viewer or PIN screens it only restores and stays (approved deviation from CE-05.3). Reset clears the pending Undo. **Snackbar order**: one at a time, the newest replaces the current one (`clearSnackBars` before show). If Saved or a failure message replaces Undo, the Undo listener shows Undo again when that message closes, for what is left of the same deadline.
6. **Status and day counts**: computed from calendar dates with the injected clock; a small `TodayBuilder` rebuilds when the route becomes current or the app resumes.
7. **Reset**: `EraseAppData` calls `LocalData.eraseAll()` first (attachments, staging and transient copies, then database marker and database file), then lock, then preferences. A failure stops before the lock is removed, so data never ends up unprotected; retry is idempotent and works on a corrupt database because files are deleted, not queried.
8. **Damaged or lost database**: the owner sees the load error, never the empty state, and the damaged file is kept ([data-model.md](data-model.md#damaged-or-lost-database)).

## New dependencies (approved 2026-12-05)

Resolved together by `flutter pub add` on a scratch copy of `pubspec.yaml`/`pubspec.lock` (Flutter 3.47.2). No code generation. No Android or iOS build was run. Reasons and rejected alternatives: [research.md](research.md).

| Package (constraint ^) | For | Publisher, latest release | iOS min | Native setup |
|---|---|---|---|---|
| `sqflite_common_ffi` 2.4.7 (brings `sqlite3` 3.5.2) | database; never deletes a damaged file; same engine in tests | tekartik.com, 2026-11 | build not verified | bundles SQLite through a build hook that downloads a hash-checked binary from the `sqlite3` GitHub releases on first build and test |
| `path_provider` 2.1.6 | support directory (already transitive) | flutter.dev, 2026-06 | within 15 | none |
| `path` 1.9.1 | path joining (already transitive) | dart.dev | n/a | none |
| `file_picker` 13.4.1 | Files source | victorcarreras.dev, 2026-11 | 14 (`file_picker_darwin` 2.5.2); Android 21 | none |
| `image_picker` 1.2.4 | gallery, camera | flutter.dev, 2026-10 | 15; Android 24 | iOS usage strings |
| `pdfx` 2.11.1 | PDF preview and viewer with pinch zoom | serge.software, 2026-11 | 13; uses platform PDF renderers | none |
| `share_plus` 13.3.1 | share sheet | fluttercommunity.dev, 2026-10 | 13 | none (own FileProvider) |
| `url_launcher` 6.3.3 | browser | flutter.dev, 2026-10 | 13; Android 24 | none |

App size: SQLite is now bundled (estimated about 1-2 MB per ABI, not measured); no PDF engine is bundled. `pdfx` also brings `photo_view`, `uuid`, `synchronized` and a few small Dart packages.

## Platform impact

| Area | Android | iOS |
|---|---|---|
| Permissions | **none added**. `CAMERA` is deliberately not declared: the system camera app is used. Verify the merged manifest gains none | `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` |
| Gradle / project | none expected | none; `Info.plist` plus both `InfoPlist.strings` |
| Backup (FR-006) | Today only `sharedpref` is excluded, and `shared_preferences` and `flutter_secure_storage` 11.2.0 both live there. Database and files under `files/hub/` are therefore included. Add `<exclude domain="file" path="hub/staging/"/>` to `backup_rules.xml` and to both sections of `data_extraction_rules.xml`. Cloud quota 25 MB | Application Support is backed up by default; nothing to add. **Gap today**: lock flags in `NSUserDefaults` are backed up while the PIN (keychain, this device only) is not moved to a new phone, so a restored phone lands on the storage error whose Reset would erase the restored certificates |
| Native code | `MainActivity`: install-marker channel (file in `noBackupFilesDir`) | `AppDelegate`: same channel (file in Application Support with `isExcludedFromBackup`) |
| Notifications, background, deep links, Firebase | none | none |

**Restore fix (approved, changes app-lock loading)**: `LockRepositoryImpl.load` checks the marker. Marker absent, lock flag on and PIN read successfully returns nothing: the settings were restored from a backup, so remove `lockEnabled` and `lockAfterMinutes`. Then create the marker. Marker present and PIN missing, or any read error, still fails closed. Existing installs (PIN present, no marker) just gain the marker. This delivers the spec assumption "restored certificates open without App lock"; PIN, lock screens and timing do not change.

**Upgrade case**: an existing install with the lock on, no marker and a PIN that is already missing (the storage error today) would be treated as restored and open unlocked.

**Fallback if Quick Start QA shows the risk**: keep the marker as a keychain item with `first_unlock_this_device` (the existing secure storage) instead of a file. No native code, and it never transfers to another phone. Trade-off: if the keychain loses all items on the same phone, marker and PIN vanish together and the app opens unlocked instead of failing closed. The file marker keeps failing closed, but iOS Quick Start direct transfer might copy the excluded file while leaving the PIN behind, giving the storage error whose Reset erases the transferred data (device QA).

**New usage strings (approved 2026-12-05, FR-010)**

| Key | English | Arabic |
|---|---|---|
| `NSCameraUsageDescription` | Helbawy Hub uses the camera so you can photograph a certificate and attach it. | يستخدم هلباوي هب الكاميرا لتصوّر الشهادة وترفقها. |
| `NSPhotoLibraryUsageDescription` | Helbawy Hub reads the photo you choose from your gallery to attach it to a certificate. | يقرأ هلباوي هب الصورة التي تختارها من المعرض لإرفاقها بالشهادة. |

## Shared-module changes

Non-additive changes approved 2026-12-05.

| Change | Kind |
|---|---|
| `EraseAppData` takes `LocalData` and erases it first | non-additive |
| `LockRepositoryImpl.load` restore check; `InstallMarker` dependency | non-additive |
| `StorageErrorActions` moved to `shared/widgets/stored_data_error.dart` | non-additive (move) |
| `AppGate` clears snackbars on lock | non-additive |
| `HomePage` shows row, count states, conditional empty state | non-additive |
| `FailureKind` + `storageFull`, `permissionDenied`, `notFound`, `actionFailed` | additive |
| new `shared/certificate_count` and `shared/local_data` | additive |
| `AppRoutes`, router, DI, `app_dimensions.dart`, `.arb` files, test harness and fakes | additive |

Registry deliverables (written by `context-registrar`): `specs/feature_catalog.json` entry and `specs/002-certificates/feature_context.md`. No API catalog entry (no contract).

Docs to update with the code: `home.md`, `app_lock.md`, new `certificates.md` files, `README.md` (storage, packages, structure), `specs/project_profile.md` refresh. No privacy policy exists; store disclosures stay "no data collected".

## Implementation slices (one code review each)

**A. Data, Home, add, list, view**: **gate first**: with dependencies and native changes in place, Android and iOS builds pass and the bundled SQLite `.so` files are checked for 16 KB page-size alignment on Android; then database, schema v1, file store, `LocalData`; certificate domain/data (create, read, count) and the count interface; backup rules, marker and restore fix; Home row and states; list and states; add form with attach sources, validation, discard, storage-full; detail; viewer; share; link; routes, DI, l10n, tests.
Covers US1, US2, US3, US6 (except HOME-CE.3), FR-001-003, FR-006-010.

**B. Edit, delete, undo, reset**: edit form and update with file replacement/removal; delete dialog, swipe row and semantics action; deletion cubit and Undo listener; `AppGate` snackbar change; `EraseAppData` extension; tests.
Covers US4, US5, HOME-CE.3, FR-004, FR-005.

Slice A alone is not releasable: Reset does not yet erase certificates.

## Requirement map

| Requirements | Plan part |
|---|---|
| CE-01.1-6, E1-E8; FR-001 | form bloc, `ValidateCertificate`, `AttachFile`, save protocol, lock behaviour |
| CE-02.1-3, E1-E5 | list cubit, ordering query, status, `StoredDataError` |
| CE-03.1-4, E1-E9 | detail and viewer cubits, `FileCondition`, share/link gateways, original colours (no tint or filter, white PDF page) |
| CE-04.1-4, E1-E3 | form bloc edit mode, update protocol, dirty comparison |
| CE-05.1-3, E1-E5 | confirm dialog, swipe row, deletion cubit |
| HOME-CE.1-4 | Home cubit and row |
| FR-002, FR-003 | data-model durability and cleanup |
| FR-004, FR-005 | soft delete, `LocalData` |
| FR-006 | Platform impact: backup |
| FR-007, FR-008 | lock route on top, snackbar clearing, share file only |
| FR-009, FR-010 | contracts/ui-and-l10n.md, approved usage strings |
| SC-001-007, UI matrix | test plan, quickstart |

## Test plan

| Layer | Tests |
|---|---|
| Domain | validation (spaces-only, equal and earlier dates, link rule), status boundaries (yesterday, today, +30, +31, no expiry), tags, file limits (20 MB exact and +1), fallback names |
| Data (ffi, temp dir) | schema v1 create, reopen, downgrade refused, ordering and ties, soft delete/undo, tags; every step of the save protocol failing; startup cleanup; erase on a corrupt database; failed open is retried; damaged file kept byte for byte and reported as `storageUnreadable`; missing or empty database with the marker, or new database with attachments present, never lists as empty; erase and startup cleanup remove staging, `cacheDir/share_plus` and picker copies; storage-full mapping; restore-check matrix |
| State | every holder's states incl. Empty, Error, Retry, NotFound; detail `reportUnreadable` removes Share for a same-size damaged file; snackbar order; double save; failed delete and Undo; Undo expiry and replacement with injected clock |
| Widget (fake repository and gateways) | list, Home, detail, form, dialogs, swipe in LTR and RTL, semantics action; `ui_matrix_test.dart` extended: light/dark x EN/AR, small width, large text; Arabic dates use Western digits |
| App flow | add to list; lock during attach and under dialog, snackbar and viewer; Undo across lock; reset erases; nested route survives refresh |
| Existing | harness registers fakes; Home and lock tests updated (missing-PIN cases seed the marker) |

DoD (profile section 15 and workflow): `flutter pub get`, `flutter gen-l10n`, `dart format lib test`, `flutter analyze` (zero issues), `flutter test`; staging builds for Android and iOS; UI matrix. Native pickers, camera denial, share sheet, PDF rendering, backup/restore and lock during pickers are **pending device QA** until run on devices.

## Risks

- A damaged database has no in-app repair (accepted, OQ6).
- Bundled SQLite via build hook is unverified on device builds; slice A builds both platforms first.
- Transient cleanup assumes pickers and share use only Android `cacheDir` and iOS `tmp/` (read from package sources; confirm on device).
- No platform build with the new plugins yet (AGP 9.1 with `builtInKotlin=false`; `pdfx` pins `compileSdk 35`).
- `file_picker` copies the whole chosen file into cache before the size can be checked; very large picks cost time and space, then are refused and cleared.
- Android may end the app while the camera is open; the form is lost (D30).
- `MainActivity` has `taskAffinity=""`; returning through the launcher while a picker is open needs device QA.
- Android HEIC gallery images are refused by the type rule; iOS converts them to JPEG.

## User decisions (2026-12-05: "restructure, and approve plan, all recommended")

No open questions.

| ID | Decision |
|---|---|
| OQ1 | Packages approved, including bundled SQLite and its build-time download |
| OQ2 | Both usage strings approved |
| OQ3 | iOS restore fix approved with the file marker; switch to the keychain marker if Quick Start QA shows the risk |
| OQ4 | **Approved deviation from CE-05.3**: Undo on the form, PIN screens or viewer restores and stays there (`spec.md` unchanged) |
| OQ5 | Accepted: CE-01.E4 occurs on iOS only |
| OQ6 | (a) accepted: a damaged database file is kept but cannot be repaired in the app. The owner sees the load error and can try again, restore an earlier phone backup if one exists, or Reset, which erases it. A backup made after the damage holds the damaged file |

## Documentation (this feature)

`plan.md`, `research.md`, `data-model.md`, `contracts/interfaces.md`, `contracts/ui-and-l10n.md`, `quickstart.md`; `tasks.md` in Phase 04. `speckit-plan` scripts were not run, to avoid writes outside this folder; the template was filled by hand.

## Complexity Tracking

None.
