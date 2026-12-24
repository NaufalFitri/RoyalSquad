class_name ArenaMapGenerator
extends Node2D

const TILE_SIZE: Vector2i = Vector2i(48, 24)
const GRID_COLS: int = 32
const GRID_ROWS: int = 74
const MAP_ORIGIN: Vector2 = Vector2(-264.0, -156.0)
const ARENA_CENTER: Vector2 = Vector2(480.0, 248.0)
const DEFAULT_INITIAL_PATHS: int = 2
const MAX_PROCEDURAL_PATHS: int = 6

const TERRAIN_GRASS: int = 0
const TERRAIN_COBBLE: int = 1
const TERRAIN_FLAGSTONE: int = 2

const ISO_FLAT_GRASS_SHEET: String = "res://assets/tilesets/iso_flat_grass_sheet.png"
const ISO_FLAT_STONE_SHEET: String = "res://assets/tilesets/iso_flat_stone_sheet.png"

const PROP_DEFS: Dictionary = {
	"iso_brazier": {
		"tex": "res://assets/sprites/props/iso_brazier.png",
		"sheet": "res://assets/sprites/props/iso_brazier_sheet.png",
		"frames": 7,
		"fps": 10.0,
		"offset": Vector2(0.0, -15.0),
		"radius": 11.0,
		"glow": true,
	},
	"iso_stone_pillar": {
		"tex": "res://assets/sprites/props/iso_stone_pillar.png",
		"offset": Vector2(0.0, -19.0),
		"radius": 10.5,
		"glow": false,
		"motes": true,
	},
	"iso_banner": {
		"tex": "res://assets/sprites/props/iso_banner.png",
		"sheet": "res://assets/sprites/props/iso_banner_sheet.png",
		"frames": 7,
		"fps": 8.5,
		"offset": Vector2(0.0, -18.0),
		"radius": 8.0,
		"glow": false,
	},
	"iso_rune_obelisk": {
		"tex": "res://assets/sprites/props/iso_rune_obelisk.png",
		"offset": Vector2(0.0, -17.0),
		"radius": 11.5,
		"glow": true,
		"rune_pulse": true,
	},
	"iso_crate": {
		"tex": "res://assets/sprites/props/iso_crate.png",
		"offset": Vector2(0.0, -10.0),
		"radius": 10.5,
		"glow": false,
		"motes": true,
	},
}

static var _obelisk_rune_shader: Shader = null

@export var auto_generate_on_ready: bool = true
@export var fixed_seed: int = 0

var _ground_layer: TileMapLayer = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var enemy_spawn_points: Array[Vector2] = []
var _generated_paths: Array = []
var _current_path_count: int = DEFAULT_INITIAL_PATHS


func _ready() -> void:
	z_index = -10
	add_to_group("arena_map")
	_setup_tile_layer()
	if auto_generate_on_ready:
		generate_map(fixed_seed)


func get_enemy_spawn_points() -> Array[Vector2]:
	return enemy_spawn_points


func get_path_count() -> int:
	return _current_path_count


func _setup_tile_layer() -> void:
	if _ground_layer != null and is_instance_valid(_ground_layer):
		return

	var tileset := TileSet.new()
	tileset.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tileset.tile_layout = TileSet.TILE_LAYOUT_STACKED
	tileset.tile_offset_axis = TileSet.TILE_OFFSET_AXIS_HORIZONTAL
	tileset.tile_size = TILE_SIZE

	_add_wang_atlas_source(tileset, 0, ISO_FLAT_GRASS_SHEET)
	_add_wang_atlas_source(tileset, 1, ISO_FLAT_STONE_SHEET)

	_ground_layer = TileMapLayer.new()
	_ground_layer.name = "GroundLayer"
	_ground_layer.position = MAP_ORIGIN
	_ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ground_layer.tile_set = tileset
	add_child(_ground_layer)


func _add_wang_atlas_source(tileset: TileSet, source_id: int, tex_path: String) -> void:
	if not ResourceLoader.exists(tex_path):
		return
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null:
		return
	var atlas := TileSetAtlasSource.new()
	atlas.texture = tex
	atlas.texture_region_size = TILE_SIZE
	for row in range(4):
		for col in range(4):
			atlas.create_tile(Vector2i(col, row))
	tileset.add_source(atlas, source_id)


