# Quickstart: manual checks for Search, Recently Deleted and Backup

Run with `flutter run --flavor staging` (Android and iOS). Repeat the marked checks in light and dark, English and Arabic, at the smallest width and with large text. Items that need a real device are marked **device**.

Setup: create 2 certificates (one with a PDF), 3 notes and 3 goals; give one certificate, one note and one goal the tag `work`; star one note.

1. **Search (SO-01)**: Home > "Search everything". Type `w` (hint stays). Type `wo`: groups with counts, matches highlighted. Tap a result, go Back: text kept. Type `zzz`: "No matches" / "Try a different word."
2. **Arabic matching**: add a note titled `أَحْمَد` and a goal `إبراهيم`. Search `احمد` and `ابراهيم`: both found; search `أبراهيم`: found.
3. **Filter and sort (SO-02)**: on each list open "Filter and sort": pick a tag, Favorites only, the own-field option; check the chips and "Clear all". Pick a sort, close the app completely, reopen: same sort.
4. **Tags (SO-03)**: open a goal form, type `wo` in Tags: `work` is suggested; Enter on `Work` reuses `work`. Tap the tag on a detail: tag page lists the three entries grouped.
5. **Favorites (SO-04)**: open a certificate, tap the star; Home "Favorites" shows it. Unstar: it leaves. Star does not change Updated at.
6. **Delete and Recently Deleted (HB-02)**: delete a note: dialog says "Move to Recently Deleted?"; Undo within 5 seconds restores; again delete and wait. Settings > Recently Deleted: row with type and days left. Restore: back in its list with tags and file. Delete another and "Delete permanently" > confirm: gone.
7. **30-day purge**: **device/simulator**: set the device date 31 days ahead, relaunch: the entry is gone and its file too (check no file under `attachments/` for it).
8. **Backup export (HB-03.1)**: Settings > Backup > Export. Password `short` shows "Use at least 8 characters."; mismatching confirmation shows the second error. Valid password: share sheet opens; save to Files / send to yourself. **device**
9. **Restore Replace**: change data (delete a goal, add a note). Restore > pick the file > wrong password: error, data unchanged. Right password > Replace all data > confirm: summary; data equals the backup, files open.
10. **Restore Merge**: restore again with Merge: nothing duplicated (skipped counts shown); add a new note first to see it kept.
11. **Failure**: pick a text file as backup: "This is not a backup file from this app."; edit one byte of a backup and restore: "…or the file is damaged"; data unchanged. Turn on airplane mode: everything still works.
12. **App lock** with Search or Backup open: relock and unlock return to the same page.
13. **Reset app**: erases Recently Deleted entries and files too; the forgot-PIN text mentions restoring a backup.

Automated: `dart format lib test` · `flutter analyze` · `flutter test`.
