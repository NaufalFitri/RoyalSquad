---
name: code-review
description: Review recent changes before committing. Use when the user asks for a code review, a pre-commit check, or to inspect the current git diff. Finds bugs, edge cases, security issues, and AGENTS.md violations, and reports findings with file and line references.
---

# Code Review

Review the current changes for bugs, edge cases, security issues, and rule violations. This skill reports findings. Do not rewrite code or commit unless the user asks.

## Rules

- Review what changed first, then read full files for context. Do not review a diff line in isolation.
- Do not report style preferences as bugs unless `AGENTS.md` or the surrounding file clearly requires it.
- Do not modify files during review unless the user asks for fixes. If you do fix, keep fixes to the reported issues.
- Never commit or push as part of a review.
- Never paste secret values into the report. Name the file and line only.

## Steps

1. **Collect the scope.**
   ```bash
   git status --short
   git diff --stat
   git diff --staged --stat
   ```
   Review both staged and unstaged changes. If the user named a commit range or branch, use that instead:
   ```bash
   git diff <base>...<head>
   ```

2. **Read the full diff.**
   ```bash
   git diff
   git diff --staged
   ```
   For each changed file, read the full file when the change depends on context outside the diff.

3. **Check for bugs and logic errors.**
   - Off-by-one errors in loops, slot indices, and arrays.
   - Null handling: `slot_cards` entries can be `null`; check for null before access.
   - Typed arrays: `Array[CardData]` rejects wrong types; confirm pushed values are typed correctly.
   - Signal connections and disconnections; handlers called after a node is freed.
   - State resets between prep and combat phases, and between waves.
   - Joker wildcard and `is_fusion_locked` handling in `PokerEvaluator` (a Joker on its own is not a pair).
   - Resource duplication: fields that must survive `CardData.duplicate()` need `@export`.
   - DRL mode paths (`training_mode`, `--suit=`, policy loading fallbacks).

4. **Check edge cases.**
   - Empty board, 1 card, 5 cards, all Jokers, duplicate ranks.
   - Ace-low straight and royal flush detection.
   - Hand size limits, card cost and draw limits, zero or negative chips.
   - Selling/recalling a fused or locked unit; fusing with a locked slot.
   - Missing model files in `models/` and the fallback path.
   - Missing scene nodes or exports left unassigned in `.tscn`.

5. **Check security.**
   - No secrets, tokens, API keys, passwords, or `.env` files in the diff.
   - No `print` of sensitive paths or credentials in shipped code.
   - File and OS paths come from trusted constants; user input is not joined into paths or shell commands.
   - No `OS.execute` or similar calls with untrusted input.
   - Asset imports and `.tscn` externally loaded paths stay inside the project (`res://`).

6. **Check `AGENTS.md` compliance.**
   Read `AGENTS.md` and verify against it:
   - Tabs for indentation, LF line endings, no trailing whitespace (`git diff --check`).
   - Typed variables, parameters, and return types.
   - Naming: `snake_case` functions/vars, `_` prefix for private, `UPPER_SNAKE` constants, `PascalCase` classes/enums.
   - Signals at the top; `@export` for tunable values.
   - No magic numbers where named constants or exports belong.
   - `.uid` and `.import` files are updated together with the assets/scripts they belong to.
   - No unrelated re-formatting in the same diff.
   - `addons/` is unchanged unless the task requires it.

7. **Report findings.** Group by severity:
   - **Critical** — wrong behavior, crash, data loss, or security issue. Fix before commit.
   - **Major** — bug in a realistic path or a clear rule violation. Should fix before commit.
   - **Minor** — small edge case or cleanup. Optional.
   - **Nice to have** — suggestions only.

   For each finding give `path:line`, what is wrong, why it matters, and a concrete fix. Say explicitly when no findings exist. Say what you could not verify (for example, runtime behavior that needs the game window).

8. **Optional post-fix check.** If the user asks you to fix findings, re-run:
   ```bash
   git diff --check
   ~/.local/bin/godot --headless --path . --quit
   ```
   And parse-check changed scripts:
   ```bash
   ~/.local/bin/godot --headless --path . --check-only --script res://<path>
   ```
   Report the results and do not commit unless asked.
