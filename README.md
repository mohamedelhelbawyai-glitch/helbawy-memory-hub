# my_hub

Helbawy Hub, a Flutter app with English and Arabic localization.

## What it does

- First launch: choose language and theme, optionally set up an app lock. No account.
- Home with the Certificates, Notes, Skills, Goals and To learn rows and up to three goals in progress; a bottom bar with Home, a centre Add tab that asks which section a new item belongs to, and Settings.
- Certificates: add with an attached PDF or image, list with expiry status, details, full screen viewer, share and verification link; edit; delete by button or swipe, with a 5 second Undo.
- Notes: write with a formatting toolbar (heading, bold, italic, lists, link) and Write/Preview, type and tags; list with favorites and an unsaved-draft banner; reading view; edit; delete by button, swipe or multi-select with one 5 second Undo; drafts survive backgrounding, the app lock and restart.
- Goals: title, why it matters, area, target date, milestones (reorder, tick), tags and a star; list by status (In progress, Planned, Done, Abandoned) with search, filters and sort; detail with a progress slider, milestone ticks and the Done question; edit with status chips; delete with the shared 5 second Undo.
- Skills: name, category, level (Beginner, Intermediate, Advanced), years of experience, last used, notes, tags, a star and links to certificates; list grouped by category with filters (level, tags, favorites) and sort (name, last used); duplicate-name warning; detail with linked certificates; edit; delete with the shared 5 second Undo.
- To learn (Knowledge to learn): title, source, what to cover, resource links, priority (Low, Medium, High), review date, stage (To learn, Learning, Learned), learning notes, tags, a star and an optional link to a skill; list by stage with filters (priority, tags, favorites) and sort (priority then review date, review date, title, recently updated); detail with immediate stage switching, separate learning notes, browser link handoff and turning a learned topic into a skill; edit; delete with the shared 5 second Undo.
- App lock: 4-digit PIN, optional biometric unlock, "Lock after" delay, growing waits after wrong PINs. A forgotten PIN can only be solved by resetting the app, which erases its data.
- With the lock on, the app switcher preview is hidden; on Android this also blocks screenshots.

Data stays on the device: certificates, notes, skills (with their certificate links), goals and learning topics (with their resource links, tags and skill links) in a SQLite database and certificate files in app private storage. The phone's backup includes both; app preferences (Android) and unsaved attachments are excluded. A deleted certificate, note or goal waits 30 days in Settings > Recently Deleted (restore or erase it for good) and is erased when the app starts after that. Skills and learning topics are soft-deleted with a 5-second Undo and stay stored until a reset. A reset erases everything, including those. Settings > Backup exports one password-encrypted file with all entries and attachments and restores it (Replace all data or Merge, all or nothing). Feature notes: `lib/features/*/*.md`.

## Requirements

- Flutter stable with Dart 3.13.2 or newer
- The first build and test run download a SQLite binary (the `sqlite3` package build hook)

## Commands

```sh
flutter pub get
flutter run --flavor staging
flutter analyze
flutter test
```

## Flavors

| Flavor | Android ID | iOS bundle ID | App name |
|---|---|---|---|
| `staging` | `com.helbawy.my_hub.staging` | `com.helbawy.myHub.staging` | My Hub Staging |
| `production` | `com.helbawy.my_hub` | `com.helbawy.myHub` | My Hub |

```sh
flutter run --flavor staging
flutter run --flavor production
flutter build appbundle --flavor production
flutter build ipa --flavor production
```

Android Studio (`.run/`) and VS Code (`.vscode/launch.json`) have a `staging` and a `production` run configuration. The Android Studio ones expect the project to be opened at the folder that contains `my_hub/`; VS Code expects `my_hub/` itself.

Android and iOS builds need `--flavor`. The other platforms have no flavors and use the staging settings.

Set each environment's values, such as the API base URL, in `lib/configurations/app_environment.dart`. Do not put secrets there.

## Structure

| Path | Contents |
|---|---|
| `lib/app/` | App root, dependency setup, lock gate and startup screens |
| `lib/features/` | Features; `certificates`, `notes`, `skills`, `goals` and `learning` each have their own `domain`, `data` and `presentation`; `search` (Search and tag results) and `settings` (Recently Deleted, Backup) are screens over the shared modules |
| `lib/shared/` | Preferences, security, local data erasure, the certificate, note, skill (`skill_count/`) and learning (`learning_count/`) counts, the certificate lookup used by Skills (`certificate_lookup/`), the skill lookup used by Learning (`skill_lookup/`), the goal overview (`goal_overview/`: count, goals in progress, shared goal row), the link opener, app-wide blocs, widgets; cross-type modules `entry_catalog/` (search, tags, favorites), `list_query/` (filter and sort, saved sort), `recycle_bin/` (Recently Deleted) and `backup/` (encrypted export and restore) |
| `lib/core/`, `lib/handlers/` | Result type and clock; the database and its migrations, the file store, wrappers around storage and device APIs |
| `lib/navigation/` | `go_router` routes and pages |
| `lib/network/` | `dio` client and logging interceptor |
| `lib/utils/` | Design tokens, themes and asset paths |
| `assets/` | Fonts, Lucide SVG icons, logo and their licenses |
| `lib/l10n/` | `.arb` files and generated localizations |

## Localization

Add each string to both `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, then run `flutter gen-l10n`. Do not edit `lib/l10n/generated/` by hand.

## Design system

The app follows the [Helbawy Hub Design System](https://claude.ai/artifact/65YQik9WYJ3fkSmkLnBw4W); screens and icons come from the [mobile app design](https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk).

| Need | Use |
|---|---|
| Colors | `context.colors` (`lib/utils/style/app_palette.dart`); color only means success, warning or destructive |
| Text styles | `context.typography`: Geist Mono for structure, Geist for reading, IBM Plex Sans Arabic in Arabic |
| Spacing, radii, sizes, breakpoints, motion | `lib/utils/style/app_dimensions.dart`, `app_layout.dart`, `app_motion.dart` |
| Buttons | `FilledButton` (primary), `OutlinedButton` (secondary), `TextButton` (ghost), `AppButtonStyles.destructive` |
| Screen layout | `AppPage`, `AppNavigationBar`, `CommandHeader` |
| Icons | `AppIcon(AppAssetsIcons.search)`; Lucide 0.460.0, stroke 1.5 |
| Other widgets | `LogoMark`, `AppBadge`, `AppEmptyState`, `TitledComponent`, `ShimmerContainer` |

Depth comes from 1px borders and surface steps, not shadows or gradients.
