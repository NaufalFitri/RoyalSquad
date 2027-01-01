class_name BaseUnit
extends CharacterBody2D

signal unit_died

var anim_sprite: AnimatedSprite2D
# Arena fits directly inside the 960x540 HUD border at zoom 1.0.
const ARENA_ACTOR_SCALE: float = 1.0
const PHOENIX_IDLE_SHEET := preload("res://assets/sprites/units/phoenix_idle_sheet.png")
const WYVERN_IDLE_SHEET := preload("res://assets/sprites/units/wyvern_idle_sheet.png")
const GOLEM_IDLE_SHEET := preload("res://assets/sprites/units/golem_idle_sheet.png")
const ELF_IDLE_SHEET := preload("res://assets/sprites/units/elf_idle_sheet.png")
const SUN_JOKER_IDLE_SHEET := preload("res://assets/sprites/units/sun_joker_idle_sheet.png")
const MOON_JOKER_IDLE_SHEET := preload("res://assets/sprites/units/moon_joker_idle_sheet.png")

const BASE_IDLE_SHEETS := {
	CardData.Suit.SPADE: WYVERN_IDLE_SHEET,
	CardData.Suit.HEART: PHOENIX_IDLE_SHEET,
	CardData.Suit.CLUB: GOLEM_IDLE_SHEET,
	CardData.Suit.DIAMOND: ELF_IDLE_SHEET,
}
const ASCENDED_FORM_PREFIX := {
	CardData.AscendedForm.STRAIGHT_AVATAR: "ascend",
	CardData.AscendedForm.GREATER_FLUSH: "greater",
	CardData.AscendedForm.FULL_HOUSE_PARAGON: "paragon",
	CardData.AscendedForm.FOUR_KIND_CHAMPION: "champion",
	CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: "sovereign",
	CardData.AscendedForm.ROYAL_MONARCH: "monarch",
	CardData.AscendedForm.MYTH_FIVE_KIND: "myth5k",
	CardData.AscendedForm.MYTH_FOUR_FLUSH: "myth4f",
	CardData.AscendedForm.MYTH_FLUSH_HOUSE: "mythfh",
	CardData.AscendedForm.MYTH_FIVE_FLUSH: "myth5f",
	CardData.AscendedForm.IMPOSSIBLE_CELESTIAL: "imp6",
	CardData.AscendedForm.IMPOSSIBLE_DIVINE: "imp8",
}
const SUIT_SHEET_SLUG := {
	CardData.Suit.SPADE: "wyvern",
	CardData.Suit.HEART: "phoenix",
	CardData.Suit.CLUB: "golem",
	CardData.Suit.DIAMOND: "elf",
}

@export var tex_spade: Texture2D = preload("res://assets/sprites/units/Wyvern.png")
@export var tex_heart: Texture2D = preload("res://assets/sprites/units/Phoenix.png")
@export var tex_club: Texture2D = preload("res://assets/sprites/units/BaseGolem.png")
@export var tex_diamond: Texture2D = preload("res://assets/sprites/units/BaseElf.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_timer: Timer = $AttackTimer
@onready var ai_controller: Node = $AIController2D

@export var arena_min: Vector2 = Vector2(30.0, 75.0)
@export var arena_max: Vector2 = Vector2(930.0, 465.0)
var assigned_gate_id: String = ""

const FUSION_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")
const PHOENIX_HEAL_AURA_SHEET := preload("res://assets/sprites/vfx/phoenix_heal_aura.png")
const SHADOW_BLINK_VFX_SHEET := preload("res://assets/sprites/vfx/shadow_blink_vfx.png")
const SEISMIC_SLAM_VFX_SHEET := preload("res://assets/sprites/vfx/seismic_slam_vfx.png")
const PIERCING_VOLLEY_VFX_SHEET := preload("res://assets/sprites/vfx/piercing_volley_vfx.png")
const PROJECTILE_BOLT_VFX_SHEET := preload("res://assets/sprites/vfx/projectile_bolt_vfx.png")
const ARCHER_ARROW_TEX := preload("res://assets/sprites/vfx/archer_arrow_vfx.png")
const PROJECTILE_ORB_VFX_SHEET := preload("res://assets/sprites/vfx/projectile_orb_vfx.png")
const IMPACT_BURST_VFX_SHEET := preload("res://assets/sprites/vfx/impact_burst_vfx.png")
const ATTACK_SYNC_META_PATH := "res://assets/sprites/attack_sync_meta.json"
static var _unit_attack_sync_cache: Dictionary = {}
static var _sprite_frames_cache: Dictionary = {}
static var _death_frames_cache: Dictionary = {}
static var _vfx_sf_cache: Dictionary = {}
static var _active_vfx_count: int = 0
static var _phoenix_aura_shader: Shader = null
static var _wing_wind_frames: SpriteFrames = null
const ASCENDED_NOVA_VFX_SHEET := preload("res://assets/sprites/vfx/ascended_nova_vfx.png")
const GREATER_TEMPEST_VFX_SHEET := preload("res://assets/sprites/vfx/greater_tempest_vfx.png")
const PARAGON_CONVERGENCE_VFX_SHEET := preload("res://assets/sprites/vfx/paragon_convergence_vfx.png")
const SOVEREIGN_DECREE_VFX_SHEET := preload("res://assets/sprites/vfx/sovereign_decree_vfx.png")
const PHOENIX_VFX_SUNBURST := preload("res://assets/sprites/vfx/phoenix_vfx_sunburst.png")
const PHOENIX_VFX_VERDANT := preload("res://assets/sprites/vfx/phoenix_vfx_verdant.png")
const PHOENIX_VFX_CHOIR := preload("res://assets/sprites/vfx/phoenix_vfx_choir.png")
const PHOENIX_VFX_HALO := preload("res://assets/sprites/vfx/phoenix_vfx_halo.png")
const PHOENIX_VFX_SUNRISE := preload("res://assets/sprites/vfx/phoenix_vfx_sunrise.png")
const VFX_SHADOW_SLASH := preload("res://assets/sprites/vfx/vfx_shadow_slash.png")
const VFX_SEISMIC_SHATTER := preload("res://assets/sprites/vfx/vfx_seismic_shatter.png")
const VFX_ARCANE_VOLLEY := preload("res://assets/sprites/vfx/vfx_arcane_volley.png")
const VFX_SUN_JOKER := preload("res://assets/sprites/vfx/vfx_sun_joker.png")
const VFX_MOON_JOKER := preload("res://assets/sprites/vfx/vfx_moon_joker.png")
const MONARCH_CATACLYSM_VFX_SHEET := preload("res://assets/sprites/vfx/monarch_cataclysm_vfx.png")
const VFX_KINGDOM_HALBERD_CLEAVE := preload("res://assets/sprites/vfx/vfx_kingdom_halberd_cleave.png")
const VFX_KINGDOM_CATHEDRAL_LIGHT := preload("res://assets/sprites/vfx/vfx_kingdom_cathedral_light.png")
const VFX_KINGDOM_WARHAMMER_CRAG := preload("res://assets/sprites/vfx/vfx_kingdom_warhammer_crag.png")
const VFX_KINGDOM_SIEGE_BASTION := preload("res://assets/sprites/vfx/vfx_kingdom_siege_bastion.png")
const VFX_KINGDOM_CROWN_VOLLEY := preload("res://assets/sprites/vfx/vfx_kingdom_crown_volley.png")
const VFX_KINGDOM_ABYSSAL_CROWN := preload("res://assets/sprites/vfx/vfx_kingdom_abyssal_crown.png")
const VFX_KINGDOM_SOLAR_MANDATE := preload("res://assets/sprites/vfx/vfx_kingdom_solar_mandate.png")
const VFX_KINGDOM_ASTRAL_SIGIL := preload("res://assets/sprites/vfx/vfx_kingdom_astral_sigil.png")

const EVOLUTION_SKILL_NAMES := {
	CardData.AscendedForm.STRAIGHT_AVATAR: {
		CardData.Suit.SPADE: "Nightblade Lunge",
		CardData.Suit.HEART: "Sunburst Mending",
		CardData.Suit.CLUB: "Tectonic Crag",
		CardData.Suit.DIAMOND: "Gale Twinshot",
	},
	CardData.AscendedForm.GREATER_FLUSH: {
		CardData.Suit.SPADE: "Abyssal Ambush",
		CardData.Suit.HEART: "Verdant Renewal",
		CardData.Suit.CLUB: "Ironclad Quake",
		CardData.Suit.DIAMOND: "Starfall Barrage",
	},
	CardData.AscendedForm.FULL_HOUSE_PARAGON: {
		CardData.Suit.SPADE: "Twinfang Eclipse",
		CardData.Suit.HEART: "Harmonic Choir",
		CardData.Suit.CLUB: "Bastion Vortex",
		CardData.Suit.DIAMOND: "Prism Volley",
	},
	CardData.AscendedForm.FOUR_KIND_CHAMPION: {
		CardData.Suit.SPADE: "Ravenblade Flurry",
		CardData.Suit.HEART: "Brazier Benediction",
		CardData.Suit.CLUB: "Warhammer Sunder",
		CardData.Suit.DIAMOND: "Crownhead Salvo",
	},
	CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: {
		CardData.Suit.SPADE: "Phantom Guillotine",
		CardData.Suit.HEART: "Celestial Halo",
		CardData.Suit.CLUB: "Titan Rupture",
		CardData.Suit.DIAMOND: "Skyline Railshot",
	},
	CardData.AscendedForm.ROYAL_MONARCH: {
		CardData.Suit.SPADE: "Eclipse Execution",
		CardData.Suit.HEART: "Eternal Sunrise",
		CardData.Suit.CLUB: "Worldbreaker Slam",
		CardData.Suit.DIAMOND: "Crown Meteor Volley",
	},
	CardData.AscendedForm.MYTH_FIVE_KIND: {
		CardData.Suit.SPADE: "Inquisitor's Verdict",
		CardData.Suit.HEART: "Cathedral Choir",
		CardData.Suit.CLUB: "Citadel Shatter",
		CardData.Suit.DIAMOND: "Falconer's Skyfall",
	},
	CardData.AscendedForm.MYTH_FOUR_FLUSH: {
		CardData.Suit.SPADE: "Spectral Templar Slash",
		CardData.Suit.HEART: "Sunburst Aureole",
		CardData.Suit.CLUB: "Siegebreaker Crash",
		CardData.Suit.DIAMOND: "Tempest Boltstorm",
	},
	CardData.AscendedForm.MYTH_FLUSH_HOUSE: {
		CardData.Suit.SPADE: "Abyssal Execution",
		CardData.Suit.HEART: "Pontiff's Sanctuary",
		CardData.Suit.CLUB: "Highland Cataclysm",
		CardData.Suit.DIAMOND: "Starlight Barrage",
	},
	CardData.AscendedForm.MYTH_FIVE_FLUSH: {
		CardData.Suit.SPADE: "Nightlord Apocalypse",
		CardData.Suit.HEART: "Archangel Ascension",
		CardData.Suit.CLUB: "Immortal Crusade",
		CardData.Suit.DIAMOND: "Celestial Judgment",
	},
	CardData.AscendedForm.IMPOSSIBLE_CELESTIAL: {
		CardData.Suit.SPADE: "Astral Seraph Execution",
		CardData.Suit.HEART: "Seraphic Zenith Choir",
		CardData.Suit.CLUB: "Starforged Bastion",
		CardData.Suit.DIAMOND: "Astral Horizon Volley",
	},
	CardData.AscendedForm.IMPOSSIBLE_DIVINE: {
		CardData.Suit.SPADE: "Void Imperial Oblivion",
		CardData.Suit.HEART: "Divine Dawn Sanctuary",
		CardData.Suit.CLUB: "Eternal Citadel Rupture",
		CardData.Suit.DIAMOND: "Cosmic Orion Cataclysm",
	},
}

const SUIT_VFX_TINT := {
	CardData.Suit.SPADE: Color(0.85, 0.55, 1.35, 1.0),
	CardData.Suit.HEART: Color(1.15, 0.95, 0.45, 1.0),
	CardData.Suit.CLUB: Color(1.2, 0.8, 0.4, 1.0),
	CardData.Suit.DIAMOND: Color(0.55, 1.15, 1.35, 1.0),
}

const SUN_JOKER_SKILL_NAMES := {
	CardData.AscendedForm.STRAIGHT_AVATAR: "Solar Flash",
	CardData.AscendedForm.GREATER_FLUSH: "Pyre Roulette",
	CardData.AscendedForm.FULL_HOUSE_PARAGON: "Solstice Encore",
	CardData.AscendedForm.FOUR_KIND_CHAMPION: "Chamberlain's Decree",
	CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: "Golden Corona",
	CardData.AscendedForm.ROYAL_MONARCH: "Grand Solar Jackpot",
	CardData.AscendedForm.MYTH_FIVE_KIND: "Imperial Solar Mandate",
	CardData.AscendedForm.MYTH_FOUR_FLUSH: "Augustus Sunburst",
	CardData.AscendedForm.MYTH_FLUSH_HOUSE: "Sovereign Crownblaze",
	CardData.AscendedForm.MYTH_FIVE_FLUSH: "Sol Invictus Cataclysm",
	CardData.AscendedForm.IMPOSSIBLE_CELESTIAL: "Imperial Sunburst Decree",
	CardData.AscendedForm.IMPOSSIBLE_DIVINE: "Omnipotent Dawn Judgment",
}

const MOON_JOKER_SKILL_NAMES := {
	CardData.AscendedForm.STRAIGHT_AVATAR: "Crescent Mirage",
	CardData.AscendedForm.GREATER_FLUSH: "Tidal Hex",
	CardData.AscendedForm.FULL_HOUSE_PARAGON: "Twin-Moon Swap",
	CardData.AscendedForm.FOUR_KIND_CHAMPION: "Astrolabe Sigil",
	CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: "Midnight Voidfall",
	CardData.AscendedForm.ROYAL_MONARCH: "Infinite Lunar Eclipse",
	CardData.AscendedForm.MYTH_FIVE_KIND: "Astral Convergence",
	CardData.AscendedForm.MYTH_FOUR_FLUSH: "Hierophant Requiem",
	CardData.AscendedForm.MYTH_FLUSH_HOUSE: "Void Oracle Singularity",
	CardData.AscendedForm.MYTH_FIVE_FLUSH: "Astral Eternity",
	CardData.AscendedForm.IMPOSSIBLE_CELESTIAL: "Astrolabe Rift Tempest",
	CardData.AscendedForm.IMPOSSIBLE_DIVINE: "Cosmic Eternity Singularity",
}

static func get_card_skill_name(data: CardData) -> String:
	if data == null:
		return "Shadow Blink"
	if data.is_joker:
		var is_moon: bool = data.is_moon_joker()
		if data.ascended_form != CardData.AscendedForm.NONE:
			var j_map: Dictionary = MOON_JOKER_SKILL_NAMES if is_moon else SUN_JOKER_SKILL_NAMES
			if j_map.has(data.ascended_form):
				return str(j_map[data.ascended_form])
		return "Lunar Jinx" if is_moon else "Sunfire Card"
	if data.ascended_form != CardData.AscendedForm.NONE:
		var form_map: Dictionary = EVOLUTION_SKILL_NAMES.get(data.ascended_form, {})
		if form_map.has(data.suit):
			return str(form_map[data.suit])
	match data.suit:
		CardData.Suit.SPADE: return "Shadow Blink"
		CardData.Suit.HEART: return "Solar Pulse"
		CardData.Suit.CLUB: return "Seismic Slam"
		CardData.Suit.DIAMOND: return "Piercing Volley"
	return "Shadow Blink"

const SKILL_DESCRIPTIONS := {
	"Shadow Blink": "Teleports behind the nearest enemy within 172px and strikes for 2.2x ATK backstab damage.",
	"Solar Pulse": "Unleashes a 90px golden healing wave, restoring 1.6x ATK HP to injured allies nearby.",
	"Seismic Slam": "Smashes a 60px shockwave dealing 1.5x ATK AoE damage, knocking back and slowing enemies.",
	"Piercing Volley": "Fires a 170px piercing arcane bolt dealing 1.4x ATK damage to every enemy along the line.",
	"Nightblade Lunge": "Dashes through a 155px razor corridor for 1.95x ATK damage + Shadow Bleed DoT and +10 Stamina.",
	"Abyssal Ambush": "Summons 3 shadow clones striking up to 3 separate enemies for 1.9x ATK damage and slow.",
	"Twinfang Eclipse": "Chains the 2 highest-HP enemies for 2.35x ATK damage + slow, siphoning 35% of damage as HP.",
	"Phantom Guillotine": "Dives onto the highest-HP enemy, pulls nearby foes in for missing-HP execute damage, and resets Dash.",
	"Eclipse Execution": "Unleashes a meteor void slash cluster for 3.1x ATK damage, granting Frenzy (+SPD/+ATK Rate/Lifesteal) and resetting Dash.",
	"Sunburst Mending": "Launches a global Sun Lance healing the lowest-HP ally (2.55x ATK) while scorching nearby enemies for 1.4x ATK.",
	"Verdant Renewal": "Plants a 4s Emerald Lotus Garden pulsing 4 healing waves (0.95x ATK each) and hasting allies inside.",
	"Harmonic Choir": "Equalizes living allies' HP upward to match the healthiest ally, fires orbs at nearby foes, and grants +22 Stamina.",
	"Celestial Halo": "Cloaks allies within 150px in 2.4x ATK absorbing Flame Barriers (45% thorns reflect) and heals 1.1x ATK.",
	"Eternal Sunrise": "Arena-wide blessing healing allies for 2.2x ATK with haste while burning enemies within 240px with Solar DoT.",
	"Tectonic Crag": "Drives a 165px fissure line that deals 1.95x ATK damage and roots all enemies hit for 1.6s.",
	"Ironclad Quake": "Heals 20% Max HP, gains 45% Damage Reduction (4s), and taunts enemies within 145px while crushing for 1.55x ATK.",
	"Bastion Vortex": "Pulls enemies within 140px inward for 2.1x ATK damage + slow and heals allies within 115px.",
	"Titan Rupture": "Heals 18% Max HP and erupts 3 expanding tremor rings (up to 152px) that knock back and deal heavy bonus damage to elites.",
	"Worldbreaker Slam": "Meteor leaps onto the densest pack (140px) for 3.15x ATK damage + knockback, healing 25% Max HP and gaining 60% armor.",
	"Gale Twinshot": "Fires a 5-arrow 185px fan volley (1.6x ATK each) and backsteps to safety.",
	"Starfall Barrage": "Rains 4 waves of AoE sky arrows over 1.8s onto the densest enemy cluster.",
	"Prism Volley": "Fires a crystal beam ricocheting across up to 6 enemies, healing the lowest ally and adding +12 Stamina.",
	"Skyline Railshot": "Global-range sniper shot on the highest-HP enemy dealing 3.35x ATK damage and applying +35% Vulnerability (4.5s).",
	"Crown Meteor Volley": "Rapid-fires 7 homing crown arrows with 50px star-nova splash while granting +35% attack speed frenzy.",
	"Sunfire Card": "Blasts enemies with solar fire (+Burn DoT), heals allies within 105px (1.1x ATK), and grants +12 Stamina.",
	"Lunar Jinx": "Opens a 88px moon vortex dealing 1.75x ATK damage with Slow and +20% Vulnerability while self-healing.",
	"Solar Flash": "Juggles 4 solar orbs onto enemies dealing 1.85x ATK splash damage and applying burn DoT.",
	"Pyre Roulette": "Heals allies within 145px (1.45x ATK), grants Frenzy haste, and blasts enemies within 115px.",
	"Solstice Encore": "Drops a 98px solar nova dealing 2.4x ATK damage + burn DoT and restores +18 Squad Stamina.",
	"Golden Corona": "Detonates top 2 highest-HP enemies (2.6x ATK) and grants allies 4s Thorns Shields (38% reflect).",
	"Grand Solar Jackpot": "Unleashes an arena-wide Solar Frenzy healing all allies (1.8x ATK) and scorching clusters for 3.15x ATK + burn.",
	"Crescent Mirage": "Blinks behind the nearest enemy and unleashes an 82px lunar slash dealing 2.0x ATK damage and strong Slow.",
	"Tidal Hex": "Chains lunar beams through top 3 enemies dealing 1.95x ATK damage with Slow and +30% Vulnerability.",
	"Twin-Moon Swap": "Opens a 145px gravity rift pulling enemies inward for 2.25x ATK damage and siphoning 30% as HP.",
	"Midnight Voidfall": "Warps into the densest enemy cluster with 45% Damage Reduction, chilling Curse DoT, and 2.65x ATK damage.",
	"Infinite Lunar Eclipse": "Unleashes twin 125px eclipse rifts dealing 3.25x ATK + 45% Vulnerability while granting Frenzy and resetting Dash.",
	"Ravenblade Flurry": "Steps rapidly across up to 4 foes within 230px with royal halberd slashes (2.15x ATK) + Bleed DoT and +12 Stamina.",
	"Inquisitor's Verdict": "Brands top 2 threats with an Astral Sigil pulling nearby foes in for 2.85x ATK damage and +35% Vulnerability.",
	"Spectral Templar Slash": "Carves twin crimson-abyssal templar arcs through a 210px line (3.0x ATK) while granting 30% Damage Reduction (3.5s).",
	"Abyssal Execution": "Summons an Abyssal Crown over the densest pack (95px) dealing 2.6x-4.2x missing-HP execute damage and siphoning 35% HP.",
	"Nightlord Apocalypse": "Chains 5 spectral crown-halberd strikes (3.85x ATK) across enemies while granting Eclipse Frenzy and resetting Dash.",
	"Brazier Benediction": "Kindles a Solar Mandate cleansing & healing nearby allies (2.15x ATK) while scorching enemies within 115px + Burn DoT.",
	"Cathedral Choir": "Calls Cathedral Light beams onto 3 lowest-HP allies, healing 2.65x ATK and granting 35% Damage Reduction barriers (3.5s).",
	"Sunburst Aureole": "Blesses allies within 180px with 2.85x ATK Thorns Shields (45% reflect) + haste while burning foes nearby.",
	"Pontiff's Sanctuary": "Raises a sacred cathedral sanctum pulsing 3 grand heals (1.55x ATK each) + +24 Stamina and scorching nearby foes.",
	"Archangel Ascension": "Arena-wide Cathedral Mandate restoring 3.4x ATK HP, granting +35% haste, and smiting enemies within 260px + Burn.",
	"Warhammer Sunder": "Crushes the frontline with a seismic warhammer shockwave (135px) for 2.4x ATK damage, +30% Vulnerability, and heavy Slow.",
	"Citadel Shatter": "Drops a Siege Bastion fortifying allies within 165px (+40% Armor for 4s) while smashing foes for 2.75x ATK + knockback.",
	"Siegebreaker Crash": "Charges into enemy clusters, healing 25% Max HP, taunting foes (4s), and shattering ground for 3.0x ATK damage.",
	"Highland Cataclysm": "Erupts dual seismic warhammer crags (up to 165px) dealing 3.25x ATK damage and rooting all hit enemies for 2.0s.",
	"Immortal Crusade": "Raises an unbreakable Siege Bastion granting 65% Armor + 50% Reflect Thorns and dealing 3.9x ATK AoE shockwave.",
	"Crownhead Salvo": "Launches 5 armored royal bolts in a 220px fan volley (2.05x ATK each) with piercing crown bursts + tactical backstep.",
	"Falconer's Skyfall": "Locks the highest-HP enemy under an Astral Sigil, crashing 4 skyfall arrows for 2.45x ATK splash and +35% Vulnerability.",
	"Tempest Boltstorm": "Fires 5 staggered Crown Volley salvos bombarding enemies within 320px (1.75x ATK splash per wave) + move haste.",
	"Starlight Barrage": "Channels Astral Sigil celestial beams across up to 8 foes (1.8x-2.9x ATK escalating), heals lowest ally, and adds +20 Stamina.",
	"Celestial Judgment": "Calls an orbital Solar Crown storm onto the battlefield dealing 3.55x ATK area damage + granting +40% Attack Speed Frenzy.",
	"Chamberlain's Decree": "Proclaims a Solar Mandate buffing nearby allies with ATK/SPD Frenzy, +16 Stamina, and 2.15x ATK golden blast.",
	"Imperial Solar Mandate": "Sanctifies allies in Cathedral Light shields (2.4x ATK, 35% reflect) while detonating clusters for 2.75x ATK + Burn.",
	"Augustus Sunburst": "Unleashes royal Crown Volleys across 4 priority enemies (2.55x ATK splash) while mending all allies nearby.",
	"Sovereign Crownblaze": "Drops radiant Mandate pillars on top 3 threats (3.0x ATK + Burn) and restores 2.2x ATK HP + haste to allies.",
	"Sol Invictus Cataclysm": "Summons an arena-wide Solar Judgment healing all allies (2.6x ATK), granting Frenzy, and obliterating foes for 3.7x ATK.",
	"Astrolabe Sigil": "Etches an Astral Sigil pulling enemies within 155px inward for 2.15x ATK damage, Slow, and +30% Vulnerability.",
	"Astral Convergence": "Arcs Astral Sigil lightning across up to 5 enemies (2.45x ATK) while siphoning 30% of damage dealt as HP.",
	"Hierophant Requiem": "Manifests an Abyssal Crown granting 45% Damage Reduction while cursing foes within 135px (2.9x ATK + Curse DoT + Slow).",
	"Void Oracle Singularity": "Collapses a 165px abyssal gravity singularity dealing missing-HP execute damage (2.7x-4.1x ATK) and +20 Stamina.",
	"Astral Eternity": "Opens twin Abyssal-Astral apocalypses (3.85x ATK + 50% Vulnerability), resets Dash, and empowers self with Frenzy.",
	"Astral Seraph Execution": "Channels Impossible Celestial blades across enemy ranks, dealing massive astral burst damage, siphoning HP, and resetting Dash.",
	"Seraphic Zenith Choir": "Unleashes an Impossible Celestial sanctuary healing allies upward with +20% empower and burning nearby foes.",
	"Starforged Bastion": "Raises an Impossible Celestial citadel crush rooting foes, pulsing +22% reinforced warhammer impact, and shielding self.",
	"Astral Horizon Volley": "Fires an Impossible Celestial storm chaining across up to 8 foes with +45% Vulnerability and restoring Stamina.",
	"Imperial Sunburst Decree": "Proclaims an Impossible Celestial solar mandate healing allies with +22% amplified starfire blast.",
	"Astrolabe Rift Tempest": "Collapses an Impossible Celestial void singularity pulling enemies inward with massive amplified execute damage.",
	"Void Imperial Oblivion": "Erases enemy clusters in an Impossible Divine storm (+42% power), chaining 5 cosmic strikes, Frenzy, and Dash reset.",
	"Divine Dawn Sanctuary": "Bathes the entire battlefield in Impossible Divine radiance (+42% healing & haste) while incinerating foes with holy light.",
	"Eternal Citadel Rupture": "Grants Immortal Shield + 50% Reflect Thorns and detonates an Impossible Divine +42% earthshattering shockwave.",
	"Cosmic Orion Cataclysm": "Calls down an Impossible Divine star-crown barrage (+42% splash damage), +40% Frenzy, and +40% Vulnerability.",
	"Omnipotent Dawn Judgment": "Triggers an Impossible Divine arena-wide solar judgment (+42% healing & cluster obliteration) with full Frenzy.",
	"Cosmic Eternity Singularity": "Detonates twin Impossible Divine cosmic singularities (+42% damage, +50% Vulnerability), Dash reset, and Frenzy.",
}

static func get_card_skill_description(data: CardData) -> String:
	var sname := get_card_skill_name(data)
	return str(SKILL_DESCRIPTIONS.get(sname, "Unleashes this hero's signature combat technique."))

static func get_card_skill_icon_path(data: CardData) -> String:
	if data == null:
		return "res://assets/sprites/ui/skills/skill_spade.png"
	match data.highest_fusion_hand:
		PokerEvaluator.HandType.DOUBLE_TRIPS:
			return "res://assets/sprites/ui/skills/skill_evo_imp_twin_trips.png"
		PokerEvaluator.HandType.SIX_OF_A_KIND:
			return "res://assets/sprites/ui/skills/skill_evo_imp_six_kind.png"
		PokerEvaluator.HandType.FULL_MANSION:
			return "res://assets/sprites/ui/skills/skill_evo_imp_full_mansion.png"
		PokerEvaluator.HandType.SEVEN_OF_A_KIND:
			return "res://assets/sprites/ui/skills/skill_evo_imp_seven_kind.png"
		PokerEvaluator.HandType.OCTET_FLUSH:
			return "res://assets/sprites/ui/skills/skill_evo_imp_octet_flush.png"
	if data.ascended_form != CardData.AscendedForm.NONE:
		match data.ascended_form:
			CardData.AscendedForm.STRAIGHT_AVATAR:
				return "res://assets/sprites/ui/skills/skill_evo_ascend.png"
			CardData.AscendedForm.GREATER_FLUSH:
				return "res://assets/sprites/ui/skills/skill_evo_greater.png"
			CardData.AscendedForm.FULL_HOUSE_PARAGON:
				return "res://assets/sprites/ui/skills/skill_evo_paragon.png"
			CardData.AscendedForm.FOUR_KIND_CHAMPION:
				if data.is_joker:
					return "res://assets/sprites/ui/skills/skill_evo_champion_heart.png" if not data.is_moon_joker() else "res://assets/sprites/ui/skills/skill_evo_champion_diamond.png"
				match data.suit:
					CardData.Suit.SPADE: return "res://assets/sprites/ui/skills/skill_evo_champion_spade.png"
					CardData.Suit.HEART: return "res://assets/sprites/ui/skills/skill_evo_champion_heart.png"
					CardData.Suit.CLUB: return "res://assets/sprites/ui/skills/skill_evo_champion_club.png"
					CardData.Suit.DIAMOND: return "res://assets/sprites/ui/skills/skill_evo_champion_diamond.png"
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				return "res://assets/sprites/ui/skills/skill_evo_sovereign.png"
			CardData.AscendedForm.ROYAL_MONARCH:
				return "res://assets/sprites/ui/skills/skill_evo_monarch.png"
			CardData.AscendedForm.MYTH_FIVE_KIND:
				return "res://assets/sprites/ui/skills/skill_evo_myth_five.png"
			CardData.AscendedForm.MYTH_FOUR_FLUSH:
				return "res://assets/sprites/ui/skills/skill_evo_myth_four_flush.png"
			CardData.AscendedForm.MYTH_FLUSH_HOUSE:
				return "res://assets/sprites/ui/skills/skill_evo_myth_flush_house.png"
			CardData.AscendedForm.MYTH_FIVE_FLUSH:
				return "res://assets/sprites/ui/skills/skill_evo_myth_apex.png"
			CardData.AscendedForm.IMPOSSIBLE_CELESTIAL:
				return "res://assets/sprites/ui/skills/skill_evo_imp_six_kind.png"
			CardData.AscendedForm.IMPOSSIBLE_DIVINE:
				return "res://assets/sprites/ui/skills/skill_evo_imp_octet_flush.png"
	if data.is_joker:
		return "res://assets/sprites/ui/skills/skill_moon_joker.png" if data.is_moon_joker() else "res://assets/sprites/ui/skills/skill_sun_joker.png"
	match data.suit:
		CardData.Suit.SPADE: return "res://assets/sprites/ui/skills/skill_spade.png"
		CardData.Suit.HEART: return "res://assets/sprites/ui/skills/skill_heart.png"
		CardData.Suit.CLUB: return "res://assets/sprites/ui/skills/skill_club.png"
		CardData.Suit.DIAMOND: return "res://assets/sprites/ui/skills/skill_diamond.png"
	return "res://assets/sprites/ui/skills/skill_spade.png"
var _level_label: Label
var _hp_bar: PixelHealthBar
var _shadow_poly: Polygon2D
var _foot_ground_offset: Vector2 = Vector2(0.0, 14.0)
var _measured_head_y: float = -28.0
var _shadow_base_rx: float = 13.0
static var _unit_foot_cache: Dictionary = {}
var _wave_signals_bound: bool = false
var _action_anim: String = ""
var _action_anim_timer: float = 0.0
var _attack_strike_delay: float = 0.24
var _attack_duration: float = 0.45
var _attack_hit_tween: Tween

var card_data: CardData
var slot_index: int = 0
var max_hp: float = 100.0
var hp: float = 100.0
var move_speed: float = 95.0
var attack_damage: float = 18.0
var attack_range: float = 70.0
var hive_link_active: bool = false

enum CombatStance { ATTACK, DEFENSE, STAY }
const ORDER_MOVE_DURATION: float = 2.6
const STAY_TRIGGER_RADIUS: float = 84.0
const STAY_BREAK_ALLY_RADIUS: float = 165.0

var _base_move_speed: float = 95.0
var _base_attack_wait: float = 0.8
var _base_lifesteal: float = 0.0
var _base_skill_max_cooldown: float = 6.0
var _base_skill_stamina_cost: float = 25.0
var _perm_damage_reduction: float = 0.0
var _perm_reflect_ratio: float = 0.0
var _execute_bonus: float = 0.0
var _skill_power_mult: float = 1.0
var stance: CombatStance = CombatStance.ATTACK
var base_stance: CombatStance = CombatStance.ATTACK
var _stay_anchor: Vector2 = Vector2.ZERO
var _stay_anchor_set: bool = false
var has_order_point: bool = false
var order_target_pos: Vector2 = Vector2.ZERO
var _order_move_timer: float = 0.0
var _order_gate_id: String = ""
var is_tactical_selected: bool = false
var _damage_reduction: float = 0.0
var _dr_timer: float = 0.0
var _reflect_ratio: float = 0.0
var _reflect_timer: float = 0.0
var _lifesteal_ratio: float = 0.0
var _frenzy_timer: float = 0.0
var _shield_hp: float = 0.0
var _shield_timer: float = 0.0
var _persistent_shield_hp: float = 0.0
var _wave_relic_atk_bonus: float = 0.0
var _invuln_timer: float = 0.0
var _relic_aspect_active: bool = false
var _relic_bell_active: bool = false
var _relic_heal_mult: float = 1.0
var _relic_stamina_mult: float = 1.0
var _relic_armor_pierce: bool = false
var _relic_base_dr: float = 0.0
var _relic_base_range: float = 70.0
var _relic_base_hp: float = 100.0
var _relic_base_atk: float = 18.0
var _relic_base_spd: float = 95.0
var _relic_base_wait: float = 0.8
var _relic_base_skill_mult: float = 1.0

# Action inputs set by UnitAIController2D (or heuristic fallback)
var desired_move_dir: Vector2 = Vector2.ZERO
var dash_cooldown: float = 0.0
var skill_cooldown: float = 0.0
var skill_max_cooldown: float = 6.0

var is_dead: bool = false
var is_training_unit: bool = false
var stationed_on_tower: bool = false
var _attack_ready: bool = false
var _skill_pending: bool = false
var _skill_pending_card: CardData = null
var _respawn_timer: float = 0.0
const TRAINING_RESPAWN_DELAY: float = 2.0

signal unit_clicked(slot_index: int)

const DASH_STAMINA_COST := 15.0
var skill_stamina_cost: float = 35.0

var _dash_tween: Tween
var _wing_wind_timer: float = 0.0
var _idle_hysteresis: float = 0.0
var _defense_back_dir: Vector2 = Vector2(-1.0, 0.0)
var _defense_repositioning: bool = false
var _prop_slide_sign: float = 1.0
var _prop_unstick_timer: float = 0.0
var _prop_unstick_dir: Vector2 = Vector2.ZERO
var _prop_stall_time: float = 0.0
var _skill_tweens: Array[Tween] = []
var _cached_board: Node = null
var _cached_map_node: Node = null
var _cached_castle_node: Node = null
var _cached_tower_node: Node = null
var _cached_fountain_node: Node = null
var _last_order_draw_pos: Vector2 = Vector2.INF
var _cached_nearest_enemy: Node2D = null
var _cached_nearest_enemy_frame: int = -1
var _cached_obstacles: Array = []
var _cached_obstacles_frame: int = -100
var _nav_cached_dir: Vector2 = Vector2.ZERO
var _nav_cached_time: float = -10.0
var _nav_cached_goal: Vector2 = Vector2.ZERO
var _order_kill_resumed: bool = false

var ring_state: String = "normal" # "normal", "hand", "fusion", "off"
var _rank_badge: PanelContainer
var _combat_arrow: Sprite2D = null
var _arrow_base_y: float = -22.0

var is_hovered: bool = false
var _show_badge: bool = true

const COMBAT_ARROW_TEX := preload("res://assets/sprites/ui/unit_combat_arrow.png")

const BADGE_SUIT_TEXTURES := {
	CardData.Suit.SPADE: preload("res://assets/sprites/ui/cards/Spade.png"),
	CardData.Suit.HEART: preload("res://assets/sprites/ui/cards/Heart.png"),
	CardData.Suit.CLUB: preload("res://assets/sprites/ui/cards/Club.png"),
	CardData.Suit.DIAMOND: preload("res://assets/sprites/ui/cards/Diamond.png"),
}
const JOKER_SYM_PATH := "res://assets/sprites/ui/cards/jokerSym.png"
const STAR_SYM_PATH := "res://assets/sprites/ui/cards/star.png"
const ROYAL_LABEL_TEX := preload("res://assets/sprites/ui/royal_unit_label.png")
const FONT_ROYAL := preload("res://assets/fonts/Silkscreen.ttf")

func _sync_combat_arrow_color() -> void:
	if _combat_arrow == null or not is_instance_valid(_combat_arrow):
		return
	var col := Color(1.0, 0.56, 0.12) if stance == CombatStance.STAY else Color.WHITE
	_combat_arrow.modulate = Color(col.r, col.g, col.b, _combat_arrow.modulate.a)


func _steer_with_nav(goal: Vector2) -> Vector2:
	var raw := goal - global_position
	if raw.length_squared() <= 9.0:
		return Vector2.ZERO
	var direct := raw.normalized()
	if not is_inside_tree():
		return direct
	if _cached_map_node == null or not is_instance_valid(_cached_map_node):
		_cached_map_node = get_tree().get_first_node_in_group("arena_map")
	if _cached_map_node == null or not _cached_map_node.has_method("find_nav_direction"):
		return direct
	var now_s := Time.get_ticks_msec() * 0.001
	if (now_s - _nav_cached_time) >= 0.18 or _nav_cached_goal.distance_squared_to(goal) > 2304.0 or _nav_cached_dir == Vector2.ZERO:
		_nav_cached_dir = _cached_map_node.call("find_nav_direction", global_position, goal)
		_nav_cached_time = now_s
		_nav_cached_goal = goal
	return _nav_cached_dir if _nav_cached_dir.length_squared() > 0.01 else direct


func _push_outside_props(pos: Vector2, extra_pad: float = 14.0) -> Vector2:
	var out := pos
	if _cached_map_node == null or not is_instance_valid(_cached_map_node):
		_cached_map_node = get_tree().get_first_node_in_group("arena_map")
	var obs_list: Array = []
	if _cached_map_node != null and _cached_map_node.has_method("get_cached_obstacles"):
		obs_list = _cached_map_node.call("get_cached_obstacles")
	else:
		var cur_frame := Engine.get_physics_frames()
		if _cached_obstacles_frame < 0 or (cur_frame - _cached_obstacles_frame) >= 30:
			_cached_obstacles_frame = cur_frame
			_cached_obstacles = get_tree().get_nodes_in_group("map_obstacles")
		obs_list = _cached_obstacles
	for obs in obs_list:
		var obs_pos := Vector2.ZERO
		var base_r := 10.0
		if obs is Dictionary:
			obs_pos = obs["pos"]
			base_r = float(obs["radius"])
		elif obs is Node2D and is_instance_valid(obs):
			obs_pos = (obs as Node2D).global_position
			base_r = float((obs as Node).get_meta("obstacle_radius", 10.0))
		else:
			continue
		var min_r := base_r + extra_pad
		var diff := out - obs_pos
		if absf(diff.x) > min_r or absf(diff.y) > min_r:
			continue
		var d2 := diff.length_squared()
		if d2 < min_r * min_r:
			var d := sqrt(d2)
			var push_dir := diff / d if d > 0.01 else Vector2.RIGHT
			out = obs_pos + push_dir * min_r
	return out


func _push_outside_obstacles(pos: Vector2, allow_tower: bool = false) -> Vector2:
	var clamped := pos
	if not allow_tower and is_inside_tree():
		if _cached_map_node == null or not is_instance_valid(_cached_map_node):
			_cached_map_node = get_tree().get_first_node_in_group("arena_map")
		var map_node := _cached_map_node
		var is_castle := map_node != null and map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map())
		if not is_castle:
			if _cached_tower_node == null or not is_instance_valid(_cached_tower_node):
				_cached_tower_node = get_tree().get_first_node_in_group("tower")
			if _cached_tower_node != null and is_instance_valid(_cached_tower_node) and _cached_tower_node.has_method("push_outside_tower"):
				clamped = _cached_tower_node.push_outside_tower(clamped, 10.0)
			if _cached_fountain_node == null or not is_instance_valid(_cached_fountain_node):
				_cached_fountain_node = get_tree().get_first_node_in_group("heart_fountain")
			if _cached_fountain_node != null and is_instance_valid(_cached_fountain_node) and _cached_fountain_node.has_method("push_outside_fountain"):
				clamped = _cached_fountain_node.push_outside_fountain(clamped, 4.0)
		if _cached_castle_node == null or not is_instance_valid(_cached_castle_node):
			_cached_castle_node = get_tree().get_first_node_in_group("royal_castle")
		if _cached_castle_node != null and is_instance_valid(_cached_castle_node) and _cached_castle_node.has_method("push_outside_castle"):
			clamped = _cached_castle_node.push_outside_castle(clamped, 8.0)
		if map_node != null and map_node.has_method("push_outside_moat"):
			clamped = map_node.push_outside_moat(clamped, 10.0)
		clamped = _push_outside_props(clamped, 13.0)
	return clamped


