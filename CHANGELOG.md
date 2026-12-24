# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [d1249ef] - 2026-12-24 15:49:46 IST

- **Progression**: `762e2be` --> `d1249ef`
- **Old Commit Hash**: `762e2be`
- **New Commit Hash**: `d1249ef`
- **Timestamp (IST)**: `2026-12-24 15:49:46 IST`
- **Commit Message**: `feat(reminders): implement event reminders`

### Progression Summary
Added persisted one-day, few-hour and custom event reminders with duplicate prevention.
Added reminder cancellation, rescheduling and preference controls plus an Android reminder screen.
Added Android and web platform scaffolding and Android notification/exact-alarm permission declarations.
Added local notification integration with graceful handling for denied or unavailable native scheduling.

### Keylogger Report
No keylogger log file was present in setup/keylogger/Windows/logs during this commit.
The keylogger directory contains only .gitkeep and no session record.
No keylogger activity was inferred or fabricated for this implementation.
The report is based only on the reminder files and verified test output.

---

## [7e0c8d1] - 2026-12-24 15:33:14 IST

- **Progression**: `196b68d` --> `7e0c8d1`
- **Old Commit Hash**: `196b68d`
- **New Commit Hash**: `7e0c8d1`
- **Timestamp (IST)**: `2026-12-24 15:33:14 IST`
- **Commit Message**: `feat(notifications): implement notification centre`

### Progression Summary
Added persisted user-specific notification records with read, unread and delete support.
Added mark-all-read, unread counts, notification types and per-type preferences.
Synchronized attendance confirmation and event create, update, cancellation and deletion activity.
Built a senior-friendly notification centre with loading, empty and retry states.

### Keylogger Report
No keylogger log file was present in setup/keylogger/Windows/logs during this commit.
The keylogger directory contains only .gitkeep and no session record.
No keylogger activity was inferred or fabricated for this implementation.
The report is based only on the notification files and verified test output.

---

## [02c5869] - 2026-12-24 15:24:44 IST

- **Progression**: `c9eb070` --> `02c5869`
- **Old Commit Hash**: `c9eb070`
- **New Commit Hash**: `02c5869`
- **Timestamp (IST)**: `2026-12-24 15:24:44 IST`
- **Commit Message**: `feat(calendar): implement interactive event calendar`

### Progression Summary
Added monthly, weekly and daily SeniorSync calendar views with large date controls.
Added event highlighting, event counts, month and day navigation and selected-day event listing.
Connected calendar events to persisted event data and confirmed attendance responses.
Added event create, update and delete database operations for calendar synchronization.

### Keylogger Report
No keylogger log file was present in setup/keylogger/Windows/logs during this commit.
The keylogger directory contains only .gitkeep and no session record.
No keylogger activity was inferred or fabricated for this implementation.
The report is based only on the calendar files and verified test output.

---

## [1806f05] - 2026-12-24 15:13:29 IST

- **Progression**: `f4c8bae` --> `1806f05`
- **Old Commit Hash**: `f4c8bae`
- **New Commit Hash**: `1806f05`
- **Timestamp (IST)**: `2026-12-24 15:13:29 IST`
- **Commit Message**: `feat(attendance): implement attendance management`

### Progression Summary
Added Going, Maybe and Not Going responses associated with persisted user and event IDs.
Prevented duplicate records and enforced event capacity while supporting response changes and cancellation.
Added attendance history for senior citizens and registration totals plus response statistics for organizers.
Synchronized attendance actions across event details and the dashboard data service.

### Keylogger Report
No keylogger log file was present in setup/keylogger/Windows/logs during this commit.
The keylogger directory contains only .gitkeep and no session record.
No keylogger activity was inferred or fabricated for this implementation.
The report is based only on the attendance files and verified test output.

---

## [92f3d10] - 2026-12-24 15:08:15 IST

- **Progression**: `f93086f` --> `92f3d10`
- **Old Commit Hash**: `f93086f`
- **New Commit Hash**: `92f3d10`
- **Timestamp (IST)**: `2026-12-24 15:08:15 IST`
- **Commit Message**: `feat(events): implement event details screen`

### Progression Summary
Added an ID-based event details screen with banner, complete schedule, venue, organizer and capacity information.
Added working registration and cancellation attendance actions with persisted demo event data.
Handled cancelled, completed and unavailable events with appropriate status messages and disabled actions.
Connected event listing and dashboard event cards to the event-details route.

### Keylogger Report
No keylogger log file was present in setup/keylogger/Windows/logs during this commit.
The keylogger directory contains only .gitkeep and no session record.
No keylogger activity was inferred or fabricated for this implementation.
The report is based only on the event-details files and verified test output.

---

## [a1931ed] - 2026-12-24 15:00:31 IST

- **Progression**: `6f65dc3` --> `a1931ed`
- **Old Commit Hash**: `6f65dc3`
- **New Commit Hash**: `a1931ed`
- **Timestamp (IST)**: `2026-12-24 15:00:31 IST`
- **Commit Message**: `feat(dashboard): implement senior citizen dashboard`

### Progression Summary
Built a responsive senior citizen dashboard with personalized greeting and profile avatar.
Added today's, upcoming, weekly, pending, confirmed, announcement and reminder sections.
Connected dashboard mutations and data to a persisted local SharedPreferences service.
Added working quick actions, loading, error, empty, confirmation and dismissal states.

### Keylogger Report
No keylogger log file was present in setup/keylogger/Windows/logs during this commit.
The keylogger directory contains only .gitkeep and no session record.
No keylogger activity was inferred or fabricated for this implementation.
The report is based only on the dashboard files and verified test output.

---

## [a83921b] - 2026-12-24 14:49:24 IST

- **Progression**: `0e575ff` --> `a83921b`
- **Old Commit Hash**: `0e575ff`
- **New Commit Hash**: `a83921b`
- **Timestamp (IST)**: `2026-12-24 14:49:24 IST`
- **Commit Message**: `feat(navigation): implement role-based navigation`

### Progression Summary
Added separate Senior Citizen and Organizer navigation menus with persisted selected-tab state.
Added protected role routes and explicit access-denied handling for unauthorized organizer features.
Added persistent user role sessions and separate organizer dashboard, events, attendees and announcements screens.
Verified role permissions and navigation with passing authentication and role navigation tests.

### Keylogger Report
No keylogger log file was present in setup/keylogger/Windows/logs during this commit.
The keylogger directory contains only .gitkeep and no session record.
No keylogger activity was inferred or fabricated for this implementation.
The report is based only on the staged navigation files and test output.

---

## [80188aa] - 2026-12-24 14:30:10 IST

- **Progression**: `0bc95d4` --> `80188aa`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `80188aa`
- **Timestamp (IST)**: `2026-12-24 14:30:10 IST`
- **Commit Message**: `feat(auth): implement authentication system`

### Progression Summary
Established the SeniorSync Flutter architecture, design system, responsive widgets, and feature folders.
Added login, registration, password visibility, validation, demo authentication, forgot-password and reset-password screens.
Added role-aware user models for Senior Citizen and Organizer accounts without storing plaintext passwords.
Added authentication and design-system tests and the complete Flutter dependency setup.

### Keylogger Report
No keylogger log file was present in setup/keylogger/Windows/logs during this commit.
The setup keylogger directory contains only .gitkeep and no session record.
No keylogger activity was inferred or fabricated for this implementation.
The commit summary is based only on verified staged files and test output.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
