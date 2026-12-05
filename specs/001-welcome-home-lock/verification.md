# Verification: Welcome, Home and App Lock (WI-0002)

Date: 2026-12-05 · Phase 06

**User approval:** 2026-12-05, "I approve WI-0002" (work item U14). `final-auditor` round 2 was skipped (U12); pending device QA and review finding #8 remain open.

## Gates
| Check | Result |
|---|---|
| `dart format lib test` | clean |
| `flutter analyze` | No issues found |
| `flutter test` | 123 passed, 0 failed, 0 skipped (`+123: All tests passed!`) |
| Line coverage (`flutter test --coverage`, generated l10n excluded) | 2038 / 2171 = 93.9%, measured at 120 tests |
| `flutter build apk --debug --flavor staging` | built (after the review fixes) |
| `flutter build ios --debug --no-codesign --flavor staging` | built (after the review fixes) |
| `flutter build appbundle --flavor production` | built (after the review fixes); signed with debug keys (existing setup) |
| Signed `flutter build ipa` | not run |

## Scenario coverage
Files: FLOW=`test/app/app_lock_flow_test.dart`, WS=`test/app/welcome_and_settings_test.dart`, REG=`test/app/app_lock_regression_test.dart`, MX=`test/app/ui_matrix_test.dart`, SEC=`test/shared/security/lock_security_test.dart`, SH=`test/shared/blocs/state_holders_test.dart`, CON=`test/utils/style/contrast_test.dart`, ACC=`test/app/acceptance_test.dart`, EMU=Android emulator (Android 17, staging debug).

| Scenario | Evidence | Verdict |
|---|---|---|
| AL-01.1 | WS "first launch: three steps…"; EMU welcome → Home | pass |
| AL-01.2 | WS same test (restart goes to Home) | pass |
| TH-01.1, TH-01.3 | ACC "a first launch follows a dark phone"; WS "the system theme follows the phone while running" | pass |
| TH-01.2 | WS "theme and language switch in place and survive a restart" | pass |
| TH-02.1 | CON (palette text, button and outline ratios; icons use the text colors) | pass |
| TH-02.3 | ACC "the lock, its dialog and the status bar are dark when chosen" | pass in tests; seen on a device in light only |
| LO-01.1 | WS `a "ar"/"en"/"fr" phone starts the app accordingly` | pass |
| LO-01.2, LO-01.3 | WS "theme and language switch in place…"; EMU switch to Arabic stays on Settings | pass |
| LO-02.1, LO-02.2 | MX and WS assert right-to-left direction; `test/shared/widgets/app_widgets_test.dart` "flips only directional icons" (search is the non-directional sample) | partial: lists, lock and settings icons and swipe direction pending device QA |
| LO-02.3 (step indicator, PIN dots) | ACC "Arabic step marks and PIN dots fill from the right" | pass |
| AL-02.1, AL-02.2, cancel | FLOW "turning the lock on asks for the PIN twice"; ACC "cancelling PIN setup leaves the lock off"; EMU setup | pass |
| AL-02.3 | SEC "stores no trace of the PIN itself", "the hasher salts every record…" | pass |
| AL-03.1 | WS "biometric unlock turns on only after confirmation" (fake gateway) | pass in tests; real prompt pending device QA |
| AL-03.2, AL-03.3 | ACC asserts the switch is disabled (no biometrics; lock off); WS asserts the notes; EMU note shown | pass |
| AL-04.1 | FLOW "a locked app shows no data…", "returning after Lock after…", "Immediately…"; SEC lock-after boundaries; EMU cold start, 65 s locks, 10 s does not | pass |
| AL-04.2, AL-04.3 | FLOW biometric auto prompt and cancelled prompt (fake gateway) | pass in tests; real prompt pending device QA |
| AL-04.4 | FLOW "locks, then restores the screen", "an open dialog…" | pass |
| AL-04.5 | EMU window has the secure flag with the lock on, not with it off; iOS cover only compiled | Android pass (flag); iOS and visual check of both switchers pending device QA |
| AL-04.6 | FLOW "the back button cannot leave the lock screen" (uses Lock now); EMU | pass |
| AL-05.1, AL-05.2, AL-05.3 | FLOW "five wrong PINs…survives a restart"; SEC wait schedule, clock rollback, biometric cannot skip | pass |
| AL-06.1 | FLOW "changing the PIN needs the current one" | pass |
| AL-06.2 | FLOW "turning the lock off needs the PIN and drops biometrics"; ACC "a biometric can turn the lock off" (fake gateway); REG short trip away; EMU with PIN | pass; real biometric pending device QA |
| AL-06.3 (reset part) | FLOW "a forgotten PIN can only be reset…"; ACC "a reset erases everything and stays erased" | pass |
| HOME.1-3 | ACC "Home and Settings show everything specified (en)/(ar)"; WS and FLOW "Lock now" only with the lock on, "Change PIN" only with the lock on | pass |
| TH-03.1 | MX: en/ar × light/dark × text 1.0/2.0 at 320×568, welcome, PIN, lock, home, settings, dialogs, storage error; overflow fails the test | pass for overflow; visual overlap/theming pending device QA |
| FR-001 | WS and SH restart tests (theme, language, welcome); ACC "Lock after and biometric unlock survive a restart" | pass |
| FR-002 | no network call added; no account UI | pass (inspection) |
| FR-003 | `flutter gen-l10n` catalogs en + ar; MX uses localized strings | pass |
| FR-004, D10 | ACC "a reset erases everything and stays erased"; REG "a reset during the welcome starts it again" | pass |