func generate_map(seed_override: int = 0, path_count_override: int = 0) -> void:
	if _ground_layer == null:
		_setup_tile_layer()
	_ground_layer.clear()

	if seed_override != 0:
		_rng.seed = seed_override
	else:
		_rng.randomize()

	_build_procedural_paths(path_count_override)

	var vw: int = GRID_COLS * 2 + 3
	var vh: int = GRID_ROWS + 2
	var verts: Array[int] = []
	verts.resize(vw * vh)
	verts.fill(TERRAIN_GRASS)

	for vy_idx in range(vh):
		var vy: int = vy_idx - 1
		for vx_idx in range(vw):
			var vx: int = vx_idx - 1
			var world_pos: Vector2 = MAP_ORIGIN + Vector2(float(vx) * 24.0, float(vy) * 12.0)
			var dx: float = absf(world_pos.x - ARENA_CENTER.x)
			var dy: float = absf(world_pos.y - ARENA_CENTER.y)
			var iso_d: float = dx + dy * 2.0
			var on_road: bool = _dist_to_paths_iso(world_pos) <= 28.0
			var terrain: int = TERRAIN_GRASS
			if iso_d <= 200.0:
				terrain = TERRAIN_FLAGSTONE
			elif iso_d <= 272.0 or on_road:
				terrain = TERRAIN_COBBLE
			verts[vy_idx * vw + vx_idx] = terrain

	# Buffer Flagstone away from Grass by at least 1 Cobble vertex step so Wang lookup never mixes 0 and 2
	for gy in range(GRID_ROWS):
		for gx in range(GRID_COLS):
			var cx: int = 2 * gx + (gy % 2)
			var cy: int = gy
			var v_idxs: Array[int] = [
				(cy) * vw + (cx + 1),       # NW (Top): (cx, cy - 1)
				(cy + 1) * vw + (cx + 2),   # NE (Right): (cx + 1, cy)
				(cy + 1) * vw + (cx),       # SW (Left): (cx - 1, cy)
				(cy + 2) * vw + (cx + 1),   # SE (Bottom): (cx, cy + 1)
			]
			var has_flagstone := false
			var has_grass := false
			for vi in v_idxs:
				if verts[vi] == TERRAIN_FLAGSTONE:
					has_flagstone = true
				elif verts[vi] == TERRAIN_GRASS:
					has_grass = true
			if has_flagstone and has_grass:
				for vi in v_idxs:
					if verts[vi] == TERRAIN_GRASS:
						verts[vi] = TERRAIN_COBBLE

	for gy in range(GRID_ROWS):
		for gx in range(GRID_COLS):
			var cx: int = 2 * gx + (gy % 2)
			var cy: int = gy
			var nw_t: int = verts[(cy) * vw + (cx + 1)]
			var ne_t: int = verts[(cy + 1) * vw + (cx + 2)]
			var sw_t: int = verts[(cy + 1) * vw + (cx)]
			var se_t: int = verts[(cy + 2) * vw + (cx + 1)]

			var uses_stone_sheet: bool = (nw_t == TERRAIN_FLAGSTONE or ne_t == TERRAIN_FLAGSTONE or sw_t == TERRAIN_FLAGSTONE or se_t == TERRAIN_FLAGSTONE)
			var source_id: int = 1 if uses_stone_sheet else 0
			var primary_terrain: int = TERRAIN_FLAGSTONE if uses_stone_sheet else TERRAIN_GRASS

			# Both PixelLab 4x4 sheets store tile_i at (i % 4, i / 4) where set bits mark the primary terrain.
			var b_nw: int = 1 if nw_t == primary_terrain else 0
			var b_ne: int = 1 if ne_t == primary_terrain else 0
			var b_sw: int = 1 if sw_t == primary_terrain else 0
			var b_se: int = 1 if se_t == primary_terrain else 0
			var wang: int = (b_nw << 3) | (b_ne << 2) | (b_sw << 1) | b_se

			var atlas_coord: Vector2i = Vector2i(wang % 4, int(wang / 4))
			_ground_layer.set_cell(Vector2i(gx, gy), source_id, atlas_coord)

	_populate_isometric_props()


