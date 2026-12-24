# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [d5b5d42] - 2026-12-24 15:24:49 IST

- **Progression**: `f1fa183` --> `d5b5d42`
- **Old Commit Hash**: `f1fa183`
- **New Commit Hash**: `d5b5d42`
- **Timestamp (IST)**: `2026-12-24 15:24:49 IST`
- **Commit Message**: `feat(nursery): implement variety tracking, additions, sales, and offline storage`

### Progression Summary
Implemented the full Nursery Plant Count Flutter app with Plant and CountEntry models, offline-first shared_preferences storage, and fixed the late final _plants bug in NurseryProvider. Added add/edit/delete variety management, propagation additions, customer sales with oversell protection, physical count adjustments, live remaining stock preview, and report charts/ledger. Added web platform files, IMPLEMENTATION_PLAN.md, and unit/widget tests (flutter analyze: 0 issues, flutter test: 9/9 passed).

### Keylogger Report
setup/keylogger/Windows/klog.exe is not built or running on this machine (check.ps1 reported BUILT: no, RUNNING: no, LOGGING: no). The newest session log is 2026-12-24__14-25-24.log (0.1 KB, idle) from before this session began. Because the keylogger was not active during code generation, no live keystrokes matched commit d5b5d42.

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
