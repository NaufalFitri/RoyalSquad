# res://scripts/ui/ShopPanel.gd
extends Control

signal shop_opened
signal shop_closed
signal drl_policy_upgraded(new_variant: String, new_level: int)
signal relic_purchased(relic_id: String)
signal wave_special_purchased(special_id: String, payload: Dictionary)

const UITheme := preload("res://scripts/ui/RoyalUITheme.gd")
const CardArt := preload("res://scripts/ui/CardArtBuilder.gd")
const TEX_SHOP := preload("res://assets/sprites/shop/shop_medieval.png")
const TEX_SUN_SHEET := preload("res://assets/sprites/ui/tavern/sun_joker_disguised_idle_sheet.png")
const TEX_COIN := preload("res://assets/sprites/props/gold_chip.png")
const TEX_CLOSE := UITheme.TEX_CLOSE_BTN
const RELIC_DIR := "res://assets/sprites/relics/RoyalSquad_pixel_relics/native_128x128/"
const RELIC_OUTLINE_SHADER := preload("res://shaders/fusion_outline.gdshader")
const FONT_TITLE := preload("res://assets/fonts/medieval-pixel.ttf")
const FONT_PIXEL_BODY := preload("res://assets/fonts/Silkscreen.ttf")

const RELIC_PRICE := 160
const RELIC_ORB_PRICE := 3
const PURCHASE_ORB_STEP := 1
const BASE_REROLL_COST := 230
const REROLL_WAVE_STEP := 10
const REROLL_ESCALATION_MULT := 2.0
const REROLL_COST := BASE_REROLL_COST
const OFFER_COUNT := 3
const COLOR_ORB := Color(0.45, 0.90, 1.0)
static var _orb_icon_tex: Texture2D = null

const NATIVE_SIZE := Vector2(1344.0, 756.0)
const PANEL_SIZE := Vector2(832.0, 468.0)
const PANEL_HOME := Vector2((960.0 - PANEL_SIZE.x) * 0.5, (540.0 - PANEL_SIZE.y) * 0.5)
const SLIDE_DISTANCE := 920.0
const DIM_COLOR := Color(0.01, 0.005, 0.02, 0.76)

# Native pixel coordinates measured in shop_medieval.png (1344x756)
const BOOTH_CLIP_NATIVE := Rect2(136.0, 118.0, 134.0, 176.0)
const GOLD_PLAQUE_NATIVE := Rect2(488.0, 121.0, 164.0, 45.0)
const OWNED_PLAQUE_NATIVE := Rect2(972.0, 110.0, 192.0, 42.0)
const CUBBY_NATIVE := [
	Rect2(478.0, 316.0, 176.0, 130.0),
	Rect2(696.0, 316.0, 188.0, 130.0),
	Rect2(926.0, 316.0, 178.0, 130.0),
]
const SPEECH_BOX_NATIVE := Rect2(46.0, 338.0, 286.0, 128.0)
const SPECIAL_BOX_NATIVE := Rect2(44.0, 480.0, 290.0, 214.0)
const DETAIL_BOX_NATIVE := Rect2(346.0, 566.0, 648.0, 120.0)
const REROLL_PLAQUE_NATIVE := Rect2(1038.0, 554.0, 228.0, 118.0)
const LANTERN_NATIVE := [
	Vector2(106.0, 596.0),
	Vector2(1260.0, 342.0),
]

const COLOR_GOLD := Color(1.0, 0.87, 0.46)
const COLOR_TEXT := Color(0.98, 0.93, 0.80)
const COLOR_SUN := Color(1.0, 0.74, 0.30)

const SUN_JOKER_RELIC_ID := "sun_joker_relic"
const DRL_CODEX_RELIC_ID := "drl_war_grimoire"
const MAX_DRL_RELIC_LEVEL := 3
const DRL_POLICY_VARIANTS := ["200k", "400k", "600k", "800k"]
const WAVE_SPECIALS := [
	{
		"id": "suit_recruit",
		"title": "Mercenary Card",
		"price": 65,
		"desc": "Recruit a Rank 7-10 Suit card directly into your hand.",
	},
	{
		"id": "squad_whetstone",
		"title": "Royal Whetstone",
		"price": 85,
		"desc": "Empower every hand & board card with +5 ATK and +40 HP.",
	},
	{
		"id": "castle_mason",
		"title": "Bastion Masonry",
		"price": 70,
		"desc": "Repair 25% Max HP of your Castle, Tower, or Heart Fountain.",
	},
	{
		"id": "stamina_tonic",
		"title": "Jester Espresso",
		"price": 60,
		"desc": "Refill full Stamina & gain +30% faster Stamina regen this wave.",
	},
	{
		"id": "orb_discount",
		"title": "Shrewd Haggle",
		"price": 75,
		"desc": "Cut -1 Energy Orb off all 3 shop shelves until rerolled.",
	},
]

const RELICS := [
	{
		"id": "silverwing_legion_whistle",
		"name": "Silverwing Legion Whistle",
		"file": "silverwing_summon_whistle.png",
		"desc": "Adds +3 extra card slots into battle (raises deployed squad cap by +3).",
	},
	{
		"id": "arcane_deck_satchel",
		"name": "Arcane Deck Satchel",
		"file": "arcane_deck_satchel.png",
		"desc": "Increases maximum hand size by +3 cards (from 5 up to 8).",
	},
	{
		"id": "sovereigns_courier_scroll",
		"name": "Sovereign's Courier Scroll",
		"file": "sovereigns_courier_scroll.png",
		"desc": "Receive 1 card from your deck for free (0 Gold) at the start of every round.",
	},
	{
		"id": "twinsoul_mirror_prism",
		"name": "Twinsoul Mirror Prism",
		"file": "twinsoul_mirror_prism.png",
		"desc": "USE in Prep (1x/run): Copy any normal card in your hand cleanly into your hand.",
	},
	{
		"id": "phoenix_ash_urn",
		"name": "Phoenix Ash Urn",
		"file": "phoenix_ash_urn.png",
		"desc": "Once per wave, the first allied unit slain revives onto the battlefield at 100% HP with flame armor.",
	},
	{
		"id": "sacred_bastion_chalice",
		"name": "Sacred Bastion Chalice",
		"file": "royal_fusion_chalice.png",
		"desc": "USE anytime (2 charges/run): Heal your Castle, Tower, or Heart Fountain for 35% Max HP.",
	},
	{
		"id": "runic_aspect_tablet",
		"name": "Runic Aspect Tablet",
		"file": "stone_oath_tablet.png",
		"desc": "Boosts each class role: Hearts +35% Heal, Spades +25% ASPD & Pierce, Clubs +30% HP & +15% DR, Diamonds +25% Range & ATK, Jokers +25% Skill DMG & -20% Stamina.",
	},
	{
		"id": "judgement_cataclysm_seal",
		"name": "Judgement Cataclysm Seal",
		"file": "judgement_cataclysm_seal.png",
		"desc": "USE in Combat (1x/run): Clears the entire wave, destroying every enemy except Bosses.",
	},
	{
		"id": "warhorn_of_fury",
		"name": "Warhorn of Fury",
		"file": "crimson_warhorn.png",
		"desc": "On enemy death or Royal Fusion, all living allies gain +12% Attack Speed & Move Speed for 5s.",
	},
	{
		"id": "bastion_lion_aegis",
		"name": "Bastion Lion Aegis",
		"file": "lionheart_aegis.png",
		"desc": "USE in Combat (1x — consumed on use): Shield all allies for 25% Max HP + 40% Damage Reduction for 5s.",
	},
	{
		"id": "chronos_sandglass",
		"name": "Chronos Sandglass",
		"file": "hourglass_of_tides.png",
		"desc": "USE in Combat (1x/wave): Freeze all enemies for 2.5s, reset cooldowns, and refill 100% Stamina.",
	},
	{
		"id": "sovereigns_gold_pouch",
		"name": "Sovereign's Gold Pouch",
		"file": "sovereigns_gold_pouch.png",
		"desc": "Earn +35% bonus Battle Gold from clears & kills plus +30 Treasury Gold each wave.",
	},
	{
		"id": "seers_tactical_spyglass",
		"name": "Seer's Tactical Spyglass",
		"file": "eagle_eye_spyglass.png",
		"desc": "-25% Draw Gold cost. USE in Prep (1x/wave): Peek top 3 cards and draw 1 free.",
	},
	{
		"id": "jesters_miracle_bell",
		"name": "Jester's Miracle Bell",
		"file": "jesters_chaos_bell.png",
		"desc": "Jokers gain all 4 class buffs from Runic Aspect Tablet & Royal Fusions refund +30 Gold.",
	},
	{
		"id": "grand_reliquary_belt",
		"name": "Grand Reliquary Belt",
		"file": "grand_reliquary_belt.png",
		"desc": "Increases maximum held relics in a run by +2 (up to 7) and grants +1 active Passive slot (up to 3). Must stay active while holding 6-7 relics.",
	},
	{
		"id": SUN_JOKER_RELIC_ID,
		"name": "Sun Joker",
		"file": "card:joker_sun",
		"desc": "Active (ACTIVATE when hand has space, 1x/run): Adds a radiant Sun Joker wildcard to your hand + +15% Draw Gold discount for the run.",
	},
	{
		"id": DRL_CODEX_RELIC_ID,
		"name": "Tactician's War Codex",
		"file": "drl_war_grimoire.png",
		"desc": "Upgrades Squad AI policy: Lv.1->400k, Lv.2->600k, Lv.3->800k (starts at 200k). WARNING: Higher AI training levels change positioning and can sometimes perform worse or unexpectedly!",
	},
]

