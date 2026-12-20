class_name ArenaMapGenerator
extends Node2D

const TILE_SIZE: Vector2i = Vector2i(48, 24)
const GRID_COLS: int = 18
const GRID_ROWS: int = 39
const MAP_ORIGIN: Vector2 = Vector2(72.0, 12.0)
const ARENA_CENTER: Vector2 = Vector2(480.0, 248.0)
# The ArenaMap node is scaled up 1.68x about ARENA_CENTER to cover the 1200x675 arena.
# Props are added under Entities/MapProps, outside that node, so scale their positions here.
const WORLD_SCALE: float = 1.68

const TERRAIN_GRASS: int = 0
const TERRAIN_COBBLE: int = 1
const TERRAIN_FLAGSTONE: int = 2

const ISO_FLAT_GRASS_SHEET: String = "res://assets/tilesets/iso_flat_grass_sheet.png"
const ISO_FLAT_STONE_SHEET: String = "res://assets/tilesets/iso_flat_stone_sheet.png"
const GRASS_STONE_META_PATH: String = "res://assets/tilesets/grass_stone_tileset.json"
const STONE_ARENA_META_PATH: String = "res://assets/tilesets/stone_arena_tileset.json"

const DEFAULT_WANG_COORDS: Dictionary = {
	0: Vector2i(2, 1),
	1: Vector2i(3, 1),
	2: Vector2i(2, 2),
	3: Vector2i(1, 2),
	4: Vector2i(2, 0),
	5: Vector2i(3, 2),
	6: Vector2i(0, 1),
	7: Vector2i(3, 3),
	8: Vector2i(1, 1),
	9: Vector2i(2, 3),
	10: Vector2i(1, 0),
	11: Vector2i(0, 2),
	12: Vector2i(3, 0),
	13: Vector2i(0, 0),
	14: Vector2i(1, 3),
	15: Vector2i(0, 3),
}

const PROP_DEFS: Dictionary = {
	"iso_brazier": {
		"tex": "res://assets/sprites/props/iso_brazier.png",
		"offset": Vector2(0.0, -18.0),
		"glow": true,
	},
	"iso_stone_pillar": {
		"tex": "res://assets/sprites/props/iso_stone_pillar.png",
		"offset": Vector2(0.0, -24.0),
		"glow": false,
	},
	"iso_banner": {
		"tex": "res://assets/sprites/props/iso_banner.png",
		"offset": Vector2(0.0, -25.0),
		"glow": false,
	},
	"iso_rune_obelisk": {
		"tex": "res://assets/sprites/props/iso_rune_obelisk.png",
		"offset": Vector2(0.0, -24.0),
		"glow": true,
	},
	"iso_crate": {
		"tex": "res://assets/sprites/props/iso_crate.png",
		"offset": Vector2(0.0, -15.0),
		"glow": false,
	},
}

@export var auto_generate_on_ready: bool = true
@export var fixed_seed: int = 0

var _ground_layer: TileMapLayer = null
var _grass_wang: Dictionary = {}
var _stone_wang: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	z_index = -10
	_setup_tile_layer()
	if auto_generate_on_ready:
		generate_map(fixed_seed)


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

	_grass_wang = _load_wang_lookup(GRASS_STONE_META_PATH)
	_stone_wang = _load_wang_lookup(STONE_ARENA_META_PATH)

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


func _load_wang_lookup(meta_path: String) -> Dictionary:
	var lookup: Dictionary = DEFAULT_WANG_COORDS.duplicate()
	if not FileAccess.file_exists(meta_path):
		return lookup
	var raw: String = FileAccess.get_file_as_string(meta_path)
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return lookup
	var tileset_data: Dictionary = parsed.get("tileset_data", {})
	var tiles: Array = tileset_data.get("tiles", [])
	for t in tiles:
		if typeof(t) != TYPE_DICTIONARY:
			continue
		var corners: Dictionary = t.get("corners", {})
		var bbox: Dictionary = t.get("bounding_box", {})
		var nw: int = 1 if str(corners.get("NW", "lower")) == "upper" else 0
		var ne: int = 1 if str(corners.get("NE", "lower")) == "upper" else 0
		var sw: int = 1 if str(corners.get("SW", "lower")) == "upper" else 0
		var se: int = 1 if str(corners.get("SE", "lower")) == "upper" else 0
		var wang_idx: int = (nw << 3) | (ne << 2) | (sw << 1) | se
		var col: int = int(bbox.get("x", 0)) / 32
		var row: int = int(bbox.get("y", 0)) / 32
		lookup[wang_idx] = Vector2i(col, row)
	return lookup


