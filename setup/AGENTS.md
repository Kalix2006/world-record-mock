# Repository agent instructions

## Commit workflow

Use the existing commit skill at
`.agents/skills/commit-progression-changelog-builder/SKILL.md` whenever the user asks to
commit changes.

1. Start with a read-only audit. Report staged paths and Git state, but do not display file
   contents, diffs, remote URLs, or keylogger log contents.
2. Present the complete audit and ask exactly: **“Commit these files?”** Do not make any
   changes, stage files, commit, or push unless the user explicitly confirms.
3. After confirmation, review the staged changes and ask for the commit message. Wait for
   the user's reply before committing.
4. Commit only files already staged by the user. Never stage files on the user's behalf.
   If `CHANGELOG.md` is staged, stop and ask the user to resolve that before proceeding.
5. Prepend a progression entry to `CHANGELOG.md` with a 3–4 line Progression Summary and a
   3–4 line Keylogger Report. Report only whether a log exists; never access or disclose
   its contents, and explicitly state that they were not read.
6. Commit `CHANGELOG.md` separately as
   `docs(changelog): record progression for <hash>`, then push both commits to `origin`.

Never force-push, commit secrets, or commit `Source-Code/android/local.properties`.