func _build_procedural_paths(path_count_override: int = 0) -> void:
	enemy_spawn_points.clear()
	_generated_paths.clear()

	var dirs: Array[String] = ["west_upper", "east_lower", "north_west", "south_east", "west_lower", "east_upper"]
	for i in range(dirs.size() - 1, 0, -1):
		var j: int = _rng.randi() % (i + 1)
		var tmp := dirs[i]
		dirs[i] = dirs[j]
		dirs[j] = tmp

	if path_count_override > 0:
		_current_path_count = clampi(maxi(_current_path_count, path_count_override), DEFAULT_INITIAL_PATHS, MAX_PROCEDURAL_PATHS)
	else:
		_current_path_count = clampi(_current_path_count, DEFAULT_INITIAL_PATHS, MAX_PROCEDURAL_PATHS)

	for idx in range(_current_path_count):
		var d: String = dirs[idx]
		var pts: Array[Vector2] = []
		var spawn_pt := Vector2.ZERO
		match d:
			"west_upper":
				var wy: float = _rng.randf_range(135.0, 215.0)
				var wmid_y: float = clampf(wy + _rng.randf_range(-28.0, 28.0), 115.0, 240.0)
				spawn_pt = Vector2(36.0, wy)
				pts = [Vector2(-220.0, wy), spawn_pt, Vector2(180.0, wmid_y), Vector2(360.0, ARENA_CENTER.y + _rng.randf_range(-25.0, 10.0))]
			"west_lower":
				var wly: float = _rng.randf_range(295.0, 390.0)
				var wlmid_y: float = clampf(wly + _rng.randf_range(-28.0, 28.0), 265.0, 415.0)
				spawn_pt = Vector2(36.0, wly)
				pts = [Vector2(-220.0, wly), spawn_pt, Vector2(180.0, wlmid_y), Vector2(360.0, ARENA_CENTER.y + _rng.randf_range(-10.0, 30.0))]
			"east_upper":
				var euy: float = _rng.randf_range(135.0, 215.0)
				var eumid_y: float = clampf(euy + _rng.randf_range(-28.0, 28.0), 115.0, 240.0)
				spawn_pt = Vector2(924.0, euy)
				pts = [Vector2(1180.0, euy), spawn_pt, Vector2(780.0, eumid_y), Vector2(600.0, ARENA_CENTER.y + _rng.randf_range(-25.0, 10.0))]
			"east_lower":
				var ey: float = _rng.randf_range(295.0, 390.0)
				var emid_y: float = clampf(ey + _rng.randf_range(-28.0, 28.0), 265.0, 415.0)
				spawn_pt = Vector2(924.0, ey)
				pts = [Vector2(1180.0, ey), spawn_pt, Vector2(780.0, emid_y), Vector2(600.0, ARENA_CENTER.y + _rng.randf_range(-10.0, 30.0))]
			"north_west":
				# Avoid placing North gate directly behind the centered START WAVE orb
				var nx: float = _rng.randf_range(185.0, 390.0) if _rng.randf() < 0.5 else _rng.randf_range(570.0, 775.0)
				var nmid_x: float = clampf(nx + _rng.randf_range(-34.0, 34.0), 175.0, 785.0)
				spawn_pt = Vector2(nx, 82.0)
				pts = [Vector2(nx, -110.0), spawn_pt, Vector2(nmid_x, 152.0), Vector2(ARENA_CENTER.x + _rng.randf_range(-38.0, 38.0), 208.0)]
			"south_east":
				var sx: float = _rng.randf_range(185.0, 775.0)
				var smid_x: float = clampf(sx + _rng.randf_range(-34.0, 34.0), 175.0, 785.0)
				spawn_pt = Vector2(sx, 456.0)
				pts = [Vector2(sx, 630.0), spawn_pt, Vector2(smid_x, 360.0), Vector2(ARENA_CENTER.x + _rng.randf_range(-38.0, 38.0), 292.0)]

		enemy_spawn_points.append(spawn_pt)
		_generated_paths.append(pts)


