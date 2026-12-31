---
name: commit-progression-changelog-builder
description: Audits staged paths and Git state, then with user confirmation commits already-staged changes, adds a progression entry to CHANGELOG.md, and pushes both commits to origin without reading keylogger log contents.
---

# Commit Progression Changelog Builder

Portable project-template skill for a two-commit Git progression workflow:
1. **Primary commit (`<new_commit>`)**: Commits the user's staged changes with their chosen commit message.
2. **Automatic changelog commit (`<new_changelog_commit>`)**: Prepends a 3–4 line Progression Summary and a 3–4 line Keylogger Report to `CHANGELOG.md` and commits it separately.
3. **Push to remote**: Pushes both commits to the configured Git remote (`origin`).

Commit chain across runs:
`<old_commit_a> --> <old_changelog_commit_a> --> <new_commit> --> <new_changelog_commit>`

---

## Step-by-Step Workflow

### Step 1: Read-Only Audit and Confirmation
Run:
```bash
git diff --cached --name-only
```

Also report the current Git state and staged paths. This audit must not display file
contents, diffs, remote URLs, or keylogger log contents. Do not read keylogger logs.

Present the complete audit and ask exactly **“Commit these files?”** Wait for an explicit
affirmative response before making any changes. If nothing is staged, stop and ask the user
to stage files themselves.

### Step 2: Review Changes and Ask for Commit Message
After confirmation, resolve the prior commit hashes and inspect the staged changes to prepare
the progression summary. Determine whether a log exists by checking filenames only; never
open or read its contents.

Ask:
*"What commit message would you like to use for this commit?"*
Wait for the user's reply before committing.

If `CHANGELOG.md` is staged, stop and ask the user to unstage it. Do not change the index
on the user's behalf.

### Step 3: Create Primary Commit (`<new_commit>`)
Commit only the files already staged by the user:
```bash
git commit -m "<user_commit_message>"
```
Capture `NEW_HASH` (`git rev-parse --short=7 HEAD`) and current IST timestamp
(`YYYY-MM-DD HH:MM:SS IST`).

### Step 4: Prepend Progression Section to `CHANGELOG.md`
Prepend immediately below the `---` divider under `# Changelog`:

```markdown
## [<new_commit>] - <YYYY-MM-DD HH:MM:SS IST>

- **Progression**: `<old_commit_a>` --> `<new_commit>`
- **Old Commit Hash**: `<old_commit_a>`
- **New Commit Hash**: `<new_commit>`
- **Timestamp (IST)**: `<YYYY-MM-DD HH:MM:SS IST>`
- **Commit Message**: `<user_commit_message>`

### Progression Summary
<3 to 4 simple, plain-English lines summarizing what changed.>

### Keylogger Report
<3 to 4 simple, plain-English lines stating whether a log exists, that its contents were not read, and that no comparison with its contents was made.>

---
```

*(If a prior changelog commit `<old_changelog_commit_a>` exists, format Progression as `` `<old_commit_a>` --> `<old_changelog_commit_a>` --> `<new_commit>` ``.)*

You can also run the bundled helper script:
```bash
python .agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py \
  --changelog CHANGELOG.md \
  --from-git \
  --summary "<3-4 line summary>" \
  --keylog-comparison "<3-4 line keylogger report>" \
  --auto-commit \
  --auto-push
```

### Step 5: Create Separate Changelog Commit (`<new_changelog_commit>`)
```bash
git add CHANGELOG.md
git commit -m "docs(changelog): record progression for <new_commit>"
```

### Step 6: Push to Remote
```bash
git push -u origin HEAD
```
Report the new commit hash, changelog commit hash, push status, and added `CHANGELOG.md` section to the user.
