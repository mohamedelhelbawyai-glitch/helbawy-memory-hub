# Project Profile: My Hub (`my_hub`)

> The short page to read before working on this project. Raw versions, packages and lists: `specs/project_facts.md`.

| Field | Value |
|---|---|
| Updated | 2026-12-03 · commit: none (branch `main` has no commits) · work item `WI-0001` |
| Facts file | `specs/project_facts.md` (generated 2026-12-03) |

## 1. Snapshot
- **What it is:** a personal Flutter app where the owner keeps and checks their own data: certificates, notes, skills, goals, knowledge to learn. No accounts, payments or health data (`CLAUDE.md`).
- **State:** a skeleton. Theme, localization, router, network client, one global bloc, a few shared widgets and a placeholder home page; no features yet (`lib/features/` holds only `.gitkeep`).
- **Platforms:** Android and iOS matter; leave `web/`, `macos/`, `linux/`, `windows/` alone unless asked (`CLAUDE.md`). **Stack:** Flutter / Dart (facts §3).
- **Key docs:** `CLAUDE.md`, `.claude/rules/clean-code.md`, `.claude/rules/mobile-project-awareness.md`, `README.md`. `.specify/memory/constitution.md` is an unfilled template. Mistakes log: not found.

## 2. Rules Digest (must follow)
| Area | Rule | From |
|---|---|---|
| Architecture | Mirror the existing code; feature code goes in `lib/features/`, shared blocs and widgets in `lib/shared/` | `CLAUDE.md`, `README.md` |
| State management | Use `flutter_bloc` (the library already in use); do not add a second one | `lib/shared/blocs/settings_bloc.dart`, `.claude/rules/mobile-project-awareness.md` §3 |
| Dependency injection | No DI container; app-wide objects are static `instance` singletons | `lib/shared/blocs/settings_bloc.dart`, `lib/network/network_handler.dart` |
| Network | Use the existing `dio` client (`DioClient.instance`); keep network logging debug-only | `lib/network/network_handler.dart`, `CLAUDE.md` |
| Storage / backend | Not decided: ask the owner before choosing either | `CLAUDE.md` |
| Navigation | `go_router`; register routes in `app_router.dart`, path constants in `AppRoutes` (no raw strings) | `lib/navigation/app_router.dart`, `lib/navigation/app_routes.dart` |
| Localization | Every user-facing string in both `app_en.arb` and `app_ar.arb`; never edit `lib/l10n/generated/` | `CLAUDE.md` |
| Design system | Colors from `context.colors`, text styles from `context.typography`, themes in `utils/style/theme/`; check light and dark | `.claude/rules/mobile-project-awareness.md` §8, `CLAUDE.md`, `lib/utils/style/` |
| Environments | Per-flavor settings go in `AppEnvironment`; no secrets in source | `CLAUDE.md`, `lib/configurations/app_environment.dart` |
| Models / JSON | not found (no models or code generation yet) | facts §3, §12 |
| Process | Features follow `.claude/workflows/build_new_feature/build_new_feature_workflow.md`; Spec Kit is not the default; solo mode unless asked; commit only when asked | `CLAUDE.md` |
| Code quality | Clean code rules are mandatory; add or update tests for behavior changes | `.claude/rules/clean-code.md` |
| Forbidden | A second state, HTTP, routing or DI package for a solved problem; hand-editing generated files; secrets in source | `.claude/rules/mobile-project-awareness.md` §3, §9 |

## 3. Structure
| Path (`lib/`) | Holds | Source |
|---|---|---|
| `main.dart` | App entry and `MaterialApp.router` wiring | `lib/main.dart` |
| `configurations/` | Flavor environments | `lib/configurations/app_environment.dart` |
| `features/` | Feature code (empty) | `README.md` |
| `handlers/`, `toolkit/` | Empty (`.gitkeep` only); intended contents: not found | file tree (facts §6) |
| `l10n/` | `.arb` catalogs and `generated/` | `l10n.yaml` |
| `navigation/` | Router, route constants, app-level `pages/` | `lib/navigation/` |
| `network/` | Dio client, request object, logging interceptor | `lib/network/` |
| `shared/` | `blocs/`, `widgets/` | `README.md` |
| `utils/` | `assets/` path registries, `style/` theme, `images/` (empty) | `lib/utils/` |