func _get_map_bounds() -> Rect2:
	var b := Rect2(72.0, 56.0, 816.0, 396.0)
	if is_inside_tree():
		if _cached_map_node == null or not is_instance_valid(_cached_map_node):
			_cached_map_node = get_tree().get_first_node_in_group("arena_map")
		var map_node := _cached_map_node
		if map_node != null:
			if map_node.has_method("get_playable_unit_bounds"):
				b = map_node.get_playable_unit_bounds()
			elif map_node.has_method("is_castle_siege_map") and bool(map_node.is_castle_siege_map()) and map_node.has_method("get_world_bounds"):
				var wb: Rect2 = map_node.get_world_bounds()
				b = Rect2(wb.position + Vector2(24.0, 24.0), wb.size - Vector2(48.0, 48.0))
	return b


func _clamp_to_full_map(pos: Vector2, allow_tower: bool = false) -> Vector2:
	var wb := _get_map_bounds()
	var min_b := wb.position
	var max_b := wb.end
	var clamped := Vector2(clampf(pos.x, min_b.x, max_b.x), clampf(pos.y, min_b.y, max_b.y))
	clamped = _push_outside_obstacles(clamped, allow_tower)
	return Vector2(clampf(clamped.x, min_b.x, max_b.x), clampf(clamped.y, min_b.y, max_b.y))


func _is_on_own_gate_path(pos: Vector2, max_dist: float = 92.0) -> bool:
	if is_training_unit or not is_inside_tree():
		return false
	if _cached_map_node == null or not is_instance_valid(_cached_map_node):
		_cached_map_node = get_tree().get_first_node_in_group("arena_map")
	var map_node := _cached_map_node
	if map_node == null or not map_node.has_method("is_point_on_gate_path"):
		return false
	if assigned_gate_id == "sw_gate" and pos.x > 1195.0:
		return false
	if assigned_gate_id == "se_gate" and pos.x < 1205.0:
		return false
	return bool(map_node.call("is_point_on_gate_path", pos, assigned_gate_id, max_dist))


func _clamp_to_arena(pos: Vector2, allow_tower: bool = false) -> Vector2:
	# Non-training units are bounded strictly to the full playable map size (plus obstacle/moat avoidance).
	if not is_training_unit:
		return _clamp_to_full_map(pos, allow_tower)
	var wb := _get_map_bounds()
	var min_x := maxf(arena_min.x, wb.position.x)
	var max_x := minf(arena_max.x, wb.end.x)
	var min_y := maxf(arena_min.y, wb.position.y)
	var max_y := minf(arena_max.y, wb.end.y)
	var clamped := Vector2(
		clampf(pos.x, min_x, maxf(min_x, max_x)),
		clampf(pos.y, min_y, maxf(min_y, max_y))
	)
	clamped = _push_outside_obstacles(clamped, allow_tower)
	return Vector2(
		clampf(clamped.x, min_x, maxf(min_x, max_x)),
		clampf(clamped.y, min_y, maxf(min_y, max_y))
	)


func get_gate_idle_flip_h() -> bool:
	return assigned_gate_id == "sw_gate"


func set_assigned_gate(gate_id: String, s_min: Vector2, s_max: Vector2) -> void:
	assigned_gate_id = gate_id
	arena_min = s_min
	arena_max = s_max
	if desired_move_dir.length_squared() < 0.01 and _action_anim == "":
		_set_visual_flip_h(get_gate_idle_flip_h())

func set_tower_stationed(stationed: bool, perch_pos: Vector2 = Vector2.ZERO) -> void:
	stationed_on_tower = stationed
	var col_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if stationed:
		collision_mask = 0
		if col_shape != null:
			col_shape.set_deferred("disabled", true)
		z_index = 20
		if perch_pos != Vector2.ZERO:
			snap_to_pedestal(perch_pos)
	else:
		collision_mask = 9
		if col_shape != null:
			col_shape.set_deferred("disabled", false)
		z_index = 0

func _track_skill_tween(tw: Tween) -> Tween:
	tw.bind_node(self)
	_skill_tweens.append(tw)
	return tw

func get_visual_interaction_rect() -> Rect2:
	return Rect2(global_position + Vector2(-24.0, -48.0), Vector2(48.0, 58.0))

func is_point_in_interaction(world_pos: Vector2) -> bool:
	return get_visual_interaction_rect().has_point(world_pos)

func _setup_interaction_area() -> void:
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.input_pickable = true
	area.monitoring = false
	area.monitorable = false
	area.collision_layer = 0
	area.collision_mask = 0
	var col := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 24.0
	cap.height = 56.0
	col.shape = cap
	col.position = Vector2(0.0, -18.0)
	area.add_child(col)
	area.mouse_entered.connect(func():
		is_hovered = true
		_update_fusion_visuals()
	)
	area.mouse_exited.connect(func():
		is_hovered = false
		_update_fusion_visuals()
	)
	add_child(area)

func _ready() -> void:
	add_to_group("player_units")
	_prop_slide_sign = 1.0 if (get_instance_id() % 2 == 0) else -1.0
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	input_pickable = false
	_setup_interaction_area()
	_setup_ground_shadow()
	_setup_health_bar()


func _setup_ground_shadow() -> void:
	if _shadow_poly != null and is_instance_valid(_shadow_poly):
		return
	_shadow_poly = Polygon2D.new()
	_rebuild_shadow_shape(13.0)
	_shadow_poly.position = _foot_ground_offset
	_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.44)
	_shadow_poly.z_index = -1
	add_child(_shadow_poly)


func _rebuild_shadow_shape(rx: float) -> void:
	if _shadow_poly == null:
		return
	_shadow_base_rx = rx
	var ry := rx * 0.44
	var pts := PackedVector2Array()
	for i in range(18):
		var a := (TAU / 18.0) * i
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	_shadow_poly.polygon = pts


static func _measure_unit_foot_metrics(cache_key: String, sf: SpriteFrames, fallback_tex: Texture2D, sprite_offset: Vector2, is_flyer: bool = false) -> Dictionary:
	if _unit_foot_cache.has(cache_key):
		return _unit_foot_cache[cache_key]
	var tex_samples: Array[Texture2D] = []
	if sf != null and sf.has_animation("idle"):
		var cnt := sf.get_frame_count("idle")
		for fi in range(mini(cnt, 9)):
			var ft := sf.get_frame_texture("idle", fi)
			if ft != null:
				tex_samples.append(ft)
	if tex_samples.is_empty() and fallback_tex != null:
		tex_samples.append(fallback_tex)
	if tex_samples.is_empty():
		return { "foot_cx": 0.0, "foot_y": 14.0, "head_y": -28.0, "span": 26.0 }
	var sheet_img_cache: Dictionary = {}
	var max_bottom := -1
	var min_top := 99999
	var fw_ref := 64
	var fh_ref := 64
	var sum_x := 0.0
	var count_x := 0
	var sum_span := 0.0
	var span_frames := 0
	for ft in tex_samples:
		var atlas := ft as AtlasTexture
		var base_tex: Texture2D = atlas.atlas if atlas != null else ft
		var region := Rect2i(atlas.region) if atlas != null else Rect2i(0, 0, base_tex.get_width(), base_tex.get_height())
		if base_tex == null:
			continue
		var rid := base_tex.get_rid()
		var img: Image = sheet_img_cache.get(rid, null)
		if img == null:
			img = base_tex.get_image()
			if img == null:
				continue
			if img.is_compressed():
				img.decompress()
			sheet_img_cache[rid] = img
		var fw := clampi(region.size.x, 1, img.get_width() - region.position.x)
		var fh := clampi(region.size.y, 1, img.get_height() - region.position.y)
		fw_ref = fw
		fh_ref = fh
		var ox := region.position.x
		var oy := region.position.y
		var frame_bot := -1
		for y in range(fh - 1, -1, -1):
			var row_has := false
			for x in range(fw):
				if img.get_pixel(ox + x, oy + y).a > 0.12:
					row_has = true
					break
			if row_has:
				frame_bot = y
				break
		if frame_bot < 0:
			continue
		max_bottom = maxi(max_bottom, frame_bot + 1)
		for y in range(frame_bot + 1):
			var top_has := false
			for x in range(fw):
				if img.get_pixel(ox + x, oy + y).a > 0.12:
					top_has = true
					break
			if top_has:
				min_top = mini(min_top, y)
				break
		var f_min_x := fw
		var f_max_x := -1
		# Flying sprites have dangling tails at the bottom; use full-body centroid for horizontal alignment.
		var start_y := 0 if is_flyer else maxi(0, frame_bot - 5)
		for y in range(start_y, frame_bot + 1):
			for x in range(fw):
				if img.get_pixel(ox + x, oy + y).a > 0.12:
					sum_x += float(x)
					count_x += 1
					if y >= maxi(0, frame_bot - 8):
						f_min_x = mini(f_min_x, x)
						f_max_x = maxi(f_max_x, x)
		if f_max_x >= f_min_x:
			sum_span += float(f_max_x - f_min_x + 1)
			span_frames += 1
	var foot_y := (float(max_bottom) - float(fh_ref) * 0.5 + sprite_offset.y) if max_bottom >= 0 else 14.0
	var head_y := (float(min_top) - float(fh_ref) * 0.5 + sprite_offset.y) if min_top < fh_ref else -28.0
	var raw_cx := ((sum_x / float(count_x)) - float(fw_ref) * 0.5) if count_x > 0 else 0.0
	var foot_cx := clampf(raw_cx, -3.5, 3.5) if is_flyer else clampf(raw_cx, -6.0, 6.0)
	var span := (sum_span / float(span_frames)) if span_frames > 0 else 26.0
	var res := { "foot_cx": foot_cx, "foot_y": foot_y, "head_y": head_y, "span": span }
	_unit_foot_cache[cache_key] = res
	return res


func _get_signed_foot_center() -> Vector2:
	var flipped := _is_visually_flipped()
	return Vector2(-_foot_ground_offset.x if flipped else _foot_ground_offset.x, _foot_ground_offset.y)


func _is_visually_flipped() -> bool:
	if anim_sprite != null and is_instance_valid(anim_sprite) and anim_sprite.visible:
		return anim_sprite.flip_h
	if sprite != null and is_instance_valid(sprite):
		return sprite.flip_h
	return false


func _sync_shadow_position(sway_x: float = 0.0) -> void:
	if _shadow_poly == null or not is_instance_valid(_shadow_poly):
		return
	var foot := _get_signed_foot_center()
	_shadow_poly.position = Vector2(foot.x + sway_x, foot.y)
	
func _build_sheet_frames(sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float = 12.0) -> SpriteFrames:
	var sf := SpriteFrames.new()
	_add_sheet_animation(sf, "idle", sheet, hframes, vframes, frame_count, fps, true)
	return sf


func _add_sheet_animation(sf: SpriteFrames, anim_name: String, sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float, should_loop: bool) -> void:
	_add_sheet_animation_to(sf, anim_name, sheet, hframes, vframes, frame_count, fps, should_loop)


static func _add_sheet_animation_to(sf: SpriteFrames, anim_name: String, sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float, should_loop: bool) -> void:
	if sheet == null:
		return
	if not sf.has_animation(anim_name):
		sf.add_animation(anim_name)
	else:
		sf.clear(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, should_loop)

	var frame_w := int(sheet.get_width() / hframes)
	var frame_h := int(sheet.get_height() / vframes)

	for i in range(frame_count):
		var col := i % hframes
		var row := int(i / hframes)
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
		sf.add_frame(anim_name, atlas)

func set_badge_visible(show: bool, duration: float = 0.25) -> void:
	_show_badge = show
	if _combat_arrow != null and is_instance_valid(_combat_arrow):
		_combat_arrow.visible = (not show) and not is_training_unit
		_combat_arrow.modulate.a = 1.0
		_sync_combat_arrow_color()
	if _rank_badge == null or card_data == null:
		return

	if _badge_tween and _badge_tween.is_valid():
		_badge_tween.kill()

	_badge_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if show:
		_rank_badge.visible = true
		_badge_tween.tween_property(_rank_badge, "modulate:a", 1.0, duration)
	else:
		_badge_tween.tween_property(_rank_badge, "modulate:a", 0.0, duration)
		_badge_tween.tween_callback(func():
			if is_instance_valid(_rank_badge) and not _show_badge:
				_rank_badge.visible = false
		)

func _setup_rank_badge() -> void:
	if _rank_badge == null:
		_rank_badge = PanelContainer.new()
		_rank_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rank_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_rank_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_rank_badge.z_index = 5

		var row := HBoxContainer.new()
		row.name = "Row"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 3)
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_rank_badge.add_child(row)

		add_child(_rank_badge)

	# Ornate crimson-navy & gold filigree royal banner frame (tinted slightly per star tier)
	var box_style := StyleBoxTexture.new()
	box_style.texture = ROYAL_LABEL_TEX
	box_style.texture_margin_left = 14.0
	box_style.texture_margin_right = 14.0
	box_style.texture_margin_top = 6.0
	box_style.texture_margin_bottom = 6.0
	box_style.content_margin_left = 9.0
	box_style.content_margin_right = 9.0
	box_style.content_margin_top = 5.0
	box_style.content_margin_bottom = 5.0
	box_style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	box_style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	if card_data != null and card_data.exclude_from_fusion:
		box_style.modulate_color = Color(0.75, 0.75, 0.82, 0.92)
	elif card_data != null and card_data.evolution_tier >= 4:
		box_style.modulate_color = Color(1.14, 1.06, 0.90, 1.0)
	elif card_data != null and card_data.evolution_tier >= 2:
		box_style.modulate_color = Color(1.05, 1.03, 0.98, 1.0)
	else:
		box_style.modulate_color = Color.WHITE
	_rank_badge.add_theme_stylebox_override("panel", box_style)

	var hbox := _rank_badge.get_node("Row") as HBoxContainer
	# remove_child() BEFORE queue_free() so old nodes don't inflate minimum width!
	for child in hbox.get_children():
		hbox.remove_child(child)
		child.queue_free()

	if card_data == null:
		_rank_badge.visible = false
		return

	var is_red := (card_data.suit == CardData.Suit.HEART or card_data.suit == CardData.Suit.DIAMOND)
	var text_col := Color(1.0, 0.90, 0.38) if card_data.is_joker else (Color(1.0, 0.86, 0.86) if is_red else Color(1.0, 1.0, 1.0))
	var outline_col := Color(0.05, 0.03, 0.08, 1.0)

	# 1. Rank label (Normal cards use rank text; Jokers use the PixelLab Joker icon directly!)
	if not card_data.is_joker:
		var rank_lbl := Label.new()
		rank_lbl.text = card_data.get_rank_label()
		rank_lbl.add_theme_font_override("font", FONT_ROYAL)
		rank_lbl.add_theme_font_size_override("font_size", 9)
		rank_lbl.add_theme_color_override("font_color", text_col)
		rank_lbl.add_theme_color_override("font_outline_color", outline_col)
		rank_lbl.add_theme_constant_override("outline_size", 2)
		rank_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(rank_lbl)

	# 2. Suit or Joker icon seated inside a cream-gold royal seal medallion for contrast
	var sym_tex: Texture2D = null
	if card_data.is_joker:
		if ResourceLoader.exists(JOKER_SYM_PATH):
			sym_tex = load(JOKER_SYM_PATH) as Texture2D
	else:
		sym_tex = BADGE_SUIT_TEXTURES.get(card_data.suit)

	if sym_tex != null:
		var seal := PanelContainer.new()
		seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var seal_sb := StyleBoxFlat.new()
		seal_sb.bg_color = Color(0.97, 0.92, 0.80, 0.96)
		seal_sb.border_color = Color(0.84, 0.65, 0.24, 0.95)
		seal_sb.set_border_width_all(1)
		seal_sb.set_corner_radius_all(5)
		seal_sb.set_content_margin_all(1)
		seal.add_theme_stylebox_override("panel", seal_sb)

		var sym_icon := TextureRect.new()
		sym_icon.texture = sym_tex
		var icon_sz := Vector2(11.0, 11.0) if card_data.is_joker else Vector2(8.0, 8.0)
		sym_icon.custom_minimum_size = icon_sz
		sym_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sym_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sym_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sym_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sym_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sym_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seal.add_child(sym_icon)
		hbox.add_child(seal)

	# 3. PixelLab golden Star icon + tier number (when evolution_tier > 1)
	if card_data.evolution_tier > 1:
		if ResourceLoader.exists(STAR_SYM_PATH):
			var star_icon := TextureRect.new()
			star_icon.texture = load(STAR_SYM_PATH) as Texture2D
			star_icon.custom_minimum_size = Vector2(10.0, 10.0)
			star_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			star_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			star_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			star_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			star_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hbox.add_child(star_icon)

		var tier_lbl := Label.new()
		tier_lbl.text = "%d" % card_data.evolution_tier
		tier_lbl.add_theme_font_override("font", FONT_ROYAL)
		tier_lbl.add_theme_font_size_override("font_size", 9)
		tier_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.38))
		tier_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.06, 1.0))
		tier_lbl.add_theme_constant_override("outline_size", 2)
		tier_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(tier_lbl)

	# 4. Locked card indicator
	if card_data.exclude_from_fusion:
		var off_lbl := Label.new()
		off_lbl.text = "LOCKED"
		off_lbl.add_theme_font_override("font", FONT_ROYAL)
		off_lbl.add_theme_font_size_override("font_size", 7)
		off_lbl.add_theme_color_override("font_color", Color(1.0, 0.42, 0.38))
		off_lbl.add_theme_color_override("font_outline_color", outline_col)
		off_lbl.add_theme_constant_override("outline_size", 2)
		off_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(off_lbl)

	# Force shrink-to-fit immediately
	hbox.reset_size()
	_rank_badge.reset_size()
	var min_s := _rank_badge.get_combined_minimum_size()
	_rank_badge.size = min_s
	_rank_badge.position.x = -min_s.x * 0.5
	_rank_badge.visible = _show_badge
	_rank_badge.modulate.a = 1.0 if _show_badge else 0.0
	if _combat_arrow == null:
		_combat_arrow = Sprite2D.new()
		_combat_arrow.texture = COMBAT_ARROW_TEX
		_combat_arrow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_combat_arrow.scale = Vector2(0.75, 0.75)
		_combat_arrow.z_index = 6
		add_child(_combat_arrow)
	_combat_arrow.visible = (not _show_badge) and not is_training_unit
	_sync_combat_arrow_color()

var _badge_tween: Tween

func _setup_health_bar() -> void:
	_hp_bar = PixelHealthBar.new()
	_hp_bar.position = Vector2(0.0, -21.0) # Sits right below Lv.X badge (-34.0) and above sprite
	add_child(_hp_bar)

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if is_inside_tree() and get_tree().get_first_node_in_group("modal_open") != null:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if board and board.is_selecting_fusion_target:
			var eligible: Array = board.current_hand_result.get("slot_indices", [])
			if slot_index in eligible:
				var hud_node := get_tree().get_first_node_in_group("combat_hud")
				if hud_node != null and hud_node.has_method("try_execute_board_fusion"):
					hud_node.call("try_execute_board_fusion", slot_index)
				else:
					board.is_selecting_fusion_target = false
					board.execute_royal_fusion(slot_index)
				get_viewport().set_input_as_handled()
			return
		if event.double_click:
			unit_clicked.emit(slot_index)

static var _sep_cache_frame: int = -1
static var _sep_cache_units: Array = []
static var _sep_cache_enemies: Array = []

func _get_separation_force(group_name: String, min_dist: float = 44.0) -> Vector2:
	var fid := Engine.get_physics_frames()
	if _sep_cache_frame != fid:
		_sep_cache_frame = fid
		_sep_cache_units = get_tree().get_nodes_in_group("player_units")
		_sep_cache_enemies = get_tree().get_nodes_in_group("enemies")
	var list: Array = _sep_cache_units if group_name == "player_units" else (_sep_cache_enemies if group_name == "enemies" else get_tree().get_nodes_in_group(group_name))
	var push := Vector2.ZERO
	var min_d2 := min_dist * min_dist
	for other in list:
		if other == self or not is_instance_valid(other):
			continue
		if other.get("is_dead") == true or other.get("stationed_on_tower") == true:
			continue
		var diff: Vector2 = global_position - other.global_position
		if absf(diff.x) > min_dist or absf(diff.y) > min_dist:
			continue
		var iso_diff := Vector2(diff.x, diff.y * 1.45)
		var d2 := iso_diff.length_squared()
		if d2 > 0.0001 and d2 < min_d2:
			var d := sqrt(d2)
			push += diff.normalized() * ((min_dist - d) / min_dist)
	return push

func _resolve_visual_hand_rank() -> int:
	if card_data == null:
		return 0
	if card_data.highest_fusion_hand > 0:
		return card_data.highest_fusion_hand
	match card_data.ascended_form:
		CardData.AscendedForm.IMPOSSIBLE_DIVINE: return 18
		CardData.AscendedForm.IMPOSSIBLE_CELESTIAL: return 15
		CardData.AscendedForm.MYTH_FIVE_FLUSH: return 13
		CardData.AscendedForm.MYTH_FLUSH_HOUSE: return 12
		CardData.AscendedForm.MYTH_FOUR_FLUSH: return 11
		CardData.AscendedForm.MYTH_FIVE_KIND: return 10
		CardData.AscendedForm.ROYAL_MONARCH: return 9
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: return 8
		CardData.AscendedForm.FOUR_KIND_CHAMPION: return 7
		CardData.AscendedForm.FULL_HOUSE_PARAGON: return 6
		CardData.AscendedForm.GREATER_FLUSH: return 5
		CardData.AscendedForm.STRAIGHT_AVATAR: return 4
	if card_data.evolution_tier >= 10: return 13
	if card_data.evolution_tier == 9: return 11
	if card_data.evolution_tier == 8: return 10
	if card_data.evolution_tier == 7: return 9
	if card_data.evolution_tier == 6: return 8
	if card_data.evolution_tier == 5: return 7
	if card_data.evolution_tier == 4: return 3
	if card_data.evolution_tier == 3: return 2
	if card_data.evolution_tier == 2: return 1
	return 0