func _dist_to_paths_iso(pos: Vector2) -> float:
	var best: float = INF
	for path in _generated_paths:
		var pts: Array = path
		for i in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(pos, a, b)
			var diff: Vector2 = pos - closest
			var d: float = Vector2(diff.x * 0.9, diff.y * 1.35).length()
			if d < best:
				best = d
	return best


func _populate_isometric_props() -> void:
	var props_root: Node = get_node_or_null("../Entities/MapProps")
	if props_root == null:
		return
	for child in props_root.get_children():
		child.queue_free()

	# Keep the ground completely flat; place only crisp isometric props away from courtyard and generated roads
	var anchor_props: Array[Dictionary] = [
		{"kind": "iso_brazier", "pos": Vector2(288.0, 136.0)},
		{"kind": "iso_brazier", "pos": Vector2(672.0, 136.0)},
		{"kind": "iso_brazier", "pos": Vector2(288.0, 386.0)},
		{"kind": "iso_brazier", "pos": Vector2(672.0, 386.0)},
		{"kind": "iso_banner", "pos": Vector2(240.0, 160.0)},
		{"kind": "iso_banner", "pos": Vector2(720.0, 160.0)},
	]
	for item in anchor_props:
		var p_pos: Vector2 = item["pos"] as Vector2
		if _dist_to_paths_iso(p_pos) > 34.0:
			_spawn_prop_node(props_root, str(item["kind"]), p_pos)

	var perimeter_spots: Array[Vector2] = [
		Vector2(196.0, 118.0),
		Vector2(764.0, 118.0),
		Vector2(158.0, 198.0),
		Vector2(802.0, 198.0),
		Vector2(158.0, 336.0),
		Vector2(802.0, 336.0),
		Vector2(216.0, 412.0),
		Vector2(744.0, 412.0),
		# Outer meadow props visible when zoomed out during Combat Phase
		Vector2(78.0, 128.0),
		Vector2(882.0, 128.0),
		Vector2(66.0, 260.0),
		Vector2(894.0, 260.0),
		Vector2(82.0, 416.0),
		Vector2(878.0, 416.0),
		Vector2(340.0, 96.0),
		Vector2(620.0, 96.0),
		Vector2(340.0, 444.0),
		Vector2(620.0, 444.0),
	]
	var outer_kinds: Array[String] = ["iso_stone_pillar", "iso_rune_obelisk", "iso_crate", "iso_banner"]
	for pos in perimeter_spots:
		if _rng.randf() < 0.72:
			var kind: String = outer_kinds[_rng.randi() % outer_kinds.size()]
			var jitter := Vector2(_rng.randf_range(-8.0, 8.0), _rng.randf_range(-4.0, 4.0))
			var candidate: Vector2 = pos + jitter
			if _dist_to_paths_iso(candidate) > 34.0:
				_spawn_prop_node(props_root, kind, candidate)