- Feature folder layout (UI-only vs business logic) and import direction between features: not found.
- Imports inside `lib/` are relative; tests import `package:my_hub/...` (`lib/main.dart`, `test/widget_test.dart`).
- Tests mirror the source path (`test/configurations/`, `test/network/`, `test/shared/widgets/`); app-level flows are in `test/widget_test.dart`.

## 4. Architecture & Design Patterns
- **Layering:** no domain, data or repository layer exists yet (facts §6).
- **State:** a `Bloc` with `sealed` events and a `final` `Equatable` state with `copyWith`, in one file. Only one example: `lib/shared/blocs/settings_bloc.dart`.
- **Global bloc:** private constructor, `static instance`, factory returning it; provided with `BlocProvider.value` above `MaterialApp` (`lib/shared/blocs/settings_bloc.dart`, `lib/main.dart`).
- **Pages:** `StatelessWidget` that reads `AppLocalizations.of(context)` (`lib/navigation/pages/home_page.dart`, `lib/navigation/pages/not_found_page.dart`).
- **Namespaces:** constants live in `abstract` / `abstract final` classes (`lib/navigation/app_routes.dart`, `lib/utils/assets/app_assets_icons.dart`).

## 5. Packages that matter
Full list and constraints: facts §3 (`pubspec.yaml`).

| Package | Used for | Example |
|---|---|---|
| `flutter_bloc`, `equatable` | State, value equality | `lib/shared/blocs/settings_bloc.dart` |
| `go_router` | Routing | `lib/navigation/app_router.dart` |
| `dio`, `logger` | HTTP, debug request logging | `lib/network/` |
| `flutter_localizations`, `intl` | Generated localizations | `l10n.yaml` |
| `flutter_svg` | SVG icons | `lib/shared/widgets/app_icon.dart` |
| `shimmer_animation` | Loading placeholder | `lib/shared/widgets/shimmer_container.dart` |
| `flutter_test`, `flutter_lints` | Tests, lints | `analysis_options.yaml` |

Storage, DI, code generation and mocking packages: none (facts §3).

## 6. OS & Build Configs
- **Android:** SDK levels, NDK and version code/name come from Flutter defaults (concrete numbers: not found in the repo). Gradle, AGP, Kotlin and JVM target: facts §4. Kotlin DSL (`android/app/build.gradle.kts`).
- **iOS:** deployment target, Swift version and bundle IDs: facts §5. No `ios/Podfile`; the Xcode project references the Flutter Swift package (`ios/Runner.xcodeproj/project.pbxproj`).
- **Flavors:** `staging` (Android ID suffix `.staging`) and `production`, dimension `environment` (`android/app/build.gradle.kts`); iOS schemes `staging`, `production`, `Runner` (`ios/Runner.xcodeproj/xcshareddata/xcschemes/`). ID and app-name table: `README.md`.
- **Permissions:** Android `INTERNET` only; iOS has no usage-description keys (facts §4–§5).
- **iOS languages:** `en`, `ar` in `CFBundleLocalizations` (`ios/Runner/Info.plist`).
- **Signing:** Android `release` uses the debug signing config, marked TODO (`android/app/build.gradle.kts`). iOS signing: not checked.
- **Firebase, CI, release automation:** not found (facts §2, §10).

## 7. App Config & Environments
- `AppEnvironment` enum (`staging`, `production`) holds per-flavor values; `current` is derived from Flutter's `appFlavor` (`lib/configurations/app_environment.dart`).
- No flavor means `staging`; an unknown flavor name throws `ArgumentError` (same file, `test/configurations/app_environment_test.dart`).
- The only setting is `apiBaseUrl`, empty in both environments.
- Endpoint, key and persistence-key constant classes: not found.
- IDE run configs per flavor: `.run/`, `.vscode/launch.json`.
- Secret files: none listed by the script (facts §12). `.env` and `.env.*` are git-ignored except `.env.example` (`.gitignore`).