func _update_fusion_visuals() -> void:
	if card_data == null:
		return

	var hand_rank := _resolve_visual_hand_rank()
	var show_outline := is_hovered or is_tactical_selected or hand_rank > 0 or card_data.evolution_tier > 1
	var outline_col := Color(0.25, 0.85, 1.0, 1.0)
	var outline_col_b := Color(0.88, 0.28, 1.0, 1.0)
	var outline_mode := 0

	if is_hovered or is_tactical_selected:
		outline_col = Color.WHITE
		outline_mode = 0
	elif hand_rank >= 14:
		outline_col = Color(0.32, 0.96, 1.0, 1.0)
		outline_col_b = Color(1.0, 0.88, 0.34, 1.0)
		outline_mode = 2 # Impossible Combinations — Cosmic Cyan/Gold Prismatic
	elif hand_rank == 13 or card_data.ascended_form == CardData.AscendedForm.MYTH_FIVE_FLUSH:
		outline_col = Color(1.0, 0.32, 0.62, 1.0)
		outline_col_b = Color(1.0, 0.92, 0.34, 1.0)
		outline_mode = 2 # Myth: 5 of a Kind Flush — Cosmic Prismatic Rainbow
	elif hand_rank == 12 or card_data.ascended_form == CardData.AscendedForm.MYTH_FLUSH_HOUSE:
		outline_col = Color(1.0, 0.18, 0.32, 1.0)
		outline_col_b = Color(1.0, 0.88, 0.24, 1.0)
		outline_mode = 1 # Myth: Flush House — Crimson & Solar Gold
	elif hand_rank == 11 or card_data.ascended_form == CardData.AscendedForm.MYTH_FOUR_FLUSH:
		outline_col = Color(1.0, 0.22, 0.84, 1.0)
		outline_col_b = Color(0.46, 0.28, 1.0, 1.0)
		outline_mode = 1 # Myth: 4 of a Kind Flush — Astral Magenta & Violet
	elif hand_rank == 10 or card_data.ascended_form == CardData.AscendedForm.MYTH_FIVE_KIND:
		outline_col = Color(0.18, 0.96, 1.0, 1.0)
		outline_col_b = Color(1.0, 0.86, 0.28, 1.0)
		outline_mode = 1 # Myth: 5 of a Kind — Celestial Frost & Gold
	elif hand_rank == 9 or card_data.ascended_form == CardData.AscendedForm.ROYAL_MONARCH:
		outline_col = Color(1.0, 0.3, 0.4, 1.0)
		outline_mode = 2 # Animated moving rainbow for Royal Monarch
	elif hand_rank == 8 or card_data.ascended_form == CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
		outline_col = Color(0.22, 0.92, 1.0, 1.0)
		outline_col_b = Color(0.88, 0.28, 1.0, 1.0)
		outline_mode = 1 # Two-color animated gradient for Sovereign
	elif hand_rank == 7 or card_data.ascended_form == CardData.AscendedForm.FOUR_KIND_CHAMPION:
		outline_col = Color(1.0, 0.48, 0.14, 1.0) # Four of a Kind Champion: Flame Orange
	elif hand_rank == 6:
		outline_col = Color(1.0, 0.26, 0.56, 1.0) # Paragon: Crimson Rose
	elif hand_rank == 5:
		outline_col = Color(0.76, 0.34, 1.0, 1.0) # Greater: Vivid Violet
	elif hand_rank == 4 or hand_rank == 2:
		outline_col = Color(1.0, 0.82, 0.2, 1.0) # Straight / Two Pair: Radiant Gold
	elif hand_rank == 3:
		outline_col = Color(0.28, 0.94, 0.56, 1.0) # Three of a Kind: Emerald
	elif hand_rank == 1 or card_data.evolution_tier == 2:
		outline_col = Color(0.25, 0.85, 1.0, 1.0) # Pair: Cyan

	for target_node in [sprite, anim_sprite]:
		if target_node == null:
			continue
		var mat := target_node.material as ShaderMaterial
		if mat == null:
			mat = ShaderMaterial.new()
			mat.shader = FUSION_OUTLINE_SHADER
			target_node.material = mat
		mat.set_shader_parameter("outline_width", 1.0 if show_outline else 0.0)
		if show_outline:
			mat.set_shader_parameter("outline_color", outline_col)
			mat.set_shader_parameter("outline_color_b", outline_col_b)
			mat.set_shader_parameter("outline_mode", outline_mode)
		


func setup_from_card(data: CardData, assigned_slot: int) -> void:
	card_data = data
	slot_index = assigned_slot
	
	if sprite == null:
		sprite = $Sprite2D
	if attack_timer == null:
		attack_timer = $AttackTimer
	if ai_controller == null:
		ai_controller = get_node_or_null("AIController2D")
	
	var rank_mult := 1.0 + (data.rank - 2) * 0.06
	var tier_mult := 1.0 + (data.evolution_tier - 1) * 0.45
	
	match data.suit:
		CardData.Suit.SPADE: # Assassin (Shadow Wyvern)
			sprite.texture = tex_spade
			max_hp = 85.0 * rank_mult * tier_mult
			move_speed = 125.0
			attack_damage = 24.0 * rank_mult * tier_mult
			attack_range = 46.0
			attack_timer.wait_time = 0.55
			skill_max_cooldown = 6.0
			skill_stamina_cost = 25.0
		CardData.Suit.HEART: # Medic (Golden Phoenix)
			sprite.texture = tex_heart
			max_hp = 90.0 * rank_mult * tier_mult
			move_speed = 105.0
			attack_damage = 14.0 * rank_mult * tier_mult
			attack_range = 85.0
			attack_timer.wait_time = 0.75
			skill_max_cooldown = 7.0
			skill_stamina_cost = 30.0
		CardData.Suit.CLUB: # Bruiser (Stone Golem)
			sprite.texture = tex_club
			max_hp = 165.0 * rank_mult * tier_mult
			move_speed = 75.0
			attack_damage = 22.0 * rank_mult * tier_mult
			attack_range = 44.0
			attack_timer.wait_time = 0.9
			skill_max_cooldown = 6.0
			skill_stamina_cost = 25.0
		CardData.Suit.DIAMOND: # Marksman (Arcane Archer)
			sprite.texture = tex_diamond
			max_hp = 80.0 * rank_mult * tier_mult
			move_speed = 95.0
			attack_damage = 26.0 * rank_mult * tier_mult
			attack_range = 140.0
			attack_timer.wait_time = 0.85
			skill_max_cooldown = 5.0
			skill_stamina_cost = 25.0
			
	max_hp += data.bonus_hp
	attack_damage += data.bonus_atk
	if data.is_joker:
		max_hp = (92.0 * rank_mult * tier_mult) + data.bonus_hp
		attack_damage = (22.0 * rank_mult * tier_mult) + data.bonus_atk
		move_speed = 112.0
		attack_range = 105.0
		attack_timer.wait_time = 0.72
		skill_max_cooldown = 5.5
		skill_stamina_cost = 25.0
	_base_move_speed = move_speed
	_base_attack_wait = attack_timer.wait_time
	_base_lifesteal = 0.0
	_base_skill_max_cooldown = skill_max_cooldown
	_base_skill_stamina_cost = skill_stamina_cost
	_perm_damage_reduction = 0.0
	_perm_reflect_ratio = 0.0
	_execute_bonus = 0.0
	_skill_power_mult = 1.0
	var raw_stance := clampi(data.combat_stance, 0, 2)
	base_stance = CombatStance.DEFENSE if raw_stance == int(CombatStance.DEFENSE) else CombatStance.ATTACK
	if data.is_staying or raw_stance == int(CombatStance.STAY):
		data.combat_stance = int(base_stance)
		data.is_staying = true
		stance = CombatStance.STAY
	else:
		stance = base_stance
	_stay_anchor = global_position
	_stay_anchor_set = true
	has_order_point = data.has_order_point
	order_target_pos = data.order_target_pos
	_order_move_timer = 0.0
	_damage_reduction = 0.0
	_dr_timer = 0.0
	_reflect_ratio = 0.0
	_reflect_timer = 0.0
	_lifesteal_ratio = 0.0
	_frenzy_timer = 0.0
	_shield_hp = 0.0
	_shield_timer = 0.0
	_persistent_shield_hp = 0.0
	_wave_relic_atk_bonus = 0.0
	_invuln_timer = 0.0
	_relic_aspect_active = false
	_relic_bell_active = false
	_relic_heal_mult = 1.0
	_relic_stamina_mult = 1.0
	_relic_armor_pierce = false
	_relic_base_dr = 0.0
	_relic_base_range = attack_range
	_relic_base_hp = max_hp
	_relic_base_atk = attack_damage
	_relic_base_spd = _base_move_speed
	_relic_base_wait = _base_attack_wait
	_relic_base_skill_mult = _skill_power_mult

	sprite.modulate = Color.WHITE
	var used_custom_sprite := false

	# --- 1. JOKER & ASCENDED FORM SPRITE OVERRIDES ---
	if data.is_joker:
		var variant := "MoonJoker" if data.is_moon_joker() else "SunJoker"
		var j_form: String = CardData.get_form_portrait_prefix(data.ascended_form)
		var joker_path := ("res://assets/sprites/units/%s%s.png" % [j_form, variant]) if j_form != "" else ("res://assets/sprites/units/moonJoker.png" if data.is_moon_joker() else "res://assets/sprites/units/sunJoker.png")
		if ResourceLoader.exists(joker_path):
			sprite.texture = load(joker_path) as Texture2D
			used_custom_sprite = true
		else:
			sprite.modulate = Color(1.4, 1.25, 0.5)
	elif data.ascended_form != CardData.AscendedForm.NONE:
		var suit_name: String = {
			CardData.Suit.SPADE: "Wyvern",
			CardData.Suit.HEART: "Phoenix",
			CardData.Suit.CLUB: "Golem",
			CardData.Suit.DIAMOND: "Elf",
		}.get(data.suit, "Wyvern")
		var form_prefix: String = CardData.get_form_portrait_prefix(data.ascended_form)

		if form_prefix != "":
			var path := "res://assets/sprites/units/%s%s.png" % [form_prefix, suit_name]
			if ResourceLoader.exists(path):
				var tex := load(path) as Texture2D
				sprite.texture = _get_sheet_frame(tex, 4, 4, 0) # Frame 0 for 4x4 sheets, full image for single portraits
				used_custom_sprite = true

	# Fallback tint only if the custom sprite file isn't found yet
	if not used_custom_sprite and not data.is_joker:
		match data.ascended_form:
			CardData.AscendedForm.STRAIGHT_AVATAR:
				sprite.modulate = Color(0.85, 1.25, 1.35)
			CardData.AscendedForm.GREATER_FLUSH:
				sprite.modulate = Color(1.25, 1.15, 0.75)
			CardData.AscendedForm.FULL_HOUSE_PARAGON:
				sprite.modulate = Color(1.25, 0.85, 1.35)
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
				sprite.modulate = Color(1.45, 0.75, 1.45)
			CardData.AscendedForm.ROYAL_MONARCH:
				sprite.modulate = Color(1.6, 1.35, 0.5)
	
	# --- 2. IDLE ANIMATION SHEETS (base suits, jokers, and ascended forms) ---
	sprite.scale = Vector2.ONE
	var idle_frames: SpriteFrames = _resolve_idle_frames(data)

	if idle_frames != null:
		if anim_sprite == null:
			anim_sprite = AnimatedSprite2D.new()
			anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			anim_sprite.position = sprite.position
			anim_sprite.offset = sprite.offset
			anim_sprite.animation_finished.connect(_on_anim_sprite_finished)
			add_child(anim_sprite)
		anim_sprite.scale = Vector2.ONE
		_action_anim = ""
		_action_anim_timer = 0.0
		anim_sprite.sprite_frames = idle_frames
		anim_sprite.modulate = sprite.modulate
		anim_sprite.visible = true
		anim_sprite.play("idle")
		sprite.visible = false
	else:
		if anim_sprite != null:
			anim_sprite.visible = false
		sprite.visible = true

	var hp_ratio := clampf(data.spawn_hp_ratio, 0.05, 1.0)
	hp = maxf(1.0, max_hp * hp_ratio)
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)
	
	if has_meta("_summon_tw"):
		var old_stw := get_meta("_summon_tw") as Tween
		if old_stw != null and old_stw.is_valid():
			old_stw.kill()
	var frame_h := 80
	if idle_frames != null and idle_frames.has_animation("idle") and idle_frames.get_frame_count("idle") > 0:
		var ft := idle_frames.get_frame_texture("idle", 0)
		if ft != null:
			frame_h = ft.get_height()
	elif sprite.texture != null:
		frame_h = sprite.texture.get_height()
	# Normalize larger evolved sheets (88-112px+) so tier scaling never balloons units past ~1.18x base height.
	var frame_norm := clampf(80.0 / maxf(80.0, float(frame_h)), 0.72, 1.0)
	scale = Vector2.ONE * ARENA_ACTOR_SCALE * frame_norm * (1.0 + clampf(float(data.evolution_tier - 1), 0.0, 5.0) * 0.03)
	set_meta("_base_unit_scale", scale)
	var is_fly := _is_high_flyer()
	var foot_key := "%s_%s_%s_%s" % [
		str(data.suit),
		str(data.ascended_form),
		("moon" if data.is_moon_joker() else "sun") if data.is_joker else "norm",
		"fly" if is_fly else "gnd",
	]
	var foot_m := _measure_unit_foot_metrics(foot_key, idle_frames, sprite.texture, sprite.offset, is_fly)
	var measured_fy := float(foot_m.get("foot_y", 14.0))
	if is_fly:
		measured_fy = maxf(measured_fy, 13.0)
	_foot_ground_offset = Vector2(float(foot_m.get("foot_cx", 0.0)), measured_fy)
	_measured_head_y = float(foot_m.get("head_y", -28.0))
	var shadow_rx := clampf(float(foot_m.get("span", 26.0)) * 0.44, 11.5, 18.0)
	if data.suit == CardData.Suit.CLUB:
		shadow_rx = maxf(shadow_rx, 15.5)
	_rebuild_shadow_shape(shadow_rx)
	if _shadow_poly and is_instance_valid(_shadow_poly):
		if data.suit == CardData.Suit.SPADE or data.suit == CardData.Suit.HEART:
			_shadow_poly.scale = Vector2(0.92, 0.92)
			_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.36)
		elif data.suit == CardData.Suit.CLUB:
			_shadow_poly.scale = Vector2(1.12, 1.10)
			_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.48)
		else:
			_shadow_poly.scale = Vector2(0.98, 0.98)
			_shadow_poly.color = Color(0.03, 0.03, 0.06, 0.42)
		_sync_shadow_position()
	if not _wave_signals_bound:
		var board_ref := get_tree().get_first_node_in_group("board_manager")
		if board_ref and board_ref.get("wave_spawner") != null:
			var ws: Node = board_ref.get("wave_spawner") as Node
			if ws:
				if ws.has_signal("combat_phase_started"):
					ws.combat_phase_started.connect(func(_w): queue_redraw())
				if ws.has_signal("prep_phase_started"):
					ws.prep_phase_started.connect(func(_w): queue_redraw())
				_wave_signals_bound = true
	if ai_controller and ai_controller.has_method("set_suit"):
		ai_controller.set_suit(data.suit)
		var board := get_tree().get_first_node_in_group("board_manager")
		if board == null or board.get("training_mode") != true:
			if ai_controller.has_method("load_suit_policy"):
				var policy_var := "200k"
				if board != null and board.has_method("get_drl_policy_variant"):
					policy_var = str(board.call("get_drl_policy_variant"))
				ai_controller.load_suit_policy(data.suit, policy_var)
	var board_ref2 := get_tree().get_first_node_in_group("board_manager")
	if board_ref2 != null and board_ref2.get("active_run_buffs") is Dictionary:
		apply_run_buffs(board_ref2.get("active_run_buffs"))
	_update_fusion_visuals()
	_setup_rank_badge()
	_align_head_ui()
	queue_redraw()

func _resolve_idle_frames(data: CardData) -> SpriteFrames:
	var wait_t: float = attack_timer.wait_time if attack_timer else 0.75
	var cache_key := "%s_%s_%s_%d" % [
		str(data.suit),
		str(data.ascended_form),
		("moon" if data.is_moon_joker() else "sun") if data.is_joker else "norm",
		int(round(wait_t * 100.0)),
	]
	if _sprite_frames_cache.has(cache_key):
		var atk_cached_key := _get_attack_sheet_key(data)
		var sync_cached: Dictionary = _get_unit_attack_sync_meta(atk_cached_key)
		var cached_fc: int = clampi(int(sync_cached.get("count", 9)), 2, 9)
		var cached_sf: int = clampi(int(sync_cached.get("strike", 4)), 1, cached_fc - 1)
		var cached_dur: float = clampf(wait_t * 0.62, 0.26, 0.42)
		_attack_duration = cached_dur
		_attack_strike_delay = float(cached_sf) / (float(cached_fc) / cached_dur)
		return _sprite_frames_cache[cache_key]

	var sf: SpriteFrames = null
	if data.is_joker:
		var j_slug := _get_joker_slug(data)
		var j_idle_path := "res://assets/sprites/units/%s_idle_sheet.png" % j_slug
		if ResourceLoader.exists(j_idle_path):
			var j_tex := load(j_idle_path) as Texture2D
			sf = _build_horizontal_or_grid_idle(j_tex, 8.0)
		else:
			var joker_sheet: Texture2D = MOON_JOKER_IDLE_SHEET if data.is_moon_joker() else SUN_JOKER_IDLE_SHEET
			sf = _build_horizontal_or_grid_idle(joker_sheet, 8.0)
	elif data.ascended_form != CardData.AscendedForm.NONE:
		var form_prefix: String = ASCENDED_FORM_PREFIX.get(data.ascended_form, "")
		var suit_slug: String = SUIT_SHEET_SLUG.get(data.suit, "")
		if form_prefix != "" and suit_slug != "":
			var sheet_path := "res://assets/sprites/units/%s_%s_idle_sheet.png" % [form_prefix, suit_slug]
			if ResourceLoader.exists(sheet_path):
				var tex := load(sheet_path) as Texture2D
				sf = _build_horizontal_or_grid_idle(tex, 8.0)
	else:
		var base_sheet: Texture2D = BASE_IDLE_SHEETS.get(data.suit)
		if base_sheet != null:
			sf = _build_horizontal_or_grid_idle(base_sheet, 8.5)

	if sf == null:
		return null

	var move_sheet := _resolve_action_sheet(data, "move")
	if move_sheet != null:
		var move_cols := clampi(int(round(float(move_sheet.get_width()) / maxf(1.0, float(move_sheet.get_height())))), 1, 16)
		var move_fps := 14.5 if (data.suit == CardData.Suit.SPADE or data.suit == CardData.Suit.HEART) else 13.0
		_add_sheet_animation(sf, "move", move_sheet, move_cols, 1, move_cols, move_fps, true)

	var dash_sheet := _resolve_action_sheet(data, "dash")
	if dash_sheet != null:
		var dash_cols := clampi(int(round(float(dash_sheet.get_width()) / maxf(1.0, float(dash_sheet.get_height())))), 1, 16)
		var dash_fps := 26.0 if data.ascended_form != CardData.AscendedForm.NONE else 20.0
		_add_sheet_animation(sf, "dash", dash_sheet, dash_cols, 1, dash_cols, dash_fps, false)

	var attack_sheet := _resolve_action_sheet(data, "attack")
	if attack_sheet != null:
		var atk_key := _get_attack_sheet_key(data)
		var sync_meta: Dictionary = _get_unit_attack_sync_meta(atk_key)
		var atk_cols := clampi(int(round(float(attack_sheet.get_width()) / maxf(1.0, float(attack_sheet.get_height())))), 1, 16)
		var frame_count: int = clampi(int(sync_meta.get("count", atk_cols)), 2, atk_cols)
		var strike_frame: int = clampi(int(sync_meta.get("strike", 4)), 1, frame_count - 1)
		var target_dur: float = clampf(wait_t * 0.62, 0.26, 0.42)
		var atk_fps: float = float(frame_count) / target_dur
		_attack_duration = target_dur
		_attack_strike_delay = float(strike_frame) / atk_fps
		_add_sheet_animation(sf, "attack", attack_sheet, atk_cols, 1, frame_count, atk_fps, false)

	var skill_sheet := _resolve_action_sheet(data, "skill")
	if skill_sheet != null:
		var skill_cols := clampi(int(round(float(skill_sheet.get_width()) / maxf(1.0, float(skill_sheet.get_height())))), 1, 16)
		_add_sheet_animation(sf, "skill", skill_sheet, skill_cols, 1, skill_cols, 17.5, false)

	_sprite_frames_cache[cache_key] = sf
	return sf


func _get_joker_slug(data: CardData) -> String:
	var base := "moon_joker" if data.is_moon_joker() else "sun_joker"
	if data.ascended_form != CardData.AscendedForm.NONE:
		var form_prefix: String = ASCENDED_FORM_PREFIX.get(data.ascended_form, "")
		if form_prefix != "":
			return "%s_%s" % [form_prefix, base]
	return base


func _get_attack_sheet_key(data: CardData) -> String:
	if data.is_joker:
		return _get_joker_slug(data)
	var suit_slug: String = SUIT_SHEET_SLUG.get(data.suit, "wyvern")
	if data.ascended_form != CardData.AscendedForm.NONE:
		var form_prefix: String = ASCENDED_FORM_PREFIX.get(data.ascended_form, "")
		if form_prefix != "":
			var key := "%s_%s" % [form_prefix, suit_slug]
			var p := "res://assets/sprites/units/%s_attack_sheet.png" % key
			if ResourceLoader.exists(p):
				return key
	return suit_slug


static func _get_unit_attack_sync_meta(key: String) -> Dictionary:
	if _unit_attack_sync_cache.is_empty() and FileAccess.file_exists(ATTACK_SYNC_META_PATH):
		var raw := FileAccess.get_file_as_string(ATTACK_SYNC_META_PATH)
		var parsed = JSON.parse_string(raw)
		if typeof(parsed) == TYPE_DICTIONARY:
			_unit_attack_sync_cache = parsed
	return _unit_attack_sync_cache.get(key, {})


func _resolve_action_sheet(data: CardData, action_slug: String) -> Texture2D:
	if data.is_joker:
		var joker_slug := _get_joker_slug(data)
		var j_path := "res://assets/sprites/units/%s_%s_sheet.png" % [joker_slug, action_slug]
		if ResourceLoader.exists(j_path):
			return load(j_path) as Texture2D
		var fallback_action := "move" if action_slug == "dash" else "attack"
		if data.ascended_form != CardData.AscendedForm.NONE:
			# Never revert evolved Jokers (Ascended/Greater/.../Divine) back to tier-1 base Joker sprites during dash or skill.
			var j_fb := "res://assets/sprites/units/%s_%s_sheet.png" % [joker_slug, fallback_action]
			if ResourceLoader.exists(j_fb):
				return load(j_fb) as Texture2D
			var j_idle_fb := "res://assets/sprites/units/%s_idle_sheet.png" % joker_slug
			if ResourceLoader.exists(j_idle_fb):
				return load(j_idle_fb) as Texture2D
		var base_j := "moon_joker" if data.is_moon_joker() else "sun_joker"
		var j_base_path := "res://assets/sprites/units/%s_%s_sheet.png" % [base_j, action_slug]
		if ResourceLoader.exists(j_base_path):
			return load(j_base_path) as Texture2D
		var j_fb2 := "res://assets/sprites/units/%s_%s_sheet.png" % [joker_slug, fallback_action]
		if ResourceLoader.exists(j_fb2):
			return load(j_fb2) as Texture2D
		return null

	var suit_slug: String = SUIT_SHEET_SLUG.get(data.suit, "")
	if suit_slug == "":
		return null

	if data.ascended_form != CardData.AscendedForm.NONE:
		var form_prefix: String = ASCENDED_FORM_PREFIX.get(data.ascended_form, "")
		if form_prefix != "":
			var asc_path := "res://assets/sprites/units/%s_%s_%s_sheet.png" % [form_prefix, suit_slug, action_slug]
			if ResourceLoader.exists(asc_path):
				return load(asc_path) as Texture2D
			# Keep evolved unit silhouette intact during dash/skill instead of reverting to tier-1 base sprite.
			var fallback_action := "move" if action_slug == "dash" else "attack"
			var asc_fallback := "res://assets/sprites/units/%s_%s_%s_sheet.png" % [form_prefix, suit_slug, fallback_action]
			if ResourceLoader.exists(asc_fallback):
				return load(asc_fallback) as Texture2D
			var asc_idle := "res://assets/sprites/units/%s_%s_idle_sheet.png" % [form_prefix, suit_slug]
			if ResourceLoader.exists(asc_idle):
				return load(asc_idle) as Texture2D

	var base_path := "res://assets/sprites/units/%s_%s_sheet.png" % [suit_slug, action_slug]
	if ResourceLoader.exists(base_path):
		return load(base_path) as Texture2D
	return null


func _is_action_locked() -> bool:
	if _action_anim == "attack" or _action_anim == "skill":
		return true
	if anim_sprite != null and anim_sprite.is_playing():
		return anim_sprite.animation == "attack" or anim_sprite.animation == "skill"
	return false


func _play_action_anim(anim_name: String, duration_fallback: float = 0.6) -> void:
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return
	if not anim_sprite.sprite_frames.has_animation(anim_name):
		return
	if (anim_name == "attack" or anim_name == "skill") and _dash_tween and _dash_tween.is_valid():
		_dash_tween.kill()
	_action_anim = anim_name
	var clip_len := duration_fallback
	var fps: float = anim_sprite.sprite_frames.get_animation_speed(anim_name)
	var frames: int = anim_sprite.sprite_frames.get_frame_count(anim_name)
	if fps > 0.0 and frames > 0:
		clip_len = maxf(clip_len, float(frames) / fps + 0.08)
	_action_anim_timer = clip_len
	anim_sprite.stop()
	anim_sprite.frame = 0
	anim_sprite.play(anim_name)


func _on_anim_sprite_finished() -> void:
	if _action_anim == "":
		return
	var finished_action := _action_anim
	_action_anim = ""
	_action_anim_timer = 0.0
	if finished_action == "skill" and _skill_pending:
		_flush_pending_skill()
	if anim_sprite == null or anim_sprite.sprite_frames == null:
		return
	if _is_combat_active() and velocity.length() > 5.0 and anim_sprite.sprite_frames.has_animation("move"):
		anim_sprite.play("move")
	elif anim_sprite.sprite_frames.has_animation("idle"):
		anim_sprite.play("idle")

func _set_visual_flip_h(flipped: bool) -> void:
	var changed := false
	if sprite and sprite.flip_h != flipped:
		sprite.flip_h = flipped
		changed = true
	if anim_sprite and anim_sprite.flip_h != flipped:
		anim_sprite.flip_h = flipped
		changed = true
	if changed:
		_sync_shadow_position()
		queue_redraw()

func _set_visual_rotation(angle: float) -> void:
	if sprite:
		sprite.rotation = angle
	if anim_sprite:
		anim_sprite.rotation = angle

func _set_visual_modulate(col: Color) -> void:
	if sprite:
		sprite.modulate = col
	if anim_sprite:
		anim_sprite.modulate = col

func _build_horizontal_or_grid_idle(tex: Texture2D, fps: float = 8.0) -> SpriteFrames:
	if tex == null:
		return null
	if tex.get_width() >= tex.get_height() * 2:
		var cols := clampi(int(round(float(tex.get_width()) / maxf(1.0, float(tex.get_height())))), 1, 16)
		return _build_sheet_frames(tex, cols, 1, cols, fps)
	return _build_sheet_frames(tex, 3, 3, 9, fps)


func _get_sheet_frame(tex: Texture2D, hframes: int = 4, vframes: int = 4, index: int = 0) -> Texture2D:
	if tex == null:
		return null
	# Single medieval unit sprites up to 128x128 return un-sliced; 4x4 sheets (256x256+) extract cell index.
	if tex.get_width() <= 128 and tex.get_height() <= 128:
		return tex
	var frame_w := int(tex.get_width() / hframes)
	var frame_h := int(tex.get_height() / vframes)
	var col := index % hframes
	var row := int(index / hframes)
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
	return atlas

