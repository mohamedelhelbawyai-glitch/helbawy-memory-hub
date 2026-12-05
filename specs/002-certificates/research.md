# Research: Certificates

Versions and publishers from the pub.dev API on 2026-12-05; resolution from a scratch-copy `flutter pub add`; native minimums from the downloaded package sources.

| Decision | Chosen | Why | Rejected |
|---|---|---|---|
| Database | `sqflite_common_ffi` (bundled SQLite) | real SQL tables, `user_version` migrations, no code generation, never deletes a damaged file, tests run the shipped engine. Cost: app size and a build-time binary download | `sqflite` 2.4.6 (system SQLite): its Android read-write open keeps the platform handler that deletes a corrupt file (`Database.java`), after which an empty one is created. Snapshot copies on top of it: extra code and still a deleted live file. A native override would mean forking the plugin. `drift`: adds code generation. Key-value stores: no tables or migrations |
| Location | application support directory, `hub/` | durable on both, backed up, not user-visible | sqflite default path (iOS Documents, differs per platform); cache/temp (purgeable, user ruled out) |
| Files | files on disk, relative paths in rows | 20 MB blobs bloat the database and exceed Android cursor window limits | BLOB columns |
| Files source | `file_picker` | streams the pick to a cache copy, returns name and size, extension filter | `file_selector` 1.1.0 (flutter.dev): its Android code reads the whole file into one memory array before returning, so a large pick can crash the app |
| Gallery, camera | `image_picker`, `requestFullMetadata: false`, no resize or quality options | only maintained option with camera; no photo library prompt; original bytes | `camera` (own camera UI needed); `file_picker` for gallery only (still needs a camera package) |
| PDF | `pdfx` (`PdfViewPinch`; page 1 render for preview) | Android `PdfRenderer` and Apple PDF APIs, no engine in the app, pages stacked with pinch zoom and page number | `pdfrx`: latest 3.2.0 needs Dart 3.14; older 3.0.0 resolves but bundles PDFium on both platforms. `flutter_pdfview`: unverified publisher, no preview render. `printing`: printing suite, no zoom viewer. Opening in another app: fails CE-03.2 |
| Image zoom | `InteractiveViewer` | built in | `photo_view` as a direct dependency |
| Share | `share_plus`, file only, `sharePositionOrigin` for iPad | standard share sheet | own platform channel |
| Link | `url_launcher`, external application; `false` or throw is a failure | official; no `canLaunchUrl`, so no query declarations | own platform channel |
| Swipe row | own small widget | one button, mirrored; `Dismissible` dismisses instead of revealing | `flutter_slidable` |
| Ids | SQLite autoincrement | local single owner | `uuid` |
| Mocks | hand-written fakes | project pattern | mocking library |
| Arabic digits | `intl` `ar` symbols have no native zero digit (`ar_EG` does); keep locale `ar` and assert in tests, including the Material date picker | D26 | |
| Install marker | tiny platform channel, same style as the privacy channel | only native code can exclude a file from iOS backup | moving lock flags to the keychain (key migration, larger change); excluding the whole preferences plist (not supported by iOS); cache-directory marker (purgeable) |
| Unmapped `retrieveLostData` | not used | D30: closing or ending the app loses the form | restoring forms after process death |
