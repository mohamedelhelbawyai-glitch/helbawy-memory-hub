# Quickstart: verifying Notes

```sh
flutter pub get
flutter gen-l10n
dart format lib test
flutter analyze
flutter test
flutter run --flavor staging
```

## Device checks (Android and iOS)

1. **Home & count sync**: With 0 Certificates and 0 Notes, confirm `"Nothing here yet"` shows above both rows (`Certificates`, `Notes`). Add 1 note -> `"Nothing here yet"` disappears and `Notes` shows `1 item`; delete it -> returns after 5 s Undo expires.
2. **Write, formatting & Preview**: Open `Add note` (cursor starts in Title); apply all 6 toolbar actions (`H`, `B`, `I`, Bulleted list, Numbered list, `[label](url)` Link, plus test invalid link rejection); switch between `Write` and `Preview`; add up to 8 tags (9th/duplicate ignored, `#` stripped); save a body-only note and confirm auto-title (first line, max 60 chars).
3. **Draft persistence**: Start a new note, background/lock the app (unlock returns directly into the open editor), then force-stop and reopen; confirm the `"Unsaved draft"` banner in Notes (`Continue` resumes; `Discard` prompts `"Discard your changes?"` and clears it). Repeat with an edit draft on an existing note and confirm new-note and edit drafts do not overwrite each other.
4. **Reading view & Favorite**: Open a rich-formatted note; verify Type pill, `Notes` caption, full title, tags, `Created ... · Updated ...` dates, and formatted body. Toggle `★`/`☆` on both Reading view and List rows; confirm star updates immediately without reordering the list (`updated_at` order preserved). Tap a link -> opens device browser without opening Edit; tap non-link body text -> opens `Edit note` focused in Body.
5. **Edit semantics**: Tap `Back` (`<` or system back) after edits -> saves changes, updates `Updated at`, clears edit draft, returns with `"Saved"`. Open `Edit note` with no changes and tap `Back` / `Cancel` -> closes without dialog and without changing `Updated at`. Clear both Title & Body and tap `Save changes` / `Back` -> blocked with inline error, existing note untouched. Tap `Cancel` with changes -> `"Discard your changes?"` (`Keep editing` / `Discard`).
6. **Delete, Multi-select & Undo**: Delete from Reading view, swipe-to-delete on list (both LTR & RTL), and long-press multi-select delete (`N >= 2`); confirm Undo lasts 5 s, restores all notes unchanged while staying on Notes list or Home, replaces earlier Undo on consecutive delete (including across Certificates & Notes), hides behind App lock, and still restores if unlocked within 5 s. Verify edit draft clears cleanly when its note is deleted.
7. **Storage full, damaged DB & Reset**: Fill storage / simulate `ENOSPC` -> out-of-storage banner keeps form & draft. Corrupt or delete `my_hub.db` while keeping `db.initialized` -> load error shows on Home/Notes/Detail, never empty state, damaged file untouched. Trigger Reset from Settings/Forgot PIN/Error -> all notes (including soft-deleted) and all drafts are erased.
8. **UI matrix & offline**: Verify Light/Dark × EN/AR, `320px` narrow width, `2.0x` large text, Arabic Western digits (`0-9`) with Arabic month names, and airplane mode (all Notes features work offline except external web page loading).