var drl_relic_level: int = 0

const GREETING := "Welcome! Shelves restock every 2 waves—or pay Gold to Reroll early!"
const BOUGHT_LINE := "Fine taste, commander! That relic is yours."
const BOUGHT_SUN_JOKER_LINE := "Sold! Do not tell anyone where you got it—I mean, enjoy your unrelated card!"
const NO_GOLD_LINE := "Not enough gold in your pouch to reroll!"
const NO_ORBS_LINE := "Not enough Energy Orbs! Start waves (+1), slay Elites (+1), or defeat Bosses (+10)!"
const REROLL_LINE := "Fresh wares hauled from the vault! Behold!"
const REROLL_HINT := "Reroll all 3 shop shelves (scales per wave and doubles each reroll!)."
const GONE_LINE := "Already claimed! Look at a fresh shelf."
const INSPECT_LINES := [
	"Ah, %s! Double-click its shelf or press BUY for %d Energy Orbs.",
	"Finest quality: %s, gleaming for %d Energy Orbs.",
	"A shrewd pick! %s is yours for %d Energy Orbs.",
]
const SUN_JOKER_DENIALS := [
	"Sun Joker?! Never met him! Clearly my magnificent snowy beard proves I am a humble peddler.",
	"Me in a crimson jester hat? Ridiculous! That is obviously my cousin Sunny McFool.",
	"Ignore the glowing sun staff beside me. Purely for... roasting chestnuts.",
	"Why would the Sun Joker sell his own relic for Energy Orbs? ...Buy it anyway, quick!",
	"Ahem! Do not mind the mustache itching. Natural facial hair of a totally normal merchant.",
]
const MERCHANT_POKES := [
	"Nothing to see here! Just an ordinary bearded relic vendor.",
	"Hands off the beard! ...Err, it is attached with knightly honor.",
	"Looking for bargains? Pay no attention to any golden bells.",
]

var wave_spawner: WaveSpawner
var gold_label: Label
var orb_label: Label
var owned_label: Label
var bubble_label: Label
var detail_title_label: Label
var detail_tag_label: Label
var detail_desc_label: Label
var buy_button: Button
var reroll_button: Button
var _reroll_cost_label: Label
var close_button: Button
var _offer_cards: Array[PanelContainer] = []
var _merchant_sprite: AnimatedSprite2D
var _merchant_home_pos: Vector2 = Vector2.ZERO
var _merchant_scale: float = 1.94

var offers: Array[Dictionary] = []
var owned_relic_ids: Array[String] = []
var max_held_relics: int = GameConfig.BASE_MAX_HELD_RELICS_PER_RUN
var selected_offer: int = -1
var hovered_offer: int = -1
var current_wave_num: int = 1
var last_refresh_wave: int = 1
var rerolls_this_wave: int = 0
var purchases_this_wave: int = 0

var _dim: ColorRect
var _content: Control
var _relic_outline_mat: ShaderMaterial
var _slide_tween: Tween
var _bubble_tween: Tween
var _merchant_bounce_tw: Tween

var _last_click_slot: int = -1
var _last_click_time: int = 0
var _deny_idx: int = 0
var _poke_idx: int = 0
var shelf_orb_discount: int = 0
var _wave_special: Dictionary = {}
var _wave_special_bought: bool = false
var _wave_special_unseen: bool = false
var _special_last_rolled_wave: int = 0
var _special_header_label: Label
var _special_title_label: Label
var _special_desc_label: Label
var _special_buy_btn: Button

static func resolve_relic_icon_path(file_val: String) -> String:
	if file_val.begins_with("res://") or file_val.begins_with("card:"):
		return file_val
	return RELIC_DIR + file_val

static func load_relic_icon_texture(file_val: String) -> Texture2D:
	var resolved := resolve_relic_icon_path(file_val)
	if resolved.begins_with("card:"):
		return CardArt.load_icon_spec(resolved)
	if resolved != "" and ResourceLoader.exists(resolved):
		return load(resolved) as Texture2D
	return null

static func get_orb_icon_texture() -> Texture2D:
	if _orb_icon_tex != null:
		return _orb_icon_tex
	var img := Image.create(20, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var center := Vector2(9.5, 9.5)
	for y in range(20):
		for x in range(20):
			var d := Vector2(float(x), float(y)).distance_to(center)
			if d <= 8.5:
				var t := d / 8.5
				var col := Color(0.92, 0.99, 1.0, 1.0).lerp(Color(0.24, 0.78, 1.0, 0.98), clampf(t * 1.15, 0.0, 1.0))
				if d >= 7.0:
					col = Color(0.10, 0.45, 0.78, clampf((8.5 - d) / 1.5, 0.0, 1.0))
				if Vector2(float(x) - 7.0, float(y) - 7.0).length() <= 2.3:
					col = Color(1.0, 1.0, 1.0, 1.0)
				img.set_pixel(x, y, col)
	_orb_icon_tex = ImageTexture.create_from_image(img)
	return _orb_icon_tex


func setup(spawner: WaveSpawner) -> void:
	wave_spawner = spawner
	if wave_spawner:
		if not wave_spawner.chips_changed.is_connected(_on_chips_changed):
			wave_spawner.chips_changed.connect(_on_chips_changed)
		if not wave_spawner.energy_orbs_changed.is_connected(_on_orbs_changed):
			wave_spawner.energy_orbs_changed.connect(_on_orbs_changed)
		if not wave_spawner.wave_changed.is_connected(_on_wave_changed):
			wave_spawner.wave_changed.connect(_on_wave_changed)
		current_wave_num = maxi(1, wave_spawner.current_wave if wave_spawner.current_wave > 0 else 1)


func get_reroll_base_cost(wave_num: int = current_wave_num) -> int:
	return BASE_REROLL_COST + clampi(wave_num - 1, 0, 30) * REROLL_WAVE_STEP


func get_current_reroll_cost() -> int:
	var base := get_reroll_base_cost(current_wave_num)
	return int(round(float(base) * pow(REROLL_ESCALATION_MULT, float(mini(rerolls_this_wave, 6)))))


func set_wave_number(wave_num: int) -> void:
	current_wave_num = maxi(1, wave_num)
	_update_buttons()


func _on_wave_changed(wave_num: int, _max_waves: int) -> void:
	set_wave_number(wave_num)

func _panel_home() -> Vector2:
	var vp := get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		return PANEL_HOME
	return (vp - PANEL_SIZE) * 0.5


func _offscreen_x() -> float:
	return minf(_panel_home().x - SLIDE_DISTANCE, -PANEL_SIZE.x - 60.0)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 114
	# Keep pixel art relics, sprites, icons, disguises, and pixel fonts razor-sharp.
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_dim = ColorRect.new()
	_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent):
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and visible:
			close()
	)
	add_child(_dim)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	_content = Control.new()
	_content.size = PANEL_SIZE
	_content.position = Vector2(_offscreen_x(), _panel_home().y)
	_content.pivot_offset = PANEL_SIZE * 0.5
	if is_mob:
		_content.scale = Vector2(1.07, 1.07)
	_content.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_content)

	_build_background()
	_build_merchant_booth()
	_build_atmosphere()
	_build_header()
	_build_relic_cards()
	_build_merchant_dialogue()
	_build_wave_special_card()
	_build_detail_plaque()
	_build_action_row()
	_build_close_button()

func _native_to_panel(rect: Rect2) -> Rect2:
	var scale_v := Vector2(PANEL_SIZE.x / NATIVE_SIZE.x, PANEL_SIZE.y / NATIVE_SIZE.y)
	return Rect2(rect.position * scale_v, rect.size * scale_v)

func _native_point(pt: Vector2) -> Vector2:
	return Vector2(pt.x * (PANEL_SIZE.x / NATIVE_SIZE.x), pt.y * (PANEL_SIZE.y / NATIVE_SIZE.y))