Edge cases: unreadable data (FLOW, REG) · save failure (SEC "a failing store", SH; user told: ACC "a change that cannot be saved is reported") · biometrics removed (REG) · closed mid-welcome (REG).

| Success criterion | Evidence | Verdict |
|---|---|---|
| SC-001 | WS first launch; EMU | pass |
| SC-002 | FLOW locked app shows no data; EMU secure flag | partial: app switcher not viewed; iOS and review #8 pending |
| SC-003 | MX (overflow), CON (palette), ACC dark lock | partial: visual check pending |
| SC-004 | WS, SH, ACC restart tests; FLOW running wait survives restart | pass |

## Independent review (`code-reviewer`)
Verdict on first pass: FAIL (2 high, 4 medium, 7 low). The fixes below were **not** re-reviewed by `code-reviewer`.

| # | Finding | Result |
|---|---|---|
| 1 H | Partly failed reset opened the app | fixed; SEC test |
| 2 H | Cover blocked the storage error buttons | fixed; REG test |
| 3 M | Unlock popped a dialog instead of the lock | fixed; REG test |
| 4 M | Cancel during save still saved | fixed; REG test |
| 5 M | Partly failed PIN change changed the PIN | fixed; SEC test |
| 6 M | Partly failed disable; success shown early; stale biometric flag | fixed; SEC tests; success messages now follow the stored state |
| 7 L | PIN screen finishing under the lock popped the lock | fixed; REG test |
| 8 L | Dart cover not painted while hidden; possible one-frame flash on iOS resume | **open**: pending device QA |
| 9 L | Reset during welcome stayed on step 3 | fixed; REG test |
| 10 L | Failed PIN screen start had no retry | fixed; SH test (button not widget-tested) |
| 11 L | Deep links not disabled | fixed; EMU deep-link intent ignored |
| 12 L | Concurrent storage events | fixed: storage events run in sequence; SH "a slow refresh cannot undo a later change" |
| 13 L | `NormalTheme` not AppCompat | fixed; builds |

Found while fixing: the router drops a pushed route's result when it refreshes, so a short trip away during "turn off" or "Change PIN" did nothing. The verify screen now performs the action itself (REG test; EMU).

