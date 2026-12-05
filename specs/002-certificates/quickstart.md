# Quickstart: verifying Certificates

```sh
flutter pub get
flutter gen-l10n
dart format lib test
flutter analyze
flutter test        # first run downloads the SQLite binary (sqlite3 build hook)
flutter run --flavor staging
```

Slice A gate, before other work: Android and iOS builds pass; every bundled SQLite `.so` in the APK has 16 KB aligned LOAD segments (`llvm-readelf -l`, alignment `0x4000` or more) and `zipalign -c -P 16 -v 4 <apk>` passes.

## Device checks (Android and iOS)

1. Add with a PDF, a gallery image and a camera photo; force-stop and reopen; all present, order and badges right.
2. 20 MB exact accepted; larger and other types refused, earlier attachment kept. Cancel each picker.
3. iOS: refuse camera, see the message; check both permission texts in English and Arabic.
4. App lock "immediately": attach from each source, share, open a link; unlock returns to the same screen with entries and file.
5. Viewer: multi-page PDF, pinch, drag, original colors in dark theme; damaged and password-protected PDF show "cannot be opened".
6. Edit and replace a file; delete by button and swipe (both directions); Undo, expiry, lock while Undo shows; nothing appears on the lock screen.
7. Fill storage; save shows the out-of-storage banner and keeps the form.
8. Share a file, then Reset from forgot-PIN and from a load error; `hub/` holds no files or database, and Android `cacheDir` (including `share_plus`, `file_picker`) and iOS `tmp/` hold no copies. Repeat after force-stopping during an attach, then relaunching.
9. UI matrix: light/dark x EN/AR, small screen, large text; Western digits in Arabic, including the date picker.
10. Airplane mode: everything except the web page works.
11. Overwrite the database with garbage, then delete it (sidecar kept): load error both times, never the empty state, garbage file unchanged.

## Backup checks

- Android: confirm `allowBackup` in the merged manifest; `adb shell bmgr backupnow <applicationId>`, reinstall and restore: certificates and files return, no lock, no staging files. Repeat device-to-device transfer if possible.
- iOS: back up with App lock on, restore to a different device or erased simulator state: certificates and files return, app opens without lock and does not show the storage error. Restore to the same device keeps the lock when the keychain returns.
- iOS Quick Start direct transfer with App lock on: the new phone must not show the storage error. If it does, use the keychain marker (OQ3).
- Upgrade from the current build with App lock on: still locked, PIN works.