func _make_pill_sb(bg: Color, border: Color, border_w: int = 1, radius: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	return sb

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = TEX_SHOP
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.position = Vector2.ZERO
	bg.size = PANEL_SIZE
	# Only the high-res illustrated wooden frame uses linear filtering; foreground widgets stay crisp nearest.
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(bg)

func _build_sun_joker_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("idle")
	sf.set_animation_loop("idle", true)
	sf.set_animation_speed("idle", 8.5)
	var fw := TEX_SUN_SHEET.get_width() / 4
	var fh := TEX_SUN_SHEET.get_height() / 4
	for idx in range(16):
		var col := idx % 4
		var row := idx / 4
		var atlas := AtlasTexture.new()
		atlas.atlas = TEX_SUN_SHEET
		atlas.region = Rect2(col * fw, row * fh, fw, fh)
		sf.add_frame("idle", atlas)
	return sf

func _build_merchant_booth() -> void:
	var clip_rect := _native_to_panel(BOOTH_CLIP_NATIVE)
	var booth_clip := Control.new()
	booth_clip.position = clip_rect.position
	booth_clip.size = clip_rect.size
	booth_clip.clip_contents = true
	booth_clip.mouse_filter = Control.MOUSE_FILTER_STOP
	booth_clip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	booth_clip.gui_input.connect(func(ev: InputEvent):
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_on_merchant_clicked()
	)
	_content.add_child(booth_clip)

	_merchant_home_pos = Vector2(clip_rect.size.x * 0.50, clip_rect.size.y * 0.72)
	_merchant_sprite = AnimatedSprite2D.new()
	_merchant_sprite.name = "DisguisedSunJoker"
	_merchant_sprite.sprite_frames = _build_sun_joker_frames()
	_merchant_sprite.position = _merchant_home_pos
	_merchant_sprite.scale = Vector2(_merchant_scale, _merchant_scale)
	_merchant_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_merchant_sprite.play("idle")
	booth_clip.add_child(_merchant_sprite)

	var plaque_rect := _native_to_panel(Rect2(106.0, 293.0, 196.0, 28.0))
	var speaker_pill := Panel.new()
	speaker_pill.position = plaque_rect.position
	speaker_pill.size = plaque_rect.size
	speaker_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speaker_pill.add_theme_stylebox_override("panel", _make_pill_sb(UITheme.BURGUNDY_BG, COLOR_GOLD, 1, 4))
	_content.add_child(speaker_pill)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var merch_lbl := Label.new()
	merch_lbl.text = "HUMBLE PEDDLER"
	merch_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	merch_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	merch_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	merch_lbl.add_theme_font_override("font", FONT_TITLE)
	merch_lbl.add_theme_font_size_override("font_size", 12 if is_mob else 10)
	merch_lbl.add_theme_color_override("font_color", COLOR_GOLD)
	merch_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.02))
	merch_lbl.add_theme_constant_override("outline_size", 2)
	merch_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speaker_pill.add_child(merch_lbl)

func _bounce_merchant(tilt_deg: float = -7.0) -> void:
	if _merchant_sprite == null or not is_instance_valid(_merchant_sprite):
		return
	if _merchant_bounce_tw != null and _merchant_bounce_tw.is_valid():
		_merchant_bounce_tw.kill()
	_merchant_sprite.position = _merchant_home_pos
	_merchant_sprite.rotation = 0.0
	_merchant_sprite.scale = Vector2(_merchant_scale, _merchant_scale)
	_merchant_bounce_tw = create_tween()
	_merchant_bounce_tw.set_ignore_time_scale(true)
	_merchant_bounce_tw.set_parallel(true)
	_merchant_bounce_tw.tween_property(_merchant_sprite, "position:y", _merchant_home_pos.y - 5.0, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_merchant_bounce_tw.tween_property(_merchant_sprite, "rotation", deg_to_rad(tilt_deg), 0.08)
	_merchant_bounce_tw.chain().set_parallel(true)
	_merchant_bounce_tw.tween_property(_merchant_sprite, "position:y", _merchant_home_pos.y, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_merchant_bounce_tw.tween_property(_merchant_sprite, "rotation", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_merchant_clicked() -> void:
	AudioManager.play("merchant_voice", 0.08, -4.0)
	_bounce_merchant(-8.0 if _poke_idx % 2 == 0 else 8.0)
	_set_bubble_text(MERCHANT_POKES[_poke_idx % MERCHANT_POKES.size()])
	_poke_idx += 1

func _make_glow_dot_texture() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.add_point(0.45, Color(1.0, 1.0, 1.0, 0.45))
	grad.set_color(grad.get_point_count() - 1, Color(1.0, 1.0, 1.0, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 16
	tex.height = 16
	return tex

func _build_atmosphere() -> void:
	var dot_tex := _make_glow_dot_texture()
	var fade := Gradient.new()
	fade.set_color(0, Color(1.0, 0.78, 0.32, 0.0))
	fade.add_point(0.3, Color(1.0, 0.78, 0.32, 0.40))
	fade.set_color(fade.get_point_count() - 1, Color(1.0, 0.78, 0.32, 0.0))

	for pt in LANTERN_NATIVE:
		var motes := CPUParticles2D.new()
		motes.texture = dot_tex
		motes.position = _native_point(pt)
		motes.amount = 6
		motes.lifetime = 2.2
		motes.preprocess = 2.2
		motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		motes.emission_sphere_radius = 12.0
		motes.direction = Vector2(0.0, -1.0)
		motes.spread = 32.0
		motes.gravity = Vector2(0.0, -5.0)
		motes.initial_velocity_min = 4.0
		motes.initial_velocity_max = 10.0
		motes.scale_amount_min = 0.12
		motes.scale_amount_max = 0.22
		motes.color_ramp = fade
		_content.add_child(motes)

func _build_header() -> void:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var gold_rect := _native_to_panel(GOLD_PLAQUE_NATIVE)
	gold_label = Label.new()
	var current_chips: int = wave_spawner.chips if wave_spawner != null else 0
	gold_label.text = "%d GOLD" % current_chips
	gold_label.position = gold_rect.position + Vector2(6.0, 0.0)
	gold_label.size = gold_rect.size - Vector2(12.0, 0.0)
	gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gold_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gold_label.add_theme_font_override("font", FONT_TITLE)
	gold_label.add_theme_font_size_override("font_size", 14 if is_mob else 12)
	gold_label.add_theme_color_override("font_color", COLOR_GOLD)
	gold_label.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
	gold_label.add_theme_constant_override("outline_size", 3)
	gold_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(gold_label)

	var orb_pill := Panel.new()
	var orb_rect := _native_to_panel(Rect2(724.0, 114.0, 198.0, 42.0))
	orb_pill.position = orb_rect.position
	orb_pill.size = orb_rect.size
	orb_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orb_pill.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.05, 0.11, 0.18, 0.96), COLOR_ORB, 1, 5))
	_content.add_child(orb_pill)

	var orb_hb := HBoxContainer.new()
	orb_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	orb_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	orb_hb.add_theme_constant_override("separation", 5)
	orb_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orb_pill.add_child(orb_hb)

	var orb_ico := TextureRect.new()
	orb_ico.texture = get_orb_icon_texture()
	orb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	orb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	orb_ico.custom_minimum_size = Vector2(16.0, 16.0)
	orb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	orb_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orb_hb.add_child(orb_ico)

	orb_label = Label.new()
	orb_label.text = "%d ORBS" % (wave_spawner.energy_orbs if wave_spawner != null else 0)
	orb_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	orb_label.add_theme_font_override("font", FONT_TITLE)
	orb_label.add_theme_font_size_override("font_size", 12 if is_mob else 10)
	orb_label.add_theme_color_override("font_color", COLOR_ORB)
	orb_label.add_theme_color_override("font_outline_color", Color(0.02, 0.05, 0.10))
	orb_label.add_theme_constant_override("outline_size", 2)
	orb_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	orb_hb.add_child(orb_label)

	var owned_rect := _native_to_panel(OWNED_PLAQUE_NATIVE)
	var owned_pill := Panel.new()
	owned_pill.position = owned_rect.position
	owned_pill.size = owned_rect.size
	owned_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	owned_pill.add_theme_stylebox_override("panel", _make_pill_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 4))
	_content.add_child(owned_pill)

	owned_label = Label.new()
	owned_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	owned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	owned_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	owned_label.add_theme_font_override("font", FONT_TITLE)
	owned_label.add_theme_font_size_override("font_size", 12 if is_mob else 10)
	owned_label.add_theme_color_override("font_color", COLOR_TEXT)
	owned_label.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
	owned_label.add_theme_constant_override("outline_size", 2)
	owned_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	owned_pill.add_child(owned_label)
	_update_owned_label()

func _build_merchant_dialogue() -> void:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var speech_rect := _native_to_panel(SPEECH_BOX_NATIVE)
	var speech_panel := Panel.new()
	speech_panel.position = speech_rect.position
	speech_panel.size = speech_rect.size
	speech_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speech_panel.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.12, 0.075, 0.05, 0.94), UITheme.GOLD_BORDER, 2, 5))
	_content.add_child(speech_panel)

	bubble_label = Label.new()
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.text = GREETING
	bubble_label.position = Vector2(8.0, 6.0) if is_mob else Vector2(10.0, 8.0)
	bubble_label.size = speech_rect.size - (Vector2(16.0, 12.0) if is_mob else Vector2(20.0, 16.0))
	bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	bubble_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	bubble_label.add_theme_font_override("font", FONT_PIXEL_BODY)
	bubble_label.add_theme_font_size_override("font_size", 10 if is_mob else 8)
	bubble_label.add_theme_color_override("font_color", COLOR_TEXT)
	bubble_label.add_theme_constant_override("line_spacing", 3)
	bubble_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speech_panel.add_child(bubble_label)

