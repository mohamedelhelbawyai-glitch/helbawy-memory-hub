# Feature Specification: Welcome, Home and App Lock

**Spec folder**: `specs/001-welcome-home-lock` (no branch: work stays on `main`, user decision) · **Created**: 2026-12-05 · **Status**: Approved by the user, 2026-12-05
**Work item**: `WI-0002`
**Input**: user stories TH-01..03, LO-01..04, AL-01..06 and "Build Home and BIN/Biometric lock" (BIN = PIN)
**Design**: <https://claude.ai/artifact/X56mtYyUq4xT7LszfK48mk>, page *Mobile App Design v1* (flows: welcome, unlock, home, app lock, language and theme; EN/AR × light/dark). The link's page id `d6d518ab63ed` does not exist in the canvas; the user approved using this page.

## User Scenarios & Testing

Acceptance scenarios are quoted from the user's stories. **[Deferred]** marks scenarios the user agreed to leave out because nothing exists to apply them to.

### US1 - First launch welcome (P1) · AL-01 (Must, MVP)
As the owner, I want the app to open without any account or sign-in, so that it is quick to use.

- **AL-01.1** Given I open the app for the first time, when it launches, then I go through a short welcome to pick language, theme and an optional lock; I land on Home without creating an account.
- **AL-01.2** Given App lock is off, when I open the app, then I go straight to Home.

Design: three steps with step label and three-dot indicator: (1) language: English, Arabic, System; (2) theme: Light, Dark, System; (3) app lock switch; once a PIN is set, "PIN is set" and the biometric switch appear. Back from step 2, Next on steps 1-2, "Get started" on step 3, note "No account. No sign-in. Everything stays on this device." System options name what the phone currently uses.
**Independent test**: fresh install → complete the welcome → Home; restart → Home, no welcome.

### US2 - Theme (P1) · TH-01 (Must, MVP), TH-02 (Must, MVP)
- **TH-01.1** Given it is the first launch, when the app opens, then the theme follows the device setting.
- **TH-01.2** Given I am in Settings > Appearance, when I pick Light, Dark or System, then the whole app switches immediately; the choice is kept after a restart.
- **TH-01.3** Given the theme is System, when the device switches between light and dark, then the app follows without a restart.
- **TH-02.1** Given either theme, when any screen is shown, then text and icons meet WCAG AA contrast (4.5:1 for body text, 3:1 for large text and icons).
- **TH-02.2** [Deferred] Dark-theme certificate image/PDF preview in original colors (no certificates yet).
- **TH-02.3** Given either theme, when the lock screen, dialogs and the OS status bar are shown, then they match the selected theme.

**Independent test**: Settings → switch theme; restart; change the phone theme while on System.

### US3 - Language and direction (P1) · LO-01, LO-02 (Must, MVP)
- **LO-01.1** Given it is the first launch, when the device language is Arabic, then the app starts in Arabic; any other device language starts it in English.
- **LO-01.2** Given I am in Settings > Appearance, when I pick English, Arabic or System, then the whole interface switches immediately without a restart; I stay on the same screen.
- **LO-01.3** Given I picked a language, when I reopen the app, then that language is still used.
- **LO-02.1** Given the language is Arabic, when any screen is shown, then layout, navigation, lists, back arrows, chevrons and swipe directions are mirrored right-to-left.
- **LO-02.2** Given the language is Arabic, when a screen shows icons with no direction (search, star, settings, lock), then those icons are not mirrored.
- **LO-02.3** Given the language is Arabic, when progress bars, sliders and milestone lists are shown, then they fill and order from right to left. Applies now only to the welcome step indicator and PIN dots; sliders, progress bars and milestones are [Deferred] (none exist).
- **LO-03.1-3** [Deferred] Mixed-language text fields, display and search (no text fields, entries or search yet).
- **LO-04.1-3** [Deferred] Localized dates, digit setting, date pickers (no dates yet; Release 2).

The numeric PIN keypad keeps its 1-2-3 order in both languages, as in the design.

### US4 - Set up a PIN (P1) · AL-02 (Must, MVP)
- **AL-02.1** Given I am in Settings > Privacy, when I turn on App lock, then I am asked to choose a 4-digit PIN, then enter it again to confirm.
- **AL-02.2** Given I entered two different PINs, when I confirm, then I see "The PINs did not match. Start again."; I start again from the first entry.
- **AL-02.3** Given the two PINs match, when I confirm, then App lock is on; only a salted hash of the PIN is stored, in secure storage.

The same setup starts from welcome step 3 and returns there. Cancel returns to where setup started and leaves the lock unchanged.

### US5 - Unlock (P1) · AL-04 (Must, MVP)
- **AL-04.1** Given App lock is on, when I open the app, or return after the "Lock after" time (immediately, 1, 5 or 15 minutes), then the lock screen shows before any data.
- **AL-04.2** Given Biometric unlock is on, when the lock screen shows, then the biometric prompt opens automatically; I can choose to use my PIN instead.
- **AL-04.3** Given the biometric prompt failed or was cancelled, when I am back on the lock screen, then I can enter my PIN.
- **AL-04.4** Given I am on the lock screen, when I enter the correct PIN or pass biometrics, then I go to the screen I was last on.
- **AL-04.5** Given App lock is on, when I open the OS app switcher, then the app preview is hidden or blurred.
- **AL-04.6** Given App lock is on and I am on Home, when I tap "Lock now", then the lock screen shows immediately.

