# Verification: Certificates (FEAT-002, WI-0003)

| Field | Value |
|---|---|
| Date | 2026-12-05 |
| Branch | `002-certificates`; verified while uncommitted on top of `d06eb46` |
| Written by | The orchestrator session (user chose "continue" on the trimmed option: no `qa-verifier`, no `final-auditor`). **The evidence below has not been independently audited.** |
| Status | Approved by the user 2026-12-05, device testing still pending. Verbatim reply: "approve, all recommended" |

## Gates (run after the last code change)

| Check | Result |
|---|---|
| `dart format --set-exit-if-changed lib test` | 286 files, 0 changed |
| `flutter analyze` | No issues found |
| `flutter test --coverage` | 424 passed, 0 failed |
| Line coverage without generated l10n | 94.0% (4258/4528); files with "certificate" in the path 94.4% (1882/1994) |
| `flutter build apk --debug --flavor staging` | Built |
| `flutter build ios --debug --no-codesign --flavor staging` | Built |
| SQLite 16 KB alignment, merged permissions (no `CAMERA`) | Reported by `flutter-expert`; not re-run here |
| Import sweep | `shared`, `handlers`, `core`, `utils` import no feature; certificates domain imports no plugin or Flutter; no `print`, `debugPrint`, `TODO` in `lib` |
| Code review 1 (slice A) | PASS, no CRITICAL/HIGH |
| Code review 2 (slice B) | PASS, no CRITICAL/HIGH |
| Release builds, signed IPA | Not run |

## Android emulator run (Pixel 4 XL image, API 37, 16 KB pages, staging debug, English, light)

| Observed | Criteria |
|---|---|
| Home shows the Certificates row, "No items yet", then "1 item" with the empty message hidden | HOME-CE |
| Empty list with "Add certificate" | CE-02.3 |
| Form fields, issue date pre-filled | CE-01.1 |
| System back on a changed form asks Keep editing / Discard | CE-04.4 behaviour on a new form |
| Attach sheet; a PDF picked from Files shows name, type, size, Replace, Remove | CE-01.2 (Files only) |
| Save returns to the list with the row, badge and "Saved" | CE-01.6, CE-02.1 |
| After force-stop the certificate, database and file are still there (`files/hub/`) | persistence |
| Detail with a rendered PDF preview; full-screen viewer with "Page 1 of 1" | CE-03.1, CE-03.2 (one page; pinch not exercised) |
| Share sheet opens with that one file | CE-03.4 |
| Delete dialog; "Moved to Recently Deleted" with Undo; the soft-deleted file is kept | CE-05.1, CE-05.2 |
| Swipe reveals Delete; confirm, Undo opens the detail again | CE-05.1, CE-05.3 |
| The shared copy in `cache/share_plus` was gone after restart | startup cleanup |
| Install marker present in `no_backup/` | restore fix |
| No `E/flutter` or fatal exception in the log at the end | |

## Acceptance coverage by automated tests

The suite passed as a whole. The mapping below follows the task matrix in `tasks.md`; individual assertions were not re-read for this report.

| Criteria | Test files (under `test/`) |
|---|---|
| CE-01 | `features/certificates/domain/validate_certificate_test`, `data/certificate_repository_test`, `data/attachment_repository_test`, `presentation/certificate_form_{bloc,page}_test`, `app/certificates_flow_test` |
| CE-02 | `domain/certificate_status_test`, `presentation/certificates_list_{cubit,page}_test` |
| CE-03 | `presentation/certificate_{detail,viewer}_{cubit,page}_test`, `data/share_and_link_test` |
| CE-04 | `data/certificate_update_test`, `presentation/certificate_form_bloc_edit_test`, `presentation/certificate_edit_page_test` |
| CE-05 | `data/certificate_delete_test`, `presentation/certificate_deletion_cubit_test`, `presentation/certificate_delete_ui_test`, `app/certificate_delete_flow_test` |
| Home row | `features/home/*` |
| Database, files, reset, restore marker | `handlers/*`, `shared/local_data/*`, `shared/security/*`, `app/certificate_reset_flow_test` |
| UI matrix (en/ar, light/dark, 320x568, text 2.0) | `app/ui_matrix_test` |

## Not verified (pending device QA)

- **Nothing was run on iOS** (build only): bundled SQLite at run time, install marker, pickers, usage strings, share sheet, PDF rendering.
- Arabic and dark theme on a device (tests only).
- Gallery and camera attach, camera refusal, 20 MB boundary with real files, cancelling each picker.
- Multi-page PDF, pinch and drag, damaged or password-protected PDF.
- Opening a verification link in the browser; editing and replacing a file on a device.
- App lock during pickers, share, link and Undo.
- Backup and restore on both platforms, iPhone Quick Start, upgrade of an install with the lock on.
- Full storage, airplane mode, damaged database on a device.
- Reset on a device.
- SC-001 (add in under a minute) was not timed.

## Approved deviations

- CE-05.3: Undo on a form, PIN screen or viewer restores and stays there.
- "Reset from Settings" in `tasks.md` T076 and `quickstart.md` check 8: Settings has no reset action; reset was tested from other entry points. Approved by the user 2026-12-05: the wording is corrected instead of adding a button; reset is reached from load-error screens and forgot-PIN.

## Open issues (none CRITICAL or HIGH)

The user decided on 2026-12-05 not to fix issues 1-4 now; they are recorded for later.

| # | Severity | Issue |
|---|---|---|
| 1 | Medium | The reset flow test passes even if reset stops clearing a pending Undo. |
| 2 | Medium | No test for a failure while deleting a replaced file after the save commits. |
| 3 | Medium | An Undo queued behind another message can be lost with time left, for example after lock and unlock. No data is lost. |
| 4 | Low | A delete failing while a restore is running could leave the Undo state stuck (needs a millisecond race). |
| 5 | Existing | No iOS back swipe on any screen: `go_router` does not detect this app's `MaterialApp`. Present before this feature. |
| 6 | Known limits | A damaged database has no in-app repair; the form is lost if the phone ends the app behind the camera; Android cloud backup stops above 25 MB. |
| 7 | Open | The attach sheet uses a phone icon for Camera; adding a camera icon is not decided. |
| 8 | Docs | `specs/project_profile.md` is stale: run Project Discovery in refresh mode. `research.md` wrongly says Arabic uses Western digits by default (fixed in code). |

## Definition of Done

Not met in full: no `qa-verifier` or `final-auditor` verdict, device QA pending, `tasks.md` T083-T085 deferred. Box-by-box result: `specs/work_ledger/work_items/WI-0003-certificates.md` §8 *Definition of Done*.