func _build_wave_special_card() -> void:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var srect := _native_to_panel(SPECIAL_BOX_NATIVE)
	var spanel := Panel.new()
	spanel.position = srect.position
	spanel.size = srect.size
	spanel.mouse_filter = Control.MOUSE_FILTER_STOP
	spanel.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.11, 0.065, 0.045, 0.96), Color(0.96, 0.72, 0.24), 2, 5))
	_content.add_child(spanel)

	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(8.0, 5.0)
	top_bar.size = Vector2(srect.size.x - 16.0, 16.0 if is_mob else 14.0)
	top_bar.add_theme_constant_override("separation", 4)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spanel.add_child(top_bar)

	_special_header_label = Label.new()
	_special_header_label.text = "WAVE %d DEAL" % maxi(1, current_wave_num)
	_special_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_special_header_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_special_header_label.add_theme_font_override("font", FONT_TITLE)
	_special_header_label.add_theme_font_size_override("font_size", 10 if is_mob else 8)
	_special_header_label.add_theme_color_override("font_color", Color(1.0, 0.80, 0.34))
	_special_header_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(_special_header_label)

	var lim_pill := Label.new()
	lim_pill.text = "1X/WAVE"
	lim_pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lim_pill.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lim_pill.add_theme_font_override("font", FONT_TITLE)
	lim_pill.add_theme_font_size_override("font_size", 8 if is_mob else 7)
	lim_pill.add_theme_color_override("font_color", COLOR_GOLD)
	var lim_sb := _make_pill_sb(UITheme.OAK_DARK, Color(0.90, 0.66, 0.24), 1, 3)
	lim_sb.content_margin_left = 5.0
	lim_sb.content_margin_right = 5.0
	lim_sb.content_margin_top = 1.0
	lim_sb.content_margin_bottom = 1.0
	lim_pill.add_theme_stylebox_override("normal", lim_sb)
	lim_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(lim_pill)

	_special_title_label = Label.new()
	_special_title_label.position = Vector2(8.0, 22.0)
	_special_title_label.size = Vector2(srect.size.x - 16.0, 18.0 if is_mob else 16.0)
	_special_title_label.clip_text = true
	_special_title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_special_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_special_title_label.add_theme_font_override("font", FONT_TITLE)
	_special_title_label.add_theme_font_size_override("font_size", 11 if is_mob else 9)
	_special_title_label.add_theme_color_override("font_color", COLOR_SUN)
	_special_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spanel.add_child(_special_title_label)

	_special_desc_label = Label.new()
	_special_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_special_desc_label.position = Vector2(8.0, 41.0 if is_mob else 39.0)
	_special_desc_label.size = Vector2(srect.size.x - 16.0, srect.size.y - (78.0 if is_mob else 74.0))
	_special_desc_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_special_desc_label.add_theme_font_override("font", FONT_PIXEL_BODY)
	_special_desc_label.add_theme_font_size_override("font_size", 9 if is_mob else 7)
	_special_desc_label.add_theme_color_override("font_color", COLOR_TEXT)
	_special_desc_label.add_theme_constant_override("line_spacing", 2)
	_special_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spanel.add_child(_special_desc_label)

	var btn_h := 28.0 if is_mob else 25.0
	_special_buy_btn = Button.new()
	_special_buy_btn.position = Vector2(8.0, srect.size.y - btn_h - 6.0)
	_special_buy_btn.size = Vector2(srect.size.x - 16.0, btn_h)
	_special_buy_btn.custom_minimum_size = _special_buy_btn.size
	_special_buy_btn.text = "CLAIM · 65G"
	_special_buy_btn.focus_mode = Control.FOCUS_NONE
	_special_buy_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UITheme.style_confirm_button(_special_buy_btn, 9 if is_mob else 8)
	_special_buy_btn.pressed.connect(_on_buy_special_pressed)
	_bind_btn_anim(_special_buy_btn)
	spanel.add_child(_special_buy_btn)

	if _wave_special.is_empty():
		_roll_wave_special(maxi(1, current_wave_num), false)
	else:
		_update_wave_special_ui()

func has_unseen_wave_special() -> bool:
	return _wave_special_unseen and not _wave_special_bought

func _roll_wave_special(wave_num: int, emit_badge: bool = true) -> void:
	var prev_id := str(_wave_special.get("id", ""))
	var candidates: Array = WAVE_SPECIALS.duplicate(true)
	if candidates.size() > 1 and prev_id != "":
		var filtered := candidates.filter(func(d): return str(d.get("id", "")) != prev_id)
		if not filtered.is_empty():
			candidates = filtered
	_wave_special = candidates[randi() % candidates.size()].duplicate(true)
	_wave_special_bought = false
	_wave_special_unseen = true
	_special_last_rolled_wave = maxi(1, wave_num)
	_update_wave_special_ui()

func _update_wave_special_ui() -> void:
	if _special_header_label != null and is_instance_valid(_special_header_label):
		_special_header_label.text = "WAVE %d DEAL" % maxi(1, current_wave_num)
	if _special_title_label != null and is_instance_valid(_special_title_label):
		_special_title_label.text = str(_wave_special.get("title", "Wave Special")).to_upper()
	if _special_desc_label != null and is_instance_valid(_special_desc_label):
		_special_desc_label.text = str(_wave_special.get("desc", ""))
	if _special_buy_btn != null and is_instance_valid(_special_buy_btn):
		var price := int(_wave_special.get("price", 65))
		var chips_now := wave_spawner.chips if wave_spawner != null else 0
		if _wave_special_bought:
			_special_buy_btn.text = "CLAIMED"
			_special_buy_btn.disabled = true
			_special_buy_btn.scale = Vector2.ONE
			UITheme.style_compact_button(_special_buy_btn, 8, false, Color(0.75, 0.72, 0.66))
		elif chips_now < price:
			_special_buy_btn.text = "NEED %d GOLD" % price
			_special_buy_btn.disabled = true
			_special_buy_btn.scale = Vector2.ONE
			UITheme.style_confirm_button(_special_buy_btn, 8)
		else:
			_special_buy_btn.text = "CLAIM DEAL (%dG)" % price
			_special_buy_btn.disabled = false
			UITheme.style_confirm_button(_special_buy_btn, 8)

func _on_buy_special_pressed() -> void:
	if _wave_special_bought or _wave_special.is_empty():
		return
	var sid := str(_wave_special.get("id", ""))
	var price := int(_wave_special.get("price", 65))
	var hud := get_parent()
	if hud != null and hud.has_method("can_purchase_wave_special"):
		var blocker := str(hud.call("can_purchase_wave_special", sid))
		if blocker != "":
			_set_bubble_text(blocker)
			AudioManager.play("ui_click", 0.04, -5.0)
			return
	if wave_spawner == null or not wave_spawner.spend_chips(price):
		_set_bubble_text("Need %d Gold for %s! %s" % [price, str(_wave_special.get("title", "this deal")), NO_GOLD_LINE])
		return
	_wave_special_bought = true
	_wave_special_unseen = false
	if sid == "orb_discount":
		shelf_orb_discount += 1
		_update_cards()
		_update_detail_plaque()
	wave_special_purchased.emit(sid, _wave_special.duplicate(true))
	AudioManager.play("shop_purchase", 0.04, -3.0)
	AudioManager.play("coins_clink", 0.05, -5.0)
	_bounce_merchant(7.0)
	_set_bubble_text("Smart pick! %s is yours for %dG!" % [str(_wave_special.get("title", "Deal")), price])
	_update_wave_special_ui()
	_update_buttons()

