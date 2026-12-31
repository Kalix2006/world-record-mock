Use the existing repository commit skill:
`.agents/skills/commit-progression-changelog-builder/SKILL.md`.

First perform its read-only audit. Present staged paths and Git state without showing file
contents, diffs, remote URLs, or keylogger log contents. Present the complete audit and ask
exactly **“Commit these files?”** Wait for an explicit affirmative response before making
any changes.

After confirmation, follow the skill and `setup/AGENTS.md`: ask for the commit message,
commit only already-staged files, update and separately commit `CHANGELOG.md`, and push
both commits to `origin`. Never stage files on the user's behalf or read keylogger log
contents.
