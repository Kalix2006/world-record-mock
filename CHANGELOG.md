# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [b779c40] - 2026-12-31 15:06:11 IST

- **Progression**: `d1b4f3e` --> `6e01c5b` --> `b779c40`
- **Old Commit Hash**: `d1b4f3e` (changelog commit: `6e01c5b`)
- **New Commit Hash**: `b779c40`
- **Timestamp (IST)**: `2026-12-31 15:06:11 IST`
- **Commit Message**: `feat(attendance): show live event totals`

### Progression Summary
Displays each event's persisted registered and checked-in participant totals on the dashboard.
Adds loading and retryable error states for attendance data.
Refreshes dashboard counts after returning from an event check-in list.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [d1b4f3e] - 2026-12-31 15:01:39 IST

- **Progression**: `11dfc85` --> `c9639d1` --> `d1b4f3e`
- **Old Commit Hash**: `11dfc85` (changelog commit: `c9639d1`)
- **New Commit Hash**: `d1b4f3e`
- **Timestamp (IST)**: `2026-12-31 15:01:39 IST`
- **Commit Message**: `feat(attendance): check in event participants`

### Progression Summary
Adds accessible check-in and undo controls for each registered participant.
Persists arrival changes and shows checked-in totals and participant status in event details.
Tests check-in persistence and the updated count after reopening the event.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [11dfc85] - 2026-12-31 14:57:37 IST

- **Progression**: `e87c1b8` --> `88fe30f` --> `11dfc85`
- **Old Commit Hash**: `e87c1b8` (changelog commit: `88fe30f`)
- **New Commit Hash**: `11dfc85`
- **Timestamp (IST)**: `2026-12-31 14:57:37 IST`
- **Commit Message**: `feat(participants): register event participants`

### Progression Summary
Adds a validated participant registration form to each event.
Loads and displays the event-specific roster with a registered-participant count.
Covers registration persistence and roster visibility after reopening the event.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [e87c1b8] - 2026-12-31 14:41:38 IST

- **Progression**: `0c0ffe0` --> `738f183` --> `e87c1b8`
- **Old Commit Hash**: `0c0ffe0` (changelog commit: `738f183`)
- **New Commit Hash**: `e87c1b8`
- **Timestamp (IST)**: `2026-12-31 14:41:38 IST`
- **Commit Message**: `feat(events): choose sort direction`

### Progression Summary
Adds a menu to sort event names from A to Z or Z to A.
Keeps case-insensitive ordering with stable ID tie-breaking for equal names.
Covers reverse sorting and a populated dashboard at narrow phone width.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [0c0ffe0] - 2026-12-31 14:38:44 IST

- **Progression**: `5961650` --> `7956ed2` --> `0c0ffe0`
- **Old Commit Hash**: `5961650` (changelog commit: `7956ed2`)
- **New Commit Hash**: `0c0ffe0`
- **Timestamp (IST)**: `2026-12-31 14:38:44 IST`
- **Commit Message**: `feat(events): search and sort event list`

### Progression Summary
Sorts the event list by name in a stable, case-insensitive order.
Adds case-insensitive event-name filtering and a clear-search action.
Shows a dedicated no-match state and verifies filtering behavior.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [5961650] - 2026-12-31 14:35:10 IST

- **Progression**: `8d54290` --> `cbf0d61` --> `5961650`
- **Old Commit Hash**: `8d54290` (changelog commit: `cbf0d61`)
- **New Commit Hash**: `5961650`
- **Timestamp (IST)**: `2026-12-31 14:35:10 IST`
- **Commit Message**: `feat(events): confirm deletion and remove events`

### Progression Summary
Added confirmation before permanently deleting an event.
Event deletion clears the associated participant roster through the repository.
Widget tests verify both cancellation and confirmed removal.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [8d54290] - 2026-12-31 14:33:07 IST

- **Progression**: `9c8ec08` --> `05b6653` --> `8d54290`
- **Old Commit Hash**: `9c8ec08` (changelog commit: `05b6653`)
- **New Commit Hash**: `8d54290`
- **Timestamp (IST)**: `2026-12-31 14:33:07 IST`
- **Commit Message**: `feat(events): support editing event details`

### Progression Summary
Added event editing from the event details screen.
Reuses the validated form and preserves the existing event ID.
Refreshes event details and the dashboard after a successful save.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [9c8ec08] - 2026-12-31 14:29:43 IST

- **Progression**: `71a0118` --> `82eaa80` --> `9c8ec08`
- **Old Commit Hash**: `71a0118` (changelog commit: `82eaa80`)
- **New Commit Hash**: `9c8ec08`
- **Timestamp (IST)**: `2026-12-31 14:29:43 IST`
- **Commit Message**: `feat(events): create and list persisted events`

### Progression Summary
Loads persisted events with explicit loading, error, and retry states.
Adds event creation, local persistence, dashboard refresh, and detail navigation.
Covers event creation and detail opening with widget tests.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [71a0118] - 2026-12-31 14:25:30 IST