func _make_cubby_glow_sb(gone: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if gone:
		sb.bg_color = Color(0.02, 0.015, 0.03, 0.52)
	else:
		sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.set_border_width_all(0)
	sb.set_corner_radius_all(4)
	return sb

func _build_relic_cards() -> void:
	_relic_outline_mat = ShaderMaterial.new()
	_relic_outline_mat.shader = RELIC_OUTLINE_SHADER
	_relic_outline_mat.set_shader_parameter("outline_color", Color(1.0, 0.86, 0.28, 1.0))
	_relic_outline_mat.set_shader_parameter("outline_width", 3.0)

	var empty_sb := StyleBoxEmpty.new()
	empty_sb.set_content_margin_all(0)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var card_w := 134.0 if is_mob else 126.0
	var card_h := 148.0 if is_mob else 138.0

	for i in range(OFFER_COUNT):
		var cubby := _native_to_panel(CUBBY_NATIVE[i])
		var cubby_cx := cubby.position.x + cubby.size.x * 0.5

		var card := PanelContainer.new()
		card.position = Vector2(cubby_cx - card_w * 0.5, cubby.position.y)
		card.size = Vector2(card_w, card_h)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", empty_sb)
		card.gui_input.connect(_on_card_gui_input.bind(i))
		card.mouse_entered.connect(_on_card_mouse_entered.bind(i))
		card.mouse_exited.connect(_on_card_mouse_exited.bind(i))
		_content.add_child(card)
		_offer_cards.append(card)

		var holder := Control.new()
		holder.name = "Holder"
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(holder)

		var glow_x := (card_w - cubby.size.x) * 0.5 + 3.0
		var cubby_glow := Panel.new()
		cubby_glow.name = "PlaqueGlow"
		cubby_glow.position = Vector2(glow_x, 3.0)
		cubby_glow.size = Vector2(cubby.size.x - 6.0, cubby.size.y - 8.0)
		cubby_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cubby_glow.add_theme_stylebox_override("panel", _make_cubby_glow_sb(false))
		holder.add_child(cubby_glow)

		var icon_home_y := (cubby.size.y - 64.0) * 0.5 - 3.0

		# 64x64 exact 128/2 pixel icon centered cleanly inside each wooden cubby.
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size = Vector2(64.0, 64.0)
		icon.pivot_offset = icon.size * 0.5
		icon.position = Vector2((card_w - icon.size.x) * 0.5, icon_home_y)
		icon.set_meta("_home_y", icon_home_y)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(icon)

		var state_label := Label.new()
		state_label.name = "State"
		state_label.position = Vector2(glow_x, 0.0)
		state_label.size = Vector2(cubby.size.x - 6.0, cubby.size.y)
		state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		state_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		state_label.add_theme_font_override("font", FONT_TITLE)
		state_label.add_theme_font_size_override("font_size", 12)
		state_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.36))
		state_label.add_theme_color_override("font_outline_color", Color(0.06, 0.02, 0.02))
		state_label.add_theme_constant_override("outline_size", 4)
		state_label.visible = false
		state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(state_label)

		var name_plaque := Panel.new()
		name_plaque.name = "NamePlaque"
		name_plaque.position = Vector2(-2.0, cubby.size.y + 3.0)
		name_plaque.size = Vector2(card_w + 4.0, 32.0 if is_mob else 28.0)
		name_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_plaque.add_theme_stylebox_override("panel", _make_pill_sb(UITheme.OAK_DARK, UITheme.GOLD_BORDER, 1, 4))
		holder.add_child(name_plaque)

		var name_label := Label.new()
		name_label.name = "Name"
		name_label.clip_text = true
		name_label.position = Vector2(4.0, 2.0)
		name_label.size = Vector2(card_w - 4.0, 28.0 if is_mob else 24.0)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.add_theme_font_override("font", FONT_PIXEL_BODY)
		name_label.add_theme_font_size_override("font_size", 9 if is_mob else 8)
		name_label.add_theme_color_override("font_color", COLOR_TEXT)
		name_label.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02))
		name_label.add_theme_constant_override("outline_size", 2)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_plaque.add_child(name_label)

		var p_btn_w := 90.0 if is_mob else 78.0
		var p_btn_h := 22.0 if is_mob else 19.0
		var price_btn := Button.new()
		price_btn.name = "PricePill"
		price_btn.position = Vector2((card_w - p_btn_w) * 0.5, cubby.size.y + (37.0 if is_mob else 33.0))
		price_btn.size = Vector2(p_btn_w, p_btn_h)
		price_btn.text = ""
		price_btn.focus_mode = Control.FOCUS_NONE
		price_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		price_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		price_btn.tooltip_text = "Click to buy for %d Energy Orbs" % RELIC_ORB_PRICE
		var p_norm := _make_pill_sb(Color(0.06, 0.12, 0.19, 0.96), COLOR_ORB, 1, 4)
		var p_hov := _make_pill_sb(Color(0.11, 0.24, 0.36, 0.98), Color(0.75, 0.96, 1.0), 2, 4)
		price_btn.add_theme_stylebox_override("normal", p_norm)
		price_btn.add_theme_stylebox_override("hover", p_hov)
		price_btn.add_theme_stylebox_override("pressed", p_hov)
		price_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		price_btn.pressed.connect(_buy.bind(i))
		holder.add_child(price_btn)

		var p_row := HBoxContainer.new()
		p_row.set_anchors_preset(Control.PRESET_FULL_RECT)
		p_row.alignment = BoxContainer.ALIGNMENT_CENTER
		p_row.add_theme_constant_override("separation", 4)
		p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		price_btn.add_child(p_row)

		var p_coin := TextureRect.new()
		p_coin.texture = get_orb_icon_texture()
		p_coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p_coin.custom_minimum_size = Vector2(12.0, 12.0)
		p_coin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_child(p_coin)

		var p_lbl := Label.new()
		p_lbl.name = "PriceLabel"
		p_lbl.text = "%d ORBS" % RELIC_ORB_PRICE
		p_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p_lbl.add_theme_font_override("font", FONT_PIXEL_BODY)
		p_lbl.add_theme_font_size_override("font_size", 10 if is_mob else 8)
		p_lbl.add_theme_color_override("font_color", COLOR_ORB)
		p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_child(p_lbl)

func _build_detail_plaque() -> void:
	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var drect := _native_to_panel(DETAIL_BOX_NATIVE)
	var plaque := Panel.new()
	plaque.position = drect.position
	plaque.size = drect.size
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_theme_stylebox_override("panel", UITheme.make_box_sb(Color(0.08, 0.05, 0.04, 0.96), UITheme.GOLD_BORDER, 2, 5))
	_content.add_child(plaque)

	detail_title_label = Label.new()
	detail_title_label.clip_text = true
	detail_title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	detail_title_label.text = "SELECT A RELIC SHELF"
	detail_title_label.position = Vector2(12.0, 4.0 if is_mob else 5.0)
	detail_title_label.size = Vector2(drect.size.x - 252.0, 18.0 if is_mob else 16.0)
	detail_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	detail_title_label.add_theme_font_override("font", FONT_TITLE)
	detail_title_label.add_theme_font_size_override("font_size", 13 if is_mob else 11)
	detail_title_label.add_theme_color_override("font_color", COLOR_GOLD)
	detail_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_child(detail_title_label)

	detail_tag_label = Label.new()
	detail_tag_label.clip_text = true
	detail_tag_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	detail_tag_label.text = "RELIC"
	detail_tag_label.position = Vector2(drect.size.x - 238.0, 5.0)
	detail_tag_label.size = Vector2(116.0, 16.0 if is_mob else 14.0)
	detail_tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_tag_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	detail_tag_label.add_theme_font_override("font", FONT_TITLE)
	detail_tag_label.add_theme_font_size_override("font_size", 10 if is_mob else 8)
	detail_tag_label.add_theme_color_override("font_color", COLOR_TEXT)
	detail_tag_label.add_theme_stylebox_override("normal", _make_pill_sb(UITheme.OAK_MID, UITheme.GOLD_BORDER_SUBTLE, 1, 3))
	detail_tag_label.visible = false
	detail_tag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_child(detail_tag_label)

	var desc_sc := ScrollContainer.new()
	desc_sc.position = Vector2(12.0, 23.0)
	desc_sc.size = Vector2(drect.size.x - 134.0, drect.size.y - 27.0)
	desc_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	desc_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	plaque.add_child(desc_sc)
	UITheme.style_scrollbar(desc_sc)

	detail_desc_label = Label.new()
	detail_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_desc_label.custom_minimum_size = Vector2(drect.size.x - 150.0, drect.size.y - 29.0)
	detail_desc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_desc_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	detail_desc_label.text = "Click a shelf above to inspect a relic (price scales by rarity + buys this round), or Reroll with Gold."
	detail_desc_label.add_theme_font_override("font", FONT_PIXEL_BODY)
	detail_desc_label.add_theme_font_size_override("font_size", 9 if is_mob else 8)
	detail_desc_label.add_theme_color_override("font_color", COLOR_TEXT)
	detail_desc_label.add_theme_constant_override("line_spacing", 1)
	detail_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_sc.add_child(detail_desc_label)

	buy_button = Button.new()
	buy_button.position = Vector2(drect.size.x - 118.0, (drect.size.y - 44.0) * 0.5) if is_mob else Vector2(drect.size.x - 114.0, (drect.size.y - 40.0) * 0.5)
	buy_button.size = Vector2(108.0, 44.0) if is_mob else Vector2(102.0, 40.0)
	buy_button.text = "BUY RELIC"
	buy_button.clip_text = true
	UITheme.style_confirm_button(buy_button, 10 if is_mob else 9)
	buy_button.pressed.connect(_on_buy_button_pressed)
	_bind_btn_anim(buy_button)
	plaque.add_child(buy_button)

