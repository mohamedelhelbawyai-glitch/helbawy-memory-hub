# WI-0002 Welcome, Home and app lock

## 1. Identity
| Field | Value |
|---|---|
| ID | `WI-0002` |
| Task name | Welcome, Home and app lock |
| Workflow file | `.claude/workflows/build_new_feature/build_new_feature_workflow.md` 1.2.0 |
| Execution mode | solo with qwen and two independent reviewers (user option C) |
| Requested by | user |
| Created / updated | 2026-12-05 / 2026-12-05 |
| Related | `specs/001-welcome-home-lock/`; branch `main` (no commits) |

## 2. Task Description
**Request (verbatim):**
> "Task: Build the Welcome/Onboarding Feature - you will work on this feature as an orchestrator - you will run this workflow @.claude/workflows/build_new_feature/ - you must read and pass this userstories withn the workflow: [TH-01, TH-02, TH-03, LO-01, LO-02, LO-03, LO-04, AL-01..AL-06] - this is the design you must follow from claude design : https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk#page-d6d518ab63ed, if you can't access the link then use chrome tap. Extra Task to do: Build Home and BIN/Biometric lock; they are separated as a features, but they are small so we can include him in the same workflow of building the welcome feature"

Story text and acceptance criteria are quoted in `specs/001-welcome-home-lock/spec.md`.

**Restatement:** Build the first-launch welcome, persisted theme and language, the PIN/biometric app lock, a Home shell and a Settings screen, following the design, with tests.

**Out of scope:** see U4, U5.

## 3. Status
**Current status:** `Completed`

| When | From → To | Reason | By |
|---|---|---|---|
| 2026-12-05 | — → Initiated → In Progress | Created; intake started | solo |
| 2026-12-05 | In Progress → Blocked | Waiting for spec approval | solo |
| 2026-12-05 | Blocked → In Progress | Spec approved | user |
| 2026-12-05 | In Progress → Blocked | Waiting for plan approval | solo |
| 2026-12-05 | Blocked → In Progress | Plan approved | user |
| 2026-12-05 | In Progress → Blocked | Router check failed (Q4) | solo |
| 2026-12-05 | Blocked → In Progress | Option A chosen (U11) | user |
| 2026-12-05 | In Progress → Blocked | Waiting for verification approval (Q7); recorded now, the row was not added then | context-registrar |
| 2026-12-05 | Blocked → Completed | User approved WI-0002 (U14), with the exceptions in §8 *Closure* | user |

## 4. Progress
**Resume point:** none; closed. Carried-over items: §8 *Closure*.

| # | Phase | Status | Verdict | Outcome |
|---|---|---|---|---|
| 00 | Ledger | DONE | — | this item, `summary.md` |
| 01 | Intake | DONE | PASS (self-review) | §8 |
| 02 | Specify | DONE | self-review PASS; user approved | `spec.md`, `checklists/requirements.md` |
| 03 | Plan | DONE | self-review PASS; user approved | `plan.md`, `research.md`, `data-model.md`, `contracts/`, `quickstart.md` |
| 04 | Tasks | DONE | self-review | `tasks.md` |
| 05 | Implement | DONE | `code-reviewer` round 2: PASS (2 minor, fixed); low #8 open for device QA | T001-T022 |
| 06 | Verify | DONE | `final-auditor` round 1: FAIL; fixed; round 2 skipped (U12), so no audit `PASS`; user approved (U14) | `verification.md` |
| 07 | Handoff | DONE | — | `feature_context.md`, `specs/feature_catalog.json`, `tasks.md`, `summary.md`; baseline commit approved (U15) |

## 5. Context Registry
Loaded: `CLAUDE.md`, `.claude/rules/*`, workflow file, phase guides 00-02, `agentic-orchestration`, `local-worker`, `claude-delegate` skills, `specs/project_profile.md`, `pubspec.yaml`, `.specify/templates/spec-template.md`, design canvas `f384b175-8a30-4dde-8d10-28c893dd45b7` (canvas.json, flow boards, `Main.dc.html` sections).

