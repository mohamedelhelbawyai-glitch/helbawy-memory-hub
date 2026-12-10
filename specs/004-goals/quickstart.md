# Quickstart: verifying Goals

```sh
flutter pub get
flutter gen-l10n
dart format lib test
flutter analyze
flutter test
flutter run --flavor staging
```

Focused runs while building:

```sh
flutter test test/features/goals test/shared/goal_overview test/core
flutter test test/handlers/database/app_database_test.dart
flutter test test/features/home test/app/goals_flow_test.dart test/app/goals_delete_flow_test.dart
flutter test test/app/ui_matrix_test.dart
flutter test test/features/certificates test/features/notes   # moved widgets and Undo must not change them
```

## Device checks (Android and iOS)

1. **Home**: with no certificates, notes or goals, "Nothing here yet" shows above three rows; the Goals row sits below Notes and reads "No items yet". Add one goal → the empty state goes, the row reads "1 item" (`HOME-GO.1`, `HOME-GO.2`).
2. **Create**: Goals → "Add goal". Save with an empty or spaces-only Title → "Add a title to save this." Type 81 characters → stops at 80, "80 / 80". Pick yesterday → Save → "This date has passed": "Change date" keeps the form; "Save anyway" saves. The list opens on Planned with the new goal at 0% and "Saved" (`GO-01`).
3. **Milestones on a new goal**: add 3, tick 1, leave one title empty → summary "1 / 2 done · Progress 50%"; reorder by drag and by Move up / Move down; Save → goal is In progress at 50% and the empty milestone is gone. Tick all → Save → "Mark this goal as done?" (`GO-01.E6`, `GO-02`).
4. **List**: tabs In progress, Planned, Done, Abandoned with counts, In progress selected; row shows title (one line), "Area · date", bar with %, status badge, "N days left" (warning at 14 or fewer), "Due today", "Overdue", up to 2 tags + "+N", star. Done and Abandoned goals and goals without a date show no due badge (`GO-03`, `U9`).
5. **Detail**: slider moves in 5% steps and saves on release; a Planned goal becomes In progress; reaching 100% asks; "Not now" keeps status; slider disabled for Done and Abandoned and with milestones ("Set by your milestones"); ticks save at once; 1 of 8 → 13% (`GO-04`, `GO-02.E6`).
6. **Edit**: status chips; Done on a goal without milestones sets 100%; leaving Done clears the completion date (checked in tests); Back with changes → "Discard your changes?"; Back without changes leaves without asking and Updated at stays (`GO-05`).
7. **Search, filter, sort**: search by title and by tag ignoring case; "Filter and sort" → Favorites only, tags, three sorts, "Show N"; chips with "Remove filter" and "Clear all"; "No matches" with Clear all; switching tabs keeps filters; reopening from Home resets them (`GO-SF`).
8. **Favorite**: star on a row, on the detail screen and on Home; order and Updated at do not change; survives restart (`GO-FAV`).
9. **Delete and Undo**: delete from detail → list without the goal, counts and Home updated, "Moved to Recently Deleted" with Undo for 5 seconds; Undo → detail opens with everything as before; delete a note right after → the note's Undo replaces the goal's; lock during Undo → hidden, still offered after unlock if time is left; Reset during Undo erases everything (`GO-06`).
10. **Home "Goals in progress"**: with 0 In progress goals the section is hidden; with 5 it shows the 3 most recently updated; tapping opens the detail and Back returns to Home (`HOME-GP`).
11. **Storage and damage**: fill the device storage → saving shows the out-of-storage banner with "Try again" and keeps the entries. A damaged `my_hub.db` shows "Could not open your memories" on Home, the list and the detail, never the empty state.
12. **UI matrix and offline**: light and dark × English and Arabic, smallest phone width, largest text; Arabic shows Arabic month names and Western digits; tabs, chips, slider and Move up / Move down follow right to left; everything works in airplane mode.

Anything above not run on a real device is reported as **pending device QA** in `verification.md`.