## 8. Design System
- **Source:** Helbawy Hub Design System, monochrome; links and a usage table in `README.md`.
- **Themes:** `AppTheme.light` / `dark`, plus Arabic variants swapped in by `AppTheme.localized` (`MaterialApp.builder`) (`lib/utils/style/theme/`). Mode comes from `SettingsBloc`, default `system`. Widget tests need `theme: AppTheme.light`.
- **Colors:** `context.colors` → `AppPalette`; raw ramp in `AppColors` (`lib/utils/style/`).
- **Typography:** `context.typography` → `AppTypography`, mobile sizes; bundled Geist, Geist Mono, IBM Plex Sans Arabic (`assets/fonts/`).
- **Tokens:** `AppSpacing`, `AppRadius`, `AppSizes` (`app_dimensions.dart`), `AppLayout`, `AppMotion`.
- **Assets:** 86 Lucide icons registered in `AppAssetsIcons`; logo in `AppAssetsImages`; licenses registered by `registerAssetLicenses`.

## 9. Predefined Components
| Component (`lib/shared/widgets/`) | Use for |
|---|---|
| `AppPage` (`layout/`) | Standard scrolling screen with gutter and section spacing |
| `AppNavigationBar` (`layout/`) | Bottom tabs |
| `CommandHeader` | `$ command` page heading; localized title in right-to-left |
| `AppIcon` | SVG icon; size and color from `IconTheme`, mirrors directional icons |
| `LogoMark`, `AppBadge`, `AppEmptyState`, `DashedBorder` | Brand mark, status label, empty content |
| `TitledComponent` | Section title with optional "View All" |
| `ShimmerContainer` | Loading placeholder |
| `CancelKeyboardGesture` | Tap outside to drop focus (used by `AppPage`) |

## 10. Navigation
- A top-level `GoRouter appRouter`, `initialLocation: AppRoutes.home` (`lib/navigation/app_router.dart`).
- One route (`/` → `HomePage`); unknown paths show `NotFoundPage`, which returns home with `context.go` (`lib/navigation/pages/not_found_page.dart`).
- Argument passing, guards, redirects, deep links: not found (`lib/navigation/app_router.dart`, `android/app/src/main/AndroidManifest.xml`).

## 11. Network & Data
- **Client:** singleton `DioClient.instance`; base URL from `AppEnvironment.current`; sets an `Accept: application/json` header (`lib/network/network_handler.dart`).
- **Requests:** `request(RequestInstructions, {onError})` calls `onError` and rethrows (same file, `lib/network/request_instructions.dart`). `method` is applied only when `options` is also passed and has no method (see §16).
- **Per-request extras:** `connectTimeout` (a `Duration`) and `sensitivePayload: true`, which redacts logged request and response bodies (`lib/network/network_handler.dart`, `lib/network/dio_interceptor.dart`).
- **Logging:** added only under `kDebugMode`; redacts keys containing `token` or `credential`, or equal to `authorization`, `apikey`, `password` (ignoring case, `-`, `_`) (`lib/network/dio_interceptor.dart`).
- Error/failure model, auth flow, serialization, repositories, local storage, caching, offline: not found.

## 12. Handlers, Utilities & Global State
| Name | Path | Owns / does |
|---|---|---|
| `SettingsBloc.instance` | `lib/shared/blocs/settings_bloc.dart` | Theme mode and locale (`null` = system); ignores unsupported locales; held in memory only |
| `DioClient.instance` | `lib/network/network_handler.dart` | HTTP client |
| `DioLoggingInterceptor` | `lib/network/dio_interceptor.dart` | Redacted debug logs |
| `AppEnvironment.current` | `lib/configurations/app_environment.dart` | Flavor settings |

Handler classes in `lib/handlers/`: none.