Design: logo, "Enter your PIN", "Your memories are locked.", four dots, keypad with biometric key and delete key, "Forgot PIN?". A failed biometric shows "Fingerprint not recognised. Enter your PIN instead." "Last screen" is kept while the app stays in memory; after the app was closed, unlocking opens Home.

### US6 - Biometric unlock (P1) · AL-03 (Must, MVP)
- **AL-03.1** Given a PIN is set and the device has enrolled biometrics, when I turn on Biometric unlock, then the OS biometric prompt confirms it; Biometric unlock is on.
- **AL-03.2** Given the device has no enrolled biometrics, when I open Settings > Privacy, then Biometric unlock is disabled with a note explaining why.
- **AL-03.3** Given App lock is off, when I look at Biometric unlock, then it is disabled until a PIN is set.

A cancelled or failed confirmation leaves the switch off.

### US7 - Wrong PIN attempts (P1) · AL-05 (Must, MVP)
- **AL-05.1** Given I am on the lock screen, when I enter a wrong PIN, then I see "That PIN is not right. Try again." and the attempts left before a wait.
- **AL-05.2** Given I entered a wrong PIN 5 times in a row, when the 5th attempt fails, then PIN entry is blocked for 30 seconds with a countdown; each further 5 failures doubles the wait, up to 15 minutes.
- **AL-05.3** Given a wait is running, when the app is restarted, then the wait continues where it was.

### US8 - Change, turn off, forgot (P1) · AL-06 (Must, MVP)
- **AL-06.1** Given App lock is on, when I tap "Change PIN", then I must enter the current PIN before choosing a new one.
- **AL-06.2** Given App lock is on, when I turn App lock off, then I must enter the current PIN or pass biometrics first; Biometric unlock turns off too.
- **AL-06.3** Given I am on the lock screen, when I tap "Forgot PIN", then I am told the only recovery is to reset the app; resetting erases all data. [Deferred: "unless I restore a backup (HB-03)"; HB-03 was not provided.]

### US9 - Home shell and Settings (P1) · "Build Home" (user task; scope approved 2026-12-05)
- **HOME.1** Given I am on Home, then I see the header (logo, app name), the `ls ~/memory` heading ("Your memory" in Arabic), the tagline, the design's empty state, and bottom tabs Home and Settings.
- **HOME.2** Given App lock is on, then the Home header shows "Lock now"; given it is off, it does not.
- **HOME.3** Given I open the Settings tab, then I see Appearance (Theme, Language) and Privacy (App lock, Biometric unlock, Lock after, and Change PIN when the lock is on).

Not built (approved): Add tab and button, search, the five area rows, favorites and other Home sections, Recently Deleted, the "about" line.

### US10 - Every combination looks right (P2) · TH-03 (Should, Release 2)
- **TH-03.1** Given any of English-light, English-dark, Arabic-light or Arabic-dark, when I go through every screen, then there are no clipped labels, overlapping elements or unthemed areas.

### Edge cases
- Settings or lock data cannot be read at launch: the app does **not** open unlocked; it shows the design's error state ("Something went wrong while reading this device…") with Retry and Reset the app (with confirmation).
- Saving a PIN fails: the lock stays as it was and the user is told.
- Biometrics removed from the device while the switch is on: the lock screen offers the PIN only; Settings shows the "not available" note.
- App closed during the welcome: the welcome starts again; if a PIN was already set, the lock screen comes first.
- Offline: no effect, the feature uses no network.
- Small screens and large text: content scrolls; nothing is clipped.

## Requirements

Functional requirements are the scenario IDs above (TH, LO, AL, HOME), plus:
- **FR-001** Theme, language, welcome completion and "Lock after" persist on the device.
- **FR-002** No account, sign-in or network call is introduced.
- **FR-003** Every user-facing string exists in English and Arabic, using the design's wording unless a story gives the wording.
- **FR-004** Reset erases everything the app stores and returns to welcome step 1.

### Key entities
- **App preferences**: theme choice, language choice, welcome completed, Lock after (default 1 minute).
- **App lock**: lock on/off, salted PIN hash, biometric on/off.
- **Attempt state**: consecutive wrong attempts, end of the current wait.

## Success Criteria
- **SC-001** A new owner reaches Home from a fresh install in three welcome steps without an account.
- **SC-002** No app content is visible while locked, including in the app switcher.
- **SC-003** All four language × theme combinations of every built screen show no clipping or unthemed areas.
- **SC-004** Theme, language, lock settings and a running wait survive a restart.

## Own decisions (not given by the stories; please confirm)
| ID | Decision | Why |
|---|---|---|
| D1 | App name stays "Helbawy Hub" (the design says "memory_hub" / "ذاكرتي"). | Existing project name |
| D2 | Wrong-PIN text is the story's sentence followed by the design's "N tries left." | Story wording wins |
| D3 | Waits are 30 s, 1, 2, 4, 8, then 15 min; the count resets only after a successful unlock. The design shows a flat 30 s. | Story wins |
| D4 | During a wait the whole keypad, including the biometric key, is disabled and no biometric prompt opens. | Follows the design |
| D5 | Biometric unlock is off until the owner turns it on. | AL-03.1 |
| D6 | "Lock after" defaults to 1 minute. | Design default |
| D7 | The Forgot-PIN text drops "unless you restore a backup afterwards". | No backup exists |
| D8 | Arabic screens use Western digits (0-9). | LO-04 deferred; its stated default |
| D9 | Wrong PINs while changing or turning off the lock count toward the same five. | Design |
| D10 | Reset also returns theme and language to System and turns the lock off. | "Erases all data" |

## Assumptions
- One owner per device; no backend.
- "Data" today means the app's own settings and lock information.