Also loaded: phase guides 03-06, `.claude/templates/feature_context_template.md`, `.claude/rules/mobile-clean-architecture.md`.

Produced: in `specs/001-welcome-home-lock/` `spec.md`, `checklists/requirements.md`, `plan.md`, `research.md`, `data-model.md`, `contracts/interfaces.md`, `quickstart.md`, `tasks.md`, `feature_context.md`, `verification.md`; `specs/feature_catalog.json`; `specs/work_ledger/`; code in `lib/`, `android/app/`, `ios/Runner/`; tests in `test/`; `README.md`.

## 6. Decisions Registry
### 6.1 Agent decisions
| # | Phase | Decision |
|---|---|---|
| A1 | 00 | `summary.md` was missing; recreated including `WI-0001`. |
| A2 | 00 | qwen not used for these first records: their inputs were short and only in the conversation. |
| A3 | 02 | Spec decisions D1-D10 in `spec.md`. |
| A4 | 05 | Deviation: PIN checking lives in a per-screen `PinEntryBloc`, not in `AppLockBloc`. |
| A5 | 05 | Added `androidx.appcompat:appcompat` (Gradle) as the parent of the launch theme approved in U3. |
| A6 | 05 | qwen drafted the four feature `.md` files; its errors and two missing file entries were corrected by hand. |
| A7 | 05 | The verify screen acts on success itself: the router drops pushed-route results on refresh. |
| A8 | 05 | Review fixes were verified by tests and emulator, not by a second `code-reviewer` round. |
| A9 | 05 | `androidx.appcompat:appcompat:1.7.1` added (A5) and deep linking disabled (review #11): approved (U12). |

### 6.2 User decisions (2026-12-05)
| # | Question | Decision |
|---|---|---|
| U1 | Execution mode | "C": solo, qwen, subagents `code-reviewer` and `final-auditor` only |
| U2 | Storage / packages | Approved: `shared_preferences`, `flutter_secure_storage`, `local_auth`, `cryptography`; no backend |
| U3 | Native changes | Approved: Android biometric permission, `FlutterFragmentActivity`, compatible launch theme, hidden app-switcher preview, secure data out of auto-backup; iOS Face ID usage text, switcher privacy cover |
| U4 | Home scope | Approved: empty Home with header, Lock now, tagline, empty message, Home and Settings tabs; Settings = Appearance + Privacy |
| U5 | Deferrals | Approved: TH-02.2, LO-02.3 (sliders/progress/milestones), LO-03, LO-04, AL-06.3 restore part |
| U6 | Design page, branch, extra inputs | Use *Mobile App Design v1*; work on `main`, no commit; no extra notes/rules ("approve the rest") |
| U7 | Spec and D1-D10 | "approve" |
| U8 | Plan structure | "please for the planned strucutre you must follow this rule @.claude/rules/mobile-clean-architecture.md" |
| U9 | Navigation | "for the navigation make sure you are going to use goRouter" |
| U10 | Revised plan, `get_it`, Android screenshot blocking | "approved the plan" |
| U11 | Router approach after the failed check | "got with option A": redirect at startup only; `/lock` pushed and re-pushed during use |
| U12 | Review round 2, additions, audit round 2 (resolves Q5-Q7) | "run code-reviewer on the fixes, approve both additions, skip final-auditor" |
| U13 | Extra quick task | "the two configs you did for the android studio editor (staging, production) they can't run cause they can't read the entry point" |
| U14 | Verification approval (resolves Q7). Asked: "Welcome and app lock (WI-0002) still awaits your verification approval, and its final audit round was skipped. Do you approve it, or leave it open?" | "B, all recommended, and I approve WI-0002" |
| U15 | Baseline commit of the current code | Approved, as part of "all recommended" in U14; commit only, no push |

## 7. Open Questions & Blockers
| # | Item | Type | Waiting on |
|---|---|---|---|
| Q1 | Approve `spec.md` and D1-D10 (resolved: U7) | blocker | — |
| Q2 | Approve revised `plan.md` (resolved: U10) | blocker | — |
| Q3 | Approve `get_it` (resolved: U10) | blocker | — |
| Q4 | Router check: an enforcing redirect drops the screens under `/lock` (resolved: U11) | blocker | — |
| Q5 | `code-reviewer` round 2 on the fixes, or accept them unreviewed | blocker (resolved: U12; round 2 PASS) | — |
| Q6 | Approve `androidx.appcompat` and disabled deep linking (resolved: U12, approved) | blocker | — |
| Q7 | `final-auditor` round 2 skipped (U12); verification approval (resolved 2026-12-05: U14) | blocker | — |

## 8. Workflow Notes
### Intake
- Profile: `specs/project_profile.md` (2026-12-03). I3 backend: no. I6/I8/I9: none (U6). I7: design above.
- Reuse: `SettingsBloc` (theme/locale, memory only; extend with persistence), `AppTheme`/`AppPalette`/`AppTypography`/dimensions, `AppPage`, `AppNavigationBar`, `CommandHeader`, `LogoMark`, `AppIcon`, `AppEmptyState`, `ShimmerContainer`, `appRouter`/`AppRoutes`, l10n catalogs. `HomePage` placeholder to move into `lib/features/`.
- Classification: business logic + shared modules (settings, routing, app root). Touchpoints: routes/redirects, persistence, native Android/iOS, new dependencies, lifecycle.

### Coverage matrix (scenario → tasks → evidence in `verification.md`)
| IDs | Tasks | Test files |
|---|---|---|
| AL-01 | T012 | `welcome_and_settings`, `acceptance` |
| TH-01, TH-02.1, TH-02.3 | T009, T015, T019 | `welcome_and_settings`, `acceptance`, `contrast` |
| LO-01, LO-02 | T003, T009, T018 | `welcome_and_settings`, `acceptance`, `ui_matrix`, `app_widgets` |
| AL-02 | T007, T013 | `app_lock_flow`, `lock_security`, `acceptance` |
| AL-03 | T008, T015 | `welcome_and_settings`, `acceptance` |
| AL-04 | T010, T011, T013, T016, T017 | `app_lock_flow`, `lock_security`, emulator |
| AL-05 | T008, T013 | `app_lock_flow`, `lock_security` |
| AL-06 | T008, T013 | `app_lock_flow`, `app_lock_regression`, `acceptance` |
| HOME.1-3 | T011, T014, T015 | `acceptance`, `app_lock_flow` |
| TH-03.1 | T018 | `ui_matrix` |
| FR-001..004 | T003, T006, T007, T012 | `state_holders`, `acceptance`, `lock_security` |

### Verification summary (2026-12-05)
Analyze clean; 123 tests passed; line coverage 93.9% (at 120 tests); Android APK, app bundle and unsigned iOS builds succeed. `code-reviewer`: round 1 FAIL, round 2 PASS. `final-auditor`: round 1 FAIL, round 2 skipped by the user. Device-only items are pending (`verification.md`).

### Closure (Phase 07, 2026-12-05, orchestrator-mode `context-registrar`)
Closed on the user's approval (U14). Exceptions that remain true:
- `final-auditor` has no `PASS`: round 1 FAIL, fixes made, round 2 skipped (U12).
- The two fixes after `code-reviewer` round 2 were not re-reviewed.
- Review finding #8 (low) is open, pending device QA.
- Pending device QA, partial scenarios and success criteria (LO-02.1, LO-02.2, SC-002, SC-003), and the partial UI matrix: `verification.md`.
- Signed `flutter build ipa` not run.
- `specs/project_profile.md` is stale; a Project Discovery refresh is proposed.
- Gate results were not re-run at closure.
