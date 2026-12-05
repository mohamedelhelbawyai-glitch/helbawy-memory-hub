# my_hub

Helbawy Hub, a Flutter app with English and Arabic localization.

## What it does

- First launch: choose language and theme, optionally set up an app lock. No account.
- Home (empty for now) and Settings tabs.
- App lock: 4-digit PIN, optional biometric unlock, "Lock after" delay, growing waits after wrong PINs. A forgotten PIN can only be solved by resetting the app, which erases its data.
- With the lock on, the app switcher preview is hidden; on Android this also blocks screenshots.

Data stays on the device and Android backup of the app's preferences is excluded. Feature notes: `lib/features/*/*.md`.

## Requirements

- Flutter stable with Dart 3.13.2 or newer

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
| `lib/features/` | Feature screens and their state holders |
| `lib/shared/` | Preferences and security (domain and data), app-wide blocs, widgets |
| `lib/core/`, `lib/handlers/` | Result type and clock; wrappers around storage and device APIs |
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