func _bind_btn_anim(btn: Button) -> void:
	btn.pivot_offset = btn.size * 0.5
	btn.mouse_entered.connect(func():
		if btn.disabled:
			return
		AudioManager.play("ui_hover", 0.05, -13.0)
		var tw := btn.create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(btn, "scale", Vector2(1.04, 1.04), 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_exited.connect(func():
		var tw := btn.create_tween()
		tw.set_ignore_time_scale(true)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	)

func _build_action_row() -> void:
	var rrect := _native_to_panel(REROLL_PLAQUE_NATIVE)
	reroll_button = Button.new()
	reroll_button.position = rrect.position
	reroll_button.size = rrect.size
	reroll_button.text = ""
	reroll_button.tooltip_text = REROLL_HINT
	reroll_button.focus_mode = Control.FOCUS_NONE
	reroll_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty_reroll_sb := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		reroll_button.add_theme_stylebox_override(st, empty_reroll_sb)
	reroll_button.pressed.connect(_on_reroll_pressed)
	_bind_btn_anim(reroll_button)
	_content.add_child(reroll_button)

	var is_mob := GameConfig != null and GameConfig.is_mobile_layout()
	var cost_w := 142.0 if is_mob else 128.0
	var cost_h := 24.0 if is_mob else 20.0
	var cost_pill := Panel.new()
	cost_pill.name = "CostPill"
	cost_pill.position = Vector2((rrect.size.x - cost_w) * 0.5, rrect.size.y - (18.0 if is_mob else 16.0))
	cost_pill.size = Vector2(cost_w, cost_h)
	cost_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_pill.add_theme_stylebox_override("panel", _make_pill_sb(UITheme.OAK_DARK, COLOR_GOLD, 1, 4))
	reroll_button.add_child(cost_pill)
	reroll_button.mouse_entered.connect(func():
		if not reroll_button.disabled:
			cost_pill.add_theme_stylebox_override("panel", _make_pill_sb(UITheme.OAK_HOVER, Color(1.0, 0.94, 0.58), 2, 4))
	)
	reroll_button.mouse_exited.connect(func():
		cost_pill.add_theme_stylebox_override("panel", _make_pill_sb(UITheme.OAK_DARK, COLOR_GOLD, 1, 4))
	)

	var c_row := HBoxContainer.new()
	c_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	c_row.alignment = BoxContainer.ALIGNMENT_CENTER
	c_row.add_theme_constant_override("separation", 4)
	c_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_pill.add_child(c_row)

	var coin := TextureRect.new()
	coin.texture = TEX_COIN
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.custom_minimum_size = Vector2(12.0, 12.0)
	coin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c_row.add_child(coin)

	var lbl := Label.new()
	lbl.text = "REROLL %dG" % get_current_reroll_cost()
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FONT_PIXEL_BODY)
	lbl.add_theme_font_size_override("font_size", 10 if is_mob else 8)
	lbl.add_theme_color_override("font_color", COLOR_GOLD)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c_row.add_child(lbl)
	_reroll_cost_label = lbl

func _build_close_button() -> void:
	close_button = Button.new()
	close_button.text = ""
	close_button.icon = TEX_CLOSE
	close_button.expand_icon = true
	close_button.position = Vector2(PANEL_SIZE.x - 42.0, 10.0)
	close_button.size = Vector2(34.0, 34.0)
	close_button.custom_minimum_size = close_button.size
	close_button.pivot_offset = close_button.size * 0.5
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	close_button.mouse_filter = Control.MOUSE_FILTER_STOP
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_button.tooltip_text = "Close the shop (Esc)"
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		close_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	close_button.mouse_entered.connect(func(): _tween_close_scale(1.12))
	close_button.mouse_exited.connect(func(): _tween_close_scale(1.0))
	close_button.pressed.connect(_close)
	_content.add_child(close_button)

func _tween_close_scale(target: float) -> void:
	if close_button == null or not is_instance_valid(close_button):
		return
	var tw := create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(close_button, "scale", Vector2(target, target), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _get_offer_rarity_weight(entry: Dictionary) -> float:
	var rarity := get_relic_rarity(str(entry.get("id", "")))
	match rarity:
		"COMMON":
			return 48.0
		"UNCOMMON":
			return 28.0
		"RARE":
			return 22.0
		"EPIC":
			if current_wave_num <= 3:
				return 4.0
			elif current_wave_num <= 6:
				return 8.0
			return 13.0
		"LEGENDARY":
			if current_wave_num <= 3:
				return 0.5
			elif current_wave_num <= 6:
				return 3.0
			return 7.0
	return 16.0


func _pick_weighted_offer(candidates: Array) -> Dictionary:
	var total_w := 0.0
	for c in candidates:
		total_w += _get_offer_rarity_weight(c)
	if total_w <= 0.001:
		return candidates[randi() % candidates.size()]
	var roll := randf() * total_w
	var acc := 0.0
	for c in candidates:
		acc += _get_offer_rarity_weight(c)
		if roll <= acc:
			return c
	return candidates[candidates.size() - 1]


func _refresh_offers() -> void:
	var prev_ids: Array[String] = []
	for o in offers:
		if o.has("id") and o["id"] != null:
			prev_ids.append(str(o["id"]))

	offers.clear()
	var pool := RELICS.duplicate(true)
	pool = pool.filter(func(e):
		var rid := str(e.get("id", ""))
		if rid == DRL_CODEX_RELIC_ID:
			return drl_relic_level < MAX_DRL_RELIC_LEVEL
		return not owned_relic_ids.has(rid)
	)
	if pool.is_empty():
		pool = RELICS.duplicate(true)

	var fresh_pool: Array = pool.filter(func(e): return not prev_ids.has(str(e.get("id", ""))))
	var chosen: Array[Dictionary] = []
	for _slot in range(OFFER_COUNT):
		var pick_from: Array = fresh_pool if not fresh_pool.is_empty() else pool
		if pick_from.is_empty():
			break
		var picked := _pick_weighted_offer(pick_from)
		chosen.append(picked)
		var picked_id := str(picked.get("id", ""))
		fresh_pool = fresh_pool.filter(func(e): return str(e.get("id", "")) != picked_id)
		pool = pool.filter(func(e): return str(e.get("id", "")) != picked_id)
	for i in range(OFFER_COUNT):
		if i < chosen.size():
			offers.append(chosen[i])
		else:
			offers.append({
				"id": "",
				"name": "No wares",
				"file": "",
				"desc": "No wares available on this shelf.",
			})
	selected_offer = -1
	hovered_offer = -1
	_update_cards()
	_update_detail_plaque()
	_update_buttons()
	if bubble_label != null:
		_set_bubble_text(GREETING)

func refresh_for_round(wave_num: int = -1) -> void:
	if wave_num >= 1:
		current_wave_num = wave_num
		last_refresh_wave = wave_num
	rerolls_this_wave = 0
	purchases_this_wave = 0
	shelf_orb_discount = 0
	_refresh_offers()
	_roll_wave_special(current_wave_num, true)
	_update_buttons()

func sync_round_without_reset(wave_num: int = -1) -> void:
	if wave_num >= 1:
		current_wave_num = wave_num
	rerolls_this_wave = 0
	purchases_this_wave = 0
	shelf_orb_discount = 0
	if _special_last_rolled_wave != current_wave_num or _wave_special.is_empty():
		_roll_wave_special(current_wave_num, true)
	else:
		_update_wave_special_ui()
	if offers.is_empty():
		_refresh_offers()
	else:
		_update_cards()
		_update_detail_plaque()
		_update_buttons()

func on_wave_prep_started(wave_num: int) -> void:
	if wave_num <= 1:
		last_refresh_wave = 1
		sync_round_without_reset(wave_num)
		return
	if offers.is_empty() or (wave_num - last_refresh_wave) >= 2:
		refresh_for_round(wave_num)
	else:
		sync_round_without_reset(wave_num)


func get_relic_rarity(id_str: String) -> String:
	if id_str == SUN_JOKER_RELIC_ID:
		return "LEGENDARY"
	if id_str == DRL_CODEX_RELIC_ID:
		return "EPIC"
	var entry := RelicCatalog.get_relic(id_str)
	if entry.is_empty():
		return "RARE"
	return str(entry.get("rarity", "RARE")).to_upper()


func get_base_orb_price(id_str: String) -> int:
	if id_str == "":
		return 0
	var rarity := get_relic_rarity(id_str)
	var style: Dictionary = RelicCatalog.RARITY_STYLES.get(rarity, RelicCatalog.RARITY_STYLES["RARE"])
	return int(style.get("shard_price", RELIC_ORB_PRICE))


func get_offer_orb_price(id_str: String) -> int:
	if id_str == "":
		return 0
	return maxi(1, get_base_orb_price(id_str) + purchases_this_wave * PURCHASE_ORB_STEP - shelf_orb_discount)


func set_max_held_relics(cap: int) -> void:
	max_held_relics = maxi(GameConfig.BASE_MAX_HELD_RELICS_PER_RUN, cap)
	_update_owned_label()
	_update_buttons()


func sync_owned_state() -> void:
	_update_cards()
	_update_owned_label()
	_update_buttons()

func remove_owned_relic(relic_id: String) -> void:
	if relic_id == "":
		return
	owned_relic_ids.erase(relic_id)
	if relic_id == DRL_CODEX_RELIC_ID:
		drl_relic_level = 0
	sync_owned_state()

func _has_max_relics_reached(id_str: String) -> bool:
	if id_str == DRL_CODEX_RELIC_ID and owned_relic_ids.has(DRL_CODEX_RELIC_ID):
		return false
	return owned_relic_ids.size() >= max_held_relics

func _update_owned_label() -> void:
	if owned_label != null and is_instance_valid(owned_label):
		owned_label.text = "RELICS %d/%d" % [owned_relic_ids.size(), max_held_relics]

func _is_relic_maxed_or_owned(id_str: String) -> bool:
	if id_str == DRL_CODEX_RELIC_ID:
		return drl_relic_level >= MAX_DRL_RELIC_LEVEL
	return owned_relic_ids.has(id_str)

func get_drl_policy_variant() -> String:
	var idx := clampi(drl_relic_level, 0, DRL_POLICY_VARIANTS.size() - 1)
	return str(DRL_POLICY_VARIANTS[idx])

func get_relic_level(id_str: String) -> int:
	if id_str == DRL_CODEX_RELIC_ID:
		return drl_relic_level
	return 1 if owned_relic_ids.has(id_str) else 0

func _update_detail_plaque() -> void:
	if detail_title_label == null or detail_desc_label == null:
		return
	var active_idx := hovered_offer if hovered_offer >= 0 else selected_offer
	if active_idx >= 0 and active_idx < offers.size():
		var offer := offers[active_idx]
		var id_str := str(offer.get("id", ""))
		var is_joker := id_str == SUN_JOKER_RELIC_ID
		var is_drl := id_str == DRL_CODEX_RELIC_ID
		var rarity := get_relic_rarity(id_str)
		var r_col := RelicCatalog.get_rarity_color(rarity)
		var title_txt := str(offer.get("name", "")).to_upper()
		if is_drl:
			var cur_v := get_drl_policy_variant().to_upper()
			if drl_relic_level < MAX_DRL_RELIC_LEVEL:
				var nxt_v := str(DRL_POLICY_VARIANTS[drl_relic_level + 1]).to_upper()
				title_txt += "  [LV.%d -> %d  (%s -> %s)]" % [drl_relic_level, drl_relic_level + 1, cur_v, nxt_v]
			else:
				title_txt += "  [MAX LV.%d (%s)]" % [drl_relic_level, cur_v]
		detail_title_label.text = title_txt
		detail_title_label.add_theme_color_override("font_color", COLOR_SUN if is_joker else (Color(1.0, 0.72, 0.34) if is_drl else COLOR_GOLD))
		if detail_tag_label != null:
			detail_tag_label.visible = id_str != ""
			var kind_tag := "PASSIVE" if RelicCatalog.is_passive_relic(id_str) else "ACTIVE"
			detail_tag_label.text = "%s / %s" % [rarity, kind_tag]
			detail_tag_label.add_theme_color_override("font_color", r_col)
			detail_tag_label.add_theme_stylebox_override("normal", _make_pill_sb(UITheme.OAK_MID, r_col, 1, 3))
		detail_desc_label.text = str(offer.get("desc", ""))
		detail_desc_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.64) if is_drl else COLOR_TEXT)
	else:
		detail_title_label.text = "SELECT A RELIC SHELF"
		detail_title_label.add_theme_color_override("font_color", COLOR_GOLD)
		if detail_tag_label != null:
			detail_tag_label.visible = false
		detail_desc_label.text = "Click a shelf above to inspect a relic (price scales by rarity + buys this round), or Reroll with Gold."
		detail_desc_label.add_theme_color_override("font_color", COLOR_TEXT)