func _draw() -> void:
	var foot_center := _get_signed_foot_center()
	var shown_stance := base_stance if stance == CombatStance.STAY else stance
	var is_def := (shown_stance == CombatStance.DEFENSE)
	var stance_fill := Color(0.10, 0.48, 1.0, 0.34) if is_def else Color(1.0, 0.14, 0.14, 0.32)
	var stance_rim := Color(0.20, 0.60, 1.0, 0.98) if is_def else Color(1.0, 0.18, 0.18, 0.98)
	var stance_dark := Color(0.02, 0.08, 0.32, 0.75) if is_def else Color(0.30, 0.02, 0.02, 0.75)

	if _is_combat_active() and not is_training_unit:
		if has_order_point:
			var local_order := to_local(order_target_pos)
			draw_dashed_line(foot_center + Vector2(0.0, -4.0), local_order, Color(0.35, 0.95, 1.0, 0.62), 1.5, 4.0)
			draw_circle(local_order, 4.0, Color(0.35, 0.95, 1.0, 0.88))
		draw_set_transform(foot_center, 0.0, Vector2(1.0, 0.44))
		draw_circle(Vector2.ZERO, 16.5, stance_fill)
		draw_arc(Vector2.ZERO, 17.8, 0.0, TAU, 24, stance_dark, 1.2)
		draw_arc(Vector2.ZERO, 16.5, 0.0, TAU, 24, stance_rim, 2.6)
		if is_tactical_selected:
			draw_arc(Vector2.ZERO, 21.0, 0.0, TAU, 24, Color(0.36, 1.0, 0.62, 0.95), 2.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return

	draw_set_transform(foot_center, 0.0, Vector2(1.0, 0.44)) # Perspective oval at unit feet
	if ring_state == "off":
		draw_arc(Vector2.ZERO, 16.5, 0.0, TAU, 24, Color(0.35, 0.35, 0.42, 0.45), 1.5)
	else:
		draw_circle(Vector2.ZERO, 16.5, stance_fill)
		draw_arc(Vector2.ZERO, 17.8, 0.0, TAU, 24, stance_dark, 1.2)
		draw_arc(Vector2.ZERO, 16.5, 0.0, TAU, 24, stance_rim, 2.8)
	if ring_state == "hand":
		draw_arc(Vector2.ZERO, 21.0, 0.0, TAU, 24, Color(1.0, 0.82, 0.25, 0.95), 2.0)   # Gold = part of active poker hand
	elif ring_state == "fusion":
		draw_arc(Vector2.ZERO, 21.0, 0.0, TAU, 24, Color(0.3, 1.0, 0.9, 1.0), 2.5)      # Cyan = clickable fusion target
	if is_tactical_selected:
		draw_arc(Vector2.ZERO, 21.5, 0.0, TAU, 24, Color(0.36, 1.0, 0.62, 0.95), 2.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if has_order_point:
		var local_ord := to_local(order_target_pos)
		draw_dashed_line(foot_center + Vector2(0.0, -4.0), local_ord, Color(0.35, 0.95, 1.0, 0.72), 1.5, 4.0)
		draw_circle(local_ord, 4.5, Color(0.35, 0.95, 1.0, 0.92))


func set_tactical_selected(selected: bool) -> void:
	if is_tactical_selected == selected:
		return
	is_tactical_selected = selected
	_update_fusion_visuals()
	queue_redraw()


func set_combat_stance(new_stance: CombatStance) -> void:
	if new_stance == CombatStance.STAY:
		if stance != CombatStance.STAY:
			base_stance = stance if (stance == CombatStance.ATTACK or stance == CombatStance.DEFENSE) else base_stance
		stance = CombatStance.STAY
		_stay_anchor = global_position
		_stay_anchor_set = true
		if card_data != null:
			card_data.combat_stance = int(base_stance)
			card_data.is_staying = true
	else:
		base_stance = new_stance
		if stance != CombatStance.STAY:
			stance = new_stance
		if card_data != null:
			card_data.combat_stance = int(base_stance)
	_sync_combat_arrow_color()
	queue_redraw()


func set_stay_enabled(enabled: bool) -> void:
	if enabled:
		set_combat_stance(CombatStance.STAY)
	else:
		break_stay()


func break_stay() -> void:
	if stance != CombatStance.STAY:
		if card_data != null and card_data.is_staying:
			card_data.is_staying = false
		return
	stance = base_stance
	if card_data != null:
		card_data.combat_stance = int(base_stance)
		card_data.is_staying = false
	_sync_combat_arrow_color()
	queue_redraw()


func _get_order_walk_duration(target_pos: Vector2) -> float:
	var dist := global_position.distance_to(target_pos)
	var eff_spd := maxf(45.0, move_speed * 0.85)
	return clampf(dist / eff_spd + 1.6, ORDER_MOVE_DURATION, 15.0)


func set_order_target(pos: Vector2) -> void:
	order_target_pos = _clamp_to_full_map(pos)
	has_order_point = true
	_order_kill_resumed = false
	var prev_gate := assigned_gate_id
	_order_gate_id = ""
	if is_inside_tree() and not is_training_unit:
		var board := get_tree().get_first_node_in_group("board_manager")
		if board != null and board.has_method("get_gate_for_world_pos"):
			var dest_gate: Dictionary = board.get_gate_for_world_pos(order_target_pos)
			if not dest_gate.is_empty():
				_order_gate_id = str(dest_gate.get("id", ""))
				if _order_gate_id != "":
					assigned_gate_id = _order_gate_id
					arena_min = dest_gate.get("sector_min", arena_min)
					arena_max = dest_gate.get("sector_max", arena_max)
	if (_order_gate_id != "" and _order_gate_id != prev_gate) or _find_nearest_enemy() == null:
		_order_move_timer = _get_order_walk_duration(order_target_pos)
	if card_data != null:
		card_data.has_order_point = true
		card_data.order_target_pos = order_target_pos
	queue_redraw()


func clear_order_target() -> void:
	has_order_point = false
	order_target_pos = Vector2.ZERO
	_order_move_timer = 0.0
	_order_gate_id = ""
	if stance == CombatStance.STAY:
		_stay_anchor = global_position
		_stay_anchor_set = true
	if card_data != null:
		card_data.has_order_point = false
		card_data.order_target_pos = Vector2.ZERO
	queue_redraw()


func is_post_kill_order_active() -> bool:
	return has_order_point and _order_move_timer > 0.0


func _on_unit_killed_enemy() -> void:
	if has_order_point and not _order_kill_resumed:
		_order_kill_resumed = true
		_order_move_timer = _get_order_walk_duration(order_target_pos)


func _clear_shared_order_at(reached_pos: Vector2) -> void:
	clear_order_target()
	if not is_inside_tree() or is_training_unit:
		return
	for node in get_tree().get_nodes_in_group("player_units"):
		if node is BaseUnit and node != self and is_instance_valid(node):
			var ally := node as BaseUnit
			if ally.has_order_point and ally.order_target_pos.distance_to(reached_pos) <= 28.0:
				ally.clear_order_target()


func apply_run_buffs(buffs: Dictionary) -> void:
	if buffs.is_empty():
		return
	var hp_mult: float = float(buffs.get("hp_mult", 1.0))
	var atk_mult: float = float(buffs.get("atk_mult", 1.0))
	var spd_mult: float = float(buffs.get("move_speed_mult", 1.0))
	var atk_spd_mult: float = float(buffs.get("atk_speed_mult", 1.0))
	var ls_bonus: float = float(buffs.get("lifesteal_bonus", 0.0))
	var sk_dmg: float = float(buffs.get("skill_dmg_mult", 1.0))
	var perm_dr: float = clampf(float(buffs.get("damage_reduction", 0.0)), -0.45, 0.55)
	var perm_ref: float = clampf(float(buffs.get("thorn_reflect", 0.0)), 0.0, 0.85)
	var cd_mult: float = clampf(float(buffs.get("skill_cd_mult", 1.0)), 0.45, 1.0)
	var stam_mult: float = clampf(float(buffs.get("skill_stam_mult", 1.0)), 0.50, 1.80)
	var exec_b: float = clampf(float(buffs.get("execute_bonus", 0.0)), 0.0, 1.20)
	var evo_mult: float = float(buffs.get("evo_power_mult", 1.0)) if (card_data != null and card_data.evolution_tier >= 2) else 1.0
	var base_atk_curse: float = float(buffs.get("base_tier_atk_mult", 1.0)) if (card_data != null and card_data.evolution_tier <= 1) else 1.0
	if card_data != null:
		var rank_mult := 1.0 + (card_data.rank - 2) * 0.06
		var tier_mult := 1.0 + (card_data.evolution_tier - 1) * 0.45
		var base_hp := 95.0
		var base_atk := 16.0
		var base_spd := 105.0
		var base_wait := 0.75
		if card_data.is_joker:
			base_hp = 105.0
			base_atk = 21.0
			base_spd = 115.0
			base_wait = 0.72
		else:
			match card_data.suit:
				CardData.Suit.SPADE:
					base_hp = 85.0
					base_atk = 24.0
					base_spd = 125.0
					base_wait = 0.55
				CardData.Suit.HEART:
					base_hp = 90.0
					base_atk = 14.0
					base_spd = 105.0
					base_wait = 0.75
				CardData.Suit.CLUB:
					base_hp = 165.0
					base_atk = 22.0
					base_spd = 75.0
					base_wait = 0.90
				CardData.Suit.DIAMOND:
					base_hp = 78.0
					base_atk = 21.0
					base_spd = 100.0
					base_wait = 0.78
		var prev_ratio := hp / maxf(1.0, max_hp)
		max_hp = (base_hp * rank_mult * tier_mult + card_data.bonus_hp) * hp_mult * evo_mult
		hp = clampf(max_hp * prev_ratio, 1.0, max_hp)
		attack_damage = (base_atk * rank_mult * tier_mult + card_data.bonus_atk) * atk_mult * evo_mult * base_atk_curse
		_base_move_speed = base_spd * spd_mult
		move_speed = _base_move_speed
		_base_attack_wait = maxf(0.24, base_wait / maxf(0.5, atk_spd_mult))
		if attack_timer:
			attack_timer.wait_time = _base_attack_wait
		_base_lifesteal = ls_bonus
		_lifesteal_ratio = maxf(_lifesteal_ratio, ls_bonus)
		_perm_damage_reduction = perm_dr
		_perm_reflect_ratio = perm_ref
		_execute_bonus = exec_b
		skill_max_cooldown = maxf(1.8, _base_skill_max_cooldown * cd_mult)
		skill_stamina_cost = maxf(8.0, _base_skill_stamina_cost * cd_mult * stam_mult)
		_skill_power_mult = sk_dmg
		_relic_base_hp = max_hp
		_relic_base_atk = attack_damage
		_relic_base_spd = _base_move_speed
		_relic_base_wait = _base_attack_wait
		_relic_base_skill_mult = _skill_power_mult
		if _relic_aspect_active or _relic_bell_active:
			apply_relic_class_bonuses(_relic_aspect_active, _relic_bell_active)
		if _hp_bar:
			_hp_bar.set_hp(hp, max_hp, true)

func activate_squad_awakening(hand_type: int) -> void:
	hive_link_active = true
	attack_damage *= 1.35
	hp = max_hp
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)
	if not is_training_unit:
		AudioManager.play("wave_clear", 0.0, -2.0)
	_update_fusion_visuals()

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		if is_training_unit:
			_respawn_timer -= delta
			if _respawn_timer <= 0.0:
				_respawn_training_unit()
		return
		
	if not _is_combat_active():
		velocity = Vector2.ZERO
		desired_move_dir = Vector2.ZERO
		_action_anim = ""
		_action_anim_timer = 0.0
		_skill_pending = false
		_skill_pending_card = null
		if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle") and anim_sprite.animation != "idle":
			anim_sprite.play("idle")
		_update_wyvern_flight_visual(false, Vector2.ZERO, delta)
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))
		_update_wing_wind(delta)
		return

	if stationed_on_tower:
		velocity = Vector2.ZERO
		desired_move_dir = Vector2.ZERO
		global_position = _clamp_to_arena(global_position, true)
		if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle") and anim_sprite.animation != "idle":
			anim_sprite.play("idle")
		_update_wyvern_flight_visual(false, Vector2.ZERO, delta)
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))
		_update_wing_wind(delta)
		return
	
	if _combat_arrow != null and _combat_arrow.visible:
		_combat_arrow.position.y = _arrow_base_y + sin(Time.get_ticks_msec() * 0.008) * 1.5

	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
	_tick_unit_buffs(delta)
	if _action_anim != "":
		_action_anim_timer -= delta
		if _action_anim_timer <= 0.0:
			var timed_out_action := _action_anim
			_action_anim = ""
			if timed_out_action == "skill" and _skill_pending:
				_flush_pending_skill()
		elif _action_anim == "attack" or _action_anim == "skill":
			var lock_sep := _get_separation_force("player_units", 38.0)
			if lock_sep.length() > 0.05:
				velocity = Vector2(lock_sep.x, lock_sep.y * 0.5) * 42.0
				move_and_slide()
				global_position = _clamp_to_arena(global_position)
			velocity = Vector2.ZERO
			desired_move_dir = Vector2.ZERO
			_update_wyvern_flight_visual(false, Vector2.ZERO, delta)
			_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 12.0))
			_update_wing_wind(delta)
			return
	elif anim_sprite != null and anim_sprite.is_playing() and (anim_sprite.animation == "attack" or anim_sprite.animation == "skill"):
		var lock_sep2 := _get_separation_force("player_units", 38.0)
		if lock_sep2.length() > 0.05:
			velocity = Vector2(lock_sep2.x, lock_sep2.y * 0.5) * 42.0
			move_and_slide()
			global_position = _clamp_to_arena(global_position)
		velocity = Vector2.ZERO
		desired_move_dir = Vector2.ZERO
		_update_wyvern_flight_visual(false, Vector2.ZERO, delta)
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 12.0))
		_update_wing_wind(delta)
		return
	
	if _attack_ready:
		if _try_perform_attack():
			_attack_ready = false
			if attack_timer:
				attack_timer.start()

	if ai_controller == null or ai_controller.heuristic == "human":
		_apply_fallback_tactics()
	_apply_stance_and_order_steering(delta)
	
	var ally_sep_r := 44.0 if stance == CombatStance.DEFENSE else 54.0
	var ally_sep_w := 1.05 if stance == CombatStance.DEFENSE else 1.65
	var ally_sep := _get_separation_force("player_units", ally_sep_r) * ally_sep_w
	var enemy_sep := _get_separation_force("enemies", 36.0 if stance == CombatStance.DEFENSE else 32.0) * (1.25 if stance == CombatStance.DEFENSE else 0.90)
	var prop_avoid := _get_prop_avoidance_force(desired_move_dir)
	var unstick_bias := _prop_unstick_dir * 1.25 if _prop_unstick_timer > 0.0 else Vector2.ZERO
	_prop_unstick_timer = maxf(0.0, _prop_unstick_timer - delta)
	var final_dir := (desired_move_dir + ally_sep + enemy_sep + prop_avoid + unstick_bias).limit_length(1.0)
	var iso_velocity := Vector2(final_dir.x, final_dir.y * 0.5) * move_speed
	velocity = iso_velocity
	move_and_slide()
	_update_prop_slide_recovery(delta)
	global_position = _clamp_to_arena(global_position)
	if has_order_point and global_position.distance_squared_to(_last_order_draw_pos) > 0.25:
		_last_order_draw_pos = global_position
		queue_redraw()
	
	if absf(desired_move_dir.x) > 0.24 and _action_anim == "":
		_set_visual_flip_h(desired_move_dir.x < 0.0)
	
	var speed := velocity.length()
	if speed > 8.5:
		_idle_hysteresis = 0.14
	elif speed <= 4.0:
		_idle_hysteresis = maxf(0.0, _idle_hysteresis - delta)
	var is_moving := speed > 8.5 or (_idle_hysteresis > 0.0 and speed > 2.0)
	if anim_sprite and anim_sprite.sprite_frames and _action_anim == "":
		var desired_locomotion := "move" if (is_moving and anim_sprite.sprite_frames.has_animation("move")) else "idle"
		if anim_sprite.animation != desired_locomotion or not anim_sprite.is_playing():
			anim_sprite.play(desired_locomotion)

	var has_move_clip := anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("move")
	var is_flyer := _is_high_flyer()
	if is_flyer:
		var dashing := (_action_anim == "dash") or (_dash_tween != null and _dash_tween.is_valid())
		_update_wyvern_flight_visual(is_moving or dashing, final_dir, delta)
	elif is_moving:
		var lean_amp := 0.025 if has_move_clip else 0.07
		_set_visual_rotation(sin(Time.get_ticks_msec() * 0.015) * lean_amp)
	else:
		_set_visual_rotation(lerpf(sprite.rotation, 0.0, delta * 10.0))
	_update_wing_wind(delta)


func _is_high_flyer() -> bool:
	return false


func _update_wyvern_flight_visual(is_flying: bool, move_dir: Vector2, delta: float) -> void:
	if not _is_high_flyer():
		return
	var target_offset := Vector2.ZERO
	var target_rot := 0.0
	if is_flying:
		var hover_y := -22.0 + sin(Time.get_ticks_msec() * 0.012) * 2.5
		target_offset = Vector2(clampf(move_dir.x, -1.0, 1.0) * 2.8, hover_y)
		target_rot = clampf(move_dir.x, -1.0, 1.0) * 0.14 + sin(Time.get_ticks_msec() * 0.016) * 0.03
	elif _is_combat_active() and not is_dead and not stationed_on_tower:
		target_offset = Vector2(0.0, -9.0 + sin(Time.get_ticks_msec() * 0.009) * 1.8)
	var base_pos := sprite.position if sprite != null else Vector2.ZERO
	if anim_sprite != null and is_instance_valid(anim_sprite):
		anim_sprite.position = anim_sprite.position.lerp(base_pos + target_offset, minf(1.0, delta * 12.0))
	_set_visual_rotation(lerpf(sprite.rotation if sprite != null else 0.0, target_rot, minf(1.0, delta * 12.0)))
	if _shadow_poly != null and is_instance_valid(_shadow_poly):
		var target_shadow_scale := Vector2(0.56, 0.56) if is_flying else (Vector2(0.74, 0.74) if target_offset.y < -2.0 else Vector2(0.92, 0.92))
		var target_shadow_alpha := 0.20 if is_flying else 0.34
		_shadow_poly.scale = _shadow_poly.scale.lerp(target_shadow_scale, minf(1.0, delta * 10.0))
		_shadow_poly.color.a = lerpf(_shadow_poly.color.a, target_shadow_alpha, minf(1.0, delta * 10.0))
		_sync_shadow_position(target_offset.x * 0.6)

func _is_combat_active() -> bool:
	if is_training_unit:
		return true
	if _cached_board == null or not is_instance_valid(_cached_board):
		_cached_board = get_tree().get_first_node_in_group("board_manager")
	if _cached_board and _cached_board.get("wave_spawner") != null:
		return _cached_board.wave_spawner.is_wave_active
	return true

func _try_perform_attack() -> bool:
	if is_dead or not _is_combat_active() or _is_action_locked():
		return false
	if card_data and card_data.suit == CardData.Suit.HEART:
		var injured := _find_lowest_hp_ally()
		if injured and injured != self and not injured.is_dead and injured.hp < injured.max_hp:
			_set_visual_flip_h((injured.global_position.x - global_position.x) < 0.0)
			_play_action_anim("attack", _attack_duration + 0.08)
			if _attack_hit_tween and _attack_hit_tween.is_valid():
				_attack_hit_tween.kill()
			_attack_hit_tween = create_tween()
			_attack_hit_tween.tween_interval(_attack_strike_delay)
			_attack_hit_tween.tween_callback(_apply_synced_unit_heal.bind(injured.get_instance_id()))
			return true

	var target := _find_priority_enemy()
	if target and global_position.distance_to(target.global_position) <= attack_range:
		_break_stay_with_nearby_allies()
		_set_visual_flip_h((target.global_position.x - global_position.x) < 0.0)
		_play_action_anim("attack", _attack_duration + 0.08)
		if _attack_hit_tween and _attack_hit_tween.is_valid():
			_attack_hit_tween.kill()
		_attack_hit_tween = create_tween()
		_attack_hit_tween.tween_interval(_attack_strike_delay)
		_attack_hit_tween.tween_callback(_apply_synced_unit_attack.bind(target.get_instance_id()))
		return true
	return false


func _break_stay_with_nearby_allies() -> void:
	if is_training_unit or not is_inside_tree():
		return
	if stance == CombatStance.STAY:
		break_stay()
	for node in get_tree().get_nodes_in_group("player_units"):
		if not (node is BaseUnit) or node == self:
			continue
		var ally := node as BaseUnit
		if ally.is_dead or ally.stance != CombatStance.STAY:
			continue
		if assigned_gate_id != "" and ally.assigned_gate_id != "" and ally.assigned_gate_id != assigned_gate_id:
			continue
		if global_position.distance_to(ally.global_position) <= STAY_BREAK_ALLY_RADIUS:
			ally.break_stay()


func _on_attack_timer_timeout() -> void:
	if is_dead or not _is_combat_active():
		return
	if _try_perform_attack():
		_attack_ready = false
	else:
		_attack_ready = true
		if attack_timer:
			attack_timer.stop()


func _apply_synced_unit_heal(ally_id: int) -> void:
	if is_dead or not _is_combat_active():
		return
	var injured: BaseUnit = instance_from_id(ally_id) as BaseUnit if is_instance_id_valid(ally_id) else null
	if injured == null or not is_instance_valid(injured) or injured.is_dead or injured.hp >= injured.max_hp:
		injured = _find_lowest_hp_ally()
	if injured == null or injured == self or injured.is_dead or injured.hp >= injured.max_hp:
		return
	injured.heal(attack_damage * 1.2, self)
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		board.add_squad_stamina(5.0)
	if not is_training_unit:
		AudioManager.play("hand_synergy", 0.12, -8.0)
	_flash_attack_lunge(global_position + Vector2(0.0, -5.0), Color(0.75, 1.25, 0.72))
	_spawn_healing_ember_vfx(injured)
	if ai_controller and ai_controller.has_method("reward_heal"):
		ai_controller.reward_heal()


func _apply_synced_unit_attack(target_id: int) -> void:
	if is_dead or not _is_combat_active():
		return
	var target: Node2D = instance_from_id(target_id) as Node2D if is_instance_id_valid(target_id) else null
	if target == null or not is_instance_valid(target) or global_position.distance_to(target.global_position) > attack_range + 30.0:
		target = _find_nearest_enemy()
	if target == null or not is_instance_valid(target) or global_position.distance_to(target.global_position) > attack_range + 30.0:
		return
	if not is_training_unit and card_data:
		if card_data.is_joker:
			AudioManager.play("arcane_shot", 0.10, -8.0)
		else:
			match card_data.suit:
				CardData.Suit.DIAMOND:
					AudioManager.play("bow_snap", 0.12, -6.0)
				CardData.Suit.SPADE:
					AudioManager.play("stab", 0.14, -6.0)
				CardData.Suit.CLUB:
					AudioManager.play("rock_impact", 0.14, -6.0)
				CardData.Suit.HEART:
					AudioManager.play("fire_whoosh", 0.12, -7.0)
	_flash_attack_lunge(target.global_position, Color.WHITE)
	if card_data:
		var from_p := global_position + Vector2(0.0, -14.0)
		var to_p := target.global_position + Vector2(0.0, -12.0)
		if card_data.suit == CardData.Suit.DIAMOND:
			var arrow_tint: Color = Color(1.25, 1.05, 0.55) if card_data.ascended_form != CardData.AscendedForm.NONE else Color(1.0, 1.15, 1.2)
			_spawn_projectile_vfx(ARCHER_ARROW_TEX, from_p, to_p, arrow_tint, 0.65, 1, 1, 1, 0.10)
		elif card_data.suit == CardData.Suit.HEART or card_data.is_joker:
			var orb_tint: Color = Color(0.95, 0.6, 1.35) if (card_data.is_joker and card_data.card_name.to_lower().contains("moon")) else Color(1.25, 1.05, 0.6)
			_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, from_p, to_p, orb_tint, 0.72, 3, 3, 8, 0.12)
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		board.add_squad_stamina(5.0)
		if board.has_method("on_unit_performed_attack"):
			board.on_unit_performed_attack(self)
	if target.has_method("take_damage"):
		var killed: bool = _deal_enemy_damage(target, attack_damage)
		var eff_ls := maxf(_lifesteal_ratio, _base_lifesteal)
		if eff_ls > 0.0 and not is_dead:
			heal(attack_damage * eff_ls, self)
		if killed:
			_on_unit_killed_enemy()
			if ai_controller and ai_controller.has_method("reward_kill"):
				ai_controller.reward_kill()

func _tick_unit_buffs(delta: float) -> void:
	if _dr_timer > 0.0:
		_dr_timer -= delta
		if _dr_timer <= 0.0:
			_damage_reduction = 0.0
	if _reflect_timer > 0.0:
		_reflect_timer -= delta
		if _reflect_timer <= 0.0:
			_reflect_ratio = 0.0
	if _shield_timer > 0.0:
		_shield_timer -= delta
		if _shield_timer <= 0.0:
			_shield_hp = 0.0
	if _frenzy_timer > 0.0:
		_frenzy_timer -= delta
		if _frenzy_timer <= 0.0:
			_lifesteal_ratio = _base_lifesteal
			move_speed = _base_move_speed
			if attack_timer and _base_attack_wait > 0.0:
				attack_timer.wait_time = _base_attack_wait
	if _invuln_timer > 0.0:
		_invuln_timer -= delta
		if _invuln_timer <= 0.0 and sprite != null and is_instance_valid(sprite):
			sprite.modulate = Color.WHITE


func _get_defense_backline_context(delta: float = 0.016) -> Dictionary:
	var atk_center := Vector2.ZERO
	var atk_count := 0
	var def_units: Array[BaseUnit] = []
	for node in get_tree().get_nodes_in_group("player_units"):
		if not (node is BaseUnit):
			continue
		var ally := node as BaseUnit
		if ally.is_dead or ally.stationed_on_tower:
			continue
		if not is_training_unit and assigned_gate_id != "" and ally.assigned_gate_id != "" and ally.assigned_gate_id != assigned_gate_id:
			continue
		if ally.stance == CombatStance.DEFENSE:
			def_units.append(ally)
		elif ally != self and ally.stance == CombatStance.ATTACK:
			atk_center += ally.global_position
			atk_count += 1
	var def_idx := def_units.find(self)
	if def_idx < 0:
		def_idx = 0
	var def_count := maxi(1, def_units.size())
	var gate_mid := (arena_min + arena_max) * 0.5
	if not is_training_unit and assigned_gate_id != "":
		if _cached_map_node == null or not is_instance_valid(_cached_map_node):
			_cached_map_node = get_tree().get_first_node_in_group("arena_map")
		if _cached_map_node != null and _cached_map_node.has_method("get_gate_by_id"):
			var g_cfg: Dictionary = _cached_map_node.call("get_gate_by_id", assigned_gate_id)
			if not g_cfg.is_empty():
				gate_mid = g_cfg.get("plaza_center", gate_mid)
	var frontline := (atk_center / float(atk_count)) if atk_count > 0 else gate_mid

	# Aggregate proximity-weighted threat direction and nearest enemy cluster center
	var threat_vec := Vector2.ZERO
	var enemy_center := Vector2.ZERO
	var total_weight := 0.0
	var enemy_w_sum := 0.0
	var nearest_threat: Node2D = null
	var nearest_d := INF
	var self_nearest_d := INF
	var self_nearest_enemy: Node2D = null
	for e in get_tree().get_nodes_in_group("enemies"):
		if e is Node2D and _is_enemy_visible_to_units(e):
			var en := e as Node2D
			var ds := global_position.distance_to(en.global_position)
			if ds < self_nearest_d:
				self_nearest_d = ds
				self_nearest_enemy = en
			var d := frontline.distance_to(en.global_position)
			if d < nearest_d:
				nearest_d = d
				nearest_threat = en
			if d <= 340.0:
				var w := 1.0 / maxf(40.0, d)
				var from_front: Vector2 = en.global_position - frontline
				if from_front.length_squared() > 1.0:
					threat_vec += from_front.normalized() * w
					total_weight += w
				enemy_center += en.global_position * w
				enemy_w_sum += w
	if enemy_w_sum > 0.0:
		enemy_center /= enemy_w_sum

	var desired_back := _defense_back_dir
	if total_weight > 0.0 and threat_vec.length() >= total_weight * 0.14:
		desired_back = (-threat_vec).normalized()
	elif atk_count > 0:
		var to_center := gate_mid - frontline
		if to_center.length() > 12.0:
			desired_back = to_center.normalized()

	if _defense_back_dir.length_squared() < 0.01:
		_defense_back_dir = desired_back
	else:
		_defense_back_dir = _defense_back_dir.lerp(desired_back, clampf(delta * 4.5, 0.0, 1.0)).normalized()

	return {
		"atk_count": atk_count,
		"frontline": frontline,
		"gate_mid": gate_mid,
		"threat": nearest_threat,
		"self_threat": self_nearest_enemy,
		"self_threat_dist": self_nearest_d,
		"enemy_center": enemy_center,
		"has_enemy_cluster": enemy_w_sum > 0.0,
		"back_dir": _defense_back_dir,
		"def_idx": def_idx,
		"def_count": def_count,
	}


func _get_order_steer_dir(target_pos: Vector2) -> Vector2:
	return _steer_with_nav(target_pos)


func _apply_stance_and_order_steering(delta: float) -> void:
	if has_order_point:
		var dist_ord := global_position.distance_to(order_target_pos)
		if dist_ord <= 28.0:
			_clear_shared_order_at(order_target_pos)
		elif _order_move_timer > 0.0:
			_order_move_timer -= delta
			desired_move_dir = _get_order_steer_dir(order_target_pos)
			return
		elif _find_nearest_enemy() == null:
			# Idle with an active map order: march straight to the ordered rally point.
			desired_move_dir = _get_order_steer_dir(order_target_pos)
			return

	if stance == CombatStance.STAY:
		if not _stay_anchor_set:
			_stay_anchor = global_position
			_stay_anchor_set = true
		var stay_enemy := _find_nearest_enemy()
		var enemy_close := stay_enemy != null and global_position.distance_to(stay_enemy.global_position) <= STAY_TRIGGER_RADIUS
		if not enemy_close:
			var to_hold := _stay_anchor - global_position
			desired_move_dir = _steer_with_nav(_stay_anchor) if to_hold.length() > 14.0 else Vector2.ZERO
		elif stay_enemy != null:
			var to_e := stay_enemy.global_position - global_position
			var edist := to_e.length()
			if edist > attack_range * 0.90:
				desired_move_dir = _steer_with_nav(stay_enemy.global_position)
			else:
				desired_move_dir = Vector2.ZERO
		return

	if stance == CombatStance.DEFENSE:
		var ctx := _get_defense_backline_context(delta)
		var atk_count: int = int(ctx["atk_count"])
		var frontline: Vector2 = ctx["frontline"]
		var gate_mid: Vector2 = ctx["gate_mid"]
		var threat: Node2D = ctx["threat"]
		var self_threat: Node2D = ctx["self_threat"]
		var self_threat_dist: float = float(ctx["self_threat_dist"])
		var enemy_center: Vector2 = ctx["enemy_center"]
		var has_cluster: bool = bool(ctx["has_enemy_cluster"])
		var back_dir: Vector2 = ctx["back_dir"]
		var def_idx: int = int(ctx["def_idx"])
		var def_count: int = int(ctx["def_count"])

		# Keep defensive units well behind the frontline (>54px ally separation) and spaced laterally from each other
		var perp := Vector2(-back_dir.y, back_dir.x)
		var lat_off := (float(def_idx) - float(def_count - 1) * 0.5) * 44.0
		var base_anchor := (frontline + back_dir * 86.0) if atk_count > 0 else gate_mid
		var anchor := base_anchor + perp * lat_off

		# Even if a frontline ally charges solo into the enemy pack, keep DEFENSE anchor clear of the enemy cluster
		var min_safe_enemy_r := 118.0 if (card_data != null and (card_data.suit == CardData.Suit.DIAMOND or card_data.suit == CardData.Suit.HEART)) else 98.0
		if has_cluster:
			var from_cluster := anchor - enemy_center
			var cd := from_cluster.length()
			if cd < min_safe_enemy_r:
				var push_dir := from_cluster.normalized() if cd > 1.0 else back_dir
				anchor = enemy_center + push_dir * min_safe_enemy_r + perp * (lat_off * 0.65)
		if threat != null and is_instance_valid(threat):
			var from_th := anchor - threat.global_position
			var td := from_th.length()
			if td < min_safe_enemy_r * 0.92:
				var tdir := from_th.normalized() if td > 1.0 else back_dir
				anchor = threat.global_position + tdir * (min_safe_enemy_r * 0.92)
		anchor = _clamp_to_arena(anchor)

		# If an enemy walks directly toward this defensive unit, step cleanly away instead of diving into the brawl
		if self_threat != null and is_instance_valid(self_threat) and self_threat_dist < (min_safe_enemy_r * 0.86):
			var away_e := global_position - self_threat.global_position
			desired_move_dir = (away_e.normalized() if away_e.length_squared() > 1.0 else back_dir)
			_defense_repositioning = true
			return

		var to_anchor := anchor - global_position
		var dist_anchor := to_anchor.length()
		if _defense_repositioning:
			if dist_anchor <= 14.0:
				_defense_repositioning = false
		elif dist_anchor > 30.0:
			_defense_repositioning = true

		if _defense_repositioning:
			desired_move_dir = _steer_with_nav(anchor)
		elif dist_anchor > 14.0:
			desired_move_dir = to_anchor.normalized() * 0.45
		else:
			desired_move_dir = Vector2.ZERO
		return

func apply_defense_buff(dr: float, duration: float) -> void:
	_damage_reduction = maxf(_damage_reduction, clampf(dr, 0.0, 0.75))
	_dr_timer = maxf(_dr_timer, duration)

func apply_persistent_shield(shield_amount: float) -> void:
	if shield_amount <= 0.0:
		return
	_persistent_shield_hp += shield_amount

func get_persistent_shield() -> float:
	return _persistent_shield_hp

func carry_over_persistent_shield(ratio: float) -> void:
	_persistent_shield_hp = maxf(0.0, _persistent_shield_hp * clampf(ratio, 0.0, 1.0))

func add_wave_relic_atk_bonus(amount: float) -> void:
	if amount <= 0.0:
		return
	_wave_relic_atk_bonus += amount
	attack_damage += amount

func reset_wave_relic_bonuses() -> void:
	if _wave_relic_atk_bonus > 0.0:
		attack_damage = maxf(1.0, attack_damage - _wave_relic_atk_bonus)
		_wave_relic_atk_bonus = 0.0

func apply_thorns_shield(shield_amount: float, reflect_ratio: float, duration: float) -> void:
	_shield_hp = maxf(_shield_hp, shield_amount)
	_shield_timer = maxf(_shield_timer, duration)
	_reflect_ratio = maxf(_reflect_ratio, reflect_ratio)
	_reflect_timer = maxf(_reflect_timer, duration)
	apply_defense_buff(0.30, duration)

func apply_relic_class_bonuses(has_aspect: bool, has_miracle_bell: bool) -> void:
	_relic_aspect_active = has_aspect
	_relic_bell_active = has_miracle_bell
	var prev_ratio := hp / maxf(1.0, max_hp)
	_relic_heal_mult = 1.0
	_relic_stamina_mult = 1.0
	_relic_armor_pierce = false
	_relic_base_dr = 0.0
	var hp_mult := 1.0
	var atk_mult := 1.0
	var rng_mult := 1.0
	var aspd_mult := 1.0
	var sk_mult := 1.0
	if card_data != null:
		var apply_spade := has_aspect and (card_data.suit == CardData.Suit.SPADE or card_data.inherited_suits.has(CardData.Suit.SPADE))
		var apply_heart := has_aspect and (card_data.suit == CardData.Suit.HEART or card_data.inherited_suits.has(CardData.Suit.HEART))
		var apply_club := has_aspect and (card_data.suit == CardData.Suit.CLUB or card_data.inherited_suits.has(CardData.Suit.CLUB))
		var apply_diamond := has_aspect and (card_data.suit == CardData.Suit.DIAMOND or card_data.inherited_suits.has(CardData.Suit.DIAMOND))
		var apply_joker_perk := (has_aspect or has_miracle_bell) and card_data.is_joker
		if card_data.is_joker and has_miracle_bell:
			apply_spade = true
			apply_heart = true
			apply_club = true
			apply_diamond = true
		if apply_heart:
			_relic_heal_mult += 0.35
		if apply_spade:
			aspd_mult += 0.25
			_relic_armor_pierce = true
		if apply_club:
			hp_mult += 0.30
			_relic_base_dr = maxf(_relic_base_dr, 0.15)
		if apply_diamond:
			rng_mult += 0.25
			atk_mult += 0.25
		if apply_joker_perk:
			sk_mult += 0.25
			_relic_stamina_mult = 0.80
	max_hp = maxf(1.0, _relic_base_hp * hp_mult)
	hp = clampf(max_hp * prev_ratio, 1.0, max_hp)
	attack_damage = (_relic_base_atk * atk_mult) + _wave_relic_atk_bonus
	attack_range = _relic_base_range * rng_mult
	_base_attack_wait = maxf(0.20, _relic_base_wait / maxf(1.0, aspd_mult))
	if attack_timer and _frenzy_timer <= 0.0:
		attack_timer.wait_time = _base_attack_wait
	_skill_power_mult = _relic_base_skill_mult * sk_mult
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)


func apply_flame_invuln(duration: float) -> void:
	_invuln_timer = maxf(_invuln_timer, duration)
	if sprite != null and is_instance_valid(sprite):
		sprite.modulate = Color(1.25, 0.88, 0.52)


func reset_skill_cooldown() -> void:
	skill_cooldown = 0.0
	dash_cooldown = 0.0


func spawn_relic_aura_vfx(tint: Color, radius: float = 44.0) -> void:
	if not is_inside_tree():
		return
	var host: Node = _resolve_ground_vfx_layer()
	if host == null:
		host = get_parent()
	if host == null:
		return
	var ring := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(24):
		var a := (TAU / 24.0) * float(i)
		pts.append(Vector2(cos(a) * radius, sin(a) * radius * 0.5))
	ring.polygon = pts
	ring.color = Color(tint.r, tint.g, tint.b, 0.55)
	ring.global_position = global_position
	ring.scale = Vector2(0.35, 0.35)
	if host == get_parent():
		ring.z_index = -1
	host.add_child(ring)
	var tw := ring.create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector2(1.18, 1.18), 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "color:a", 0.0, 0.36)
	tw.chain().tween_callback(ring.queue_free)


func apply_frenzy_buff(spd_mult: float, atk_rate_mult: float, lifesteal: float, duration: float) -> void:
	_frenzy_timer = maxf(_frenzy_timer, duration)
	_lifesteal_ratio = maxf(_lifesteal_ratio, lifesteal)
	if _base_move_speed > 0.0:
		move_speed = maxf(move_speed, _base_move_speed * spd_mult)
	if attack_timer and _base_attack_wait > 0.0:
		attack_timer.wait_time = minf(attack_timer.wait_time, _base_attack_wait / maxf(1.0, atk_rate_mult))

