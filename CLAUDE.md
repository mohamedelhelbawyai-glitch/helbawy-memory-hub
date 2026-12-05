# My Hub

A personal Flutter app where the owner keeps and checks their own data: certificates, notes, skills, goals, and knowledge to learn. It has no accounts, payments, or health data. The backend and storage are not decided yet: ask before choosing them.

## Platforms

Android and iOS are what matter. Do not spend effort on the `web`, `macos`, `linux`, or `windows` folders unless asked.

## Commands

```sh
flutter pub get
flutter gen-l10n
dart format lib test
flutter analyze
flutter test
flutter run --flavor staging
flutter build appbundle --flavor production
flutter build ipa --flavor production
```

Android and iOS builds need `--flavor staging` or `--flavor production`.

## Project facts

Read `specs/project_profile.md` for architecture, conventions, and components. If it is missing, run `.claude/workflows/project_discovery/project_discovery_workflow.md` before building a feature. Until then, see `README.md` and mirror the existing code.

## Hard rules

- Add every user-facing string to both `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`; never edit `lib/l10n/generated/`.
- Check Arabic (right to left) and both light and dark themes for UI changes.
- Per-environment settings go in `lib/configurations/app_environment.dart`. No secrets in source.
- Keep network logging limited to debug builds.

## Workflow

- Build features with `.claude/workflows/build_new_feature/build_new_feature_workflow.md`. The Spec Kit skills are available, but they are not the default process.
- Work in solo mode. Act as an orchestrator only when the prompt asks for it, using the `agentic-orchestration` skill.
- Show the `CONTEXT CHECK` block only when a task changes code or config.
- Load the `mobile-security` skill only when a task involves security or privacy.

## Git

There is no remote repository. Commit only when asked.

## Language

Reply and write documents in English. The app supports English and Arabic.

## Delegation

- When asked to orchestrate, use the `agentic-orchestration` skill (`.claude/skills/agentic-orchestration/SKILL.md`).
- For summarizing and mechanical file CRUD, in solo or orchestrator mode, use qwen. First read "Local Model (qwen)" in that skill and follow its brief and acceptance check.