func _update_cards() -> void:
	for i in range(OFFER_COUNT):
		var card := _offer_cards[i]
		if card == null or i >= offers.size():
			continue
		var offer := offers[i]
		var cubby_glow: Panel = card.get_node_or_null("Holder/PlaqueGlow")
		var icon: TextureRect = card.get_node_or_null("Holder/Icon")
		var name_plaque: Panel = card.get_node_or_null("Holder/NamePlaque")
		var name_label: Label = card.get_node_or_null("Holder/NamePlaque/Name")
		var price_pill: Control = card.get_node_or_null("Holder/PricePill")
		var state_label: Label = card.get_node_or_null("Holder/State")
		var id_str := str(offer.get("id", ""))
		var sold := bool(offer.get("sold", false))
		var owned := _is_relic_maxed_or_owned(id_str)
		var gone := sold or owned
		var hovered := i == hovered_offer and not gone
		var selected := i == selected_offer and not gone
		var r_col := RelicCatalog.get_rarity_color(get_relic_rarity(id_str))
		if icon != null:
			if offer.has("file") and offer["file"] != "":
				icon.texture = load_relic_icon_texture(str(offer["file"]))
			else:
				icon.texture = null
			icon.modulate = Color(0.35, 0.35, 0.42, 0.72) if gone else Color.WHITE
			icon.material = _relic_outline_mat if (hovered or selected) else null
		if cubby_glow != null:
			cubby_glow.add_theme_stylebox_override("panel", _make_cubby_glow_sb(gone))
		if name_plaque != null:
			if gone:
				name_plaque.add_theme_stylebox_override("panel", _make_pill_sb(Color(0.05, 0.04, 0.05, 0.85), Color(0.34, 0.28, 0.22, 0.65), 1, 4))
			elif hovered or selected:
				name_plaque.add_theme_stylebox_override("panel", _make_pill_sb(UITheme.OAK_HOVER, r_col.lightened(0.2), 2, 4))
			else:
				name_plaque.add_theme_stylebox_override("panel", _make_pill_sb(UITheme.OAK_DARK, r_col, 1, 4))
		if name_label != null:
			var disp_name := str(offer.get("name", ""))
			if id_str == DRL_CODEX_RELIC_ID and not gone and drl_relic_level >= 1:
				disp_name = "%s +%d" % [disp_name, drl_relic_level]
			name_label.text = disp_name
			if gone:
				name_label.add_theme_color_override("font_color", Color(0.54, 0.52, 0.58))
			elif hovered or selected:
				name_label.add_theme_color_override("font_color", r_col.lightened(0.28))
			else:
				name_label.add_theme_color_override("font_color", r_col.lightened(0.15))
		if price_pill != null:
			price_pill.visible = not gone
			var offer_price := get_offer_orb_price(id_str)
			price_pill.tooltip_text = "Click to buy for %d Energy Orbs (%s)" % [offer_price, get_relic_rarity(id_str)]
			var p_lbl := price_pill.find_child("PriceLabel", true, false) as Label
			if p_lbl != null:
				p_lbl.text = "%d ORB" % offer_price if offer_price == 1 else "%d ORBS" % offer_price
		if state_label != null:
			state_label.visible = gone
			if id_str == DRL_CODEX_RELIC_ID and drl_relic_level >= MAX_DRL_RELIC_LEVEL:
				state_label.text = "MAXED"
			else:
				state_label.text = "OWNED" if owned else "SOLD"

func _say_sun_joker_denial() -> void:
	var line := str(SUN_JOKER_DENIALS[_deny_idx % SUN_JOKER_DENIALS.size()])
	_deny_idx += 1
	_bounce_merchant(-8.0)
	AudioManager.play("merchant_voice", 0.08, -4.0)
	_set_bubble_text(line)

func _inspect_offer(slot_index: int, play_sound: bool = false) -> void:
	if slot_index < 0 or slot_index >= offers.size():
		return
	var changed := selected_offer != slot_index
	selected_offer = slot_index
	var offer := offers[slot_index]
	var id_str := str(offer.get("id", ""))
	if changed:
		var relic_name := str(offer.get("name", "this relic"))
		var sold := bool(offer.get("sold", false))
		var owned := _is_relic_maxed_or_owned(id_str)
		if sold or owned:
			_set_bubble_text(GONE_LINE)
		elif id_str == SUN_JOKER_RELIC_ID:
			_say_sun_joker_denial()
		elif id_str == DRL_CODEX_RELIC_ID:
			var next_lv := mini(MAX_DRL_RELIC_LEVEL, drl_relic_level + 1)
			var next_v := str(DRL_POLICY_VARIANTS[next_lv]).to_upper()
			_set_bubble_text("Caution, commander! %s (%s, Lv.%d) shifts hero AI tactics — higher AI policies aren't always better!" % [relic_name, next_v, next_lv])
		else:
			var offer_price := get_offer_orb_price(id_str)
			var tmpl: String = INSPECT_LINES[slot_index % INSPECT_LINES.size()]
			if tmpl.count("%") == 2:
				_set_bubble_text(tmpl % [relic_name, offer_price])
			else:
				_set_bubble_text(tmpl % relic_name)
	if play_sound:
		AudioManager.play("ui_click", 0.04, -5.0)
	_update_cards()
	_update_detail_plaque()
	_update_buttons()

