---
name: safe-git-merge
description: Safely merge updates from another branch or remote into the current branch. Use when the user asks to merge a branch, pull remote changes, or sync a branch. Checks the working tree, fetches, inspects the diff, resolves or flags conflicts, and runs checks before finalizing.
---

# Safe Git Merge

Merge changes into the current branch without losing work. Never force-push and never rewrite shared history.

## Rules

- Do not merge if the working tree has uncommitted changes that touch the same files. Stop and ask the user first.
- Never run `git reset --hard`, `git checkout -- .`, `git clean -fd`, or `git push --force`.
- Do not push after the merge unless the user asks.
- Do not resolve a conflict by guessing. If the correct result is unclear, abort the merge and show the conflict to the user.
- Report unrelated modified or untracked files. Do not include them in the merge commit.

## Steps

1. **Show the current branch and status.**
   ```bash
   git branch --show-current
   git status --short
   ```
   If there are uncommitted changes, tell the user which files they are. Ask whether to continue only if they do not overlap the incoming changes.

2. **Fetch the latest refs.**
   ```bash
   git fetch --all --prune
   ```
   Confirm the fetch succeeded. If the remote name or branch is unclear, ask the user.

3. **Inspect what will be merged.**
   ```bash
   git log --oneline HEAD..<source-branch>
   git diff --stat HEAD...<source-branch>
   git diff HEAD...<source-branch>
   ```
   Summarize the incoming commits and changed files for the user.

4. **Check for likely conflicts before merging.**
   ```bash
   git merge-base HEAD <source-branch>
   git diff --name-only $(git merge-base HEAD <source-branch>) HEAD
   git diff --name-only $(git merge-base HEAD <source-branch>) <source-branch>
   ```
   If the same files appear on both sides, warn the user that conflicts are likely.

5. **Merge.**
   ```bash
   git merge --no-ff <source-branch>
   ```
   Use `--no-ff` unless the user wants a fast-forward. On a clean merge, continue to step 8.

6. **If there are conflicts:**
   - List the conflicted files: `git status --short` and `git diff --name-only --diff-filter=U`.
   - Show the conflict blocks (`<<<<<<<`, `=======`, `>>>>>>>`) to the user.
   - Resolve only conflicts that are clearly mechanical (for example, a lockfile, `.uid`/`.import` regeneration, or both sides adding the same list item in unchanged order). Keep both intents where possible.
   - If any conflict needs a design decision, stop and ask:
     ```bash
     git merge --abort
     ```
     Report the conflicted files and the options. Do not commit a half-merged tree.
   - After resolving, `git add <file>` for each resolved file. Never leave conflict markers in a file (`git diff --check` helps).

7. **Re-check the merged tree.**
   ```bash
   git status --short
   git diff --cached --check
   ```
   Confirm no conflict markers, no secrets, and no unrelated files are staged.

8. **Run the checks.** From the project root:
   ```bash
   ~/.local/bin/godot --headless --path . --quit
   ```
   Then parse-check each changed script:
   ```bash
   git diff --name-only --cached -- '*.gd'
   # for each file:
   ~/.local/bin/godot --headless --path . --check-only --script res://<path>
   ```
   If a check fails, fix the cause. If the failure comes from the incoming branch and is not a conflict error, tell the user and let them decide whether to keep the merge.

9. **Finalize.**
   - With `--no-ff`, the merge commit is already created; if conflicts paused the merge, commit with:
     ```bash
     git commit --no-edit
     ```
   - Do not push unless the user asked.
   - Report: source branch, merged commits, resolved conflicts, checks run and their results, and anything that could not be checked.
