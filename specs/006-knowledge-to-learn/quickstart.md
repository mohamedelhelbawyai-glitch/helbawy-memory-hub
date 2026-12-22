# Quickstart: verifying Knowledge to learn ("To learn")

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
flutter test test/features/learning test/features/skills/data/skill_lookup_test.dart
flutter test test/handlers/database/app_database_test.dart
flutter test test/features/home test/app/learning_flow_test.dart test/app/learning_delete_flow_test.dart
flutter test test/app/ui_matrix_test.dart
flutter test test/features/certificates test/features/notes test/features/goals test/features/skills test/app
grep -rn "features/skills" lib/features/learning && echo "cross-feature import" || true
grep -rn "features/learning" lib/features/skills && echo "cross-feature import" || true
```

## Device checks (Android and iOS)

1. **Home**: with nothing stored, `"Nothing here yet"` shows above five rows in the order Certificates, Notes, Skills, Goals, To learn (open-book icon); To learn reads `"No items yet"`. Add one topic → `"Nothing here yet"` hides and To learn reads `"1 item"` (`HOME-KL.1`, `HOME-KL.2`).
2. **Add & validation**: To learn → `"Add topic"` (`"New topic"`). Priority defaults to `Medium`; one empty Resource link row is shown; Stage is not on the New form. Save with empty or spaces-only Title → `"Add a title to save this."`. Type 81 characters → stops at 80 (`"80 / 80"`). Enter `example.com` and `https://no-host` alongside `http://example.com/guide` and `https://dart.dev/language/concurrency` and a blank row → only invalid rows show `"Enter a link that starts with http:// or https://"`; fix invalid rows, leave one blank row, pick a past or future Review on date, add `"#Dart"` then `"dart"` (second ignored) and up to 8 tags → Save → returns to `To learn` tab with `"Saved"` snackbar; blank link row dropped (`KL-01`).
3. **List tabs, counts & default sort**: create topics across `To learn`, `Learning`, `Learned` with High, Medium, Low priorities, dated and undated Review on dates, and 0, 1, 3 links. Verify three tabs (`To learn`, `Learning`, `Learned`) with exact counts; default sort inside every tab is High → Medium → Low, then earliest Review on date first (undated last), then most recently updated, then most recently added. Each row shows single-line title, `"0 links · No review date"` / `"1 link · …"` / `"3 links · …"`, priority badge (`High` warning, `Medium` outline, `Low` neutral), up to 2 tags + `"+N"`, and star (`KL-02`).
4. **Stage change & Learning notes**: open a new topic in `To learn` → verify no stage-change caption yet. Tap `Learning` in the 3-option Stage control → saves immediately, `"Stage updated {today}"` appears, topic moves to `Learning` tab. Type learning notes without saving, tap `To learn` → stage saves and unsaved learning notes stay in the box (`KL-03.E4`). Tap Back → `"Discard your changes?"` → `"Keep editing"` stays; tap `"Save notes"` → `"Saved"` shows and button disables. Clear notes and tap `"Save notes"` → saves empty. Tap a saved resource link → opens full URL in device browser (`KL-03`).
5. **Edit**: tap Edit → `"Edit topic"` pre-filled with Title, Source, What to cover, Resource links, Priority, Review on, Stage, Tags (not Learning notes). Leave unchanged and tap `"Save changes"` → closes without changing `Updated at`. Change fields without changing Stage → existing stage-change date kept, Learning notes preserved. Change Stage → stage-change date updates to today (`KL-04.1`, `KL-04.E1`–`E8`).
6. **KL-05 Turn learned topic into a skill**:
   - Move a topic (with saved Learning notes) to `Learned` on detail → `"Add as a skill?"` dialog appears. Tap `"Add as skill"` → `"New skill"` opens pre-filled with Name = Title, Notes = Learning notes, Level = `Beginner`. Tap Back without edits → closes without asking Discard (`KL-05.E3`).
   - Tap detail `"Add as skill"` button → Save → returns to topic detail with `"Saved"` snackbar; topic stays under `Learned` and shows `// Linked skill` (name + level), `"Add as skill"` button gone. Tap linked skill → opens skill detail; Back returns to topic detail (`KL-05.3`, `KL-05.E5`).
   - Duplicate name (`M1`): on a second Learned topic whose Title matches an existing skill, tap `"Add as skill"` → tap `"Save"` without editing → duplicate warning → tap `"Open existing skill"` → closes directly (no Discard prompt) without linking and opens existing skill; Back returns to topic detail. Repeat after editing a field → asks `"Discard your changes?"` → `"Discard"` opens existing skill, Back returns to topic detail (`KL-05.E4`).
   - Unsaved notes (`L2`): type unsaved Learning notes on a `Learning` topic, tap `Learned` → `"Add as a skill?"` appears → tap `"Add as skill"` → `"Discard your changes?"` asks first; `"Discard"` opens New skill pre-filled from **saved** notes (or What to cover fallback).
   - Linked skill lifecycle: soft-delete the linked skill in Skills → return to topic detail → link hidden, `"Add as skill"` offered again, `Updated at` unchanged; tap Undo on the skill within 5 s → link returns. Move a linked topic back to `Learning` → link stays visible; move back to `Learned` → no re-prompt (`KL-05.E6`–`E9`).
7. **Favorite**: star/unstar on list row and detail; order and `Updated at` stay; row tap does not open detail; survives restart (`KL-FAV`).
8. **Filter and sort**: open `"Filter and sort"` → 4 sorts (`"Priority, then review date"` default, `"Review date"`, `"Title A to Z"`, `"Recently updated"`), `"Favorites only"`, Priority chips (`Low`, `Medium`, `High`), merged case-insensitive Tag chips; `"Show N"` reflects selected tab; active chips with `"Remove filter"` and `"Clear all"`; switching tabs preserves filters while tab counts ignore filters; empty tab shows `"{Stage} · 0"` even with filters; non-empty tab with 0 matches shows `"No matches"`; reopening from Home resets tab, filters and sort (`KL-FS`).
9. **Delete and Undo**: delete a linked topic → returns to list, tab and Home counts drop, linked skill in Skills untouched, 5 s Undo bar shows; tap Undo → restores topic with links, tags, notes, stage-change date and skill link and opens detail; deleting a skill/goal/note/certificate replaces the Undo; App lock hides Undo and resumes it if time remains; Reset erases all topics and clears Undo (`KL-04.2`, `KL-04.E9`–`E16`).
10. **Storage, damage, UI matrix & offline**: out of storage shows banner with `"Try again"` and keeps entries; damaged `my_hub.db` shows `"Could not open your memories"`, never empty state; Light & Dark × EN & AR × 320 px × 2.0× text with no overflow, Western digits, Arabic month names, Arabic link counts (`0 روابط`, `رابط واحد`, `رابطان`, `3 روابط`, `11 رابطًا`, `100 رابط`); all non-browser flows work in airplane mode.

Anything not run on a real device is reported as **pending device QA** in `verification.md`.
