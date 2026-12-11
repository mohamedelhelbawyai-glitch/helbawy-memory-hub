# Quickstart: verifying Skills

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
flutter test test/features/skills test/features/certificates/data/certificate_lookup_test.dart
flutter test test/handlers/database/app_database_test.dart
flutter test test/features/home test/app/skills_flow_test.dart test/app/skills_delete_flow_test.dart
flutter test test/app/ui_matrix_test.dart
flutter test test/features/certificates test/features/notes test/features/goals test/app   # Undo listener and Home order must not change them
grep -rn "features/certificates" lib/features/skills && echo "cross-feature import" || true
```

## Device checks (Android and iOS)

1. **Home**: with nothing stored, "Nothing here yet" shows above four rows in the order Certificates, Notes, Skills, Goals; Skills reads "No items yet". Add one skill → the empty state goes, the row reads "1 item" (`HOME-SK.1`, `HOME-SK.2`).
2. **Add**: Skills → "Add skill". Level shows Beginner, years "0 years". Save with an empty or spaces-only Name → "Add a name to save this." Type 81 characters → stops at 80, "80 / 80". Years "Less" disabled at 0, "More" at 60. Last used cannot pick a date after today; "Clear date" clears it. Tags: "#Flutter" then "flutter" → the second is not added; a 9th tag is not added (`SK-01`).
3. **Duplicate**: add "Dart and Flutter", then "  dart and FLUTTER " → "You already have this skill". Dismiss → still on the form with entries. "Save anyway" → saved. Again → "Open existing skill" → "Discard your changes?" → Discard → the most recently updated "Dart and Flutter" opens; Back → Skills list. From Edit of another skill, rename to it → same; Back returns to the edited skill. A deleted skill with that name never warns (`SK-01.E3`–`E6`, `SK-04.E5`).
4. **List**: groups by category, A to Z; " programming" and "Programming" are one group; skills without a category in "No category" last; rows show name (one line), years ("1 year", none for 0), level segments (1/2/3 of 3, from the right in Arabic), up to 2 tags + "+N", star (`SK-02`).
5. **Detail**: `// Category`, `// Years of experience`, `// Last used` with "—" when empty; `// Level` with segments and name; Notes when filled; `// Linked certificates` when there are links (`SK-02.E9`).
6. **Links**: Edit → "Link certificate" → sheet "Link certificates" lists certificates A to Z with issuer and checkboxes; tick two → "Done" → both in the form; "Remove link" removes one; dismissing the sheet changes nothing. With no certificates the sheet says "No certificates yet". Save → detail lists them; tap one → certificate detail; Back → the skill (`SK-03`).
7. **Certificate deleted**: delete a linked certificate in Certificates → open the skill: the link is gone and Updated at did not change; tap the certificate's Undo within 5 seconds → the link is back. Edit and save the skill while the certificate is deleted, then undo the certificate delete → the link is still there (`SK-03.E7`, `E8`, `E12`).
8. **Edit**: Back with changes → "Discard your changes?"; Back without changes leaves without asking; changing only links counts as a change (`SK-04`, `SK-03.E10`).
9. **Favorite**: star on a row and on detail; order and Updated at stay; survives restart (`SK-FAV`).
10. **Filter and sort**: "Filter and sort" → Name A to Z / Last used, Favorites only, Level chips, Tag chips (case variants merged); "Show N"; chips with "Remove filter" and "Clear all"; "No matches" body without "shorter word"; Last used sorts inside each group, newest first, undated last; reopening from Home resets everything (`SK-FS`).
11. **Delete and Undo**: delete a skill with two links → list without it (empty group gone), Home count down, both certificates unchanged; Undo within 5 s → detail opens with fields and both links; a goal or note delete right after replaces the Undo; lock during Undo → hidden, offered after unlock if time is left; Reset during Undo erases everything (`SK-05`).
12. **Storage and damage**: out of storage → banner with "Try again", entries kept. A damaged `my_hub.db` shows "Could not open your memories" on Home, list and detail, never the empty state.
13. **UI matrix and offline**: light and dark × English and Arabic, smallest phone width, largest text; Arabic month names and Western digits; "0 سنة", "سنة واحدة", "سنتان", "3 سنوات", "11 سنة"; everything works in airplane mode.

Anything not run on a real device is reported as **pending device QA** in `verification.md`.