## 13. Localization
- Flutter `gen-l10n`: template `app_en.arb`, output `lib/l10n/generated/`, non-nullable getter (`l10n.yaml`).
- Locales `en` and `ar`; key counts in facts §8.
- Add a string: add the key (with an `@key` description in the template) to `app_en.arb`, add it to `app_ar.arb`, run `flutter gen-l10n`, read it with `AppLocalizations.of(context)` (`lib/l10n/app_en.arb`, `CLAUDE.md`).
- RTL comes from the `ar` locale and is asserted in `test/widget_test.dart`.
- Language is changed with the `LocaleChanged` event (`lib/shared/blocs/settings_bloc.dart`).

## 14. Features
| Feature | Path | Type | Notes |
|---|---|---|---|
| none yet | `lib/features/` | n/a | `HomePage` is a placeholder to move into `features/` once built (`lib/navigation/pages/home_page.dart`) |

Planned data areas (certificates, notes, skills, goals, knowledge) are named in `CLAUDE.md`; no specs for them (facts §11).

## 15. Quality & Commands
- **Commands** (`CLAUDE.md`): `flutter pub get` · `flutter gen-l10n` · `dart format lib test` · `flutter analyze` · `flutter test` · `flutter run --flavor staging` · `flutter build appbundle --flavor production` · `flutter build ipa --flavor production`. Android and iOS builds need `--flavor`.
- **Lints:** `flutter_lints`; platform folders and `build/` are excluded from analysis (`analysis_options.yaml`).
- **Tests:** `flutter_test` unit and widget tests, no mocking library (facts §3). Widget tests that touch `SettingsBloc` create it in `setUpAll` and reset it in `tearDown` (`test/widget_test.dart`). Localized widgets are tested in `en` and `ar` (`test/shared/widgets/titled_component_test.dart`).
- **UI checks:** light and dark × English (LTR) and Arabic (RTL) (`CLAUDE.md`).
- **Implementation agent:** `flutter-expert` (`.claude/workflows/build_new_feature/build_new_feature_workflow.md`, `.claude/agents/flutter-expert.md`); subagents need the user's approval first (user's global instructions).
- **Skills:** load `mobile-security` only for security or privacy tasks (`CLAUDE.md`).
- **Never touch:** `lib/l10n/generated/`, `GeneratedPluginRegistrant.*`, lockfiles by hand, keystores, `.env*`, `key.properties` (`CLAUDE.md`, `.claude/rules/mobile-project-awareness.md` §9).

## 16. Drift & Open Questions
**Doc vs code**
- `.specify/memory/constitution.md` is still the unfilled template, so it adds no rules.
- Name differs: "Helbawy Hub" in `appTitle` (`lib/l10n/app_en.arb`) and `README.md`; "My Hub" as the native app name (`android/app/build.gradle.kts`, `ios/Runner.xcodeproj/project.pbxproj`).
- `README.md` structure table omits `lib/configurations/` (mentioned elsewhere in it), `lib/handlers/` and `lib/toolkit/`.
- Comments in `lib/network/dio_interceptor.dart` mention registration/session values and an "Edge Function"; `CLAUDE.md` says no accounts and an undecided backend. They look like leftovers.
- `lib/network/network_handler.dart` declares `DioClient` (file name differs from the class) and keeps commented-out `get`/`post` code.

**Code observations (not run, not fixed)**
- `RequestInstructions` drops `method` when `options` is null, because it only does `options?.method ??= method` (`lib/network/request_instructions.dart`).
- Log redaction does not match keys such as `cookie`, `secret` or `x-api-key` (`lib/network/dio_interceptor.dart`).
- `CancelKeyboardGesture.withoutSafeArea` is passed as `SafeArea(bottom:)`, so the name reads opposite to its effect (`lib/shared/widgets/cancel_keyboard_gesture.dart`).

**Open questions**
- Backend and local storage (including whether theme and language persist).
- API base URL for each environment (empty now).
- Feature folder layout and layering for the first feature; purpose of `lib/handlers/` and `lib/toolkit/`.
- Which app name is intended: "My Hub" or "Helbawy Hub".
- Android release signing (debug keys now).
- Should the constitution be filled in?
