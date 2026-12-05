# Feature: Welcome, Home and App Lock (FEAT-001)

> Short form of the feature context. Behaviour is defined in `spec.md`.

## Document control
| Attribute | Value |
|---|---|
| Platforms | Android, iOS (Flutter) |
| Status | DONE (user approved 2026-12-05, with open items), WI-0002 |
| Version | 1.0.0 |
| Related | `spec.md`, `plan.md`, `data-model.md`, `contracts/interfaces.md`, `verification.md` |

## Overview and scope
First-launch welcome (language, theme, optional lock), PIN and biometric app lock, empty Home, Settings. No account, no backend, no API. Deferred items: `spec.md`.

## Screens and navigation
Welcome (3 steps), Home, Settings, PIN setup, PIN verify, Lock, Storage error, loading. Routes: `lib/navigation/app_routes.dart`. The redirect covers startup and welcome only; `AppGate` pushes `/lock` during use. No deep links.

## States and rules
Loading, content, empty (Home), storage error with Retry and Reset, locked, waiting after wrong PINs. Nothing opens unlocked when lock data is unreadable. Pushed-route results are dropped when the router refreshes, so PIN screens act themselves.

## Data
Local only: see `data-model.md`.

## Code and tests
`lib/features/{welcome,app_lock,home,settings}/` (each with a `.md`), `lib/shared/{preferences,security,blocs}/`, `lib/app/`, `lib/navigation/`, `lib/core/`, `lib/handlers/`. Tests: `test/app/`, `test/shared/`, `test/navigation/`, `test/utils/`.

## Open items
Pending device QA and open review finding #8: `verification.md`. `final-auditor` round 2 was skipped by the user.

## Changelog
| Version | Date | Author | Change |
|---|---|---|---|
| 1.0.0 | 2026-12-05 | context-registrar | Handoff: status DONE after user approval |
