# RoyalSquad — Project Context

## Engine & Configuration
- **Engine:** Godot 4.8 (`GL Compatibility`, `Jolt Physics` for 3D) configured in [project.godot](file:///home/fitri/royal-squad/project.godot).
- **Display:** `960x540` viewport (`canvas_items` stretch, `integer` scale mode).
- **Main Scene:** [main_arena.tscn](file:///home/fitri/royal-squad/scenes/arena/main_arena.tscn).
- **Autoloads:**
  - `PokerEvaluator` ([PokerEvaluator.gd](file:///home/fitri/royal-squad/scripts/autoload/PokerEvaluator.gd))
  - `AudioManager` ([AudioManager.gd](file:///home/fitri/royal-squad/scripts/autoload/AudioManager.gd)) — 12-player SFX pool including `merchant_voice` (`merchant_voice_1..4.ogg`)
- **Editor Plugins:** `res://addons/godot_rl_agents/plugin.cfg` (`godot_rl_agents` for DRL training/inference).

## Gameplay & Architecture
- **Core Loop:** Wave-based tactical arena battler (`Prep Phase` <-> `Combat Phase`, `max_waves = 10`) combining Poker hand evaluation for unit fusion with autonomous 2.5D (2:1 isometric Y-axis) squad combat on a `720x405` HUD-framed world arena (`arena_map1.png`, centered at `(480, 248)` inside the `960x540` HUD stone border at `min_zoom = 1.0`, `ARENA_ACTOR_SCALE = 1.0`).
- **Cards & Suits** ([CardData.gd](file:///home/fitri/royal-squad/scripts/data/CardData.gd)):
  - `SPADE` — Wyvern (Assassin, skill: *Shadow Blink*)
  - `HEART` — Phoenix (Medic, skill: *Solar Pulse*)
  - `CLUB` — Golem (Bruiser, skill: *Seismic Slam*)
  - `DIAMOND` — Archer (Marksman, skill: *Piercing Volley*)
  - Supports ranks `2..14` (`11=J, 12=Q, 13=K, 14=A`), `is_joker` wildcards, `evolution_tier`, `AscendedForm`, `is_fusion_locked`, `exclude_from_fusion`, `bonus_hp`, `bonus_atk`, and `inherited_suits`.
- **Poker Evaluation & Fusion:**
  - [PokerEvaluator.gd](file:///home/fitri/royal-squad/scripts/autoload/PokerEvaluator.gd): `evaluate_board()` evaluates the 5 board slots (`PAIR`, `TWO_PAIR`, `THREE_OF_A_KIND`, `STRAIGHT`, `FLUSH`, `FULL_HOUSE`, `FOUR_OF_A_KIND`, `STRAIGHT_FLUSH`, `ROYAL_FLUSH`), ignoring `null` and `is_fusion_locked` slots while treating Jokers as wildcards.
  - [ArenaBoardManager.gd](file:///home/fitri/royal-squad/scripts/combat/ArenaBoardManager.gd): Manages the 5 pedestal slots (`slot_cards`, `slot_units`, `pedestal_markers`, scaled by `ARENA_ACTOR_SCALE`), summoning/swapping/recalling/selling, Royal Fusion execution (stat inheritance, tier caps, ascended/locked forms), shared `squad_stamina` (`100.0` max, `16.0/sec` regen), and DRL `training_mode` (`--suit=<name>`).
- **Units, Enemies & DRL AI:**
  - [BaseUnit.gd](file:///home/fitri/royal-squad/scripts/units/BaseUnit.gd): Unit stat scaling (`rank_mult`, `tier_mult`, `bonus_hp`/`bonus_atk`, `ARENA_ACTOR_SCALE`), sprite/animated-sheet setup (idle animations for base suits, Jokers, and ascended forms), 2:1 isometric movement clamped to `arena_min = (180, 145)` .. `arena_max = (780, 418)`, dash (`DASH_STAMINA_COST = 15.0`), suit signature skills, and `_apply_fallback_tactics()` when `ai_controller.heuristic == "human"`.
  - [UnitAIController2D.gd](file:///home/fitri/royal-squad/scripts/ai/UnitAIController2D.gd): Extends `AIController2D`; loads MLP policy weights from `models/` JSON files (`load_suit_policy(suit, "500k")` -> `res://models/<suit>_500k.json`, falling back to `<suit>.json`) for live inference (`heuristic = "onnx"`), and handles DRL observations/rewards.
  - [WaveSpawner.gd](file:///home/fitri/royal-squad/scripts/combat/WaveSpawner.gd) & [BaseEnemy.gd](file:///home/fitri/royal-squad/scripts/combat/BaseEnemy.gd): Wave progression (`wave_cleared` signal), gold (`chips`) economy, and animated `GOBLIN` / `SKELETON_KNIGHT` / `GOBLIN_GOLEM` (`EnemyGolem.png`) enemy spawning around the HUD-framed arena perimeter (`ARENA_ACTOR_SCALE = 1.0`) and combat.
- **UI & Camera:**
  - [CombatHUD.gd](file:///home/fitri/royal-squad/scripts/ui/CombatHUD.gd): 22-card starter deck (ranks 2–6 per suit + Sun/Moon Jokers), `MAX_HAND_SIZE = 5`, `CARD_COST = 10`, `MAX_DRAWS_PER_WAVE = 3`, `HUD.png` overlay + sliding Prep-Phase wooden `table.png` with perspective homography shader (`QUAD_SHADER_CODE`) mapping deck/merge/sell zones, fanned hand drag-and-drop (summon/swap/sell), prep gallery, unit inspector scroll, stamina bar, fusion flow, and `codex_stats` run tracking.
  - [CodexPanel.gd](file:///home/fitri/royal-squad/scripts/ui/CodexPanel.gd): Animated Royal Codex book drawer (`z_index = 115`, `FlipLeaf` page-turn effect, `medieval-pixel.ttf`) with 5 tabs (`PROFILE`, `CARDS`, `RELICS`, `STATISTICS`, `POKER RECORDS`).
  - [ShopPanel.gd](file:///home/fitri/royal-squad/scripts/ui/ShopPanel.gd): Merchant relic shop (`shopV2.png` / `merchantV2.png`, `12` relics, `RELIC_PRICE = 5`, `REROLL_COST = 2`, tracks `owned_relic_ids`, plays `merchant_voice` blips, emits `shop_opened`/`shop_closed`).
  - [CombinationSidebar.gd](file:///home/fitri/royal-squad/scripts/ui/CombinationSidebar.gd): Slide-out Poker fusion reference drawer (`z_index = 108`, styled with `medieval-pixel.ttf`, closes `codex_panel` when opened).
  - [ArenaCamera.gd](file:///home/fitri/royal-squad/scripts/combat/ArenaCamera.gd) (`MAP_RECT = (0, 0, 960, 540)`, `min_zoom = 1.0`, `max_zoom = 2.0`), [PixelHealthBar.gd](file:///home/fitri/royal-squad/scripts/ui/PixelHealthBar.gd), [FloatingText.gd](file:///home/fitri/royal-squad/scripts/ui/FloatingText.gd).

## Directory Layout
- `scenes/` — `arena/main_arena.tscn`, `units/base_unit.tscn`, `enemies/base_enemy.tscn`, `ui/CombatHUD.tscn` (also `CombatHUD.tscn` at project root)
- `scripts/` — `ai/`, `autoload/`, `combat/`, `data/`, `ui/` (including `CodexPanel.gd`), `units/`
- `models/` — Trained policy JSONs (`spade*.json`, `heart*.json`, `club*.json`, `diamond*.json`)
- `shaders/` — `card_border_outline.gdshader`, `fusion_outline.gdshader`
- `assets/` — `audio/sfx/`, `fonts/` (`medieval-pixel.ttf`, `PressStart2P.ttf`, `Silkscreen.ttf`, `Jacquard12-Regular.ttf`), `sprites/` (`HUD/`, `shop/`, `ui/`, `map/`, `cards/`, `relics/`, `units/`, `enemies/`, `props/`)
- `addons/` — `godot_rl_agents/`, `addons/godot-git-plugin/`
- `.agents/skills/` — reusable agent skills (`safe-git-merge`, `code-review`)

## Tech Stack
- **Language:** GDScript (strictly typed where practical).
- **Engine:** Godot 4.8 (`GL Compatibility` renderer, `Jolt Physics` for 3D).
- **Editor plugin:** `godot_rl_agents` (DRL training/inference via JSON policy weights in `models/`).
- **Text/code config:** `.editorconfig` (UTF-8, LF), `.gitattributes` (`* text=auto eol=lf`).
- **No build system or package manager.** Godot loads the project directly.
- **No automated test suite and no CI.** Use the headless checks below.

## Build, Run, and Test Commands
Godot is installed at `~/.local/bin/godot` (not on `PATH`). Run all commands from the project root.

```bash
# Run the game (main scene: scenes/arena/main_arena.tscn)
~/.local/bin/godot --path .

# Validate that the project and main scene load without errors (headless)
~/.local/bin/godot --headless --path . --quit

# Parse-check a single GDScript file
~/.local/bin/godot --headless --path . --check-only --script res://scripts/autoload/PokerEvaluator.gd

# Re-import assets after adding or changing files in assets/ (headless)
~/.local/bin/godot --headless --path . --import --quit

# Export Linux build (preset "Linux", output: ../training/builds/RoyalSquad.x86_64)
~/.local/bin/godot --headless --path . --export-release "Linux" ../training/builds/RoyalSquad.x86_64

# DRL training mode
~/.local/bin/godot --path . -- --suit=spade
```

- There is no compile step. `--headless --path . --quit` is the main smoke check.
- Run `--check-only --script <path>` on every `.gd` file you changed.
- If a headless run prints script or parse errors, the change is not ready.

## Coding Style & Conventions
- **Indentation:** tabs, never spaces (`.editorconfig` uses LF, UTF-8).
- **Typing:** declare variable and parameter types (`var hp: float = 0.0`, `func foo(x: int) -> void:`).
- **Top of file:** `class_name Name` then `extends Base` on the next line; signals next.
- **Signals:** declare at the top of the file with typed parameters, e.g. `signal hand_evaluated(hand_result: Dictionary)`.
- **Naming:** `snake_case` for functions and variables; leading `_` for private members (`_episode_timer`, `_apply_fallback_tactics`); `UPPER_SNAKE` for constants (`MAX_HAND_SIZE`, `DASH_STAMINA_COST`); `PascalCase` for classes, enums, and enum values; `snake_case` for script file names (matching `class_name` where present).
- **Exports:** use `@export` (and `@export_group`) for inspector values. Use `@export` on fields that must survive `CardData.duplicate()` (e.g. `bonus_hp`, `bonus_atk`, `inherited_suits`).
- **Collections:** use typed arrays where possible (`Array[CardData]`, `Array[int]`, `Array[Vector2]`).
- **Nodes:** use `class_name` and call nodes through typed references; connect signals with `_on_<source>_<event>` handlers when adding new ones.
- **Constants:** keep gameplay tuning values as named constants or `@export` vars, never magic numbers inline.
- **Comments:** explain non-obvious logic only (e.g. why a field is `@export`); keep them short.
- **Scene/asset files:** Godot generates `.uid` and `.import` files next to assets and scripts. Keep them committed and in sync with the files they belong to.
- **Formatting:** match the surrounding file's style; do not reformat unrelated code in the same change.

## Safety Rules
- **Never commit secrets.** No API keys, tokens, passwords, or `.env` files. Check `git diff` before every commit.
- **Never force-push** shared branches (`git push --force` or `--force-with-lease`). Never rewrite history that others may have pulled.
- **Never run destructive git commands** (`git reset --hard`, `git clean -fd`, `git checkout -- .`) on uncommitted work without explicit user approval.
- **Never commit `.godot/`** (ignored) or large generated build output.
- **Ask before deleting files** you did not create. The repo currently has an untracked stray file `-7ld2ir` (pip metadata); leave it alone unless the user asks.
- **Do not commit or push unless asked.** Stage only the files for the current change.
- **Do not modify `addons/`** unless the task requires it.
- **Keep existing gameplay behavior intact** when fixing bugs; do not change tuning values without saying so.
- **Check `git status` before starting** and report unrelated modified or untracked files instead of including them in your change.
