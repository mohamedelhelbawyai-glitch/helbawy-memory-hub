# Verification: Skills (SK-01..SK-05, SK-FS, SK-FAV, HOME-SK) - WI-0006, branch 005-skills

Verifier: qa-verifier, 2026-12-11. No final-auditor (Lean roster U1): strict, evidence-only pass. The verifier edited no files; a writer placed this report.

## Summary

| Check | Result | Evidence |
|---|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | PASS | "Formatted 571 files (0 changed)", exit 0 |
| `flutter analyze` | PASS | "No issues found!", exit 0 |
| `flutter test --coverage` (full suite) | PASS | "+1278: All tests passed!", exit 0; 0 failed; only skip in the suite is `file_store_handler_test` on Windows |
| Coverage (lcov lines, 1278 tests) | INFO | lib/features/skills 1565/1636 = 95.7% (domain 281/318 = 88.4%, data 177/177 = 100%, presentation 1107/1141 = 97.0%); certificate_lookup_impl.dart 12/12 = 100%; lib/shared/certificate_lookup 6/8 = 75%; lib/features/home 93.8%; lib/ 94.7%. Under 80%: skill.dart 68.9%, skill_detail.dart 66.7%, skill_duplicate.dart 76.5%, skill_groups.dart 66.7%, linkable_certificates_state.dart 66.7%, skill_deletion_state.dart 79.3%, skill_detail_state.dart 68.8% (equality/props/state classes). No numeric target in the profile |
| `flutter build apk --debug --flavor staging` / `flutter build ios --debug --no-codesign --flavor staging` | PASS (Phase 05 T104, not re-run) | WI-0006 05-S4. iOS caveat: the iOS build's CocoaPods-to-SPM step rewrote `ios/Podfile.lock` and `project.pbxproj`; both were restored to HEAD (IM-27). Re-check the iOS build on device |
| Layer direction | PASS | skills/domain imports no flutter, sqflite or dart:convert |
| Cross-feature imports | PASS | lib/features/skills imports no other feature; lib/shared imports no feature; Home reaches Skills only via `shared/skill_count`; `features/skills` imported outside the feature only by app.dart, app_undo_listener.dart, app_gate.dart, service_locator.dart, app_router.dart |
| Certificates side unchanged (FR-012, D14) | PASS | git status: under lib/features/certificates only `certificates.md` changed and `certificate_lookup_impl.dart` added; certificate screens untouched; certificate tests green |
| Hardcoded colors/fonts/sizes/strings | PASS | 0 `Color(0x` / `Colors.` / `fontSize` / `FontWeight` / numeric EdgeInsets, SizedBox or radius in skills; 1 non-translatable interpolation `'#${option.label}'` (skills_filter_chips.dart:47, same as Goals) |
| l10n parity | PASS | app_en.arb 309 keys = app_ar.arb 309 keys, none missing on either side. Regeneration (vs hand edit) of lib/l10n/generated not provable by grep |
| print/TODO/temp | PASS | none in skills, shared/skill_count, shared/certificate_lookup, home, certificate_lookup_impl |
| Disposal | PASS | StreamSubscriptions cancelled in SkillsListCubit, SkillDetailCubit, HomeSkillsCubit; SkillRepositoryImpl merged stream and SkillCountImpl cancel on `onCancel`; SkillDeletionCubit Timer cancelled in close; cubit closed in app.dart:73 and cleared on erase in app_gate.dart:139 |
| No `_buildX()` | PASS | 0 in skills |
| Platform files | PASS | no change under android/, ios/, macos/, pubspec.yaml, pubspec.lock; no new dependency or permission |
| quickstart device checks 1-13 | NOT RUN | see Pending device QA |

## AC-to-test mapping

Legend: **V** verified by a named passing test; **P** partial; **N** not verified. Test files are under test/features/skills/ unless the path says otherwise.