func _on_card_gui_input(event: InputEvent, slot_index: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var now := Time.get_ticks_msec()
			if event.double_click or (_last_click_slot == slot_index and now - _last_click_time < 450):
				_buy(slot_index)
				_last_click_slot = -1
				_last_click_time = 0
			else:
				_inspect_offer(slot_index, true)
				_last_click_slot = slot_index
				_last_click_time = now

func _on_buy_button_pressed() -> void:
	if selected_offer >= 0 and selected_offer < offers.size():
		_buy(selected_offer)
	else:
		_set_bubble_text("Click a relic shelf first, commander!")

func _buy(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= offers.size():
		return
	selected_offer = slot_index
	var offer := offers[slot_index]
	var id_str := str(offer.get("id", ""))
	if bool(offer.get("sold", false)) or _is_relic_maxed_or_owned(id_str):
		_set_bubble_text(GONE_LINE)
		return
	if _has_max_relics_reached(id_str):
		_set_bubble_text("Relic cap reached (%d/%d)! Disband a relic on the left strip to make room!" % [owned_relic_ids.size(), max_held_relics])
		AudioManager.play("ui_click", 0.04, -5.0)
		return
	var offer_price := get_offer_orb_price(id_str)
	if wave_spawner == null or not wave_spawner.spend_energy_orbs(offer_price):
		_set_bubble_text("Need %d Energy Orbs for %s! %s" % [offer_price, str(offer.get("name", "this relic")), NO_ORBS_LINE])
		return
	purchases_this_wave += 1
	offers[slot_index]["sold"] = true
	if not owned_relic_ids.has(id_str):
		owned_relic_ids.append(id_str)
	if id_str == DRL_CODEX_RELIC_ID:
		drl_relic_level = clampi(drl_relic_level + 1, 1, MAX_DRL_RELIC_LEVEL)
		drl_policy_upgraded.emit(get_drl_policy_variant(), drl_relic_level)
	GameConfig.discover_relic(id_str)
	relic_purchased.emit(id_str)
	AudioManager.play("shop_purchase", 0.04, -3.0)
	AudioManager.play("magic_ui_2", 0.06, -4.0)
	_update_cards()
	_update_detail_plaque()
	_update_owned_label()
	_update_buttons()
	if id_str == SUN_JOKER_RELIC_ID:
		_bounce_merchant(9.0)
		_set_bubble_text(BOUGHT_SUN_JOKER_LINE)
	elif id_str == DRL_CODEX_RELIC_ID:
		_bounce_merchant(7.0)
		_set_bubble_text("AI set to %s (Lv.%d/%d)! Note: higher AI policies may fight differently — watch how they position!" % [get_drl_policy_variant().to_upper(), drl_relic_level, MAX_DRL_RELIC_LEVEL])
	else:
		_set_bubble_text(BOUGHT_LINE)

func _update_buttons() -> void:
	if reroll_button != null:
		var rr_cost := get_current_reroll_cost()
		reroll_button.disabled = wave_spawner == null or wave_spawner.chips < rr_cost
		reroll_button.tooltip_text = "Reroll all 3 shop shelves for %dG (Wave %d base: %dG; doubles each reroll!)." % [rr_cost, current_wave_num, get_reroll_base_cost(current_wave_num)]
		if _reroll_cost_label != null and is_instance_valid(_reroll_cost_label):
			_reroll_cost_label.text = "REROLL %dG" % rr_cost
		var cost_pill := reroll_button.get_node_or_null("CostPill") as Control
		if cost_pill != null:
			cost_pill.modulate = Color(0.55, 0.55, 0.58, 0.85) if reroll_button.disabled else Color.WHITE
	if buy_button != null:
		var is_gone := false
		var lack_orbs := false
		var full_slots := false
		if selected_offer >= 0 and selected_offer < offers.size():
			var offer := offers[selected_offer]
			var id_str := str(offer.get("id", ""))
			var offer_price := get_offer_orb_price(id_str)
			lack_orbs = wave_spawner == null or wave_spawner.energy_orbs < offer_price
			is_gone = bool(offer.get("sold", false)) or _is_relic_maxed_or_owned(id_str) or id_str == ""
			full_slots = not is_gone and _has_max_relics_reached(id_str)
			if bool(offer.get("sold", false)):
				buy_button.text = "SOLD"
			elif _is_relic_maxed_or_owned(id_str):
				buy_button.text = "MAXED" if id_str == DRL_CODEX_RELIC_ID else "OWNED"
			elif id_str == "":
				buy_button.text = "EMPTY"
			elif full_slots:
				buy_button.text = "FULL (%d/%d)" % [owned_relic_ids.size(), max_held_relics]
			elif id_str == DRL_CODEX_RELIC_ID and drl_relic_level >= 1:
				buy_button.text = "UPGRADE %d ORBS" % offer_price
			else:
				buy_button.text = "BUY %d ORBS" % offer_price
		else:
			buy_button.text = "SELECT A RELIC"
		buy_button.disabled = is_gone or full_slots or (selected_offer >= 0 and lack_orbs)
	_update_wave_special_ui()

func _on_card_mouse_entered(slot_index: int) -> void:
	hovered_offer = slot_index
	var card := _offer_cards[slot_index] if slot_index >= 0 and slot_index < _offer_cards.size() else null
	if card != null:
		var icon: Control = card.get_node_or_null("Holder/Icon")
		if icon != null:
			var offer := offers[slot_index] if slot_index < offers.size() else {}
			var gone := bool(offer.get("sold", false)) or _is_relic_maxed_or_owned(str(offer.get("id", "")))
			if not gone:
				AudioManager.play("ui_hover", 0.05, -14.0)
				_tween_icon(icon, 1.08, float(icon.get_meta("_home_y", icon.position.y)) - 3.0)
	_inspect_offer(slot_index)

func _on_card_mouse_exited(slot_index: int) -> void:
	if hovered_offer == slot_index:
		hovered_offer = -1
	var card := _offer_cards[slot_index] if slot_index >= 0 and slot_index < _offer_cards.size() else null
	if card != null:
		var icon: Control = card.get_node_or_null("Holder/Icon")
		if icon != null:
			_tween_icon(icon, 1.0, float(icon.get_meta("_home_y", icon.position.y)))
	_update_cards()
	_update_detail_plaque()

func _on_reroll_pressed() -> void:
	var cost := get_current_reroll_cost()
	if wave_spawner == null or not wave_spawner.spend_chips(cost):
		_set_bubble_text("Need %dG to reroll! %s" % [cost, NO_GOLD_LINE])
		return
	rerolls_this_wave += 1
	shelf_orb_discount = 0
	AudioManager.play("shop_reroll", 0.06, -3.0)
	AudioManager.play("coins_clink", 0.06, -6.0)
	_bounce_merchant(-5.0)
	_refresh_offers()
	_update_buttons()
	_set_bubble_text("Fresh wares hauled! Next reroll: %dG." % get_current_reroll_cost())

func _on_merge_executed(hand_name: String) -> void:
	if bubble_label != null:
		bubble_label.text = "FUSION EXECUTED: " + hand_name + "!"
	AudioManager.play("ui_click", 0.03, -10.0)

func _close() -> void:
	close()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()

func _set_bubble_text(text: String) -> void:
	if bubble_label == null:
		return
	if _bubble_tween != null and _bubble_tween.is_valid():
		_bubble_tween.kill()
	bubble_label.text = ""
	_bubble_tween = create_tween()
	_bubble_tween.set_ignore_time_scale(true)
	for i in range(text.length()):
		_bubble_tween.tween_callback(func():
			if bubble_label != null and is_instance_valid(bubble_label):
				bubble_label.text = text.substr(0, bubble_label.text.length() + 1)
		)
		_bubble_tween.tween_interval(0.015)

func _tween_icon(icon: Control, scale_val: float, target_y: float) -> void:
	if icon == null or not is_instance_valid(icon):
		return
	var tw := icon.create_tween().set_parallel(true)
	tw.set_ignore_time_scale(true)
	tw.tween_property(icon, "scale", Vector2(scale_val, scale_val), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(icon, "position:y", target_y, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func open() -> void:
	if visible:
		return
	add_to_group("modal_open")
	move_to_front()
	visible = true
	if offers.is_empty():
		_refresh_offers()
	_wave_special_unseen = false
	selected_offer = -1
	hovered_offer = -1
	_update_cards()
	_update_detail_plaque()
	_update_owned_label()
	_update_wave_special_ui()
	_update_buttons()
	if gold_label != null and wave_spawner != null:
		gold_label.text = "%d GOLD" % wave_spawner.chips
	if orb_label != null and wave_spawner != null:
		orb_label.text = "%d ORBS" % wave_spawner.energy_orbs
	if bubble_label != null:
		_set_bubble_text(GREETING)
	var home := _panel_home()
	if _dim != null:
		_dim.color = Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0)
	_content.position = Vector2(_offscreen_x(), home.y)
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_slide_tween.set_ignore_time_scale(true)
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", home, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _dim != null:
		_slide_tween.tween_property(_dim, "color", DIM_COLOR, 0.24)
	AudioManager.play("shop_bell", 0.0, -3.0)
	AudioManager.play("door_open", 0.04, -6.0)
	shop_opened.emit()

func close() -> void:
	if not visible:
		return
	hovered_offer = -1
	if _slide_tween and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_slide_tween.set_ignore_time_scale(true)
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_content, "position", Vector2(_offscreen_x(), _panel_home().y), 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if _dim != null:
		_slide_tween.tween_property(_dim, "color", Color(DIM_COLOR.r, DIM_COLOR.g, DIM_COLOR.b, 0.0), 0.2)
	_slide_tween.chain().tween_callback(func():
		visible = false
		remove_from_group("modal_open")
		AudioManager.play("door_close", 0.04, -6.0)
		AudioManager.play("shop_bell", 0.0, -4.0)
		shop_closed.emit()
	)

func _on_chips_changed(new_chips: int) -> void:
	if gold_label != null:
		gold_label.text = "%d GOLD" % new_chips
		_update_buttons()


func _on_orbs_changed(new_orbs: int) -> void:
	if orb_label != null and is_instance_valid(orb_label):
		orb_label.text = "%d ORBS" % new_orbs
	_update_buttons()