- **Progression**: `ec65286` --> `dc5eed4` --> `71a0118`
- **Old Commit Hash**: `ec65286` (changelog commit: `dc5eed4`)
- **New Commit Hash**: `71a0118`
- **Timestamp (IST)**: `2026-12-31 14:25:30 IST`
- **Commit Message**: `feat(events): add validated event form`

### Progression Summary
Added an event form with a visible label and required-name validation.
Trims submitted names and preserves IDs when editing.
Save errors retain entered text and present a retry path.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [ec65286] - 2026-12-31 13:25:56 IST

- **Progression**: `4ebb455` --> `04fa0c4` --> `ec65286`
- **Old Commit Hash**: `4ebb455` (changelog commit: `04fa0c4`)
- **New Commit Hash**: `ec65286`
- **Timestamp (IST)**: `2026-12-31 13:25:56 IST`
- **Commit Message**: `feat(storage): persist event rosters and check-ins`

### Progression Summary
Added SharedPreferences-backed participant rosters scoped to each event.
Persists participant updates and checked-in state without duplicate IDs.
Deleting an event clears its roster and unknown event access is rejected.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [4ebb455] - 2026-12-31 13:15:10 IST

- **Progression**: `59b5dfc` --> `83f7436` --> `4ebb455`
- **Old Commit Hash**: `59b5dfc` (changelog commit: `83f7436`)
- **New Commit Hash**: `4ebb455`
- **Timestamp (IST)**: `2026-12-31 13:15:10 IST`
- **Commit Message**: `feat(storage): add event upsert and deletion`

### Progression Summary
Added event upsert keyed by event ID to prevent duplicate records.
Added event removal with blank-ID validation.
Tested updates, deletion, and preservation of other events.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [59b5dfc] - 2026-12-31 13:10:28 IST

- **Progression**: `e0a36b6` --> `52f0992` --> `59b5dfc`
- **Old Commit Hash**: `e0a36b6` (changelog commit: `52f0992`)
- **New Commit Hash**: `59b5dfc`
- **Timestamp (IST)**: `2026-12-31 13:10:28 IST`
- **Commit Message**: `feat(storage): persist event records locally`

### Progression Summary
Added SharedPreferences-backed event storage with a versioned local key.
Loads empty storage and round-trips event records as JSON.
Surfaces malformed data and failed writes instead of hiding errors.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [e0a36b6] - 2026-12-31 13:08:11 IST

- **Progression**: `06816ba` --> `ca05c37` --> `e0a36b6`
- **Old Commit Hash**: `06816ba` (changelog commit: `ca05c37`)
- **New Commit Hash**: `e0a36b6`
- **Timestamp (IST)**: `2026-12-31 13:08:11 IST`
- **Commit Message**: `test(model): cover event and participant serialization`

### Progression Summary
Added unit coverage for Event and Participant JSON round trips.
Verified required values are trimmed and blank values are rejected.
Verified malformed records and participant check-in state handling.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [06816ba] - 2026-12-31 13:07:06 IST

- **Progression**: `e6d54cb` --> `e29f66b` --> `06816ba`
- **Old Commit Hash**: `e6d54cb` (changelog commit: `e29f66b`)
- **New Commit Hash**: `06816ba`
- **Timestamp (IST)**: `2026-12-31 13:07:06 IST`
- **Commit Message**: `feat(model): add participant entity`

### Progression Summary
Added a Participant model with an immutable identifier and normalized name.
Tracks whether the participant has checked in.
Provides JSON serialization for event roster persistence.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [e6d54cb] - 2026-12-31 13:05:01 IST

- **Progression**: `ccf3ca8` --> `55dc55c` --> `e6d54cb`
- **Old Commit Hash**: `ccf3ca8` (changelog commit: `55dc55c`)
- **New Commit Hash**: `e6d54cb`
- **Timestamp (IST)**: `2026-12-31 13:05:01 IST`
- **Commit Message**: `feat(model): add event entity`

### Progression Summary
Added an immutable Event model with normalized identifiers and names.
Rejects missing or blank identifiers and names.
Adds JSON serialization for local persistence.

### Keylogger Report
A keylogger log file was present in the configured logs folder.
Its contents were not read.
No comparison with its contents was made.

---

## [ccf3ca8] - 2026-12-31 12:59:02 IST

- **Progression**: `10c5e3c` --> `ccf3ca8`
- **Old Commit Hash**: `10c5e3c`
- **New Commit Hash**: `ccf3ca8`
- **Timestamp (IST)**: `2026-12-31 12:59:02 IST`
- **Commit Message**: `phase 1`

### Progression Summary
Replaced the rainwater placeholder with the ClubPass event dashboard and navigation.
Added themed Events and History screens with a responsive event summary card.
Updated app metadata and added widget coverage for navigation and narrow layouts.

### Keylogger Report
A keylogger log file was present for this session.
Its contents were not read.
No comparison with its contents was made.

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