### SK-01 Add
- SK-01.1 V: skill_form_page_test "Add skill opens New skill with every field"
- SK-01.2 V: validate_skill_test "an empty or spaces-only name is required"; skill_form_bloc_test "an empty name is refused and nothing saved"; skill_form_page_test "an empty name cannot be saved"
- SK-01.3 V: skill_form_page_test group "a name already used" (all 5); skill_form_bloc_test "a duplicate name asks and saves nothing"; test/app/skills_flow_test "a duplicate name can be saved anyway or opened instead"
- SK-01.4 V: skill_form_bloc_test "no duplicate saves the skill"; skill_repository_test "stores every field, tags in order and links, kept after reopen"; skills_flow_test "a skill added from Home shows in its group and opens"
- SK-01.E1 V: skill_draft_test "a new draft is Beginner with 0 years"; skill_form_bloc_test "opens clean as a new Beginner skill with 0 years"; skill_form_page_test "Add skill opens New skill with every field"
- SK-01.E2 V: skill_draft_test (limitName 80 runes, years step/limits, tags trim/#/empty/case/ninth, withoutTag); skill_form_page_test "the name stops at 80 characters", "the level starts at Beginner and can change", "years go from 0 to 60 with Less and More", "last used ends today and can be cleared", "tags are added up to 8, ignoring case"; test/shared/widgets/promoted_widgets_test AppDateInput latest
- SK-01.E3 V: skill_form_page_test "Save anyway saves the skill", "dismissing keeps the form and its entries"; skill_form_bloc_test "Save anyway saves without the check"
- SK-01.E4 V: skill_form_page_test "Open existing skill asks, then opens it over the list", "Keep editing stays on the form"
- SK-01.E5 V: skill_duplicate_test "only looks at the skills it is given, so deleted ones never match"; skill_repository_test "list is newest updated first, then higher id, without deleted"
- SK-01.E6 V: skill_duplicate_test "matches after trimming and ignoring case"; skill_text_test (keyOf)
- SK-01.E7 V: skill_form_page_test "a saved skill shows Saved on the list"
- SK-01.E8 V: skill_form_page_test "Cancel with changes asks before discarding", "Back without changes leaves without asking", "system back with changes asks first"
- SK-01.E9 V (simulated) / device pending: skill_form_page_test "a full device shows the banner and keeps the entries", "another failure says Could not save"; skill_form_bloc_test "storage full keeps the entries"; skill_repository_test "SQLITE_FULL and ENOSPC are storageFull, other write errors saveFailed"
- SK-01.E10 V: skill_form_bloc_test "repeated saves and edits while saving are ignored" (Save + SaveConfirmed during save), "edits are ignored during the duplicate check"; skill_form_page_test "Save is disabled while saving"
- SK-01.E11 P (harness): skills_flow_test "form entries survive the background and the app lock", "form entries are lost when the app closes"; real background and app switcher are device QA
- SK-01.E12 V: skill_duplicate_test "a failed read stays a failure"; skill_form_bloc_test "a failed duplicate read keeps the entries"

### SK-02 View
- SK-02.1 V: skills_list_page_test "groups by category A to Z with "No category" last", "a row shows name, years, level, two tags and the rest"
- SK-02.2 V: skills_list_page_test "tapping a row opens the skill and Back keeps the list"; skill_detail_page_test "lists linked certificates by title with their issuer", "a linked certificate opens on top and Back returns"
- SK-02.E1 V: skill_list_query_test "groups are in name order with "No category" last"; name_order_test (script buckets, Arabic folding, total order)
- SK-02.E2 V: skill_list_query_test "groups categories that differ only in case and outer spaces", "the heading is the spelling of the most recently updated skill"
- SK-02.E3 V: skill_list_query_test "name A to Z inside a group, ties newest update then higher id"
- SK-02.E4 V: skill_level_indicator_test "$level fills N of 3 segments", "fills from the right in Arabic", "reads the level name to screen readers", "reads the level name in Arabic"
- SK-02.E5 V: skills_list_page_test "a row shows name, years, level, two tags and the rest"
- SK-02.E6 V: skills_list_page_test "no skills shows the empty state with Add"; ui_matrix "an empty Skills list fits"
- SK-02.E7 V: skills_list_page_test "shows placeholders and no Add skill while reading"
- SK-02.E8 V: skills_list_page_test "an unreadable store shows the error, never the empty state"; skills_list_cubit_test "shows a read failure, never emptiness, and retries"
- SK-02.E9 V: skill_detail_page_test "shows the name, tags and facts", "empty facts and 0 years show a dash", "shows the level with its name, and notes when filled"
- SK-02.E10 V: skill_detail_page_test "shows placeholders while reading", "a read failure shows the error and can be retried"; skill_detail_cubit_test "a read failure can be retried"
- SK-02.E11 V: skill_detail_page_test "a missing skill is gone, with a way back to the list"; skill_detail_cubit_test "an unknown skill is gone", "goes to NotFound when the skill disappears"
- SK-02.E12 V: skills_filter_test "the detail keeps the filters; Home resets them"; skills_list_page_test "tapping a row opens the skill and Back keeps the list"
- SK-02.E13 V: skills_list_page_test "deleted skills are never listed"; skill_repository_test "a deleted skill leaves list, count and find, keeping its rows"

### SK-04 Edit
- SK-04.1 V: skill_edit_page_test "Save changes returns to the detail with Saved"; skill_repository_test "sets fields, tags and updatedAt and keeps createdAt and favorite"
- SK-04.2 V: skill_edit_page_test "Back with changes asks; Keep editing stays, Discard leaves"
- SK-04.E1 V: skill_edit_page_test "Edit opens Edit skill filled with the skill"; skill_form_bloc_edit_test "starts loading and fills every field and link"; skill_draft_test "of copies every field and the visible links"
- SK-04.E2 V: skill_edit_page_test "Save changes without changes leaves without Saved", "Back and Cancel without changes leave without asking"; skill_form_bloc_edit_test "saving with no change closes without writing"
- SK-04.E3 V: skill_edit_page_test "Back with changes asks; Keep editing stays, Discard leaves" (system back via handlePopRoute)
- SK-04.E4 V: skill_form_bloc_edit_test "a cleared name is refused"
- SK-04.E5 V: skill_form_bloc_edit_test "an unchanged name skips the duplicate check", "a rename to another skill asks", "a case-only rename of its own name is not a duplicate"; skill_edit_page_test "a rename to another skill can open it; Back returns to the edited skill"
- SK-04.E6 V: skill_form_bloc_edit_test "a save failure keeps the entries"
- SK-04.E7 V: skill_edit_page_test "Save changes returns to the detail with Saved"
- SK-04.E8 V: skill_edit_page_test / skill_form_bloc_edit_test "a skill deleted meanwhile is gone on save"; skill_repository_test "a deleted skill is notFound"
- SK-04.E9 V: skill_edit_page_test "a stored future Last used is kept on save"; promoted_widgets_test AppDateInput latest

### SK-05 Delete
- SK-05.1 V: test/app/skills_delete_flow_test "deleting a skill offers Undo for five seconds", "Home drops the count and the certificates stay unchanged"
- SK-05.E1 V: skill_delete_ui_test "Delete asks with the undo note, and Cancel keeps the skill", "dismissing the question deletes nothing"
- SK-05.E2 V: skill_delete_ui_test "confirming opens the list without the skill or its group"; skills_delete_flow_test "Home drops the count ..."
- SK-05.E3 V: skills_delete_flow_test "Home drops the count and the certificates stay unchanged"; skill_repository_test "Skills never writes certificate rows"
- SK-05.E4 V: skills_delete_flow_test "Undo brings the skill and its links back and opens it" (value equality on the skill, both links shown); skill_repository_test "restore brings every value and link back unchanged"
- SK-05.E5 V: skills_delete_flow_test "deleting a skill offers Undo for five seconds" (present at 4 s, gone at 6 s); skill_deletion_cubit_test "Undo after the deadline withdraws the offer"
- SK-05.E6 V (harness): skills_delete_flow_test "a skill delete replaces a goal Undo", "a goal delete replaces a skill Undo", "time runs while locked, and the lock screen stays bare", "Undo returns after unlocking with time left"
- SK-05.E7 V: skills_delete_flow_test "a failed delete says so and keeps the skill", "a failed Undo says so and offers it again"; skill_deletion_cubit_test failure scenarios
- SK-05.E8 V: skills_delete_flow_test "Reset during Undo erases skills, links and the offer"; skill_deletion_cubit_test "clear withdraws the offer"
- SK-05.E9 V: skill_delete_ui_test "deleting the last skill shows the empty state"; skills_delete_flow_test "deleting the last skill shows the empty state with Undo"
- SK-05.E10 V: skill_deletion_cubit_test "a second delete while one runs is ignored", "a second Undo while one runs is ignored"; skill_delete_ui_test "a second confirm while deleting is ignored"

### SK-03 Links
- SK-03.1 V: skill_form_page_test "linked certificates are picked, listed and removed"; skills_flow_test "linked certificates show on the skill and open on top"
- SK-03.2 V: skill_repository_test "a deleted certificate hides its link until it is restored"; skills_flow_test "a deleted certificate hides its link until its Undo"
- SK-03.E1 V: certificate_picker_sheet_test "lists certificates A to Z with issuer, linked ones ticked"; certificate_lookup_test "lists the id, title and issuer of each visible certificate"
- SK-03.E2 V: certificate_picker_sheet_test "Done returns exactly the ticked certificates", "dismissing returns nothing"
- SK-03.E3 V: skill_draft_test "withoutLinkedCertificate unlinks one"; skill_form_page_test "linked certificates are picked, listed and removed"
- SK-03.E4 V: certificate_picker_sheet_test "no certificates says so and offers nothing to pick"; linkable_certificates_cubit_test "no certificates is empty"
- SK-03.E5 V: certificate_picker_sheet_test "shows placeholders while reading", "a read failure offers Try again only"; linkable_certificates_cubit_test "a read failure is an error that can be retried"
- SK-03.E6 V: skill_detail_page_test "lists linked certificates by title with their issuer", "a linked certificate opens on top and Back returns"
- SK-03.E7 V: skill_repository_test "a deleted certificate hides its link until it is restored" (updated_at unchanged); skills_flow_test "a deleted certificate hides its link until its Undo" (updatedAt unchanged); skill_detail_cubit_test "a change shows and hides a linked certificate"
- SK-03.E8 V: same three tests (link back after restore)
- SK-03.E9 V: skill_detail_page_test "a linked certificate that is gone says so"
- SK-03.E10 V: skill_form_bloc_edit_test "a links-only change is saved"; skill_draft_test "a change to the links alone makes drafts unequal"
- SK-03.E11 V: skill_repository_test "a certificate linked to two skills shows on both"; app_database_test (link primary key); skill_draft_test "keep one entry per certificate"
- SK-03.E12 V: skill_repository_test "removes only unlinked links and keeps hidden ones"; skill_form_bloc_edit_test "only links removed in the form are unlinked"; skills_flow_test "an edit while the certificate is deleted keeps its link"

### HOME-SK
- HOME-SK.1 V: test/features/home/home_page_test "the rows count $count ($language)", "the empty state sits above Certificates, Notes, Skills, Goals ($language)" (row positions), "tapping Skills opens /skills"; skills_filter_test "the detail keeps the filters; Home resets them"
- HOME-SK.2 V: home_page_test "hides Nothing here yet when only Skills has items" (+ Notes/Certificates/Goals variants)
- HOME-SK.3 V: home_skills_cubit_test "drops on delete and rises again on Undo"; skills_delete_flow_test "Home drops the count ..."
- HOME-SK.4 V: home_page_test "shows placeholders while any count is read", "an unreadable skills count offers one retry and reset"; home_skills_cubit_test "reports a failure and retries by listening again"

### SK-FS
- SK-FS.1 V: skills_filter_test "the sheet offers sort, favorites, levels and merged tags" (Show N), "no tags hides the tags section", "dismissing the sheet changes nothing"; skill_list_query_test "tagOptionsOf" group
- SK-FS.2 V: skills_filter_test "levels, tags and favorites combine; empty groups hide"; skill_list_query_test "matches" group
- SK-FS.3 V: skills_filter_test "Last used sorts inside each group, undated last"; skill_list_query_test "last used puts the newest first and skills without one last"
- SK-FS.4 V: skills_filter_test "chips remove one filter each and Clear all removes all"; skill_list_query_test "activeCount" group
- SK-FS.5 V: skills_filter_test "no matches offers Clear all, which clears filters and sort"
- SK-FS.6 V: skills_filter_test "the detail keeps the filters; Home resets them"

### SK-FAV
- SK-FAV.1 V: skills_list_page_test "the star toggles without opening the skill"; skill_detail_page_test "the star toggles and a failure is reported"; skills_flow_test "a restart keeps every field, tag, star and link"
- SK-FAV.2 V: skill_repository_test "setFavorite keeps updatedAt"; skills_list_cubit_test "toggleFavorite stars at once without reordering"
- SK-FAV.3 V: skills_list_page_test "a star that cannot be saved is put back with a message"; skills_list_cubit_test "toggleFavorite reverts and counts a failure"; skill_detail_cubit_test "toggleFavorite stars at once and reverts on failure"

### FR
- FR-001 V: skill_draft_test; test/handlers/database/app_database_test (CHECKs on level, years, favorite)
- FR-002 V: skill_list_query_test "groupsOf" group
- FR-003 V: skill_duplicate_test; skill_form_bloc_edit_test "an unchanged name skips the duplicate check"
- FR-004 V: skill_repository_test links group; skills_flow_test link tests
- FR-005 V: app_database_test (v3 to v4 upgrade keeps rows); skill_repository_test "... kept after reopen"; skills_flow_test "everything works offline"
- FR-006 V: skill_repository_test "a deleted skill leaves list, count and find, keeping its rows"
- FR-007 P (harness): skills_delete_flow_test "time runs while locked, and the lock screen stays bare"; skills_flow_test lock test; app-switcher hiding is device QA
- FR-008 V: skills_delete_flow_test "Reset during Undo erases skills, links and the offer"
- FR-009 N: OS backup scope; device/OS QA (no code change)
- FR-010 V: arb parity 309 = 309; ui_matrix en/ar; Arabic year-form test
- FR-011 V: home_page_test row counts; home_skills_cubit_test
- FR-012 V: git status (certificate screens untouched); certificate tests green; skill_repository_test "Skills never writes certificate rows"

### SC
- SC-001 N: timing; device QA
- SC-002 V: skill_repository_test "... kept after reopen"; skills_flow_test "a restart keeps every field, tag, star and link"
- SC-003 V: skill_list_query_test "groups categories that differ only in case and outer spaces"; skill_text_test
- SC-004 V: skill_duplicate_test; skill_form_bloc_edit_test; skills_flow_test duplicate test
- SC-005 V: skills_delete_flow_test "Undo brings the skill and its links back and opens it"
- SC-006 V: skill_repository_test / skills_flow_test link hiding; skill_detail_cubit_test "a change shows and hides a linked certificate"
- SC-007 V: skill_form_bloc_test failure and duplicate cases; certificate_picker_sheet_test "dismissing returns nothing"
- SC-008 P: ui_matrix_test overflow checks pass in all 8 cells; unthemed surfaces and visual look not asserted (device QA)
- SC-009 P: skills_flow_test "everything works offline: nothing here uses a network"; airplane mode device QA

Totals: 101 IDs: 95 V, 4 P (SK-01.E11, FR-007, SC-008, SC-009), 2 N (SC-001, FR-009).

## UI matrix

ui_matrix_test runs "skills screens fit" and "an empty Skills list fits" at 320x568 for en/ar × light/dark × text 1.0/2.0: 8 cells × 2 tests = 16 runs, all PASS. They cover the list with groups, rows and the No category group; the filter sheet, No matches and chips; the detail with a linked certificate, Arabic month names and Western digits; the edit form with 8 tags; the stepper; the picker sheet; the duplicate dialog; the delete dialog and Undo; the new form and picker; and the empty list. Separate checks: skill_level_indicator_test for RTL fill and semantics in English and Arabic; the Arabic year-form test ("0 سنة", "سنة واحدة", "سنتان", "3 سنوات", "11 سنة"); home_page_test for the chevron `matchTextDirection` in both languages. AppIcon mirrors chevronRight in RTL.

| Cell | en light | en dark | ar light | ar dark |
|---|---|---|---|---|
| 320 px, text 1.0 | verified | verified | verified | verified |
| 320 px, text 2.0 | verified | verified | verified | verified |

No automated cell covers: the Undo timer bar direction in RTL, unthemed surfaces, and the list error and picker empty/error states at 2.0×. These are left for device QA.

## DoD (§5)

- Project rules: reuse, layering, no forbidden package, tokens and strings in constants, and honest UI states are all PASS (see Summary). UI matrix: PASS, with the gaps listed above.
- Quality: format, analyze and tests clean (1278); unit and widget tests present; disposal PASS; no prints or TODOs; pending device QA listed below.
- Phase 06 user checkpoint: approved 2026-12-11 (U17). T107 is [X] (the verifier read tasks.md before the registrar finished). T108 ticked at Phase 06 close, T109 at Phase 07. Regeneration of lib/l10n/generated is not provable by grep (flutter gen-l10n was run in T038 and T104).

## Pending device QA

1. SC-001: add a skill from Home in under 45 s.
2. Real out-of-storage banner (SK-01.E9).
3. OS backup includes skills and links and excludes App lock data (FR-009).
4. Airplane mode run of every scenario (SC-009).
5. App lock hides Skills screens, sheets, dialogs and Undo in the app switcher; unlocking returns to the same screen with form entries (FR-007, SK-01.E11).
6. Visual clipping, fonts, Arabic shaping, unthemed surfaces, and the Undo bar in RTL (SC-008).
7. iOS: re-check the build and run on a device. The iOS build's CocoaPods-to-SPM step rewrote Podfile.lock and project.pbxproj; both were reverted to HEAD (IM-27).
8. quickstart.md device checks 1–13 (Android and iOS).

## Findings

- None at CRITICAL, HIGH or MEDIUM.
- LOW: skills_filter_chips.dart:47 builds the tag chip label as `'#${option.label}'` inline. It follows the Goals pattern (goals_filter_chips.dart:33).