func take_damage(amount: float) -> bool:
	if is_dead:
		return false
	if _invuln_timer > 0.0:
		if is_inside_tree() and not is_training_unit:
			FloatingText.spawn(get_tree().current_scene, global_position + Vector2(0.0, -14.0), "IMMUNE", Color(1.0, 0.68, 0.25))
		return false
	var eff_dr := clampf(_perm_damage_reduction + _damage_reduction, -0.45, 0.80)
	if _relic_base_dr > 0.0:
		eff_dr = clampf(1.0 - (1.0 - eff_dr) * (1.0 - _relic_base_dr), -0.45, 0.85)
	var dmg := amount * (1.0 - eff_dr)
	if _shield_hp > 0.0:
		var absorbed := minf(_shield_hp, dmg)
		_shield_hp -= absorbed
		dmg -= absorbed
	if _persistent_shield_hp > 0.0 and dmg > 0.0:
		var p_absorbed := minf(_persistent_shield_hp, dmg)
		_persistent_shield_hp -= p_absorbed
		dmg -= p_absorbed
	var eff_reflect := maxf(_perm_reflect_ratio, _reflect_ratio)
	if eff_reflect > 0.0 and dmg > 0.0 and is_inside_tree():
		var thorn_dmg := maxf(2.0, amount * eff_reflect)
		for en in get_tree().get_nodes_in_group("enemies"):
			if en is Node2D and is_instance_valid(en) and global_position.distance_to(en.global_position) <= 52.0:
				if en.has_method("take_damage"):
					_deal_enemy_damage(en, thorn_dmg)
	hp -= dmg
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp)
	if ai_controller and ai_controller.has_method("reward_damage"):
		ai_controller.reward_damage(dmg / max_hp)
	
	if hp <= 0.0:
		_skill_pending = false
		_skill_pending_card = null
		if _attack_hit_tween and _attack_hit_tween.is_valid():
			_attack_hit_tween.kill()
		is_dead = true
		set_collision_layer_value(2, false)
		remove_from_group("player_units")
		if not is_training_unit:
			AudioManager.play("enemy_die", 0.12, -3.0)
			var corpse := _spawn_fallen_corpse()
			var board := get_tree().get_first_node_in_group("board_manager")
			if board != null and corpse != null and board.has_method("register_fallen_corpse"):
				board.call("register_fallen_corpse", slot_index, corpse)
		unit_died.emit()
		if is_training_unit:
			_respawn_timer = TRAINING_RESPAWN_DELAY
			visible = false
			if ai_controller:
				ai_controller.reward -= 2.0 # Extra death penalty so it values survival!
				ai_controller.done = true
		else:
			queue_free()
		return true
	
	if not is_training_unit:
		if card_data != null and card_data.suit == CardData.Suit.CLUB:
			AudioManager.play("shield_metal", 0.12, -10.0)
		else:
			AudioManager.play("hit_melee", 0.14, -11.0)
	var base_color := Color.WHITE
	_set_visual_modulate(Color(1.8, 0.4, 0.4))
	FloatingText.spawn(get_parent(), global_position, "-%d" % roundi(amount), Color(1.0, 0.26, 0.24))
	queue_redraw()
	var tween := create_tween().set_parallel(true)
	if sprite:
		tween.tween_property(sprite, "modulate", base_color, 0.08)
	if anim_sprite:
		tween.tween_property(anim_sprite, "modulate", base_color, 0.08)
	return false


