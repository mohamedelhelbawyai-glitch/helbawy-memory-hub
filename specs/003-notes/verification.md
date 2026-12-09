# Verification: Notes (NO-01..NO-05, HOME-NO) - WI-0004, branch 003-notes

## Summary

| Check | Result | Evidence |
|---|---|---|
| `flutter analyze` | PASS | "No issues found!" |
| `flutter test` | PASS | 625 passed, 0 failed ("All tests passed!") |
| (a) Layer direction in lib/features/notes | PASS | grep: domain imports no data/presentation/flutter/sqflite; presentation has no `data/` import; data has no `presentation/` import |
| (b) notes <-> certificates imports | PASS | 0 matches in both directions |
| (c) shared / home | PASS | 0 `features/` imports in lib/shared; home imports no feature, only `shared/certificate_count`, `shared/note_count` plus generic shared widgets/blocs, core, utils, navigation |
| (d) Hardcoded colors / strings | PASS | 0 `Color(0x`/`Colors.`; one literal `Text('•')` bullet glyph in note_markdown_view.dart:75 (non-translatable symbol, judged acceptable); 'ls notes/' commands intentional |
| (e) l10n parity | PASS | 36 note*/fieldBody/fieldType keys identical in en and ar; every key used in notes/app/home exists in both (`noteOf` hit is a Dart method `NoteRowModel.noteOf`, not a key). Generated files changed by `flutter gen-l10n` (regenerated, not hand-edited: not provable by grep) |
| (f) Network/secrets/print/TODO/temp | PASS | no print/debugPrint/TODO/FIXME/secrets; no temp files; only `Dio` hit is pre-existing lib/network/network_handler.dart; `http://` hits are scheme validation, not calls |
| (g) Disposal | PASS | TextEditingController, AppLifecycleListener (note_form_view dispose), TapGestureRecognizer (markdown view dispose + on update), StreamSubscriptions (cubits close; note_count_impl onCancel), Timer (deletion cubit cancel in close/replace), UndoMessage/undo listener dispose |
| (h) git status strays | PASS with note | Outside lib/test/specs/assets/README/.claude: ios/Flutter/*.xcconfig, ios/Runner.xcodeproj, ios/Runner.xcworkspace, macos/Flutter/*.xcconfig, new ios/Podfile(.lock), macos/Podfile. These come from the background iOS build/pod install, not from Notes work; decide whether to keep or revert before commit |
| quickstart device checks 1-8 | NOT RUN | need device; see Pending device QA |

## AC-to-test mapping (named passing tests)

- NO-01.1 / E2: note_form_page_test "opens with the cursor in Title and the fields"; note_form_bloc_test "starts in Loading and opens blank New note with NoteType.idea", "updates title..., type, tags"; note_draft_test tags test
- NO-01.2: note_form_page_test "offers the six formatting actions", "bold wraps the selected text"; note_markdown_test heading/bold/italic/list/insertLink
- NO-01.3 / E4: validate_note_test "returns contentRequired..."; note_form_page_test "Back with nothing written saves nothing", "Save with both empty shows the message and stays"
- NO-01.4: note_markdown_test "extracts first non-whitespace line ... 60 runes"; note_form_page_test "Back with a body saves it under its first line"; note_form_bloc_test "saves Title-only note and Body-only note with auto-title"
- NO-01.5 / E9 / E10: notes_flow_test "the draft survives the app lock...", "after a restart the draft is offered on Notes"; note_form_page_test "what is typed is kept as a draft"
- NO-01.E1: note_form_page_test "Preview hides the toolbar..."; note_markdown_view_test
- NO-01.E3: note_form_page_test "the link dialog rejects an invalid address"; validate_note_test link tests
- NO-01.E5: note_form_bloc_test Title-only save
- NO-01.E6: note_form_page_test "Cancel with content asks before discarding"; note_form_bloc_test "DiscardRequested..."
- NO-01.E7: notes_flow_test "a note written and left with Back is listed and counted"
- NO-01.E8: note_form_page_test "a full device keeps the draft and offers a retry"; note_form_bloc_test "storageFull and saveFailed..."; note_repository_test "SQLITE_FULL maps..."
- NO-01.E11: note_form_bloc_test "ignores concurrent SaveRequested..."
- NO-02.1 / E5: notes_list_page_test "rows are newest first with a preview"; note_repository_test "list orders by updatedAt DESC, createdAt DESC, id DESC"
- NO-02.2 / E6: notes_list_page_test "the star toggles without opening the note or reordering"; notes_list_cubit_test toggleFavorite (optimistic/revert); note_repository_test setFavorite
- NO-02.3: notes_list_page_test "no notes shows the empty state"
- NO-02.E1: notes_list_page_test "shows placeholders while reading"
- NO-02.E2: notes_list_page_test "an unreadable store shows the error, never the empty state"; notes_list_cubit_test "shows a failure, never emptiness, and retries"; notes_delete_flow_test "Reset from a load error..."
- NO-02.E3: notes_list_page_test "shows type and at most two tags with a +N"; note_markdown_test "strips markdown markers and unwraps links" (one-line ellipsis truncation not asserted by name; covered indirectly by ui_matrix_test "notes screens fit")
- NO-02.E4: notes_list_page_test "a note without body shows no preview"
- NO-02.E7: notes_list_page_test "shows the Unsaved draft banner above the rows", "Discard on the banner asks first"
- NO-03.1: note_detail_page_test "shows every filled value"; note_markdown_view_test; notes_flow_test "reading shows the formatted body..."
- NO-03.2 / E2: note_detail_page_test "tapping a link opens it", "a link that fails shows a message"; notes_flow_test "a link in a note opens in the browser..."
- NO-03.3 / E6: note_detail_page_test "the star toggles and is stored", "a failed star reverts and says so"
- NO-03.E1: note_detail_page_test "leaves out empty tags"; note_markdown_view_test "omits empty or whitespace body cleanly"
- NO-03.E3: notes_flow_test link-and-lock test
- NO-03.E4 / E5: note_detail_page_test "an unknown note is gone", "an unreadable store shows the error"; note_detail_cubit_test
- NO-04.1: note_edit_page_test "the Edit button opens the note with its values", "tapping body text opens the editor in Body"
- NO-04.2: note_edit_page_test "Back stores the changes and sets the Updated date"; notes_flow_test "an edit is stored, dated, and its draft is cleaned up"; note_repository_test update
- NO-04.3 / E2: note_edit_page_test "Cancel asks to Discard or Keep editing when changed"; note_form_bloc_edit_test "Discard clears the edit draft..."
- NO-04.E1: note_edit_page_test "tapping a link opens it and never the editor"
- NO-04.E3: note_edit_page_test "Back without changes...", "Cancel without changes closes at once"; note_form_bloc_edit_test "saving without changes..."
- NO-04.E4: note_form_bloc_edit_test "clearing only the title takes it from the body"
- NO-04.E5: note_edit_page_test "clearing title and body is refused"; note_form_bloc_edit_test same
- NO-04.E6: notes_flow_test "an edit draft survives the lock..."; note_edit_page_test "the edit draft is kept while typing", "Continue on the banner opens the edit draft"
- NO-04.E7: note_form_bloc_edit_test "a failed save keeps the edit draft and the note"
- NO-05.1: notes_delete_flow_test "deleting from Reading offers Undo for five seconds"; note_repository_test deleteMany
- NO-05.2: notes_delete_flow_test "one confirmation deletes every selected note, one Undo"
- NO-05.E1: note_delete_ui_test "the swipe Delete asks, and Cancel keeps the note", "Cancel on the batch dialog keeps the selection"
- NO-05.E2: note_delete_ui_test "deleting the last note shows the empty state"
- NO-05.E3: notes_delete_flow_test "Undo restores the note and stays on the list", "Undo returns the count on Home without leaving it"; note_repository_test restoreMany
- NO-05.E4: note_deletion_cubit_test "the line lasts as long as the offer"; notes_delete_flow_test "the five seconds run out behind the lock"
- NO-05.E5: notes_delete_flow_test "a newer delete replaces the earlier Undo", "...behind the lock"
- NO-05.E6: notes_delete_flow_test "a failed Undo says so and offers it again"
- NO-05.E7: notes_list_selection_test (all), note_delete_ui_test "a long press starts picking...", "while picking, Add note, stars and swipes are off", "Back ends picking..."
- NO-05.E8: note_delete_ui_test "swiping reveals only Delete and deletes nothing" (RTL swipe direction not separately named; see Gaps)
- NO-05.E9: notes_delete_flow_test "deleting a note drops its edit draft"; note_repository_test deleteMany clears drafts
- HOME-NO.1-4: home_page_test (rows count, empty state order, hides when only Notes has items, placeholders, unreadable notes count, "tapping Notes opens /notes"); home_notes_cubit_test; notes_delete_flow_test Home count

### Gaps
No acceptance criterion lacks a covering test. Weakly covered (not FAIL): NO-02.E3 one-line title ellipsis, NO-05.E8 RTL swipe direction (only matrix fit test); both also listed in quickstart device checks.

## Pending device QA (all NOT RUN)

- Live OS force-kill mid-edit, then reopen (draft banner): NOT RUN
- Physical device browser launch for links (incl. unsupported link, return after lock): NOT RUN
- OS backup/restore behaviour of my_hub.db and drafts: NOT RUN
- Physical device run (Android and iOS, staging flavor), quickstart device checks 1-8: NOT RUN
- Undo timing across a real app suspend (5 s window across OS suspend/lock): NOT RUN
- iOS/Android keyboard behaviour of the formatting toolbar (placement above keyboard, selection retained): NOT RUN