func generate_map(seed_override: int = 0) -> void:
	if _ground_layer == null:
		_setup_tile_layer()
	_ground_layer.clear()

	if seed_override != 0:
		_rng.seed = seed_override
	else:
		_rng.randomize()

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
			var on_road: bool = (dx <= 44.0) or (dy <= 22.0)
			var terrain: int = TERRAIN_GRASS
			if iso_d <= 185.0:
				terrain = TERRAIN_FLAGSTONE
			elif iso_d <= 268.0 or on_road:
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
			var threshold: int = TERRAIN_FLAGSTONE if uses_stone_sheet else TERRAIN_COBBLE

			var b_nw: int = 1 if nw_t >= threshold else 0
			var b_ne: int = 1 if ne_t >= threshold else 0
			var b_sw: int = 1 if sw_t >= threshold else 0
			var b_se: int = 1 if se_t >= threshold else 0
			var wang: int = (b_nw << 3) | (b_ne << 2) | (b_sw << 1) | b_se

			var atlas_coord: Vector2i = (_stone_wang.get(wang, Vector2i(0, 3)) if uses_stone_sheet else _grass_wang.get(wang, Vector2i(2, 1)))
			_ground_layer.set_cell(Vector2i(gx, gy), source_id, atlas_coord)

	_populate_isometric_props()


func _populate_isometric_props() -> void:
	var props_root: Node = get_node_or_null("../Entities/MapProps")
	if props_root == null:
		return
	for child in props_root.get_children():
		child.queue_free()

	# Keep the ground completely flat; place only crisp isometric props around the courtyard perimeter
	var anchor_props: Array[Dictionary] = [
		{"kind": "iso_brazier", "pos": Vector2(288.0, 136.0)},
		{"kind": "iso_brazier", "pos": Vector2(672.0, 136.0)},
		{"kind": "iso_brazier", "pos": Vector2(288.0, 386.0)},
		{"kind": "iso_brazier", "pos": Vector2(672.0, 386.0)},
		{"kind": "iso_banner", "pos": Vector2(240.0, 160.0)},
		{"kind": "iso_banner", "pos": Vector2(720.0, 160.0)},
	]
	for item in anchor_props:
		_spawn_prop_node(props_root, str(item["kind"]), item["pos"] as Vector2)

	var perimeter_spots: Array[Vector2] = [
		Vector2(196.0, 118.0),
		Vector2(764.0, 118.0),
		Vector2(158.0, 198.0),
		Vector2(802.0, 198.0),
		Vector2(158.0, 336.0),
		Vector2(802.0, 336.0),
		Vector2(216.0, 412.0),
		Vector2(744.0, 412.0),
	]
	var outer_kinds: Array[String] = ["iso_stone_pillar", "iso_rune_obelisk", "iso_crate", "iso_banner"]
	for pos in perimeter_spots:
		if _rng.randf() < 0.72:
			var kind: String = outer_kinds[_rng.randi() % outer_kinds.size()]
			var jitter := Vector2(_rng.randf_range(-8.0, 8.0), _rng.randf_range(-4.0, 4.0))
			_spawn_prop_node(props_root, kind, pos + jitter)


func _spawn_prop_node(parent_node: Node, kind: String, world_pos: Vector2) -> void:
	var def: Dictionary = PROP_DEFS.get(kind, {})
	if def.is_empty():
		return
	var tex_path: String = str(def["tex"])
	if not ResourceLoader.exists(tex_path):
		return
	var tex: Texture2D = load(tex_path) as Texture2D
	if tex == null:
		return

	var prop := Node2D.new()
	prop.position = ARENA_CENTER + (world_pos - ARENA_CENTER) * WORLD_SCALE
	prop.scale = Vector2.ONE * WORLD_SCALE

	var spr := Sprite2D.new()
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.offset = def.get("offset", Vector2(0.0, -18.0))
	prop.add_child(spr)

	if bool(def.get("glow", false)):
		var glow := Polygon2D.new()
		var pts := PackedVector2Array()
		for i in range(12):
			var a: float = (TAU / 12.0) * i
			pts.append(Vector2(cos(a) * 18.0, sin(a) * 9.0))
		glow.polygon = pts
		glow.z_index = -1
		glow.color = Color(1.0, 0.6, 0.2, 0.22) if kind == "iso_brazier" else Color(0.25, 0.85, 1.0, 0.18)
		prop.add_child(glow)

	parent_node.add_child(prop)