func _spawn_fallen_corpse() -> Node2D:
	if is_training_unit or not is_inside_tree():
		return null
	var host: Node = _resolve_ground_vfx_layer()
	if host == null:
		host = get_parent()
	if host == null:
		return null

	var corpse_tex: Texture2D = null
	var use_anim := anim_sprite != null and is_instance_valid(anim_sprite) and anim_sprite.visible and anim_sprite.sprite_frames != null
	if use_anim:
		if anim_sprite.sprite_frames.has_animation("idle") and anim_sprite.sprite_frames.get_frame_count("idle") > 0:
			corpse_tex = anim_sprite.sprite_frames.get_frame_texture("idle", 0)
		elif anim_sprite.sprite_frames.has_animation(anim_sprite.animation) and anim_sprite.sprite_frames.get_frame_count(anim_sprite.animation) > 0:
			corpse_tex = anim_sprite.sprite_frames.get_frame_texture(anim_sprite.animation, anim_sprite.frame)
	if corpse_tex == null and sprite != null and is_instance_valid(sprite):
		corpse_tex = sprite.texture
	if corpse_tex == null:
		return null

	var corpse := Node2D.new()
	corpse.name = "FallenCorpse_%d" % slot_index
	corpse.add_to_group("fallen_corpses")
	corpse.global_position = global_position
	var tier_f := clampf(float(card_data.evolution_tier - 1), 0.0, 6.0) if card_data != null else 0.0
	corpse.scale = Vector2.ONE * ARENA_ACTOR_SCALE * (1.0 + tier_f * 0.04)
	corpse.z_index = 0
	corpse.set_meta("slot_index", slot_index)
	host.add_child(corpse)

	var foot_c := _get_signed_foot_center()
	var sh_poly := Polygon2D.new()
	if _shadow_poly != null and is_instance_valid(_shadow_poly) and not _shadow_poly.polygon.is_empty():
		sh_poly.polygon = _shadow_poly.polygon
		sh_poly.scale = _shadow_poly.scale
	else:
		var pts := PackedVector2Array()
		for i in range(16):
			var a := float(i) / 16.0 * TAU
			pts.append(Vector2(cos(a) * 14.0, sin(a) * 6.5))
		sh_poly.polygon = pts
	sh_poly.color = Color(0.02, 0.02, 0.04, 0.36)
	sh_poly.position = foot_c
	corpse.add_child(sh_poly)

	var death_sheet := _resolve_action_sheet(card_data, "death") if card_data != null else null
	if death_sheet != null and death_sheet.resource_path.ends_with("_death_sheet.png"):
		var death_spr := AnimatedSprite2D.new()
		death_spr.name = "DeathSprite"
		death_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		death_spr.sprite_frames = _get_or_build_death_frames(death_sheet)
		death_spr.flip_h = _is_visually_flipped()
		if sprite != null and is_instance_valid(sprite):
			death_spr.centered = sprite.centered
			death_spr.offset = sprite.offset
			death_spr.scale = anim_sprite.scale if use_anim else sprite.scale
			death_spr.position = sprite.position
		death_spr.modulate = Color(1.45, 0.55, 0.55, 1.0)
		corpse.add_child(death_spr)
		death_spr.play("death")

		var hit_tw := corpse.create_tween()
		hit_tw.tween_property(death_spr, "modulate", Color(0.86, 0.82, 0.86, 0.96), 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		var sh_tw := corpse.create_tween().set_parallel(true)
		sh_tw.tween_property(sh_poly, "scale", Vector2(1.45, 0.82), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		sh_tw.tween_property(sh_poly, "color:a", 0.30, 0.55)
		var dust_tw := corpse.create_tween()
		dust_tw.tween_interval(0.38)
		dust_tw.tween_callback(Callable(BaseUnit, "_spawn_corpse_dust_burst").bind(corpse, foot_c, Color(0.76, 0.72, 0.64), 6, 16.0))
		corpse.set_meta("pixellab_death", true)
		corpse.set_meta("death_archetype", "pixellab")
		return corpse

	var pivot_pos := Vector2(foot_c.x, foot_c.y - 6.0)
	var body_pivot := Node2D.new()
	body_pivot.position = pivot_pos
	corpse.add_child(body_pivot)

	var spr_copy := Sprite2D.new()
	spr_copy.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr_copy.texture = corpse_tex
	spr_copy.flip_h = _is_visually_flipped()
	if sprite != null and is_instance_valid(sprite):
		spr_copy.centered = sprite.centered
		spr_copy.offset = sprite.offset
		spr_copy.scale = anim_sprite.scale if use_anim else sprite.scale
		var vis_pos := anim_sprite.position if use_anim else sprite.position
		spr_copy.position = vis_pos - pivot_pos
		spr_copy.rotation = anim_sprite.rotation if use_anim else sprite.rotation
	else:
		spr_copy.position = -pivot_pos
	spr_copy.modulate = Color(1.7, 0.45, 0.45, 1.0)
	body_pivot.add_child(spr_copy)

	_play_corpse_fall_animation(corpse, body_pivot, spr_copy, sh_poly, foot_c)
	return corpse


static func _get_or_build_death_frames(sheet: Texture2D) -> SpriteFrames:
	var key := sheet.resource_path if sheet.resource_path != "" else str(sheet.get_rid())
	if _death_frames_cache.has(key):
		return _death_frames_cache[key]
	var sf := SpriteFrames.new()
	var cols := clampi(int(round(float(sheet.get_width()) / maxf(1.0, float(sheet.get_height())))), 1, 16)
	_add_sheet_animation_to(sf, "death", sheet, cols, 1, cols, 12.0, false)
	_death_frames_cache[key] = sf
	return sf


func _play_corpse_fall_animation(corpse: Node2D, body_pivot: Node2D, spr_copy: Sprite2D, sh_poly: Polygon2D, foot_c: Vector2) -> void:
	var flipped := spr_copy.flip_h
	var fall_dir := -1.0 if flipped else 1.0
	var is_joker := card_data != null and card_data.is_joker
	var suit_val := int(card_data.suit) if card_data != null else int(CardData.Suit.SPADE)
	var is_moon := card_data != null and card_data.is_moon_joker()
	var rest_tint := Color(0.70, 0.66, 0.72, 0.94)

	var hit_tw := corpse.create_tween()
	hit_tw.tween_property(spr_copy, "modulate", rest_tint, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var sh_tw := corpse.create_tween()
	sh_tw.tween_property(sh_poly, "scale", Vector2(1.38, 0.80), 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var tw := corpse.create_tween()
	var base_py := body_pivot.position.y
	var base_px := body_pivot.position.x
	if is_joker:
		corpse.set_meta("death_archetype", "joker")
		var burst_col := Color(0.65, 0.42, 1.0) if is_moon else Color(1.0, 0.84, 0.35)
		tw.tween_property(body_pivot, "rotation", -fall_dir * 0.28, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(body_pivot, "position", Vector2(base_px - fall_dir * 4.0, base_py - 2.0), 0.11)
		tw.tween_property(body_pivot, "rotation", fall_dir * 1.56, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(body_pivot, "position", Vector2(base_px + fall_dir * 4.0, base_py + 7.0), 0.25)
		tw.parallel().tween_property(body_pivot, "scale", Vector2(1.04, 0.92), 0.25)
		tw.tween_callback(Callable(BaseUnit, "_spawn_corpse_dust_burst").bind(corpse, foot_c, burst_col, 7, 18.0))
	elif suit_val == CardData.Suit.HEART:
		corpse.set_meta("death_archetype", "heart")
		tw.tween_property(body_pivot, "scale", Vector2(1.06, 0.76), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(body_pivot, "position:y", base_py + 3.5, 0.13)
		tw.tween_property(body_pivot, "rotation", fall_dir * 1.46, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(body_pivot, "position", Vector2(base_px + fall_dir * 3.0, base_py + 7.0), 0.24)
		tw.parallel().tween_property(body_pivot, "scale", Vector2(1.02, 0.90), 0.24)
		tw.tween_callback(Callable(BaseUnit, "_spawn_corpse_dust_burst").bind(corpse, foot_c, Color(1.0, 0.80, 0.36), 6, 15.0))
	elif suit_val == CardData.Suit.CLUB:
		corpse.set_meta("death_archetype", "club")
		tw.tween_property(body_pivot, "rotation", -fall_dir * 0.20, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(body_pivot, "position:x", base_px - fall_dir * 3.0, 0.10)
		tw.tween_property(body_pivot, "rotation", fall_dir * 1.57, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(body_pivot, "position", Vector2(base_px + fall_dir * 5.0, base_py + 8.5), 0.20)
		tw.parallel().tween_property(body_pivot, "scale", Vector2(1.08, 0.90), 0.20)
		tw.tween_callback(Callable(BaseUnit, "_spawn_corpse_dust_burst").bind(corpse, foot_c, Color(0.76, 0.70, 0.58), 8, 22.0))
		tw.tween_property(body_pivot, "position:y", base_py + 5.5, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(body_pivot, "position:y", base_py + 8.5, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	elif suit_val == CardData.Suit.DIAMOND:
		corpse.set_meta("death_archetype", "diamond")
		tw.tween_property(body_pivot, "position", Vector2(base_px - fall_dir * 7.0, base_py - 2.5), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(body_pivot, "rotation", -fall_dir * 0.35, 0.10)
		tw.tween_property(body_pivot, "rotation", -fall_dir * 1.50, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(body_pivot, "position", Vector2(base_px - fall_dir * 11.0, base_py + 7.5), 0.22)
		tw.parallel().tween_property(body_pivot, "scale", Vector2(1.03, 0.92), 0.22)
		tw.tween_callback(Callable(BaseUnit, "_spawn_corpse_dust_burst").bind(corpse, foot_c + Vector2(-fall_dir * 8.0, 0.0), Color(0.66, 0.78, 0.54), 6, 17.0))
	else:
		corpse.set_meta("death_archetype", "spade")
		tw.tween_property(body_pivot, "rotation", -fall_dir * 0.22, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(body_pivot, "position", Vector2(base_px - fall_dir * 5.0, base_py - 2.0), 0.08)
		tw.tween_property(body_pivot, "rotation", fall_dir * 1.52, 0.21).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(body_pivot, "position", Vector2(base_px + fall_dir * 4.0, base_py + 7.0), 0.21)
		tw.parallel().tween_property(body_pivot, "scale", Vector2(1.04, 0.92), 0.21)
		tw.tween_callback(Callable(BaseUnit, "_spawn_corpse_dust_burst").bind(corpse, foot_c, Color(0.56, 0.38, 0.80), 7, 18.0))


static func _spawn_corpse_dust_burst(corpse: Node2D, local_center: Vector2, col: Color, count: int, spread: float) -> void:
	if corpse == null or not is_instance_valid(corpse):
		return
	for i in range(count):
		var ang := (float(i) / float(maxi(1, count))) * TAU + randf_range(-0.3, 0.3)
		var dist := randf_range(spread * 0.45, spread)
		var speck := ColorRect.new()
		speck.size = Vector2(3.0, 3.0) if (i % 2 == 0) else Vector2(2.0, 2.0)
		speck.position = local_center - speck.size * 0.5 + Vector2(randf_range(-4.0, 4.0), randf_range(-2.0, 2.0))
		speck.color = Color(col.r, col.g, col.b, 0.88)
		corpse.add_child(speck)
		var end_pos := speck.position + Vector2(cos(ang) * dist, sin(ang) * (dist * 0.5) - randf_range(2.0, 7.0))
		var p_tw := corpse.create_tween().set_parallel(true)
		p_tw.tween_property(speck, "position", end_pos, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		p_tw.tween_property(speck, "modulate:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		p_tw.chain().tween_callback(speck.queue_free)

func revive_at(pos: Vector2) -> void:
	is_dead = false
	visible = true
	global_position = pos
	hp = max_hp
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)
	dash_cooldown = 0.0
	skill_cooldown = 0.0
	_action_anim = ""
	_action_anim_timer = 0.0
	_skill_pending = false
	_skill_pending_card = null
	_attack_ready = false
	_damage_reduction = 0.0
	_dr_timer = 0.0
	_reflect_ratio = 0.0
	_reflect_timer = 0.0
	_lifesteal_ratio = 0.0
	_frenzy_timer = 0.0
	_shield_hp = 0.0
	_shield_timer = 0.0
	_persistent_shield_hp = 0.0
	_wave_relic_atk_bonus = 0.0
	_invuln_timer = 0.0
	_relic_aspect_active = false
	_relic_bell_active = false
	_relic_heal_mult = 1.0
	_relic_stamina_mult = 1.0
	_relic_armor_pierce = false
	_relic_base_dr = 0.0
	_relic_base_range = attack_range
	_relic_base_hp = max_hp
	_relic_base_atk = attack_damage
	_relic_base_spd = _base_move_speed
	_relic_base_wait = _base_attack_wait
	_relic_base_skill_mult = _skill_power_mult
	if _base_move_speed > 0.0:
		move_speed = _base_move_speed
	if attack_timer:
		if _base_attack_wait > 0.0:
			attack_timer.wait_time = _base_attack_wait
		attack_timer.start()
	set_collision_layer_value(2, true)
	if not is_in_group("player_units"):
		add_to_group("player_units")
		
# Add this helper in BaseUnit.gd:
func _align_head_ui() -> void:
	var top_y := sprite.position.y + _measured_head_y * absf(sprite.scale.y)
	if _measured_head_y >= -4.0 and sprite and sprite.texture:
		var tex_h := sprite.texture.get_height() * absf(sprite.scale.y)
		top_y = sprite.position.y + sprite.offset.y - (tex_h * 0.5 if sprite.centered else tex_h)

	if _hp_bar:
		_hp_bar.position = Vector2(0.0, top_y - 9.0) # 2px gap right above the sprite's head
	_arrow_base_y = top_y - 19.0
	if _combat_arrow:
		_combat_arrow.position = Vector2(0.0, _arrow_base_y)
	if _rank_badge:
		var badge_size := _rank_badge.get_combined_minimum_size()
		_rank_badge.size = badge_size
		_rank_badge.position = Vector2(-badge_size.x * 0.5, top_y - badge_size.y - 12.0)
		
func _respawn_training_unit() -> void:
	var spawn_pos := _clamp_to_arena(Vector2(480.0, 260.0))
	var board := get_tree().get_first_node_in_group("board_manager")
	if board and "pedestal_markers" in board and slot_index < board.pedestal_markers.size():
		spawn_pos = board.pedestal_markers[slot_index].global_position
	
	if ai_controller:
		ai_controller.reset()
	revive_at(spawn_pos)
	
func _exit_tree() -> void:
	for tw in _skill_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_skill_tweens.clear()
	if ai_controller:
		var sync_node := get_tree().root.find_child("Sync", true, false)
		if sync_node and "agents_inference" in sync_node:
			sync_node.agents_inference.erase(ai_controller)
	if is_training_unit:
		push_error("TRAINING UNIT FREED! Stack trace:")
		print_stack()

func trigger_dash() -> void:
	if stationed_on_tower or is_dead or not _is_combat_active() or _is_action_locked() or dash_cooldown > 0.0 or desired_move_dir == Vector2.ZERO:
		return

	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		var nearest_enemy_dist := _get_nearest_enemy_distance()
		if not board.spend_stamina(DASH_STAMINA_COST * _relic_stamina_mult):
			if ai_controller and is_training_unit:
				ai_controller.notify_stamina_attempt("dash", false)
			return
		if ai_controller and is_training_unit:
			ai_controller.notify_stamina_attempt("dash", true, nearest_enemy_dist)

	dash_cooldown = 2.2
	var start_pos := global_position
	var dash_dir := Vector2(desired_move_dir.x, desired_move_dir.y * 0.5).normalized()
	var target_pos := _clamp_to_arena(global_position + dash_dir * 38.0)
	var actual_dist := start_pos.distance_to(target_pos)

	if _dash_tween and _dash_tween.is_valid():
		_dash_tween.kill()
	_dash_tween = create_tween()
	_dash_tween.tween_property(self, "global_position", target_pos, 0.12)
	if absf(dash_dir.x) > 0.05:
		_set_visual_flip_h(dash_dir.x < 0.0)
	_play_action_anim("dash", 0.36)
	_spawn_dash_afterimages(start_pos, target_pos)
	
	# Reward/penalize dash timing during training!
	if ai_controller and is_training_unit:
		var enemy := _find_nearest_enemy()
		if actual_dist < 15.0:
			ai_controller.reward -= 0.30 # Dashed straight into arena wall!
		elif enemy:
			var dist_before := global_position.distance_to(enemy.global_position)
			var dist_after := target_pos.distance_to(enemy.global_position)
			var is_ranged := (card_data.suit == CardData.Suit.DIAMOND or card_data.suit == CardData.Suit.HEART)
			
			if is_ranged and dist_before < 48.0 and dist_after > dist_before:
				ai_controller.reward += 0.45 # Clean kite/peel away from melee threat!
			elif not is_ranged and dist_before > 50.0 and dist_before <= 130.0 and dist_after < dist_before:
				ai_controller.reward += 0.35 # Clean gap-closer!
			elif (hp / maxf(1.0, max_hp)) < 0.45 and dist_after > dist_before:
				ai_controller.reward += 0.40 # Low-HP retreat!
			else:
				ai_controller.reward -= 0.25 # Pointless dash!
		else:
			ai_controller.reward -= 0.25 # Dashing with no enemies around!
	
	if not is_training_unit:
		AudioManager.play("dash" if randf() < 0.5 else "whoosh", 0.10, -4.0)

func snap_to_pedestal(pos: Vector2) -> void:
	if _dash_tween and _dash_tween.is_valid():
		_dash_tween.kill()
	if _attack_hit_tween and _attack_hit_tween.is_valid():
		_attack_hit_tween.kill()
	desired_move_dir = Vector2.ZERO
	velocity = Vector2.ZERO
	_attack_ready = false
	_skill_pending = false
	_skill_pending_card = null
	_damage_reduction = 0.0
	_dr_timer = 0.0
	_reflect_ratio = 0.0
	_reflect_timer = 0.0
	_lifesteal_ratio = 0.0
	_frenzy_timer = 0.0
	_shield_hp = 0.0
	_shield_timer = 0.0
	if _base_move_speed > 0.0:
		move_speed = _base_move_speed
	if attack_timer:
		if _base_attack_wait > 0.0:
			attack_timer.wait_time = _base_attack_wait
		attack_timer.start()
	global_position = pos
	_stay_anchor = pos
	_stay_anchor_set = true
	_set_visual_flip_h(get_gate_idle_flip_h())
	_set_visual_rotation(0.0)
	if sprite:
		sprite.position = Vector2.ZERO
	if anim_sprite:
		anim_sprite.position = Vector2.ZERO
	var ratio := clampf(card_data.spawn_hp_ratio, 0.05, 1.0) if card_data != null else 1.0
	hp = maxf(1.0, max_hp * ratio)
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp, true)
		
# 4. Update reset_units_to_pedestals() in ArenaBoardManager.gd:

func _get_prop_avoidance_force(move_dir: Vector2) -> Vector2:
	if not is_inside_tree():
		return Vector2.ZERO
	if _cached_map_node == null or not is_instance_valid(_cached_map_node):
		_cached_map_node = get_tree().get_first_node_in_group("arena_map")
	var obs_list: Array = []
	if _cached_map_node != null and _cached_map_node.has_method("get_cached_obstacles"):
		obs_list = _cached_map_node.call("get_cached_obstacles")
	else:
		var cur_frame := Engine.get_physics_frames()
		if _cached_obstacles_frame < 0 or (cur_frame - _cached_obstacles_frame) >= 30:
			_cached_obstacles_frame = cur_frame
			_cached_obstacles = get_tree().get_nodes_in_group("map_obstacles")
		obs_list = _cached_obstacles
	var steer := Vector2.ZERO
	var is_moving_intent := move_dir.length() > 0.1
	for obs in obs_list:
		var obs_pos := Vector2.ZERO
		var obs_r := 10.0
		if obs is Dictionary:
			obs_pos = obs["pos"]
			obs_r = float(obs["radius"])
		elif obs is Node2D and is_instance_valid(obs):
			obs_pos = (obs as Node2D).global_position
			obs_r = float((obs as Node).get_meta("obstacle_radius", 10.0))
		else:
			continue
		var clear_r := obs_r + (22.0 if is_moving_intent else 13.0)
		var diff := global_position - obs_pos
		if absf(diff.x) > clear_r or absf(diff.y) > clear_r:
			continue
		var iso_d2 := diff.x * diff.x + (diff.y * 1.45) * (diff.y * 1.45)
		if iso_d2 > 0.0001 and iso_d2 < clear_r * clear_r:
			var iso_d := sqrt(iso_d2)
			var away := diff.normalized()
			var strength := (clear_r - iso_d) / clear_r
			steer += away * strength * 1.45
			if move_dir.length() > 0.1 and move_dir.dot(-away) > 0.05:
				var tang := Vector2(-away.y, away.x)
				var side := tang.dot(move_dir)
				if absf(side) < 0.18:
					tang *= _prop_slide_sign
				elif side < 0.0:
					tang = -tang
				steer += tang * (0.95 + strength * 0.85)
	return steer


func _update_prop_slide_recovery(delta: float) -> void:
	if desired_move_dir.length() <= 0.18:
		_prop_stall_time = 0.0
		return
	var hit_normal := Vector2.ZERO
	var hit_static := false
	for ci in range(get_slide_collision_count()):
		var col := get_slide_collision(ci)
		if col == null:
			continue
		var collider := col.get_collider()
		if collider is Node and ((collider as Node).is_in_group("map_prop_bodies") or collider is StaticBody2D):
			hit_static = true
			hit_normal = col.get_normal()
			break
	if hit_static and get_real_velocity().length() < move_speed * 0.42:
		_prop_stall_time += delta
		var tang := Vector2(-hit_normal.y, hit_normal.x)
		var side := tang.dot(desired_move_dir)
		if absf(side) < 0.18:
			tang *= _prop_slide_sign
		elif side < 0.0:
			tang = -tang
		if _prop_stall_time > 0.35:
			_prop_slide_sign = -_prop_slide_sign
			_prop_stall_time = 0.0
			tang = -tang
		_prop_unstick_dir = (tang + hit_normal * 0.35).normalized()
		_prop_unstick_timer = 0.28
	else:
		_prop_stall_time = maxf(0.0, _prop_stall_time - delta * 2.0)


func _is_enemy_visible_to_units(enemy: Node) -> bool:
	if enemy == null or not is_instance_valid(enemy):
		return false
	if enemy.get("is_dead") == true:
		return false
	var e_pos := (enemy as Node2D).global_position if enemy is Node2D else global_position
	var near_threat_r := maxf(210.0, attack_range + 65.0)
	var dist_self := global_position.distance_to(e_pos) if enemy is Node2D else INF
	if not is_training_unit and enemy.get("has_entered_frame") == false and dist_self > near_threat_r:
		return false
	if not is_training_unit:
		if _cached_map_node == null or not is_instance_valid(_cached_map_node):
			_cached_map_node = get_tree().get_first_node_in_group("arena_map")
		if assigned_gate_id != "":
			var e_gate := str(enemy.get("target_gate_id")) if enemy.get("target_gate_id") != null else ""
			if e_gate != "" and e_gate != assigned_gate_id:
				var near_self := dist_self <= near_threat_r
				var ordered_there := has_order_point and _order_gate_id == e_gate
				if not near_self and not ordered_there:
					return false
		# Keep units stationed near the castle until enemies reach the inner castle-side detection zone (unless already close to this unit)
		if dist_self > near_threat_r and _cached_map_node != null and _cached_map_node.has_method("is_in_unit_detection_zone"):
			var check_gate := _order_gate_id if (has_order_point and _order_gate_id != "") else assigned_gate_id
			if not bool(_cached_map_node.call("is_in_unit_detection_zone", e_pos, check_gate)):
				return false
	return true


func _get_nearest_enemy_distance() -> float:
	var min_d2 := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not _is_enemy_visible_to_units(enemy):
			continue
		var d2 := global_position.distance_squared_to(enemy.global_position)
		if d2 < min_d2:
			min_d2 = d2
	return sqrt(min_d2) if min_d2 < INF else INF

func trigger_skill() -> void:
	if is_dead or not _is_combat_active() or _is_action_locked() or _skill_pending or skill_cooldown > 0.0 or card_data == null:
		return
	skill_cooldown = skill_max_cooldown
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	if board:
		if not board.spend_stamina(skill_stamina_cost * _relic_stamina_mult):
			if ai_controller and is_training_unit:
				ai_controller.notify_stamina_attempt("skill", false)
			return

	# Face intended target cleanly during the wind-up animation
	if card_data.suit == CardData.Suit.HEART:
		var injured := _find_lowest_hp_ally()
		if injured and injured != self:
			_set_visual_flip_h((injured.global_position.x - global_position.x) < 0.0)
	else:
		var look_target := _find_priority_enemy()
		if look_target:
			_break_stay_with_nearby_allies()
			_set_visual_flip_h((look_target.global_position.x - global_position.x) < 0.0)

	if anim_sprite != null and anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation("skill"):
		_skill_pending = true
		_skill_pending_card = card_data
		_play_action_anim("skill", 0.62)
		return

	_execute_skill_payload(card_data)


func _flush_pending_skill() -> void:
	var data := _skill_pending_card if _skill_pending_card != null else card_data
	_skill_pending = false
	_skill_pending_card = null
	if is_dead or not _is_combat_active() or data == null:
		return
	_execute_skill_payload(data)


func _execute_skill_payload(data: CardData) -> void:
	var targets_affected: int = 0
	if data.ascended_form != CardData.AscendedForm.NONE:
		targets_affected = _trigger_ascended_skill(data.ascended_form)
	elif data.is_joker:
		if not is_training_unit:
			AudioManager.play("hand_synergy", 0.06, -4.0)
			AudioManager.play("magic_ui_2", 0.06, -4.0)
		targets_affected = _skill_joker_base(data.is_moon_joker())
	else:
		match data.suit:
			CardData.Suit.SPADE:
				if not is_training_unit:
					AudioManager.play("whoosh_2", 0.08, -3.0)
					AudioManager.play("stab", 0.08, -2.0)
				targets_affected = _skill_shadow_blink()
			CardData.Suit.HEART:
				if not is_training_unit:
					AudioManager.play("fire_whoosh", 0.08, -3.0)
					AudioManager.play("magic_ui_1", 0.05, -4.0)
				targets_affected = _skill_solar_pulse()
			CardData.Suit.CLUB:
				if not is_training_unit:
					AudioManager.play("rock_debris", 0.08, -2.0)
					AudioManager.play("hit_crit", 0.10, -2.0)
				targets_affected = _skill_seismic_slam()
			CardData.Suit.DIAMOND:
				if not is_training_unit:
					AudioManager.play("bow_snap_1", 0.08, -3.0)
					AudioManager.play("whoosh_1", 0.08, -4.0)
				targets_affected = _skill_piercing_volley()

	if ai_controller and is_training_unit:
		ai_controller.notify_stamina_attempt("skill", true, float(targets_affected))

func _trigger_ascended_skill(form: CardData.AscendedForm) -> int:
	if not is_training_unit:
		AudioManager.play("hand_synergy", 0.05, -3.0)
		match form:
			CardData.AscendedForm.STRAIGHT_AVATAR:
				AudioManager.play("magic_ui_2", 0.06, -3.0)
				AudioManager.play("explosion_med", 0.08, -5.0)
			CardData.AscendedForm.GREATER_FLUSH:
				AudioManager.play("water_splash", 0.08, -3.0)
				AudioManager.play("mystic_submerge", 0.06, -5.0)
			CardData.AscendedForm.FULL_HOUSE_PARAGON, CardData.AscendedForm.FOUR_KIND_CHAMPION:
				AudioManager.play("arcane_charge", 0.06, -5.0)
				AudioManager.play("explosion_med", 0.08, -5.0)
			CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, CardData.AscendedForm.MYTH_FIVE_KIND:
				AudioManager.play("magic_ui_2", 0.06, -3.0)
				AudioManager.play("explosion_large", 0.06, -4.0)
			CardData.AscendedForm.ROYAL_MONARCH, CardData.AscendedForm.MYTH_FOUR_FLUSH, CardData.AscendedForm.MYTH_FLUSH_HOUSE, CardData.AscendedForm.MYTH_FIVE_FLUSH, CardData.AscendedForm.IMPOSSIBLE_CELESTIAL, CardData.AscendedForm.IMPOSSIBLE_DIVINE:
				AudioManager.play("explosion_large", 0.06, -3.0)
	var dispatch_meta: Array = {
		CardData.AscendedForm.STRAIGHT_AVATAR: [1, CardData.AscendedForm.STRAIGHT_AVATAR, 1.0],
		CardData.AscendedForm.GREATER_FLUSH: [2, CardData.AscendedForm.GREATER_FLUSH, 1.0],
		CardData.AscendedForm.FULL_HOUSE_PARAGON: [3, CardData.AscendedForm.FULL_HOUSE_PARAGON, 1.0],
		CardData.AscendedForm.FOUR_KIND_CHAMPION: [4, CardData.AscendedForm.FOUR_KIND_CHAMPION, 1.0],
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN: [4, CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN, 1.0],
		CardData.AscendedForm.ROYAL_MONARCH: [5, CardData.AscendedForm.ROYAL_MONARCH, 1.0],
		CardData.AscendedForm.MYTH_FIVE_KIND: [6, CardData.AscendedForm.MYTH_FIVE_KIND, 1.0],
		CardData.AscendedForm.MYTH_FOUR_FLUSH: [7, CardData.AscendedForm.MYTH_FOUR_FLUSH, 1.0],
		CardData.AscendedForm.MYTH_FLUSH_HOUSE: [8, CardData.AscendedForm.MYTH_FLUSH_HOUSE, 1.0],
		CardData.AscendedForm.MYTH_FIVE_FLUSH: [9, CardData.AscendedForm.MYTH_FIVE_FLUSH, 1.0],
		CardData.AscendedForm.IMPOSSIBLE_CELESTIAL: [10, CardData.AscendedForm.MYTH_FLUSH_HOUSE, 1.22],
		CardData.AscendedForm.IMPOSSIBLE_DIVINE: [11, CardData.AscendedForm.MYTH_FIVE_FLUSH, 1.42],
	}.get(form, [1, form, 1.0])
	if form == CardData.AscendedForm.IMPOSSIBLE_CELESTIAL or form == CardData.AscendedForm.IMPOSSIBLE_DIVINE:
		_spawn_sheet_vfx(VFX_KINGDOM_ASTRAL_SIGIL, global_position, 4, 4, 14, 18.0, Vector2.ZERO, Vector2.ONE * (1.35 if form == CardData.AscendedForm.IMPOSSIBLE_DIVINE else 1.15), true, Color(0.55, 1.15, 1.35))
		if form == CardData.AscendedForm.IMPOSSIBLE_DIVINE:
			_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, global_position, 4, 4, 14, 16.0, Vector2.ZERO, Vector2.ONE * 1.25, true, Color(0.85, 1.15, 1.4))
	var tier_idx: int = int(dispatch_meta[0])
	var dispatch_form: CardData.AscendedForm = dispatch_meta[1] as CardData.AscendedForm
	var extra_mult: float = float(dispatch_meta[2])
	var prev_mult: float = _skill_power_mult
	_skill_power_mult *= extra_mult
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			_spawn_sheet_vfx(ASCENDED_NOVA_VFX_SHEET, global_position, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.10, true, SUIT_VFX_TINT.get(card_data.suit, Color.WHITE) if card_data != null else Color.WHITE)
		CardData.AscendedForm.GREATER_FLUSH:
			_spawn_sheet_vfx(GREATER_TEMPEST_VFX_SHEET, global_position, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.18, true, SUIT_VFX_TINT.get(card_data.suit, Color.WHITE) if card_data != null else Color.WHITE)
		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			_spawn_sheet_vfx(PARAGON_CONVERGENCE_VFX_SHEET, global_position, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.25, true, SUIT_VFX_TINT.get(card_data.suit, Color.WHITE) if card_data != null else Color.WHITE)
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			_spawn_sheet_vfx(SOVEREIGN_DECREE_VFX_SHEET, global_position, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.35, true, Color.WHITE)
		CardData.AscendedForm.ROYAL_MONARCH:
			_spawn_sheet_vfx(MONARCH_CATACLYSM_VFX_SHEET, global_position, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.40, true, Color.WHITE)
	var out := 0
	if card_data != null and card_data.is_joker:
		if card_data.is_moon_joker():
			out = _skill_evo_moon_joker(tier_idx, dispatch_form)
		else:
			out = _skill_evo_sun_joker(tier_idx, dispatch_form)
	else:
		match card_data.suit:
			CardData.Suit.SPADE:
				out = _skill_evo_wyvern(tier_idx, dispatch_form)
			CardData.Suit.HEART:
				out = _skill_evo_phoenix(tier_idx, dispatch_form)
			CardData.Suit.CLUB:
				out = _skill_evo_golem(tier_idx, dispatch_form)
			CardData.Suit.DIAMOND:
				out = _skill_evo_archer(tier_idx, dispatch_form)
	_skill_power_mult = prev_mult
	return out


func _collect_enemies_in_range(max_range: float) -> Array[Node2D]:
	var out: Array[Node2D] = []
	var max_r2 := max_range * max_range
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and _is_enemy_visible_to_units(node) and global_position.distance_squared_to(node.global_position) <= max_r2:
			out.append(node as Node2D)
	return out

func _deal_enemy_damage(enemy: Node, dmg: float) -> bool:
	if enemy == null or not is_instance_valid(enemy) or not enemy.has_method("take_damage"):
		return false
	var eff_dmg := dmg
	if _execute_bonus > 0.0 and ("hp" in enemy) and ("max_hp" in enemy):
		var e_hp := float(enemy.get("hp"))
		var e_max := maxf(1.0, float(enemy.get("max_hp")))
		if e_hp <= e_max * 0.50:
			eff_dmg *= (1.0 + _execute_bonus)
	var armor_pierce := false
	if not is_training_unit and is_inside_tree():
		var board_ap := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if board_ap != null and board_ap.has_method("does_unit_pierce_armor"):
			armor_pierce = board_ap.does_unit_pierce_armor(self)
	var killed: bool = enemy.take_damage(eff_dmg, armor_pierce) if armor_pierce else enemy.take_damage(eff_dmg)
	var recorded := eff_dmg
	if "last_damage_taken" in enemy:
		recorded = float(enemy.last_damage_taken)
	if recorded > 0.0 and not is_training_unit and is_inside_tree():
		var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if board != null and board.has_method("record_unit_damage"):
			board.record_unit_damage(self, recorded)
	return killed

func _hit_enemy_node(enemy: Node2D, dmg: float) -> bool:
	if enemy == null or not is_instance_valid(enemy) or not enemy.has_method("take_damage"):
		return false
	var killed: bool = _deal_enemy_damage(enemy, dmg * _skill_power_mult)
	if killed:
		_on_unit_killed_enemy()
		if ai_controller and ai_controller.has_method("reward_kill"):
			ai_controller.reward_kill()
	return killed

func _find_densest_enemy_center(max_range: float, cluster_r: float = 70.0) -> Vector2:
	var enemies := _collect_enemies_in_range(max_range)
	if enemies.is_empty():
		return Vector2.ZERO
	var best_pos: Vector2 = enemies[0].global_position
	var best_cnt := -1
	for anchor in enemies:
		var cnt := 0
		for other in enemies:
			if anchor.global_position.distance_to(other.global_position) <= cluster_r:
				cnt += 1
		if cnt > best_cnt:
			best_cnt = cnt
			best_pos = anchor.global_position
	return best_pos

func _skill_evo_wyvern(tier_idx: int, form: CardData.AscendedForm) -> int:
	var enemies := _collect_enemies_in_range(260.0)
	if enemies.is_empty():
		return 0
	var affected := 0
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Nightblade Lunge: Carve a 155px razor wind corridor, slicing all enemies touched + Shadow Bleed DoT.
			var target := _find_nearest_enemy()
			if target == null:
				target = enemies[0]
			var start_p := global_position
			var aim_dir := (target.global_position - start_p).normalized() if start_p.distance_to(target.global_position) > 1.0 else Vector2.RIGHT
			var end_p := _clamp_to_arena(start_p + aim_dir * 155.0)
			_spawn_dash_afterimages(start_p, end_p)
			_spawn_vfx_beam(start_p + Vector2(0.0, -12.0), end_p + Vector2(0.0, -12.0), Color(0.55, 0.95, 1.1))
			global_position = end_p
			_set_visual_flip_h(aim_dir.x < 0.0)
			for en in enemies:
				if is_instance_valid(en):
					var closest := Geometry2D.get_closest_point_to_segment(en.global_position, start_p, end_p)
					if en.global_position.distance_to(closest) <= 28.0:
						affected += 1
						_spawn_sheet_vfx(VFX_SHADOW_SLASH, en.global_position, 9, 1, 9, 18.0, Vector2.ZERO, Vector2.ONE * 1.1, true, Color(0.75, 1.05, 1.25))
						_hit_enemy_node(en, attack_damage * 1.95)
						if is_instance_valid(en) and en.has_method("apply_dot"):
							en.apply_dot(attack_damage * 0.65, 2.5, Color(0.75, 0.45, 1.2))
			var b1 := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if b1:
				b1.add_squad_stamina(10.0)

		CardData.AscendedForm.GREATER_FLUSH:
			# Abyssal Ambush: Summon 3 shadow clones striking 3 separate enemies simultaneously across 240px.
			var hits_list: Array[Node2D] = _collect_enemies_in_range(240.0)
			hits_list.sort_custom(func(a, b): return a.get("hp") < b.get("hp"))
			var strikes := mini(3, hits_list.size())
			for i in range(strikes):
				var en := hits_list[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_dash_afterimages(global_position, en.global_position)
					_spawn_sheet_vfx(VFX_SHADOW_SLASH, en.global_position, 9, 1, 9, 18.0, Vector2.ZERO, Vector2.ONE * 1.25, true, Color(0.85, 0.55, 1.35))
					if en.has_method("apply_slow"):
						en.apply_slow(0.50, 1.6)
					_hit_enemy_node(en, attack_damage * 1.9)

		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Twinfang Eclipse: Tether the 2 highest-HP enemies with twin chains, draining 35% of total damage as HP.
			var sorted := _collect_enemies_in_range(210.0)
			if sorted.is_empty():
				return 0
			sorted.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var t1 := sorted[0]
			var t2 := sorted[1] if sorted.size() > 1 else sorted[0]
			var sec_suit: int = card_data.inherited_suits[0] if not card_data.inherited_suits.is_empty() else CardData.Suit.SPADE
			var link_col: Color = SUIT_VFX_TINT.get(sec_suit, Color(0.95, 0.55, 1.25))
			_spawn_vfx_beam(global_position + Vector2(0.0, -12.0), t1.global_position + Vector2(0.0, -12.0), link_col)
			if t2 != t1:
				_spawn_vfx_beam(t1.global_position + Vector2(0.0, -12.0), t2.global_position + Vector2(0.0, -12.0), link_col)
			var total_dmg := 0.0
			for target_n in ([t1, t2] if t2 != t1 else [t1]):
				if is_instance_valid(target_n):
					affected += 1
					_spawn_sheet_vfx(VFX_SHADOW_SLASH, target_n.global_position, 9, 1, 9, 18.0, Vector2.ZERO, Vector2.ONE * 1.35, true, link_col)
					if target_n.has_method("apply_slow"):
						target_n.apply_slow(0.45, 2.0)
					var dealt := attack_damage * 2.35
					total_dmg += dealt
					_hit_enemy_node(target_n, dealt)
			heal(total_dmg * 0.35)

		CardData.AscendedForm.FOUR_KIND_CHAMPION:
			# Ravenblade Flurry: Step rapidly across up to 4 enemies carving royal halberd slashes + Bleed + Stamina.
			var hits := _collect_enemies_in_range(235.0)
			if hits.is_empty():
				return 0
			hits.sort_custom(func(a, b): return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position))
			var strikes := mini(4, hits.size())
			for i in range(strikes):
				var en := hits[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_dash_afterimages(global_position, en.global_position)
					_spawn_sheet_vfx(VFX_KINGDOM_HALBERD_CLEAVE, en.global_position, 4, 3, 12, 16.0, Vector2.ZERO, Vector2.ONE * 1.15, false, Color(1.0, 0.92, 1.12))
					if en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.70, 2.5, Color(0.85, 0.45, 1.25))
					_hit_enemy_node(en, attack_damage * 2.15)
			var bm_ch := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if bm_ch:
				bm_ch.add_squad_stamina(12.0)

		CardData.AscendedForm.MYTH_FIVE_KIND:
			# Inquisitor's Verdict: Stamp top 2 threats with Astral Sigil pulling nearby foes in + 35% Vulnerability.
			var pool := _collect_enemies_in_range(260.0)
			if pool.is_empty():
				return 0
			pool.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			for i in range(mini(2, pool.size())):
				var boss := pool[i]
				if is_instance_valid(boss):
					_spawn_sheet_vfx(VFX_KINGDOM_ASTRAL_SIGIL, boss.global_position, 4, 4, 14, 18.0, Vector2.ZERO, Vector2.ONE * 0.72, false, Color(0.95, 0.75, 1.35))
					for en in _collect_enemies_in_range(270.0):
						if is_instance_valid(en) and en.global_position.distance_to(boss.global_position) <= 86.0:
							affected += 1
							en.global_position = _clamp_to_arena(en.global_position.lerp(boss.global_position, 0.45))
							if en.has_method("apply_vulnerable"):
								en.apply_vulnerable(1.35, 4.0)
							_hit_enemy_node(en, attack_damage * 2.85)

		CardData.AscendedForm.MYTH_FOUR_FLUSH:
			# Spectral Templar Slash: Carve a 210px royal templar corridor + 30% DR barrier.
			var target := _find_nearest_enemy()
			if target == null:
				target = enemies[0]
			var start_p := global_position
			var aim_dir := (target.global_position - start_p).normalized() if start_p.distance_to(target.global_position) > 1.0 else Vector2.RIGHT
			var end_p := _clamp_to_arena(start_p + aim_dir * 210.0)
			_spawn_dash_afterimages(start_p, end_p)
			_spawn_vfx_beam(start_p + Vector2(0.0, -12.0), end_p + Vector2(0.0, -12.0), Color(0.90, 0.48, 1.35))
			global_position = end_p
			apply_defense_buff(0.30, 3.5)
			_spawn_sheet_vfx(VFX_KINGDOM_HALBERD_CLEAVE, end_p, 4, 3, 12, 16.0, Vector2.ZERO, Vector2.ONE * 1.45, false, Color(1.05, 0.72, 1.35))
			for en in enemies:
				if is_instance_valid(en):
					var cp := Geometry2D.get_closest_point_to_segment(en.global_position, start_p, end_p)
					if en.global_position.distance_to(cp) <= 36.0:
						affected += 1
						_spawn_sheet_vfx(VFX_KINGDOM_ABYSSAL_CROWN, en.global_position, 4, 3, 12, 16.0, Vector2.ZERO, Vector2.ONE * 0.65, false, Color(1.0, 0.72, 1.3))
						_hit_enemy_node(en, attack_damage * 3.0)

		CardData.AscendedForm.MYTH_FLUSH_HOUSE:
			# Abyssal Execution: Summon Abyssal Crown over densest pack for missing-HP execute damage + 35% siphon heal.
			var center := _find_densest_enemy_center(270.0, 90.0)
			if center == Vector2.ZERO:
				return 0
			_spawn_sheet_vfx(VFX_KINGDOM_ABYSSAL_CROWN, center, 4, 3, 12, 16.0, Vector2.ZERO, Vector2.ONE * 0.95, true, Color.WHITE)
			var total_dealt := 0.0
			for en in _collect_enemies_in_range(290.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 95.0:
					affected += 1
					var miss_ratio := clampf(1.0 - float(en.get("hp")) / maxf(1.0, float(en.get("max_hp"))), 0.0, 1.0)
					var dmg_m := attack_damage * (2.6 + miss_ratio * 1.6)
					total_dealt += dmg_m
					_hit_enemy_node(en, dmg_m)
			heal(total_dealt * 0.35)

		CardData.AscendedForm.MYTH_FIVE_FLUSH:
			# Nightlord Apocalypse: Chain 5 crown-halberd executions + Eclipse Frenzy + Dash reset.
			var targets := _collect_enemies_in_range(310.0)
			if targets.is_empty():
				return 0
			targets.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			for i in range(mini(5, targets.size())):
				var en := targets[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_dash_afterimages(global_position, en.global_position)
					_spawn_sheet_vfx(VFX_KINGDOM_ABYSSAL_CROWN, en.global_position, 4, 3, 12, 16.0, Vector2.ZERO, Vector2.ONE * 0.85, true, Color(1.1, 0.78, 1.35))
					_spawn_sheet_vfx(VFX_KINGDOM_HALBERD_CLEAVE, en.global_position, 4, 3, 12, 18.0, Vector2.ZERO, Vector2.ONE * 1.25, false, Color(1.15, 0.85, 1.4))
					_hit_enemy_node(en, attack_damage * 3.85)
			apply_frenzy_buff(1.35, 1.40, 0.35, 4.5)
			dash_cooldown = 0.0

		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Phantom Guillotine: Execute dive onto the highest-HP enemy (+missing HP execute) + vortex pull + dash reset.
			var pool := _collect_enemies_in_range(250.0)
			if pool.is_empty():
				return 0
			pool.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var boss := pool[0]
			var dive_pos := _clamp_to_arena(boss.global_position + Vector2(12.0, 0.0))
			_spawn_dash_afterimages(global_position, dive_pos)
			global_position = dive_pos
			_spawn_sheet_vfx(VFX_SHADOW_SLASH, dive_pos, 9, 1, 9, 17.0, Vector2.ZERO, Vector2.ONE * 1.65, true, Color(0.9, 0.65, 1.35))
			for en in pool:
				if is_instance_valid(en) and dive_pos.distance_to(en.global_position) <= 85.0:
					affected += 1
					en.global_position = _clamp_to_arena(en.global_position.lerp(dive_pos, 0.45))
					var e_hp := float(en.get("hp"))
					var e_max := maxf(1.0, float(en.get("max_hp")))
					var missing_ratio := clampf(1.0 - (e_hp / e_max), 0.0, 1.0)
					_hit_enemy_node(en, attack_damage * (2.25 + missing_ratio * 1.45))
			dash_cooldown = 0.0

		CardData.AscendedForm.ROYAL_MONARCH:
			# Eclipse Execution: Meteor void slashes on densest enemy cluster + Eclipse Frenzy (speed, atk rate, lifesteal).
			var center := _find_densest_enemy_center(260.0, 75.0)
			if center == Vector2.ZERO:
				return 0
			_spawn_sheet_vfx(VFX_SHADOW_SLASH, center, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.95, true, Color(0.95, 0.6, 1.4))
			_spawn_vfx_ring(center, 92.0, Color(0.72, 0.35, 1.0, 0.32))
			for en in _collect_enemies_in_range(280.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 95.0:
					affected += 1
					var killed := _hit_enemy_node(en, attack_damage * 3.1)
					if killed:
						var bm := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
						if bm:
							bm.add_squad_stamina(18.0)
			apply_frenzy_buff(1.30, 1.35, 0.30, 4.0)
			dash_cooldown = 0.0
	return maxi(1, affected)


func _skill_evo_phoenix(tier_idx: int, form: CardData.AscendedForm) -> int:
	var affected := 0
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Sunburst Mending: Global-range homing Sun Lance saving the lowest-HP ratio ally + sunburst dome VFX.
			var target_ally: BaseUnit = _find_lowest_hp_ally()
			if target_ally == null or target_ally.is_dead:
				target_ally = self
			_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, global_position + Vector2(0.0, -14.0), target_ally.global_position + Vector2(0.0, -12.0), Color(1.25, 0.95, 0.45), 0.95, 3, 3, 8, 0.14)
			target_ally.heal(attack_damage * 2.55, self)
			_spawn_sheet_vfx(PHOENIX_VFX_SUNBURST, target_ally.global_position, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.25, true, Color.WHITE)
			_spawn_vfx_ring(target_ally.global_position, 68.0, Color(1.0, 0.85, 0.35, 0.22))
			affected += 1
			for en in get_tree().get_nodes_in_group("enemies"):
				if en is Node2D and is_instance_valid(en) and target_ally.global_position.distance_to(en.global_position) <= 70.0:
					affected += 1
					_hit_enemy_node(en as Node2D, attack_damage * 1.4)

		CardData.AscendedForm.GREATER_FLUSH:
			# Verdant Renewal: Plant a 4-second Emerald Lotus Sanctuary Garden pulsing 4 healing waves + hasting allies inside.
			var squad_pos := Vector2.ZERO
			var allies: Array[BaseUnit] = []
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					allies.append(node as BaseUnit)
					squad_pos += node.global_position
			var garden_center := (squad_pos / float(allies.size())) if not allies.is_empty() else global_position
			_spawn_sheet_vfx(PHOENIX_VFX_VERDANT, garden_center, 9, 1, 9, 11.0, Vector2.ZERO, Vector2.ONE * 1.5, true, Color(1.0, 1.0, 1.0, 0.86))
			for ally in allies:
				if ally.global_position.distance_to(garden_center) <= 125.0:
					affected += 1
					ally.apply_frenzy_buff(1.25, 1.22, 0.0, 4.0)
			var tw_g := _track_skill_tween(create_tween())
			for tick in range(4):
				if tick > 0:
					tw_g.tween_interval(0.95)
				tw_g.tween_callback(_tick_verdant_renewal.bind(garden_center))

		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Harmonic Choir: Equalize all living allies' HP upward, surge +22 Squad Stamina, with prismatic chime VFX.
			_spawn_sheet_vfx(PHOENIX_VFX_CHOIR, global_position, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.35, true, Color.WHITE)
			var best_ratio := 0.0
			var choir_allies: Array[BaseUnit] = []
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					var u := node as BaseUnit
					choir_allies.append(u)
					best_ratio = maxf(best_ratio, u.hp / maxf(1.0, u.max_hp))
			for u in choir_allies:
				affected += 1
				var target_hp := maxf(u.hp, u.max_hp * best_ratio)
				u.heal(maxf(attack_damage * 1.4, target_hp - u.hp), self)
				if u != self:
					_spawn_vfx_beam(global_position + Vector2(0.0, -14.0), u.global_position + Vector2(0.0, -12.0), Color(0.95, 0.72, 1.0))
				var near_e := _find_nearest_enemy_from(u.global_position, 95.0)
				if near_e != null:
					_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, u.global_position + Vector2(0.0, -12.0), near_e.global_position + Vector2(0.0, -12.0), Color(0.85, 1.1, 1.25), 0.65, 3, 3, 8, 0.12)
					_hit_enemy_node(near_e, attack_damage * 1.25)
			var b3 := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if b3:
				b3.add_squad_stamina(22.0)

		CardData.AscendedForm.FOUR_KIND_CHAMPION:
			# Brazier Benediction: Ignite Solar Mandate healing nearby allies (2.15x ATK) & scorching foes + Burn DoT.
			_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, global_position, 4, 4, 14, 15.0, Vector2(0.0, -10.0), Vector2.ONE * 0.90, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 135.0:
					affected += 1
					node.heal(attack_damage * 2.15, self)
			for en in _collect_enemies_in_range(115.0):
				if is_instance_valid(en):
					affected += 1
					_hit_enemy_node(en, attack_damage * 1.75)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.60, 2.8, Color(1.25, 0.82, 0.30))

		CardData.AscendedForm.MYTH_FIVE_KIND:
			# Cathedral Choir: Call Cathedral Light pillars onto top 3 lowest-HP allies (2.65x ATK heal + 35% DR).
			var allies: Array[BaseUnit] = []
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					allies.append(node as BaseUnit)
			allies.sort_custom(func(a, b): return (a.hp / maxf(1.0, a.max_hp)) < (b.hp / maxf(1.0, b.max_hp)))
			for i in range(mini(3, allies.size())):
				var ally := allies[i]
				affected += 1
				_spawn_sheet_vfx(VFX_KINGDOM_CATHEDRAL_LIGHT, ally.global_position, 4, 4, 14, 15.0, Vector2(0.0, -12.0), Vector2.ONE * 0.85, true, Color.WHITE)
				ally.heal(attack_damage * 2.65, self)
				ally.apply_defense_buff(0.35, 3.5)

		CardData.AscendedForm.MYTH_FOUR_FLUSH:
			# Sunburst Aureole: Bless allies within 180px with 2.85x ATK Thorns Shield (45% reflect) + haste.
			_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, global_position, 4, 4, 14, 15.0, Vector2.ZERO, Vector2.ONE * 1.05, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 180.0:
					affected += 1
					node.apply_thorns_shield(attack_damage * 2.85, 0.45, 4.5)
					node.apply_frenzy_buff(1.20, 1.25, 0.0, 4.0)
			for en in _collect_enemies_in_range(140.0):
				if is_instance_valid(en):
					affected += 1
					_hit_enemy_node(en, attack_damage * 1.95)

		CardData.AscendedForm.MYTH_FLUSH_HOUSE:
			# Pontiff's Sanctuary: Sacred cathedral sanctum pulsing 3 grand heals + +24 Squad Stamina.
			_spawn_sheet_vfx(VFX_KINGDOM_CATHEDRAL_LIGHT, global_position, 4, 4, 14, 13.0, Vector2(0.0, -12.0), Vector2.ONE * 1.15, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					affected += 1
					node.heal(attack_damage * 1.65, self)
			var tw_p := _track_skill_tween(create_tween())
			for t in range(3):
				if t > 0:
					tw_p.tween_interval(0.70)
				tw_p.tween_callback(_tick_verdant_renewal.bind(global_position))
			var bm_p := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if bm_p:
				bm_p.add_squad_stamina(24.0)

		CardData.AscendedForm.MYTH_FIVE_FLUSH:
			# Archangel Ascension: Arena-wide Cathedral Mandate restoring 3.4x ATK HP, haste, and smiting enemies.
			_spawn_sheet_vfx(VFX_KINGDOM_CATHEDRAL_LIGHT, global_position, 4, 4, 14, 14.0, Vector2(0.0, -14.0), Vector2.ONE * 1.35, true, Color.WHITE)
			_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, global_position, 4, 4, 14, 14.0, Vector2.ZERO, Vector2.ONE * 1.25, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					affected += 1
					node.heal(attack_damage * 3.4, self)
					node.apply_frenzy_buff(1.25, 1.35, 0.0, 5.0)
			for en in _collect_enemies_in_range(260.0):
				if is_instance_valid(en):
					affected += 1
					_hit_enemy_node(en, attack_damage * 2.4)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.90, 3.2, Color(1.3, 0.88, 0.35))

		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Celestial Halo: Wrap nearby allies in absorbing Flame Barriers + 45% fire reflect thorns with seraph halo VFX.
			_spawn_sheet_vfx(PHOENIX_VFX_HALO, global_position, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.35, true, Color(1.0, 1.0, 1.0, 0.92))
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 150.0:
					affected += 1
					node.apply_thorns_shield(attack_damage * 2.4, 0.45, 4.5)
					node.heal(attack_damage * 1.1, self)
					_spawn_vfx_ring(node.global_position, 28.0, Color(1.0, 0.85, 0.4, 0.35))

		CardData.AscendedForm.ROYAL_MONARCH:
			# Eternal Sunrise: Arena-wide ally restoration + attack haste + lingering solar burn DoT with cosmic sunrise circle VFX.
			_spawn_sheet_vfx(PHOENIX_VFX_SUNRISE, global_position, 9, 1, 9, 13.5, Vector2.ZERO, Vector2.ONE * 2.0, true, Color(1.0, 1.0, 1.0, 0.85))
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					affected += 1
					node.heal(attack_damage * 2.2, self)
					node.apply_frenzy_buff(1.18, 1.25, 0.0, 4.5)
			for en in _collect_enemies_in_range(240.0):
				if is_instance_valid(en):
					affected += 1
					_hit_enemy_node(en, attack_damage * 1.75)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.75, 3.0, Color(1.25, 0.85, 0.35))
	return maxi(1, affected)

func _find_nearest_enemy_from(pos: Vector2, max_r: float) -> Node2D:
	var best: Node2D = null
	var best_d := max_r
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and _is_enemy_visible_to_units(node):
			var d := pos.distance_to(node.global_position)
			if d < best_d:
				best_d = d
				best = node as Node2D
	return best


func _skill_evo_golem(tier_idx: int, form: CardData.AscendedForm) -> int:
	var affected := 1
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Tectonic Crag: Directional 165px seismic fissure spike wave toward enemies, damaging & rooting them.
			var target := _find_nearest_enemy()
			var start_p := global_position
			var aim_dir := (target.global_position - start_p).normalized() if (target != null and start_p.distance_to(target.global_position) > 1.0) else Vector2.RIGHT
			var end_p := start_p + aim_dir * 165.0
			_spawn_vfx_beam(start_p, end_p, Color(1.0, 0.68, 0.25, 0.9))
			for step_i in range(1, 5):
				_spawn_sheet_vfx(VFX_SEISMIC_SHATTER, start_p + aim_dir * (36.0 * step_i), 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 0.72, true, Color(1.0, 0.86, 0.55, 0.88))
			for en in _collect_enemies_in_range(185.0):
				if is_instance_valid(en):
					var closest := Geometry2D.get_closest_point_to_segment(en.global_position, start_p, end_p)
					if en.global_position.distance_to(closest) <= 30.0:
						affected += 1
						if en.has_method("apply_slow"):
							en.apply_slow(0.0, 1.6)
						_hit_enemy_node(en, attack_damage * 1.95)

		CardData.AscendedForm.GREATER_FLUSH:
			# Ironclad Quake: Taunt magnetic shock-roar (145px) forcing enemies onto Golem + 45% Damage Reduction (4s).
			_spawn_sheet_vfx(VFX_SEISMIC_SHATTER, global_position, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.35, true, SUIT_VFX_TINT[CardData.Suit.CLUB])
			heal(max_hp * 0.20)
			apply_defense_buff(0.45, 4.0)
			for en in _collect_enemies_in_range(145.0):
				if is_instance_valid(en):
					affected += 1
					if en.has_method("apply_taunt"):
						en.apply_taunt(self, 3.5)
					en.global_position = _clamp_to_arena(en.global_position.lerp(global_position, 0.25))
					_hit_enemy_node(en, attack_damage * 1.55)

		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Bastion Vortex: Reverse implosion pulling enemies INWARD to center + converting hits to ally healing.
			_spawn_sheet_vfx(VFX_SEISMIC_SHATTER, global_position, 9, 1, 9, 14.0, Vector2.ZERO, Vector2.ONE * 1.45, true, Color(1.1, 0.85, 0.5, 0.85))
			var pulled_hits := 0
			for en in _collect_enemies_in_range(140.0):
				if is_instance_valid(en):
					affected += 1
					pulled_hits += 1
					en.global_position = _clamp_to_arena(global_position + (en.global_position - global_position).limit_length(16.0))
					if en.has_method("apply_slow"):
						en.apply_slow(0.30, 1.8)
					_hit_enemy_node(en, attack_damage * 2.1)
			var ally_heal := attack_damage * (0.9 + 0.25 * float(pulled_hits))
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 115.0:
					node.heal(ally_heal, self)

		CardData.AscendedForm.FOUR_KIND_CHAMPION:
			# Warhammer Sunder: Frontline warhammer shockwave (135px) for 2.4x ATK + 30% Vuln + Heavy Slow.
			_spawn_sheet_vfx(VFX_KINGDOM_WARHAMMER_CRAG, global_position, 5, 4, 18, 15.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color.WHITE)
			for en in _collect_enemies_in_range(135.0):
				if is_instance_valid(en):
					affected += 1
					if en.has_method("apply_slow"):
						en.apply_slow(0.45, 2.2)
					if en.has_method("apply_vulnerable"):
						en.apply_vulnerable(1.30, 3.5)
					_hit_enemy_node(en, attack_damage * 2.4)

		CardData.AscendedForm.MYTH_FIVE_KIND:
			# Citadel Shatter: Siege Bastion fortifying allies (+40% DR 4s) & smashing foes for 2.75x ATK + knockback.
			_spawn_sheet_vfx(VFX_KINGDOM_SIEGE_BASTION, global_position, 4, 3, 12, 14.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 165.0:
					affected += 1
					node.apply_defense_buff(0.40, 4.0)
			for en in _collect_enemies_in_range(145.0):
				if is_instance_valid(en):
					affected += 1
					var away := (en.global_position - global_position)
					var ad := away.normalized() if away.length_squared() > 0.01 else Vector2.RIGHT
					en.global_position = _clamp_to_arena(en.global_position + ad * 24.0)
					_hit_enemy_node(en, attack_damage * 2.75)

		CardData.AscendedForm.MYTH_FOUR_FLUSH:
			# Siegebreaker Crash: Leap into cluster, heal 25% HP, taunt 4s, erupt Warhammer Crag (3.0x ATK).
			var center := _find_densest_enemy_center(185.0, 75.0)
			if center == Vector2.ZERO:
				center = global_position
			var land_pos := _clamp_to_arena(center)
			_spawn_dash_afterimages(global_position, land_pos)
			global_position = land_pos
			heal(max_hp * 0.25)
			_spawn_sheet_vfx(VFX_KINGDOM_WARHAMMER_CRAG, land_pos, 5, 4, 18, 16.0, Vector2.ZERO, Vector2.ONE * 1.35, true, Color.WHITE)
			for en in _collect_enemies_in_range(145.0):
				if is_instance_valid(en):
					affected += 1
					if en.has_method("apply_taunt"):
						en.apply_taunt(self, 4.0)
					_hit_enemy_node(en, attack_damage * 3.0)

		CardData.AscendedForm.MYTH_FLUSH_HOUSE:
			# Highland Cataclysm: Dual warhammer crags (up to 165px) dealing 3.25x ATK damage + root 2.0s.
			_spawn_sheet_vfx(VFX_KINGDOM_WARHAMMER_CRAG, global_position, 5, 4, 18, 14.0, Vector2.ZERO, Vector2.ONE * 1.50, true, Color(1.15, 0.92, 0.65))
			_spawn_vfx_ring(global_position, 165.0, Color(1.0, 0.72, 0.28, 0.32))
			for en in _collect_enemies_in_range(165.0):
				if is_instance_valid(en):
					affected += 1
					if en.has_method("apply_slow"):
						en.apply_slow(0.0, 2.0)
					_hit_enemy_node(en, attack_damage * 3.25)

		CardData.AscendedForm.MYTH_FIVE_FLUSH:
			# Immortal Crusade: Unbreakable Siege Bastion (65% Armor + 50% Reflect Thorns + 3.9x ATK shockwave).
			_spawn_sheet_vfx(VFX_KINGDOM_SIEGE_BASTION, global_position, 4, 3, 12, 14.0, Vector2.ZERO, Vector2.ONE * 1.55, true, Color.WHITE)
			_spawn_sheet_vfx(VFX_KINGDOM_WARHAMMER_CRAG, global_position, 5, 4, 18, 15.0, Vector2.ZERO, Vector2.ONE * 1.45, true, Color.WHITE)
			apply_thorns_shield(attack_damage * 3.5, 0.50, 5.0)
			apply_defense_buff(0.65, 5.0)
			heal(max_hp * 0.30)
			for en in _collect_enemies_in_range(175.0):
				if is_instance_valid(en):
					affected += 1
					var away := (en.global_position - global_position)
					var ad := away.normalized() if away.length_squared() > 0.01 else Vector2.RIGHT
					en.global_position = _clamp_to_arena(en.global_position + ad * 36.0)
					_hit_enemy_node(en, attack_damage * 3.9)

		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Titan Rupture: 3 sequential expanding tremor rings (60 -> 105 -> 150px) crushing elites & knocking outward.
			_spawn_sheet_vfx(VFX_SEISMIC_SHATTER, global_position, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.6, true, Color(1.2, 0.85, 0.45))
			heal(max_hp * 0.18)
			var radii := [62.0, 108.0, 152.0]
			var tw_r := _track_skill_tween(create_tween())
			for r_idx in range(radii.size()):
				var ring_r: float = radii[r_idx]
				var mult := 1.15 + float(r_idx) * 0.30
				if r_idx > 0:
					tw_r.tween_interval(0.24)
				tw_r.tween_callback(_tick_titan_rupture.bind(ring_r, mult))
			affected += _collect_enemies_in_range(152.0).size()

		CardData.AscendedForm.ROYAL_MONARCH:
			# Worldbreaker Slam: Meteor leap onto densest enemy cluster within 195px + massive crater + 60% Monolith Armor.
			var center := _find_densest_enemy_center(195.0, 80.0)
			if center == Vector2.ZERO:
				center = global_position
			var land_pos := _clamp_to_arena(center)
			_spawn_dash_afterimages(global_position, land_pos)
			global_position = land_pos
			_spawn_sheet_vfx(VFX_SEISMIC_SHATTER, land_pos, 9, 1, 9, 14.0, Vector2.ZERO, Vector2.ONE * 2.0, true, Color(1.15, 0.9, 0.6, 0.92))
			_spawn_vfx_ring(land_pos, 138.0, Color(1.0, 0.72, 0.25, 0.28))
			heal(max_hp * 0.25)
			apply_defense_buff(0.60, 4.0)
			for en in _collect_enemies_in_range(140.0):
				if is_instance_valid(en):
					affected += 1
					var away := (en.global_position - land_pos)
					var ad := away.normalized() if away.length_squared() > 0.01 else Vector2.RIGHT
					en.global_position = _clamp_to_arena(en.global_position + ad * 32.0)
					if en.has_method("apply_slow"):
						en.apply_slow(0.25, 2.4)
					_hit_enemy_node(en, attack_damage * 3.15)
	return affected


func _skill_evo_archer(tier_idx: int, form: CardData.AscendedForm) -> int:
	var affected := 0
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Gale Twinshot: 5-arrow fan cone volley + tactical backstep vault away from nearest enemy.
			var target := _find_nearest_enemy()
			if target == null:
				return 0
			var aim_dir := (target.global_position - global_position).normalized() if global_position.distance_to(target.global_position) > 0.1 else Vector2.RIGHT
			var spread := [-0.36, -0.18, 0.0, 0.18, 0.36]
			var all_enemies := _collect_enemies_in_range(195.0)
			var hit_set := {}
			for ang_off in spread:
				var ray_dir := aim_dir.rotated(ang_off)
				var ray_end := global_position + ray_dir * 185.0
				_spawn_projectile_vfx(ARCHER_ARROW_TEX, global_position + Vector2(0.0, -14.0), ray_end + Vector2(0.0, -12.0), Color(0.55, 1.35, 1.25), 0.72, 1, 1, 1, 0.11)
				for en in all_enemies:
					if is_instance_valid(en) and not hit_set.has(en.get_instance_id()):
						var cp := Geometry2D.get_closest_point_to_segment(en.global_position, global_position, ray_end)
						if en.global_position.distance_to(cp) <= 22.0:
							hit_set[en.get_instance_id()] = true
							affected += 1
							_hit_enemy_node(en, attack_damage * 1.6)
			# Kite vault backward safely inside deploy bounds
			var hop_pos := _clamp_to_arena(global_position - aim_dir * 38.0)
			_spawn_dash_afterimages(global_position, hop_pos)
			global_position = hop_pos

		CardData.AscendedForm.GREATER_FLUSH:
			# Starfall Barrage: 4 timed waves of sky-raining AoE arrows over 1.8s onto enemy cluster.
			var drop_center := _find_densest_enemy_center(260.0, 85.0)
			if drop_center == Vector2.ZERO:
				return 0
			var tw_s := _track_skill_tween(create_tween())
			for w in range(4):
				if w > 0:
					tw_s.tween_interval(0.45)
				tw_s.tween_callback(_tick_starfall_barrage.bind(drop_center))
			affected = maxi(1, _collect_enemies_in_range(260.0).size())

		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Prism Volley: Chain-ricochet crystal beam hopping across up to 6 distinct enemies + heal lowest ally.
			var pool := _collect_enemies_in_range(260.0)
			if pool.is_empty():
				return 0
			var cur_pos := global_position + Vector2(0.0, -14.0)
			var used := {}
			var max_bounces := mini(6, pool.size())
			var sec_suit: int = card_data.inherited_suits[0] if not card_data.inherited_suits.is_empty() else CardData.Suit.DIAMOND
			var beam_col: Color = SUIT_VFX_TINT.get(sec_suit, Color(0.75, 0.55, 1.35))
			for b in range(max_bounces):
				var next_e: Node2D = null
				var best_d := INF
				for cand in pool:
					if is_instance_valid(cand) and not used.has(cand.get_instance_id()):
						var d := cur_pos.distance_to(cand.global_position)
						if d < best_d:
							best_d = d
							next_e = cand
				if next_e == null:
					break
				used[next_e.get_instance_id()] = true
				affected += 1
				var next_p := next_e.global_position + Vector2(0.0, -12.0)
				_spawn_vfx_beam(cur_pos, next_p, beam_col)
				_spawn_projectile_vfx(ARCHER_ARROW_TEX, cur_pos, next_p, Color(1.15, 0.85, 1.35), 0.72, 1, 1, 1, 0.08)
				_hit_enemy_node(next_e, attack_damage * (1.45 + 0.16 * float(b)))
				cur_pos = next_p
			var needy := _find_lowest_hp_ally()
			if needy != null and not needy.is_dead:
				needy.heal(attack_damage * 1.15, self)
			var bm4 := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if bm4:
				bm4.add_squad_stamina(12.0)

		CardData.AscendedForm.FOUR_KIND_CHAMPION:
			# Crownhead Salvo: 5 royal bolts in a 220px fan volley (2.05x ATK each) + Crown burst + kite backstep.
			var target := _find_nearest_enemy()
			if target == null:
				return 0
			var aim_dir := (target.global_position - global_position).normalized() if global_position.distance_to(target.global_position) > 0.1 else Vector2.RIGHT
			var spread := [-0.34, -0.17, 0.0, 0.17, 0.34]
			var all_enemies := _collect_enemies_in_range(225.0)
			var hit_set := {}
			_spawn_sheet_vfx(VFX_KINGDOM_CROWN_VOLLEY, target.global_position, 6, 6, 34, 20.0, Vector2.ZERO, Vector2.ONE * 0.72, true, Color.WHITE)
			for ang_off in spread:
				var ray_end := global_position + aim_dir.rotated(ang_off) * 215.0
				_spawn_projectile_vfx(ARCHER_ARROW_TEX, global_position + Vector2(0.0, -14.0), ray_end + Vector2(0.0, -12.0), Color(1.25, 0.98, 0.45), 0.78, 1, 1, 1, 0.10)
				for en in all_enemies:
					if is_instance_valid(en) and not hit_set.has(en.get_instance_id()):
						var cp := Geometry2D.get_closest_point_to_segment(en.global_position, global_position, ray_end)
						if en.global_position.distance_to(cp) <= 24.0:
							hit_set[en.get_instance_id()] = true
							affected += 1
							_hit_enemy_node(en, attack_damage * 2.05)
			var hop_pos := _clamp_to_arena(global_position - aim_dir * 34.0)
			_spawn_dash_afterimages(global_position, hop_pos)
			global_position = hop_pos

		CardData.AscendedForm.MYTH_FIVE_KIND:
			# Falconer's Skyfall: Mark highest-HP foe with Astral Sigil & crash 4 skyfall arrows (2.45x ATK + 35% Vuln).
			var pool := _collect_enemies_in_range(340.0)
			if pool.is_empty():
				return 0
			pool.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var mark := pool[0]
			_spawn_sheet_vfx(VFX_KINGDOM_ASTRAL_SIGIL, mark.global_position, 4, 4, 14, 18.0, Vector2.ZERO, Vector2.ONE * 0.85, false, Color(0.85, 1.15, 1.4))
			if mark.has_method("apply_vulnerable"):
				mark.apply_vulnerable(1.35, 4.5)
			for en in pool:
				if is_instance_valid(en) and en.global_position.distance_to(mark.global_position) <= 90.0:
					affected += 1
					_hit_enemy_node(en, attack_damage * 2.45)

		CardData.AscendedForm.MYTH_FOUR_FLUSH:
			# Tempest Boltstorm: 5 staggered Crown Volley salvos bombarding enemies within 320px + move haste.
			var targets := _collect_enemies_in_range(320.0)
			if targets.is_empty():
				return 0
			apply_frenzy_buff(1.25, 1.25, 0.0, 3.8)
			affected = targets.size()
			var tw_tb := _track_skill_tween(create_tween())
			for idx in range(5):
				if idx > 0:
					tw_tb.tween_interval(0.14)
				tw_tb.tween_callback(_tick_crown_meteor.bind(idx))

		CardData.AscendedForm.MYTH_FLUSH_HOUSE:
			# Starlight Barrage: Chain Astral Sigil beams across up to 8 enemies + heal lowest ally + +20 Stamina.
			var pool := _collect_enemies_in_range(310.0)
			if pool.is_empty():
				return 0
			var cur_pos := global_position + Vector2(0.0, -14.0)
			var used := {}
			for b in range(mini(8, pool.size())):
				var next_e: Node2D = null
				var best_d := INF
				for cand in pool:
					if is_instance_valid(cand) and not used.has(cand.get_instance_id()):
						var d := cur_pos.distance_to(cand.global_position)
						if d < best_d:
							best_d = d
							next_e = cand
				if next_e == null:
					break
				used[next_e.get_instance_id()] = true
				affected += 1
				var next_p := next_e.global_position + Vector2(0.0, -12.0)
				_spawn_vfx_beam(cur_pos, next_p, Color(0.75, 1.15, 1.45))
				_spawn_sheet_vfx(VFX_KINGDOM_ASTRAL_SIGIL, next_e.global_position, 4, 4, 14, 18.0, Vector2.ZERO, Vector2.ONE * 0.55, false, Color(0.85, 1.15, 1.45))
				_hit_enemy_node(next_e, attack_damage * (1.80 + 0.16 * float(b)))
				cur_pos = next_p
			var needy := _find_lowest_hp_ally()
			if needy != null and not needy.is_dead:
				needy.heal(attack_damage * 1.45, self)
			var bm_sb := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if bm_sb:
				bm_sb.add_squad_stamina(20.0)

		CardData.AscendedForm.MYTH_FIVE_FLUSH:
			# Celestial Judgment: Orbital Solar Crown storm across densest pack (3.55x ATK) + +40% Attack Speed Frenzy.
			var center := _find_densest_enemy_center(360.0, 95.0)
			if center == Vector2.ZERO:
				return 0
			_spawn_sheet_vfx(VFX_KINGDOM_CROWN_VOLLEY, center, 6, 6, 34, 20.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color.WHITE)
			_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, center, 4, 4, 14, 16.0, Vector2.ZERO, Vector2.ONE * 1.10, true, Color(0.90, 1.18, 1.4))
			apply_frenzy_buff(1.22, 1.40, 0.0, 4.5)
			for en in _collect_enemies_in_range(360.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 120.0:
					affected += 1
					if en.has_method("apply_vulnerable"):
						en.apply_vulnerable(1.40, 4.5)
					_hit_enemy_node(en, attack_damage * 3.55)

		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Skyline Railshot: Global-range boss sniper beam targeting highest-HP enemy + 35% Vulnerability mark (4.5s).
			var all_e := _collect_enemies_in_range(999.0)
			if all_e.is_empty():
				return 0
			all_e.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var boss := all_e[0]
			affected = 1
			var from_p := global_position + Vector2(0.0, -14.0)
			var to_p := boss.global_position + Vector2(0.0, -12.0)
			_spawn_vfx_beam(from_p, to_p, Color(0.6, 0.95, 1.4, 1.0))
			_spawn_sheet_vfx(VFX_ARCANE_VOLLEY, boss.global_position, 9, 1, 9, 18.0, Vector2.ZERO, Vector2.ONE * 1.45, true, Color(0.6, 0.95, 1.4))
			if boss.has_method("apply_vulnerable"):
				boss.apply_vulnerable(1.35, 4.5)
			_hit_enemy_node(boss, attack_damage * 3.35)

		CardData.AscendedForm.ROYAL_MONARCH:
			# Crown Meteor Volley: 7 rapid homing crown arrows with 48px star-nova splash + 35% attack speed frenzy (4s).
			var targets := _collect_enemies_in_range(340.0)
			if targets.is_empty():
				return 0
			apply_frenzy_buff(1.15, 1.35, 0.0, 4.0)
			affected = targets.size()
			var tw_m := _track_skill_tween(create_tween())
			for idx in range(7):
				if idx > 0:
					tw_m.tween_interval(0.11)
				tw_m.tween_callback(_tick_crown_meteor.bind(idx))
	return maxi(1, affected)


func _tick_verdant_renewal(garden_center: Vector2) -> void:
	if is_dead or not is_inside_tree():
		return
	_spawn_vfx_ring(garden_center, 118.0, Color(0.55, 1.0, 0.72, 0.25))
	for node in get_tree().get_nodes_in_group("player_units"):
		if node is BaseUnit and not node.is_dead and node.global_position.distance_to(garden_center) <= 125.0:
			node.heal(attack_damage * 0.95, self)


func _tick_titan_rupture(ring_r: float, mult: float) -> void:
	if is_dead or not is_inside_tree():
		return
	_spawn_vfx_ring(global_position, ring_r, Color(1.0, 0.72, 0.3, 0.35))
	_spawn_sheet_vfx(VFX_SEISMIC_SHATTER, global_position, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * (ring_r / 46.0), true, Color(1.0, 0.85, 0.5, 0.78))
	for en in _collect_enemies_in_range(ring_r):
		if is_instance_valid(en):
			var push := (en.global_position - global_position)
			var pd := push.normalized() if push.length_squared() > 0.01 else Vector2.RIGHT
			en.global_position = _clamp_to_arena(en.global_position + pd * 16.0)
			var elite_bonus := 1.35 if float(en.get("max_hp")) >= 90.0 else 1.0
			_hit_enemy_node(en, attack_damage * mult * elite_bonus)


func _tick_starfall_barrage(drop_center: Vector2) -> void:
	if is_dead or not is_inside_tree():
		return
	_spawn_vfx_ring(drop_center, 85.0, Color(0.55, 0.9, 1.0, 0.28))
	for arrow_i in range(3):
		var off := Vector2(randf_range(-42.0, 42.0), randf_range(-20.0, 20.0))
		_spawn_projectile_vfx(ARCHER_ARROW_TEX, drop_center + off + Vector2(-12.0, -90.0), drop_center + off, Color(0.8, 1.25, 1.4), 0.72, 1, 1, 1, 0.12)
	for en in get_tree().get_nodes_in_group("enemies"):
		if en is Node2D and is_instance_valid(en) and drop_center.distance_to(en.global_position) <= 88.0:
			_hit_enemy_node(en as Node2D, attack_damage * 0.95)


func _tick_crown_meteor(idx: int) -> void:
	if is_dead or not is_inside_tree():
		return
	var live := _collect_enemies_in_range(340.0)
	if live.is_empty():
		return
	var pick := live[idx % live.size()]
	var dest := pick.global_position + Vector2(0.0, -12.0)
	_spawn_projectile_vfx(ARCHER_ARROW_TEX, global_position + Vector2(0.0, -14.0), dest, Color(1.35, 1.05, 0.45), 0.82, 1, 1, 1, 0.10)
	_spawn_sheet_vfx(VFX_ARCANE_VOLLEY, pick.global_position, 9, 1, 9, 18.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color(1.0, 0.92, 0.55))
	for near_en in live:
		if is_instance_valid(near_en) and near_en.global_position.distance_to(pick.global_position) <= 50.0:
			_hit_enemy_node(near_en, attack_damage * (1.2 if near_en == pick else 0.72))

func _skill_joker_base(is_moon: bool) -> int:
	var enemies := _collect_enemies_in_range(220.0)
	var center := _find_densest_enemy_center(220.0, 75.0)
	if center == Vector2.ZERO:
		center = global_position
	var affected := 0
	if is_moon:
		# Lunar Gambits: Moon vortex slowing & marking enemies + modest sustain.
		_spawn_sheet_vfx(VFX_MOON_JOKER, center, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.25, true, Color.WHITE)
		for en in enemies:
			if is_instance_valid(en) and center.distance_to(en.global_position) <= 88.0:
				affected += 1
				if en.has_method("apply_slow"):
					en.apply_slow(0.55, 2.0)
				if en.has_method("apply_vulnerable"):
					en.apply_vulnerable(1.20, 3.0)
				_hit_enemy_node(en, attack_damage * 1.75)
		heal(attack_damage * 0.9)
	else:
		# Solar Trick: Golden flame burst damaging enemy cluster + squad stamina & ally sustain.
		_spawn_sheet_vfx(VFX_SUN_JOKER, center, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.25, true, Color.WHITE)
		for en in enemies:
			if is_instance_valid(en) and center.distance_to(en.global_position) <= 85.0:
				affected += 1
				_hit_enemy_node(en, attack_damage * 1.65)
				if is_instance_valid(en) and en.has_method("apply_dot"):
					en.apply_dot(attack_damage * 0.45, 2.2, Color(1.2, 0.85, 0.3))
		for node in get_tree().get_nodes_in_group("player_units"):
			if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 105.0:
				affected += 1
				node.heal(attack_damage * 1.1, self)
		var bm := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if bm:
			bm.add_squad_stamina(12.0)
	return maxi(1, affected)


func _skill_evo_sun_joker(_tier_idx: int, form: CardData.AscendedForm) -> int:
	var affected := 0
	var enemies := _collect_enemies_in_range(260.0)
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Golden Juggle: Rapidly juggle 4 solar orbs onto nearest enemies with golden burst splashes.
			for i in range(mini(4, maxi(1, enemies.size()))):
				if enemies.is_empty():
					break
				var en := enemies[i % enemies.size()]
				if is_instance_valid(en):
					affected += 1
					_spawn_projectile_vfx(PROJECTILE_ORB_VFX_SHEET, global_position + Vector2(0.0, -14.0), en.global_position + Vector2(0.0, -12.0), Color(1.25, 0.92, 0.35), 0.8, 3, 3, 8, 0.12)
					_spawn_sheet_vfx(VFX_SUN_JOKER, en.global_position, 9, 1, 9, 17.0, Vector2.ZERO, Vector2.ONE * 1.0, true, Color.WHITE)
					_hit_enemy_node(en, attack_damage * 1.85)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.5, 2.5, Color(1.25, 0.82, 0.25))
		CardData.AscendedForm.GREATER_FLUSH:
			# Sunfire Encore: Empower allies with haste + solar heal & blast nearby foes.
			_spawn_sheet_vfx(VFX_SUN_JOKER, global_position, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.4, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 145.0:
					affected += 1
					node.heal(attack_damage * 1.45, self)
					node.apply_frenzy_buff(1.22, 1.25, 0.0, 3.5)
			for en in enemies:
				if is_instance_valid(en) and global_position.distance_to(en.global_position) <= 115.0:
					affected += 1
					_hit_enemy_node(en, attack_damage * 1.75)
		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Dawn Finale: Solar nova on densest cluster + burn DoT + +18 Squad Stamina.
			var center := _find_densest_enemy_center(260.0, 85.0)
			if center == Vector2.ZERO:
				center = global_position
			_spawn_sheet_vfx(VFX_SUN_JOKER, center, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.65, true, Color.WHITE)
			for en in enemies:
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 98.0:
					affected += 1
					_hit_enemy_node(en, attack_damage * 2.4)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.7, 3.0, Color(1.3, 0.85, 0.3))
			var bm := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if bm:
				bm.add_squad_stamina(18.0)
		CardData.AscendedForm.FOUR_KIND_CHAMPION:
			# Chamberlain's Decree: Solar Mandate buffing allies with ATK/SPD Frenzy + +16 Stamina + 2.15x ATK blast.
			_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, global_position, 4, 4, 14, 15.0, Vector2.ZERO, Vector2.ONE * 0.90, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 145.0:
					affected += 1
					node.apply_frenzy_buff(1.20, 1.24, 0.0, 3.8)
			for en in enemies:
				if is_instance_valid(en) and global_position.distance_to(en.global_position) <= 125.0:
					affected += 1
					_hit_enemy_node(en, attack_damage * 2.15)
			var bm_cd := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if bm_cd:
				bm_cd.add_squad_stamina(16.0)
		CardData.AscendedForm.MYTH_FIVE_KIND:
			# Imperial Solar Mandate: Cathedral Light shields on allies + cluster obliteration + Burn.
			var center := _find_densest_enemy_center(270.0, 90.0)
			if center == Vector2.ZERO:
				center = global_position
			_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, center, 4, 4, 14, 15.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 165.0:
					affected += 1
					node.apply_thorns_shield(attack_damage * 2.4, 0.35, 4.0)
			for en in enemies:
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 105.0:
					affected += 1
					_hit_enemy_node(en, attack_damage * 2.75)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.75, 3.0, Color(1.3, 0.85, 0.3))
		CardData.AscendedForm.MYTH_FOUR_FLUSH:
			# Augustus Sunburst: Royal Crown Volleys on top 4 threats + mend allies.
			enemies.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			for i in range(mini(4, enemies.size())):
				var en := enemies[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_sheet_vfx(VFX_KINGDOM_CROWN_VOLLEY, en.global_position, 6, 6, 34, 20.0, Vector2.ZERO, Vector2.ONE * 0.75, true, Color.WHITE)
					_hit_enemy_node(en, attack_damage * 2.55)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 160.0:
					affected += 1
					node.heal(attack_damage * 1.65, self)
		CardData.AscendedForm.MYTH_FLUSH_HOUSE:
			# Sovereign Crownblaze: Mandate pillars on top 3 threats + squad-wide heal + haste.
			enemies.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			for i in range(mini(3, enemies.size())):
				var en := enemies[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, en.global_position, 4, 4, 14, 16.0, Vector2.ZERO, Vector2.ONE * 0.90, true, Color.WHITE)
					_hit_enemy_node(en, attack_damage * 3.0)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.80, 3.0, Color(1.3, 0.88, 0.3))
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					affected += 1
					node.heal(attack_damage * 2.2, self)
					node.apply_frenzy_buff(1.22, 1.28, 0.0, 4.0)
		CardData.AscendedForm.MYTH_FIVE_FLUSH:
			# Sol Invictus Cataclysm: Arena-wide Solar Judgment healing all allies & obliterating cluster.
			var center := _find_densest_enemy_center(320.0, 100.0)
			if center == Vector2.ZERO:
				center = global_position
			_spawn_sheet_vfx(VFX_KINGDOM_SOLAR_MANDATE, center, 4, 4, 14, 15.0, Vector2.ZERO, Vector2.ONE * 1.40, true, Color.WHITE)
			_spawn_sheet_vfx(VFX_KINGDOM_CATHEDRAL_LIGHT, global_position, 4, 4, 14, 15.0, Vector2(0.0, -12.0), Vector2.ONE * 1.25, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					affected += 1
					node.heal(attack_damage * 2.6, self)
					node.apply_frenzy_buff(1.30, 1.38, 0.25, 4.5)
			for en in _collect_enemies_in_range(320.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 130.0:
					affected += 1
					_hit_enemy_node(en, attack_damage * 3.7)
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Helios Carnival: Detonate top 2 enemies + cloak allies in solar thorns barriers.
			enemies.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			for i in range(mini(2, enemies.size())):
				var en := enemies[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_sheet_vfx(VFX_SUN_JOKER, en.global_position, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.55, true, Color.WHITE)
					_hit_enemy_node(en, attack_damage * 2.6)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead and global_position.distance_to(node.global_position) <= 155.0:
					affected += 1
					node.apply_thorns_shield(attack_damage * 1.9, 0.38, 4.0)
		CardData.AscendedForm.ROYAL_MONARCH:
			# Supernova Jest: Squad-wide Solar Frenzy + massive supernova on cluster.
			var center := _find_densest_enemy_center(280.0, 95.0)
			if center == Vector2.ZERO:
				center = global_position
			_spawn_sheet_vfx(VFX_SUN_JOKER, center, 9, 1, 9, 14.0, Vector2.ZERO, Vector2.ONE * 2.1, true, Color.WHITE)
			for node in get_tree().get_nodes_in_group("player_units"):
				if node is BaseUnit and not node.is_dead:
					affected += 1
					node.heal(attack_damage * 1.8, self)
					node.apply_frenzy_buff(1.28, 1.32, 0.25, 4.2)
			for en in _collect_enemies_in_range(280.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 120.0:
					affected += 1
					_hit_enemy_node(en, attack_damage * 3.15)
					if is_instance_valid(en) and en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.85, 3.2, Color(1.3, 0.85, 0.25))
	return maxi(1, affected)


func _skill_evo_moon_joker(_tier_idx: int, form: CardData.AscendedForm) -> int:
	var affected := 0
	var enemies := _collect_enemies_in_range(260.0)
	match form:
		CardData.AscendedForm.STRAIGHT_AVATAR:
			# Crescent Illusion: Blink behind nearest enemy, unleash lunar slash & slow.
			var target := _find_nearest_enemy()
			if target != null:
				var dir := (target.global_position - global_position).normalized() if global_position.distance_to(target.global_position) > 1.0 else Vector2.RIGHT
				var jump := _clamp_to_arena(target.global_position + dir * 20.0)
				_spawn_dash_afterimages(global_position, jump)
				global_position = jump
				_spawn_sheet_vfx(VFX_MOON_JOKER, jump, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.25, true, Color.WHITE)
				for en in enemies:
					if is_instance_valid(en) and jump.distance_to(en.global_position) <= 82.0:
						affected += 1
						if en.has_method("apply_slow"):
							en.apply_slow(0.45, 2.0)
						_hit_enemy_node(en, attack_damage * 2.0)
		CardData.AscendedForm.GREATER_FLUSH:
			# Umbral Waltz: Chain beams through top 3 enemies + Vulnerability + Slow.
			enemies.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var prev := global_position + Vector2(0.0, -12.0)
			for i in range(mini(3, enemies.size())):
				var en := enemies[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_vfx_beam(prev, en.global_position + Vector2(0.0, -12.0), Color(0.75, 0.55, 1.35))
					_spawn_sheet_vfx(VFX_MOON_JOKER, en.global_position, 9, 1, 9, 16.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color.WHITE)
					if en.has_method("apply_slow"):
						en.apply_slow(0.50, 2.2)
					if en.has_method("apply_vulnerable"):
						en.apply_vulnerable(1.30, 4.0)
					_hit_enemy_node(en, attack_damage * 1.95)
					prev = en.global_position + Vector2(0.0, -12.0)
		CardData.AscendedForm.FULL_HOUSE_PARAGON:
			# Midnight Trick: Gravity rift pulling enemies inward into lunar burst & siphoning HP.
			_spawn_sheet_vfx(VFX_MOON_JOKER, global_position, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.55, true, Color.WHITE)
			var total_dmg := 0.0
			for en in enemies:
				if is_instance_valid(en) and global_position.distance_to(en.global_position) <= 145.0:
					affected += 1
					en.global_position = _clamp_to_arena(global_position + (en.global_position - global_position).limit_length(18.0))
					var dealt := attack_damage * 2.25
					total_dmg += dealt
					_hit_enemy_node(en, dealt)
			heal(maxf(attack_damage, total_dmg * 0.30))
		CardData.AscendedForm.FOUR_KIND_CHAMPION:
			# Astrolabe Sigil: Pull foes within 155px inward into astral burst + Slow + 30% Vuln.
			_spawn_sheet_vfx(VFX_KINGDOM_ASTRAL_SIGIL, global_position, 4, 4, 14, 17.0, Vector2.ZERO, Vector2.ONE * 0.90, true, Color.WHITE)
			for en in enemies:
				if is_instance_valid(en) and global_position.distance_to(en.global_position) <= 155.0:
					affected += 1
					en.global_position = _clamp_to_arena(global_position + (en.global_position - global_position).limit_length(22.0))
					if en.has_method("apply_slow"):
						en.apply_slow(0.45, 2.0)
					if en.has_method("apply_vulnerable"):
						en.apply_vulnerable(1.30, 3.8)
					_hit_enemy_node(en, attack_damage * 2.15)
		CardData.AscendedForm.MYTH_FIVE_KIND:
			# Astral Convergence: Chain Astral Sigil lightning across top 5 foes + siphon 30% HP.
			enemies.sort_custom(func(a, b): return float(a.get("hp")) > float(b.get("hp")))
			var prev := global_position + Vector2(0.0, -12.0)
			var total_d := 0.0
			for i in range(mini(5, enemies.size())):
				var en := enemies[i]
				if is_instance_valid(en):
					affected += 1
					_spawn_vfx_beam(prev, en.global_position + Vector2(0.0, -12.0), Color(0.75, 0.58, 1.4))
					_spawn_sheet_vfx(VFX_KINGDOM_ASTRAL_SIGIL, en.global_position, 4, 4, 14, 18.0, Vector2.ZERO, Vector2.ONE * 0.65, false, Color.WHITE)
					var d := attack_damage * 2.45
					total_d += d
					_hit_enemy_node(en, d)
					prev = en.global_position + Vector2(0.0, -12.0)
			heal(total_d * 0.30)
		CardData.AscendedForm.MYTH_FOUR_FLUSH:
			# Hierophant Requiem: Abyssal Crown granting 45% DR + chilling curse across 135px.
			_spawn_sheet_vfx(VFX_KINGDOM_ABYSSAL_CROWN, global_position, 4, 3, 12, 15.0, Vector2.ZERO, Vector2.ONE * 1.10, true, Color.WHITE)
			apply_defense_buff(0.45, 4.0)
			for en in enemies:
				if is_instance_valid(en) and global_position.distance_to(en.global_position) <= 135.0:
					affected += 1
					if en.has_method("apply_slow"):
						en.apply_slow(0.30, 2.8)
					if en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.70, 2.8, Color(0.72, 0.55, 1.35))
					_hit_enemy_node(en, attack_damage * 2.9)
		CardData.AscendedForm.MYTH_FLUSH_HOUSE:
			# Void Oracle Singularity: Abyssal gravity collapse dealing missing-HP execute damage + +20 Stamina.
			var center := _find_densest_enemy_center(280.0, 95.0)
			if center == Vector2.ZERO:
				center = global_position
			_spawn_sheet_vfx(VFX_KINGDOM_ABYSSAL_CROWN, center, 4, 3, 12, 15.0, Vector2.ZERO, Vector2.ONE * 1.25, true, Color.WHITE)
			for en in _collect_enemies_in_range(290.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 165.0:
					affected += 1
					en.global_position = _clamp_to_arena(center + (en.global_position - center).limit_length(24.0))
					var mr := clampf(1.0 - float(en.get("hp")) / maxf(1.0, float(en.get("max_hp"))), 0.0, 1.0)
					_hit_enemy_node(en, attack_damage * (2.7 + mr * 1.4))
			var bm_vo := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
			if bm_vo:
				bm_vo.add_squad_stamina(20.0)
		CardData.AscendedForm.MYTH_FIVE_FLUSH:
			# Astral Eternity: Twin Abyssal-Astral apocalypses + 50% Vulnerability + Dash reset + Frenzy.
			var center := _find_densest_enemy_center(320.0, 100.0)
			if center == Vector2.ZERO:
				center = global_position
			_spawn_sheet_vfx(VFX_KINGDOM_ABYSSAL_CROWN, center, 4, 3, 12, 15.0, Vector2.ZERO, Vector2.ONE * 1.35, true, Color.WHITE)
			_spawn_sheet_vfx(VFX_KINGDOM_ASTRAL_SIGIL, center, 4, 4, 14, 17.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color.WHITE)
			for en in _collect_enemies_in_range(320.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 135.0:
					affected += 1
					if en.has_method("apply_vulnerable"):
						en.apply_vulnerable(1.50, 4.5)
					_hit_enemy_node(en, attack_damage * 3.85)
			apply_frenzy_buff(1.30, 1.40, 0.30, 4.5)
			dash_cooldown = 0.0
		CardData.AscendedForm.STRAIGHT_FLUSH_SOVEREIGN:
			# Nightfall Masquerade: Warp into densest pack with 45% Damage Reduction & chilling curse.
			var center := _find_densest_enemy_center(260.0, 85.0)
			if center == Vector2.ZERO:
				center = global_position
			var warp_p := _clamp_to_arena(center)
			_spawn_dash_afterimages(global_position, warp_p)
			global_position = warp_p
			apply_defense_buff(0.45, 4.0)
			_spawn_sheet_vfx(VFX_MOON_JOKER, warp_p, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * 1.75, true, Color.WHITE)
			for en in _collect_enemies_in_range(260.0):
				if is_instance_valid(en) and warp_p.distance_to(en.global_position) <= 105.0:
					affected += 1
					if en.has_method("apply_slow"):
						en.apply_slow(0.30, 2.8)
					if en.has_method("apply_dot"):
						en.apply_dot(attack_damage * 0.65, 2.8, Color(0.65, 0.55, 1.3))
					_hit_enemy_node(en, attack_damage * 2.65)
		CardData.AscendedForm.ROYAL_MONARCH:
			# Eclipse Apocalypse: Twin lunar cataclysm rifts + Vulnerability + dash reset + frenzy.
			var center := _find_densest_enemy_center(280.0, 95.0)
			if center == Vector2.ZERO:
				center = global_position
			_spawn_sheet_vfx(VFX_MOON_JOKER, center, 9, 1, 9, 14.0, Vector2.ZERO, Vector2.ONE * 2.05, true, Color.WHITE)
			for en in _collect_enemies_in_range(280.0):
				if is_instance_valid(en) and center.distance_to(en.global_position) <= 125.0:
					affected += 1
					if en.has_method("apply_vulnerable"):
						en.apply_vulnerable(1.45, 4.5)
					_hit_enemy_node(en, attack_damage * 3.25)
			apply_frenzy_buff(1.25, 1.35, 0.25, 4.2)
			dash_cooldown = 0.0
	return maxi(1, affected)


# --- 4 SUIT SIGNATURE SKILLS ---

# 1. SPADE: Shadow Blink (Teleport behind nearest enemy within 150px & deal 2.2x backstab)
func _skill_shadow_blink() -> int:
	if stationed_on_tower:
		return 0
	var target := _find_nearest_enemy()
	if not target:
		if ai_controller and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
		return 0
	
	var dist := global_position.distance_to(target.global_position)
	if dist > 172.0 or dist < 24.0:
		if ai_controller and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
		return 0

	var dir := (target.global_position - global_position).normalized()
	global_position = _clamp_to_arena(target.global_position + dir * 18.0)
	_spawn_sheet_vfx(VFX_SHADOW_SLASH, global_position, 9, 1, 9, 18.0, Vector2.ZERO, Vector2.ONE * 1.15, true, Color.WHITE)
	
	if target.has_method("take_damage"):
		var killed: bool = _deal_enemy_damage(target, attack_damage * 2.2 * _skill_power_mult)
		if ai_controller:
			# Bonus scaling for long-range gap-close assassination
			var range_bonus := clampf(dist / 150.0, 0.5, 1.0)
			if ai_controller.has_method("reward_skill_value"):
				ai_controller.reward_skill_value(0.8 * range_bonus)
			if killed and ai_controller.has_method("reward_kill"):
				ai_controller.reward_kill()
		if killed:
			_on_unit_killed_enemy()
				
	# Whiff if target is out of range (>150px) OR wasted when already standing right in melee (<35px)
	return 1

# 2. HEART: Solar Pulse (AoE heal wave restoring HP to all allies within 90px)
func _skill_solar_pulse() -> int:
	_spawn_phoenix_heal_vfx(global_position, 90.0)
	var healed_count := 0
	var urgency_bonus := 0.0
	var heal_amount := attack_damage * 1.6
	
	for node in get_tree().get_nodes_in_group("player_units"):
		if node is BaseUnit:
			var ally := node as BaseUnit
			if not ally.is_dead and global_position.distance_to(ally.global_position) <= 90.0:
				var missing_ratio := 1.0 - (ally.hp / maxf(1.0, ally.max_hp))
				# Only count meaningful heals (ally missing at least 10% HP)
				if missing_ratio >= 0.10:
					ally.heal(heal_amount, self)
					_spawn_healing_ember_vfx(ally)
					healed_count += 1
					# Extra credit for saving critically low-HP allies (<50% HP)
					urgency_bonus += 0.45 if missing_ratio > 0.50 else 0.0
	
	if ai_controller:
		if healed_count > 0 and ai_controller.has_method("reward_skill_value"):
			ai_controller.reward_skill_value((0.75 * healed_count) + urgency_bonus)
		elif healed_count == 0 and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.7)
			
	return healed_count

# 3. CLUB: Seismic Slam (AoE stun/knockback + 1.5x damage to all enemies within 60px)
func _skill_seismic_slam() -> int:
	_spawn_sheet_vfx(VFX_SEISMIC_SHATTER, global_position, 9, 1, 9, 15.0, Vector2.ZERO, Vector2.ONE * (60.0 / 44.0), true, Color(1.0, 1.0, 1.0, 0.92))
	var hit_count := 0
	
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node):
			var enemy := node as Node2D
			var to_enemy: Vector2 = enemy.global_position - global_position
			if to_enemy.length() <= 60.0:
				hit_count += 1
				var push_dir := to_enemy.normalized() if to_enemy.length() > 0.01 else Vector2.RIGHT
				enemy.global_position += push_dir * 24.0
				if enemy.has_method("apply_slow"):
					enemy.apply_slow(0.55, 1.8)
				if enemy.has_method("take_damage"):
					var killed: bool = _deal_enemy_damage(enemy, attack_damage * 1.5 * _skill_power_mult)
					if killed:
						_on_unit_killed_enemy()
					if killed and ai_controller and ai_controller.has_method("reward_kill"):
						ai_controller.reward_kill()
	
	if ai_controller:
		if hit_count > 0 and ai_controller.has_method("reward_skill_value"):
			# Quadratic crowd bonus: hitting 3+ enemies pays way more than hitting 1 stray goblin
			var crowd_bonus := 0.25 * maxf(0, hit_count - 1)
			ai_controller.reward_skill_value((0.65 * hit_count) + crowd_bonus)
		elif hit_count == 0 and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
			
	return hit_count

# 4. DIAMOND: Piercing Volley (Line-piercing arcane shot hitting all enemies along a 170px beam)
func _skill_piercing_volley() -> int:
	var target := _find_nearest_enemy()
	if not target or global_position.distance_to(target.global_position) > 170.0:
		if ai_controller and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
		return 0
	
	var aim_dir := (target.global_position - global_position).normalized()
	var end_pos := global_position + aim_dir * 170.0
	_spawn_vfx_beam(global_position, end_pos, Color(0.3, 0.9, 1.0, 0.9))
	
	var hit_count := 0
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node):
			var enemy := node as Node2D
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(enemy.global_position, global_position, end_pos)
			if enemy.global_position.distance_to(closest) <= 18.0:
				hit_count += 1
				_spawn_sheet_vfx(VFX_ARCANE_VOLLEY, enemy.global_position, 9, 1, 9, 18.0, Vector2.ZERO, Vector2.ONE * 1.1, true, Color.WHITE)
				if enemy.has_method("take_damage"):
					var killed: bool = _deal_enemy_damage(enemy, attack_damage * 1.4 * _skill_power_mult)
					if killed:
						_on_unit_killed_enemy()
					if killed and ai_controller and ai_controller.has_method("reward_kill"):
						ai_controller.reward_kill()
	
	if ai_controller:
		if hit_count > 0 and ai_controller.has_method("reward_skill_value"):
			# Multi-pierce bonus: rewards lining up 2-3 enemies in a straight line!
			var pierce_bonus := 0.35 * maxf(0, hit_count - 1)
			ai_controller.reward_skill_value((0.70 * hit_count) + pierce_bonus)
		elif hit_count == 0 and ai_controller.has_method("reward_skill_whiff"):
			ai_controller.reward_skill_whiff(0.6)
			
	return hit_count

func _spawn_healing_ember_vfx(target_unit: Node2D) -> void:
	if is_training_unit or not is_inside_tree():
		return
	var anim := AnimatedSprite2D.new()
	anim.set_meta("heal_ember_vfx", true)
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anim.sprite_frames = _get_heal_ember_frames()
	anim.z_index = 6
	anim.offset = Vector2(0.0, -22.0)
	var parent_target: Node = target_unit if (target_unit != null and is_instance_valid(target_unit)) else get_parent()
	if parent_target == null:
		return
	if parent_target != target_unit:
		anim.global_position = target_unit.global_position if (target_unit != null and is_instance_valid(target_unit)) else global_position
	parent_target.add_child(anim)
	anim.play("embers")
	anim.animation_finished.connect(func():
		if is_instance_valid(anim):
			anim.queue_free()
	)


static var _heal_ember_frames: SpriteFrames = null


static func _get_heal_ember_frames() -> SpriteFrames:
	if _heal_ember_frames != null:
		return _heal_ember_frames
	var sf := SpriteFrames.new()
	sf.add_animation("embers")
	sf.set_animation_speed("embers", 13.0)
	sf.set_animation_loop("embers", false)
	var w := 48
	var h := 56
	# Rising smoke wisps + glowing golden/emerald healing embers
	var wisp_specs := [
		[-7.0, 44.0, 14.0, 3.8, 0.0],
		[6.0, 46.0, 10.0, 3.5, 1.9],
		[0.0, 48.0, 20.0, 4.2, 3.4],
	]
	var spark_specs := [
		[-11.0, 45.0, 12.0, 0.0, true],
		[10.0, 47.0, 9.0, 1.2, false],
		[-4.0, 49.0, 5.0, 2.3, true],
		[5.0, 44.0, 15.0, 3.7, false],
		[-14.0, 41.0, 18.0, 4.6, false],
		[13.0, 40.0, 16.0, 5.2, true],
		[1.0, 42.0, 8.0, 2.8, false],
	]
	for f in range(10):
		var t := float(f) / 9.0
		var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		var wisp_fade := clampf(sin(t * PI) * 1.15, 0.0, 0.92)
		for sp in wisp_specs:
			var bx := 24.0 + float(sp[0]) + sin(t * 5.2 + float(sp[4])) * 3.8
			var by := lerpf(float(sp[1]), float(sp[2]), t)
			var rad := float(sp[3]) * lerpf(0.85, 1.35, t)
			var r_i := int(ceil(rad + 1.0))
			for dy in range(-r_i, r_i + 1):
				for dx in range(-r_i, r_i + 1):
					var d := sqrt(float(dx * dx + dy * dy))
					if d > rad + 0.5:
						continue
					var px := int(round(bx)) + dx
					var py := int(round(by)) + dy
					if px < 0 or px >= w or py < 0 or py >= h:
						continue
					var col := Color(0.92, 1.0, 0.88, wisp_fade * 0.72) if d <= rad * 0.62 else Color(0.32, 0.72, 0.44, wisp_fade * 0.52)
					var cur := img.get_pixel(px, py)
					if col.a > cur.a:
						img.set_pixel(px, py, col)
		for em in spark_specs:
			var et := clampf(t * 1.12 - float(em[3]) * 0.03, 0.0, 1.0)
			if et <= 0.0 or et >= 1.0:
				continue
			var sx := int(round(24.0 + float(em[0]) + sin(et * 6.0 + float(em[3])) * 2.5))
			var sy := int(round(lerpf(float(em[1]), float(em[2]), et)))
			var glow_a := clampf(sin(et * PI) * 1.25, 0.0, 1.0)
			var core := Color(1.0, 0.98, 0.68, glow_a) if bool(em[4]) else Color(0.68, 1.0, 0.78, glow_a)
			var halo := Color(0.98, 0.78, 0.25, glow_a * 0.78) if bool(em[4]) else Color(0.28, 0.88, 0.48, glow_a * 0.78)
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					if absi(ox) + absi(oy) > 1:
						continue
					var px := sx + ox
					var py := sy + oy
					if px >= 0 and px < w and py >= 0 and py < h:
						img.set_pixel(px, py, core if (ox == 0 and oy == 0) else halo)
		sf.add_frame("embers", ImageTexture.create_from_image(img))
	_heal_ember_frames = sf
	return _heal_ember_frames


func _spawn_phoenix_heal_vfx(center: Vector2, radius: float) -> void:
	# Dedicated 2:1 isometric golden aura rendered softly on GroundVFX behind all units,
	# with a crisp opaque black outer border shader while keeping the interior dim.
	var aura_scale: float = radius / 54.0
	var vfx := _spawn_sheet_vfx(
		PHOENIX_HEAL_AURA_SHEET,
		center,
		4,
		3,
		12,
		12.0,
		Vector2(0.0, -16.0),
		Vector2.ONE * aura_scale,
		true,
		Color(1.15, 1.04, 0.84, 0.52)
	)
	if vfx != null:
		if _phoenix_aura_shader == null:
			_phoenix_aura_shader = Shader.new()
			_phoenix_aura_shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.05) {
		discard;
	}
	vec2 px = TEXTURE_PIXEL_SIZE * 2.0;
	float edge = min(
		min(texture(TEXTURE, UV + vec2(px.x, 0.0)).a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a),
		min(texture(TEXTURE, UV + vec2(0.0, px.y)).a, texture(TEXTURE, UV - vec2(0.0, px.y)).a)
	);
	if (edge < 0.08) {
		float fade = clamp(COLOR.a / 0.52, 0.0, 1.0);
		COLOR = vec4(0.03, 0.02, 0.03, 0.95 * fade);
	} else {
		COLOR = tex * COLOR;
	}
}
"""
		var mat := ShaderMaterial.new()
		mat.shader = _phoenix_aura_shader
		vfx.material = mat


func _resolve_ground_vfx_layer() -> Node:
	var scene := get_tree().current_scene
	if scene:
		var layer := scene.get_node_or_null("GroundVFX")
		if layer != null:
			return layer
	var ancestor: Node = get_parent()
	while ancestor != null:
		var layer := ancestor.get_node_or_null("GroundVFX")
		if layer != null:
			return layer
		ancestor = ancestor.get_parent()
	return null


func _update_wing_wind(delta: float) -> void:
	if is_dead or is_training_unit or card_data == null:
		return
	var is_phoenix := (card_data.suit == CardData.Suit.HEART)
	var is_wyvern := (card_data.suit == CardData.Suit.SPADE)
	if not is_phoenix and not is_wyvern:
		return

	var is_dashing := (_action_anim == "dash") or (_dash_tween != null and _dash_tween.is_valid())
	var is_flying_move := (velocity.length() > 5.0) or is_dashing
	if is_wyvern and not is_flying_move:
		# Reset so the next takeoff wingbeat puffs immediately.
		_wing_wind_timer = 0.0
		return

	_wing_wind_timer -= delta
	if _wing_wind_timer <= 0.0:
		_wing_wind_timer = 0.26 if is_flying_move else 0.42
		_spawn_wing_wind_gust(is_wyvern)


func _get_wing_wind_frames() -> SpriteFrames:
	if _wing_wind_frames != null:
		return _wing_wind_frames
	var sf := SpriteFrames.new()
	sf.add_animation("gust")
	sf.set_animation_speed("gust", 18.0)
	sf.set_animation_loop("gust", false)
	var w := 56
	var h := 28
	var cx := 28.0
	var cy := 14.0
	# 3 staggered isometric wind arcs (front-right, front-left, back-top)
	var arc_spans := [
		[0.25, 1.35],
		[1.95, 3.05],
		[3.90, 5.45],
	]
	for f in range(8):
		var t := float(f) / 7.0
		var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		var rx := lerpf(9.0, 24.0, t)
		var ry := rx * 0.5
		var alpha := (1.0 - t * 0.85) * 0.85
		var rim_col := Color(0.16, 0.20, 0.28, alpha * 0.55)
		var main_col := Color(1.0, 1.0, 1.0, alpha)
		var soft_col := Color(0.92, 0.96, 1.0, alpha * 0.65)
		# Pass 1: subtle 1px shadow rim below the wind arcs for crispness over pale stone
		for span in arc_spans:
			var a0: float = float(span[0]) + t * 0.18
			var a1: float = float(span[1]) + t * 0.18
			var steps := 24
			for s in range(steps + 1):
				var frac := float(s) / float(steps)
				var ang := lerpf(a0, a1, frac)
				var px := int(round(cx + cos(ang) * rx))
				var py := int(round(cy + sin(ang) * ry)) + 1
				if px >= 0 and px < w and py >= 0 and py < h:
					img.set_pixel(px, py, rim_col)
		# Pass 2: bright outer wind streaks + trailing secondary inner streaks
		for idx in range(arc_spans.size()):
			var span: Array = arc_spans[idx]
			var a0: float = float(span[0]) + t * 0.18
			var a1: float = float(span[1]) + t * 0.18
			var steps := 28
			for s in range(steps + 1):
				var frac := float(s) / float(steps)
				var ang := lerpf(a0, a1, frac)
				var px := int(round(cx + cos(ang) * rx))
				var py := int(round(cy + sin(ang) * ry))
				if px >= 0 and px < w and py >= 0 and py < h:
					# Taper ends of each wind arc for sharp brushstroke tips
					var is_tip := (s <= 2 or s >= steps - 2)
					img.set_pixel(px, py, soft_col if is_tip else main_col)
				if f >= 1 and rx > 12.0 and s >= 4 and s <= steps - 4:
					var irx := rx - 4.0
					var iry := irx * 0.5
					var ipx := int(round(cx + cos(ang + 0.12) * irx))
					var ipy := int(round(cy + sin(ang + 0.12) * iry))
					if ipx >= 0 and ipx < w and ipy >= 0 and ipy < h:
						img.set_pixel(ipx, ipy, soft_col)
		var tex := ImageTexture.create_from_image(img)
		sf.add_frame("gust", tex)
	_wing_wind_frames = sf
	return _wing_wind_frames


func _spawn_wing_wind_gust(is_wyvern: bool) -> void:
	var target_layer: Node = _resolve_ground_vfx_layer()
	if target_layer == null:
		target_layer = get_parent()
	if target_layer == null:
		return

	var gust := AnimatedSprite2D.new()
	gust.set_meta("wing_wind_gust", true)
	gust.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gust.sprite_frames = _get_wing_wind_frames()
	var gust_scale := clampf(scale.x / ARENA_ACTOR_SCALE, 0.85, 1.35)
	gust.scale = Vector2.ONE * gust_scale
	gust.flip_h = randf() < 0.5
	gust.modulate = Color(0.86, 0.92, 1.0, 0.82) if is_wyvern else Color(1.0, 0.96, 0.82, 0.82)
	if target_layer == get_parent():
		gust.z_index = -5
	gust.global_position = global_position + Vector2(randf_range(-1.5, 1.5), 3.0 + randf_range(-0.8, 0.8))
	target_layer.add_child(gust)
	gust.play("gust")
	gust.animation_finished.connect(func():
		if is_instance_valid(gust):
			gust.queue_free()
	)


func _spawn_sheet_vfx(sheet: Texture2D, world_pos: Vector2, hframes: int, vframes: int, frame_count: int, fps: float, vfx_offset: Vector2, vfx_scale: Vector2, on_ground: bool, tint: Color) -> AnimatedSprite2D:
	var target_layer: Node = _resolve_ground_vfx_layer() if on_ground else null
	if target_layer == null:
		target_layer = get_parent()
	return _spawn_sheet_vfx_on(target_layer, get_parent(), sheet, world_pos, hframes, vframes, frame_count, fps, vfx_offset, vfx_scale, on_ground, tint)


static func _get_cached_vfx_frames(sheet: Texture2D, hframes: int, vframes: int, frame_count: int, fps: float, should_loop: bool = false) -> SpriteFrames:
	var key := "%s|%d|%d|%d|%d|%d" % [sheet.resource_path, hframes, vframes, frame_count, int(round(fps * 10.0)), 1 if should_loop else 0]
	if _vfx_sf_cache.has(key):
		return _vfx_sf_cache[key]
	var sf := SpriteFrames.new()
	_add_sheet_animation_to(sf, "play", sheet, hframes, vframes, frame_count, fps, should_loop)
	_vfx_sf_cache[key] = sf
	return sf


static func _spawn_sheet_vfx_on(target_layer: Node, fallback_parent: Node, sheet: Texture2D, world_pos: Vector2, hframes: int, vframes: int, frame_count: int, fps: float, vfx_offset: Vector2, vfx_scale: Vector2, on_ground: bool, tint: Color) -> AnimatedSprite2D:
	if sheet == null or _active_vfx_count >= 38:
		return null
	var host: Node = target_layer if target_layer != null and is_instance_valid(target_layer) else fallback_parent
	if host == null or not is_instance_valid(host):
		return null

	var sf := _get_cached_vfx_frames(sheet, hframes, vframes, frame_count, fps, false)
	var vfx := AnimatedSprite2D.new()
	_active_vfx_count += 1
	vfx.tree_exited.connect(func(): _active_vfx_count = maxi(0, _active_vfx_count - 1))
	vfx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vfx.sprite_frames = sf
	vfx.offset = vfx_offset
	vfx.scale = vfx_scale
	vfx.modulate = tint
	if on_ground and host == fallback_parent:
		vfx.z_index = -5
	elif not on_ground:
		vfx.z_index = -1
	vfx.global_position = world_pos
	host.add_child(vfx)
	vfx.play("play")
	vfx.animation_finished.connect(vfx.queue_free)
	return vfx


func _spawn_vfx_ring(center: Vector2, radius: float, color: Color) -> void:
	var layer := _resolve_ground_vfx_layer()
	var host: Node = layer if layer != null else get_parent()
	if host == null:
		return
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(16):
		var angle := (TAU / 16.0) * i
		pts.append(Vector2(cos(angle) * radius, sin(angle) * radius * 0.5)) # 2:1 isometric ellipse!
	poly.polygon = pts
	poly.color = color
	poly.global_position = center
	if host == get_parent():
		poly.z_index = -5
	host.add_child(poly)
	var tween := poly.create_tween()
	tween.tween_property(poly, "modulate:a", 0.0, 0.25)
	tween.tween_callback(poly.queue_free)

func _spawn_vfx_beam(from_pos: Vector2, to_pos: Vector2, color: Color) -> void:
	var layer := _resolve_ground_vfx_layer()
	var host: Node = layer if layer != null else get_parent()
	if host == null:
		return
	var line := Line2D.new()
	line.add_point(from_pos)
	line.add_point(to_pos)
	line.width = 4.0
	line.default_color = color
	if host == get_parent():
		line.z_index = -5
	host.add_child(line)
	var tween := line.create_tween()
	tween.tween_property(line, "modulate:a", 0.0, 0.22)
	tween.tween_callback(line.queue_free)

# --- STANDALONE HEURISTIC FALLBACK ---

func _apply_fallback_tactics() -> void:
	if not card_data:
		desired_move_dir = Vector2.ZERO
		return
	
	var enemy := _find_nearest_enemy()
	if stance == CombatStance.STAY:
		if enemy != null and global_position.distance_to(enemy.global_position) <= STAY_TRIGGER_RADIUS:
			var to_e := enemy.global_position - global_position
			var dist_s := to_e.length()
			if card_data.suit == CardData.Suit.DIAMOND and dist_s <= attack_range:
				desired_move_dir = Vector2.ZERO
			else:
				desired_move_dir = to_e.normalized() if dist_s > attack_range * 0.90 else Vector2.ZERO
			if skill_cooldown <= 0.0 and dist_s <= STAY_TRIGGER_RADIUS:
				trigger_skill()
		else:
			desired_move_dir = Vector2.ZERO
		return
	if card_data.is_joker:
		if enemy:
			var to_enemy := enemy.global_position - global_position
			var dist := to_enemy.length()
			if dist < 68.0:
				desired_move_dir = -to_enemy.normalized()
			elif dist > attack_range * 0.9:
				desired_move_dir = to_enemy.normalized()
			else:
				desired_move_dir = Vector2.ZERO
			if skill_cooldown <= 0.0 and dist <= 185.0:
				trigger_skill()
		else:
			desired_move_dir = Vector2.ZERO
		return
	match card_data.suit:
		CardData.Suit.CLUB:
			if enemy:
				var to_enemy := enemy.global_position - global_position
				desired_move_dir = _steer_with_nav(enemy.global_position) if to_enemy.length() > attack_range * 0.8 else Vector2.ZERO
				if skill_cooldown <= 0.0 and to_enemy.length() <= 48.0:
					trigger_skill()
			else:
				desired_move_dir = Vector2.ZERO
		CardData.Suit.SPADE:
			if enemy:
				var to_enemy := enemy.global_position - global_position
				var dist := to_enemy.length()
				desired_move_dir = _steer_with_nav(enemy.global_position) if dist > attack_range * 0.8 else Vector2.ZERO
				if skill_cooldown <= 0.0 and dist > 60.0 and dist <= 145.0:
					trigger_skill()
			else:
				desired_move_dir = Vector2.ZERO
		CardData.Suit.DIAMOND:
			if enemy:
				var to_enemy := enemy.global_position - global_position
				var dist := to_enemy.length()
				if dist < 75.0:
					desired_move_dir = -to_enemy.normalized()
				elif dist > attack_range * 0.9:
					desired_move_dir = _steer_with_nav(enemy.global_position)
				else:
					desired_move_dir = Vector2.ZERO
				if skill_cooldown <= 0.0 and dist <= 165.0:
					trigger_skill()
			else:
				desired_move_dir = Vector2.ZERO
		CardData.Suit.HEART:
			var ally := _find_lowest_hp_ally()
			if ally:
				var to_ally := ally.global_position - global_position
				desired_move_dir = _steer_with_nav(ally.global_position) if to_ally.length() > 45.0 else Vector2.ZERO
				if skill_cooldown <= 0.0 and ally.hp < ally.max_hp * 0.85 and to_ally.length() <= 85.0:
					trigger_skill()
			else:
				desired_move_dir = Vector2.ZERO
				
func heal(amount: float, healer: BaseUnit = null) -> float:
	var h_mult := healer._relic_heal_mult if (healer != null and is_instance_valid(healer)) else _relic_heal_mult
	var adj_amount := amount * maxf(1.0, h_mult)
	var actual_heal := clampf(adj_amount, 0.0, maxf(0.0, max_hp - hp))
	hp += actual_heal
	if _hp_bar:
		_hp_bar.set_hp(hp, max_hp)
	if actual_heal > 0.0 and is_inside_tree() and not is_training_unit:
		var credit_unit: BaseUnit = healer if (healer != null and is_instance_valid(healer)) else self
		var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
		if board != null and board.has_method("record_unit_heal"):
			board.record_unit_heal(credit_unit, actual_heal)
	if actual_heal >= 1.0 and is_inside_tree() and not is_training_unit:
		FloatingText.spawn(get_tree().current_scene, global_position + Vector2(0.0, -4.0), "+%d" % roundi(actual_heal), Color(0.35, 1.0, 0.45))
	queue_redraw()
	return actual_heal

func _spawn_projectile_vfx(sheet: Texture2D, from_pos: Vector2, to_pos: Vector2, tint: Color = Color.WHITE, scale_mult: float = 0.8, hframes: int = 2, vframes: int = 2, frame_count: int = 4, flight_time: float = 0.12) -> void:
	var parent_layer := get_parent()
	if parent_layer == null or sheet == null:
		return
	var ground_layer := _resolve_ground_vfx_layer()
	var effect_host: Node = ground_layer if ground_layer != null else parent_layer
	var dir := to_pos - from_pos
	var angle := dir.angle() if dir.length_squared() > 0.01 else 0.0

	var trail := Line2D.new()
	trail.add_point(from_pos)
	trail.add_point(to_pos)
	trail.width = 1.6 if (hframes == 1 and vframes == 1) else 2.4
	trail.default_color = Color(tint.r, tint.g, tint.b, 0.42)
	if effect_host == parent_layer:
		trail.z_index = -5
	effect_host.add_child(trail)
	var trail_tw := trail.create_tween()
	trail_tw.tween_property(trail, "modulate:a", 0.0, flight_time + 0.08)
	trail_tw.tween_callback(trail.queue_free)

	var proj: Node2D
	if hframes == 1 and vframes == 1 and frame_count == 1:
		var spr := Sprite2D.new()
		spr.texture = sheet
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		proj = spr
	else:
		var sf := _get_cached_vfx_frames(sheet, hframes, vframes, frame_count, 16.0, true)
		var anim_proj := AnimatedSprite2D.new()
		anim_proj.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anim_proj.sprite_frames = sf
		anim_proj.play("play")
		proj = anim_proj

	proj.scale = Vector2.ONE * scale_mult
	proj.modulate = tint
	proj.rotation = angle
	proj.z_index = 1
	proj.global_position = from_pos
	parent_layer.add_child(proj)

	var tw := proj.create_tween()
	tw.tween_property(proj, "global_position", to_pos, flight_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		if is_instance_valid(proj):
			proj.queue_free()
		if _active_vfx_count < 22:
			_spawn_sheet_vfx_on(effect_host, parent_layer, IMPACT_BURST_VFX_SHEET, to_pos, 3, 3, 7, 18.0, Vector2.ZERO, Vector2.ONE * 0.5, true, tint)
	)


func _spawn_dash_afterimages(from_pos: Vector2, to_pos: Vector2) -> void:
	var parent_layer := get_parent()
	if parent_layer == null:
		return
	var ghost_tex: Texture2D = null
	if anim_sprite != null and anim_sprite.visible and anim_sprite.sprite_frames != null:
		var anim_name := anim_sprite.animation
		if anim_sprite.sprite_frames.has_animation(anim_name) and anim_sprite.sprite_frames.get_frame_count(anim_name) > 0:
			ghost_tex = anim_sprite.sprite_frames.get_frame_texture(anim_name, 0)
	if ghost_tex == null and sprite != null:
		ghost_tex = sprite.texture
	if ghost_tex == null:
		return

	var facing_left := (anim_sprite.flip_h if anim_sprite else sprite.flip_h)
	for i in range(3):
		var t := 0.25 + 0.25 * float(i)
		var ghost := Sprite2D.new()
		ghost.texture = ghost_tex
		ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ghost.offset = sprite.offset if sprite else Vector2(0.0, -16.0)
		ghost.scale = scale
		ghost.flip_h = facing_left
		ghost.modulate = Color(0.55, 0.9, 1.35, 0.48 - 0.1 * float(i))
		ghost.global_position = from_pos.lerp(to_pos, t)
		ghost.z_index = -1
		parent_layer.add_child(ghost)
		var tw := ghost.create_tween()
		tw.tween_property(ghost, "modulate:a", 0.0, 0.18 + 0.04 * float(i))
		tw.tween_callback(ghost.queue_free)


func _flash_attack_lunge(target_pos: Vector2, _tint: Color) -> void:
	var dir := (target_pos - global_position).normalized()
	var active_node: Node2D = anim_sprite if (anim_sprite != null and anim_sprite.visible) else sprite
	if active_node == null:
		return
	var tween := create_tween()
	tween.tween_property(active_node, "position", dir * 2.5, 0.06)
	tween.tween_property(active_node, "position", Vector2.ZERO, 0.08)

func _find_nearest_enemy() -> Node2D:
	var cur_frame := Engine.get_physics_frames()
	if cur_frame == _cached_nearest_enemy_frame and not is_training_unit:
		if _cached_nearest_enemy != null and is_instance_valid(_cached_nearest_enemy) and _cached_nearest_enemy.get("is_dead") != true:
			return _cached_nearest_enemy
	var nearest: Node2D = null
	var best_d2 := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not _is_enemy_visible_to_units(enemy):
			continue
		var d2 := global_position.distance_squared_to(enemy.global_position)
		if d2 < best_d2:
			best_d2 = d2
			nearest = enemy
	_cached_nearest_enemy = nearest
	_cached_nearest_enemy_frame = cur_frame
	return nearest


func _find_priority_enemy() -> Node2D:
	var nearest := _find_nearest_enemy()
	if card_data == null or card_data.suit != CardData.Suit.SPADE:
		return nearest
	var best: Node2D = nearest
	var best_score := INF
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not _is_enemy_visible_to_units(enemy):
			continue
		var d := global_position.distance_to(enemy.global_position)
		if d > attack_range + 45.0:
			continue
		var e_hp := float(enemy.get("hp")) if enemy.get("hp") != null else 50.0
		var finish_bonus := 30.0 if e_hp <= attack_damage * 1.6 else 0.0
		var score := d - finish_bonus
		if score < best_score:
			best_score = score
			best = enemy
	return best

func _find_lowest_hp_ally() -> BaseUnit:
	var best_ally: BaseUnit = null
	var lowest_ratio: float = 1.0
	for node in get_tree().get_nodes_in_group("player_units"):
		if node is BaseUnit and node != self:
			var ally := node as BaseUnit
			if not is_training_unit and assigned_gate_id != "" and ally.assigned_gate_id != "" and ally.assigned_gate_id != assigned_gate_id:
				continue
			var ratio: float = ally.hp / maxf(1.0, ally.max_hp)
			if ratio < lowest_ratio:
				lowest_ratio = ratio
				best_ally = ally
	return best_ally
