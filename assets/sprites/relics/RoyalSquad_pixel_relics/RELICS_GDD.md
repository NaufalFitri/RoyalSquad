# RoyalSquad — Pixel-Art Relic Asset Pack & Game Design Document
## Asset Specifications
- **Full-Resolution Sprites (`RoyalSquad_pixel_relics/*.png`):** 1024×1024 px RGBA PNGs with transparent backgrounds.
- **UI-Ready Sprites (`RoyalSquad_pixel_relics/native_128x128/*.png`):** 128×128 px nearest-neighbor downscaled RGBA PNGs ready for Godot `TextureRect` / `Sprite2D` nodes.
- **Art Style:** Medieval fantasy RPG pixel art with consistent top-left lighting, dark outlines, antique gold/bronze/steel trim, and faction-coded gemstones.

## Relic Roster & Gameplay Mechanics
| # | Relic Name | Filename | Faction / Rarity | Category | Gameplay Effect |
|---|---|---|---|---|---|
| 1 | **Wyvern Spade Crest** | `wyvern_spade_crest.png` | Spades (Wyvern) | Faction / Offensive | When a Spades (Wyvern) unit is summoned or attacks, it gains +1 Attack for the wave. If 3 or more Wyverns are on the board, Wyvern attacks pierce armor. |
| 2 | **Phoenix Ash Urn** | `phoenix_ash_urn.png` | Hearts (Phoenix) | Faction / Summoning | The first Hearts (Phoenix) card discarded or destroyed each wave is returned to your hand at 0 cost with +1 Power. *(Note: Destruction trigger requires a unit health/destruction system.)* |
| 3 | **Stone Oath Tablet** | `stone_oath_tablet.png` | Clubs (Golem) | Faction / Defensive | Clubs (Golem) units gain +2 Shield/Block on summon. At the end of each wave, unspent Shield carries over up to 50%. |
| 4 | **Eagle-Eye Spyglass** | `eagle_eye_spyglass.png` | Diamonds (Archer) | Faction / Card Manipulation | Before each wave starts, look at the top 3 cards of your deck and place them back in any order. Diamonds (Archer) cards drawn this way cost 1 less Gold. |
| 5 | **Royal Fusion Chalice** | `royal_fusion_chalice.png` | All Factions | Royal Fusion | Performing a Royal Fusion refunds 2 Gold and upgrades the resulting fused unit's base tier by +1 rank. |
| 6 | **Jester's Chaos Bell** | `jesters_chaos_bell.png` | Joker (Jester) [Legendary] | Legendary / Wildcard | Joker cards count as any faction simultaneously for faction synergies and Royal Fusion recipes. Playing a Joker triggers a random bonus effect from all 4 factions. |
| 7 | **Sovereign's Gold Pouch** | `sovereigns_gold_pouch.png` | Neutral | Economy | Gain +2 bonus Gold at the end of every wave, plus +1 extra Gold for every 5 Gold currently saved in your treasury (capped at +5 Gold). |
| 8 | **Lionheart Aegis** | `lionheart_aegis.png` | Neutral | Defensive | At the start of each wave, grant all front-row units +1 Damage Reduction (or +2 Armor) for the first 2 turns of combat. |
| 9 | **Crimson Warhorn** | `crimson_warhorn.png` | Neutral | Offensive | Whenever you summon 3 or more units in a single wave, all allied units gain +2 Attack until the wave ends. |
| 10 | **Arcane Deck Satchel** | `arcane_deck_satchel.png` | Neutral | Card Manipulation | Increase maximum hand size by +1. Once per wave, you may mulligan up to 2 cards from your hand and draw that many replacements. |
| 11 | **Silverwing Summon Whistle** | `silverwing_summon_whistle.png` | Neutral | Summoning | The first unit card you summon each wave costs 1 less Gold (minimum 0) and triggers its on-summon effect twice. |
| 12 | **Hourglass of Tides** | `hourglass_of_tides.png` | Neutral | Wave Manipulation | At the start of every 3rd wave, draw 2 extra cards and refresh all once-per-wave relic cooldowns. |