## Independent review, round 2 (fixes only)
Verdict: **PASS**, 0 important, 2 minor. Both fixed afterwards and **not** re-reviewed:

| Finding | Fix | Test |
|---|---|---|
| A PIN check ending while the app is hidden could act before the lock showed | `WhenCurrent` waits until the app is unlocked and in view | REG "a PIN check ending in the background waits for the lock" (0 and 1 minute) |
| A PIN screen over the welcome survived a reset | a reset returns the router to the welcome | REG "a reset closes a PIN screen open over the welcome" |

## UI matrix
| Cell | Automated (320×568, text 1.0 and 2.0) | Seen on a device |
|---|---|---|
| en light | yes | EMU; iPhone 17 Pro simulator, first welcome step only |
| en dark | yes | no |
| ar light | yes | no |
| ar dark | yes | EMU (labels read through the accessibility tree, not viewed) |

## Pending device QA
- Real biometric prompt: Android (including API 24-27) and iOS Face ID with the en/ar usage text.
- App switcher preview on both systems; iOS resume flash (review #8).
- iOS: everything beyond launching to the first welcome step.
- Dark status bar, visual check of dark and Arabic screens, screen readers.
- Android backup/restore exclusion; upgrade and reinstall behaviour of the iOS keychain wipe.

## Known trade-offs
- A 4-digit PIN with PBKDF2 and growing waits protects against casual access, not a compromised device.
- With the lock on, Android also blocks screenshots (approved, U10).
- Anyone holding the phone can reset the app from the lock or error screen; that erases data and reveals none (AL-06.3).

## Quickstart steps
| # | Step | Result |
|---|---|---|
| 1 | Fresh install, finish with a PIN | EMU pass (English phone, light) |
| 2 | Switch theme and language, restart | tests only; switch seen on EMU |
| 3 | Five wrong PINs, countdown, kill and reopen | tests only; EMU tried one wrong PIN |
| 4 | Background past "Lock after"; app switcher | EMU lock pass; switcher not viewed |
| 5 | Real biometrics | not run |
| 6 | Forgot PIN, reset | tests only |
| 7 | Arabic and dark | tests; EMU Arabic and dark selected, labels read, not viewed |

EMU runs: first walk-through before the review fixes; after them, setup, turn off after a short trip away, and an ignored deep-link intent.

## Definition of Done
| Item | State | Evidence |
|---|---|---|
| Phases done, reviewers PASS | met with exception | `code-reviewer` round 2 PASS. `final-auditor` round 1 FAIL; second run skipped by the user (U12) |
| Approvals | met | spec, plan and verification approved (U7, U10, U14) |
| Blockers | met | Q1-Q4 resolved |
| IDs mapped to tasks and evidence | met | work item §8, table above |
| Nothing beyond spec | met | two additions approved (U12) |
| Reuse, layering | met | work item §8 reuse; search found no cross-feature import, no presentation → data import; domain imports only Dart and `equatable` |
| Dependencies approved | met | U2, U10, U12 |
| Tokens, routes, strings in their homes | met | search found no inline colors in new code (`app_badge.dart` transparent predates it); strings in ARB, except shell commands and language names |
| UI states honest | met | loading, empty, storage error, locked/waiting; no network, so no offline state; biometrics unavailable state (ACC) |
| UI matrix | partial | table above |
| Format, analyze, tests, coverage | met | Gates |
| Unit and widget tests | met | Gates |
| Disposal, async gaps, no prints or TODOs | met | lifecycle listeners, router listener, subscriptions and timer are released; search found no `print`/`TODO` |
| Pending device QA listed | met | above |
| Registry, tasks, deviations | met | catalog `done`; T001-T023 checked; no API catalog (no API); work item §6.1 |
| Project profile | stale | refresh proposed in Phase 07 |

## Deferred (user approved, U5)
TH-02.2, LO-02.3 sliders/progress/milestones, LO-03, LO-04, AL-06.3 restore-a-backup.