func _spawn_prop_node(parent_node: Node, kind: String, world_pos: Vector2) -> void:
	var def: Dictionary = PROP_DEFS.get(kind, {})
	if def.is_empty():
		return

	var prop := Node2D.new()
	prop.position = world_pos
	var prop_offset: Vector2 = def.get("offset", Vector2(0.0, -16.0))
	var sheet_path: String = str(def.get("sheet", ""))
	var anim_created: bool = false

	if sheet_path != "" and ResourceLoader.exists(sheet_path):
		var sheet := load(sheet_path) as Texture2D
		var frame_count: int = int(def.get("frames", 7))
		if sheet != null and frame_count > 1:
			var sf := SpriteFrames.new()
			sf.add_animation("idle")
			sf.set_animation_speed("idle", float(def.get("fps", 9.0)))
			sf.set_animation_loop("idle", true)
			var fw := int(sheet.get_width() / frame_count)
			var fh := sheet.get_height()
			for i in range(frame_count):
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(i * fw, 0, fw, fh)
				sf.add_frame("idle", atlas)
			var anim := AnimatedSprite2D.new()
			anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			anim.sprite_frames = sf
			anim.offset = prop_offset
			anim.speed_scale = _rng.randf_range(0.88, 1.12)
			prop.add_child(anim)
			anim.play("idle")
			anim.frame = _rng.randi() % frame_count
			anim_created = true

	if not anim_created:
		var tex_path: String = str(def["tex"])
		if not ResourceLoader.exists(tex_path):
			return
		var tex: Texture2D = load(tex_path) as Texture2D
		if tex == null:
			return
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.offset = prop_offset
		if bool(def.get("rune_pulse", false)):
			if _obelisk_rune_shader == null:
				_obelisk_rune_shader = Shader.new()
				_obelisk_rune_shader.code = """
shader_type canvas_item;
uniform float phase = 0.0;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float is_rune = step(tex.r * 1.18 + 0.08, min(tex.g, tex.b));
	float pulse = 0.72 + 0.55 * (0.5 + 0.5 * sin(TIME * 2.8 + phase - UV.y * 5.0));
	vec3 boosted = tex.rgb * mix(1.0, 1.55 * pulse, is_rune);
	COLOR = vec4(boosted, tex.a) * COLOR;
}
"""
			var mat := ShaderMaterial.new()
			mat.shader = _obelisk_rune_shader
			mat.set_shader_parameter("phase", _rng.randf_range(0.0, TAU))
			spr.material = mat
		prop.add_child(spr)

	# Compact isometric base collider so units and enemies walk in front of or behind props instead of through them.
	var col_radius: float = float(def.get("radius", 10.0))
	if col_radius > 0.0:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var cap := CapsuleShape2D.new()
		cap.radius = col_radius * 0.55
		cap.height = col_radius * 2.0
		col.shape = cap
		col.rotation = PI * 0.5
		body.add_child(col)
		prop.add_child(body)

	if bool(def.get("glow", false)):
		var glow := Polygon2D.new()
		var pts := PackedVector2Array()
		for i in range(12):
			var a: float = (TAU / 12.0) * i
			pts.append(Vector2(cos(a) * 18.0, sin(a) * 9.0))
		glow.polygon = pts
		glow.z_index = -2
		glow.color = Color(1.0, 0.62, 0.22, 0.24) if kind == "iso_brazier" else Color(0.25, 0.88, 1.0, 0.20)
		prop.add_child(glow)
		var g_tw := prop.create_tween().set_loops()
		g_tw.tween_property(glow, "modulate:a", 1.35, _rng.randf_range(0.45, 0.75))
		g_tw.tween_property(glow, "modulate:a", 0.68, _rng.randf_range(0.45, 0.75))

	if bool(def.get("motes", false)) or kind == "iso_rune_obelisk":
		var mote_col: Color = Color(0.35, 0.95, 1.0, 0.85) if kind == "iso_rune_obelisk" else (Color(0.95, 0.92, 0.72, 0.65) if kind == "iso_stone_pillar" else Color(0.85, 0.95, 0.55, 0.7))
		for m_i in range(2):
			var mote := ColorRect.new()
			mote.size = Vector2(2.0, 2.0)
			mote.color = mote_col
			mote.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var start_x: float = _rng.randf_range(-9.0, 9.0)
			var start_y: float = _rng.randf_range(-24.0, -8.0) if kind != "iso_crate" else _rng.randf_range(-16.0, -6.0)
			mote.position = Vector2(start_x, start_y)
			mote.modulate.a = 0.0
			prop.add_child(mote)
			var rise: float = _rng.randf_range(8.0, 14.0)
			var dur: float = _rng.randf_range(1.2, 1.9)
			var tw := prop.create_tween().set_loops()
			tw.tween_interval(_rng.randf_range(0.0, 0.9) + float(m_i) * 0.45)
			tw.tween_property(mote, "modulate:a", 0.85, dur * 0.25)
			tw.parallel().tween_property(mote, "position:y", start_y - rise * 0.35, dur * 0.25)
			tw.tween_property(mote, "modulate:a", 0.0, dur * 0.75)
			tw.parallel().tween_property(mote, "position:y", start_y - rise, dur * 0.75)
			tw.tween_callback(func():
				if is_instance_valid(mote):
					mote.position = Vector2(start_x, start_y)
			)

	parent_node.add_child(prop)
