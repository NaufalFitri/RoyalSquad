extends AIController2D

@onready var unit: BaseUnit = get_parent()
@onready var ray_sensor: RaycastSensor2D = get_node_or_null("RaycastSensor2D")

const SUIT_PREFIXES := {
	CardData.Suit.SPADE: "spade",
	CardData.Suit.HEART: "heart",
	CardData.Suit.CLUB: "club",
	CardData.Suit.DIAMOND: "diamond",
}

const SUIT_MODELS := {
	CardData.Suit.SPADE: "res://models/spade.json",
	CardData.Suit.HEART: "res://models/heart.json",
	CardData.Suit.CLUB: "res://models/club.json",
	CardData.Suit.DIAMOND: "res://models/diamond.json",
}

static var _policy_cache: Dictionary = {}
var _policy_data: Dictionary = {}
var _smooth_move: Vector2 = Vector2.ZERO
var _cached_move: Vector2 = Vector2.ZERO
var _ai_tick_offset: int = 0
var _cached_board: ArenaBoardManager = null
var _cached_map: Node = null

func _get_board() -> ArenaBoardManager:
	if _cached_board == null or not is_instance_valid(_cached_board):
		_cached_board = get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
	return _cached_board

func load_suit_policy(suit: int, variant: String = "") -> void:
	var prefix: String = SUIT_PREFIXES.get(suit, "")
	if prefix == "":
		heuristic = "human"
		return

	# e.g., variant = "aggro" -> "res://models/spade_aggro.json", variant = "" -> "res://models/spade.json"
	var path := "res://models/%s_%s.json" % [prefix, variant] if variant != "" else "res://models/%s.json" % prefix
	if not FileAccess.file_exists(path):
		# Fall back to the default <suit>.json if that specific variant isn't trained yet
		path = "res://models/%s.json" % prefix
	if not FileAccess.file_exists(path):
		push_warning("Missing policy JSON at %s — using heuristic fallback." % path)
		heuristic = "human"
		return

	if _policy_cache.has(path):
		_policy_data = _policy_cache[path]
		heuristic = "onnx"
		return

	var text := FileAccess.get_file_as_string(path)
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		_policy_cache[path] = parsed
		_policy_data = parsed
		heuristic = "onnx"

var suit_id: int = 0

func _ready() -> void:
	super._ready()
	add_to_group("AGENT")
	_ai_tick_offset = absi(get_instance_id()) % 3

# Add to UnitAIController2D.gd:
@export var aggression_multiplier: float = 1.0 # Set to 1.6 for your 60k Aggressive Relic fine-tune!

func notify_stamina_attempt(action_type: String, success: bool, context_value: float = 0.0) -> void:
	if not success:
		# Tried to dash or cast skill without enough shared stamina
		reward -= 0.15
		return

	match action_type:
		"dash":
			# context_value = distance to nearest enemy
			if context_value <= 50.0:
				reward += 0.35 # Clutch dodge / gap-close!
			else:
				reward -= 0.25 * (2.0 - aggression_multiplier) # Penalize random dashing when safe
		"skill":
			# context_value = number of valid targets hit / healed
			if context_value <= 0.0:
				reward -= 0.30 # Whiffed skill & wasted shared stamina
			else:
				var mult := 1.2 if context_value >= 2.0 else 1.0
				reward += 0.25 * context_value * mult * aggression_multiplier
				var board := _get_board()
				if board and board.get_stamina_ratio() < 0.35 and context_value < 2.0 and suit_id != CardData.Suit.HEART:
					reward -= 0.12 # Discourage draining low reserve stamina on single-target casts

func set_suit(new_suit: int) -> void:
	suit_id = new_suit

# 1. OBSERVATION SPACE (Ray Sensor floats + 9 normalized tactical floats)
func get_obs() -> Dictionary:
	var obs: Array[float] = []
	var stamina_ratio := 1.0
	var can_dash := 1.0
	var can_skill := 1.0
	var board := _get_board()
	if board and unit:
		stamina_ratio = board.get_stamina_ratio()
		can_dash = 1.0 if board.can_spend_stamina(unit.DASH_STAMINA_COST) else 0.0
		can_skill = 1.0 if board.can_spend_stamina(unit.skill_stamina_cost) else 0.0

	obs.append(stamina_ratio)
	obs.append(can_dash)
	obs.append(can_skill)
	
	# 1. Self state (4 floats)
	obs.append(unit.hp / maxf(1.0, unit.max_hp))
	obs.append(1.0 if unit.dash_cooldown <= 0.0 else 0.0)
	obs.append(1.0 if unit.skill_cooldown <= 0.0 else 0.0)
	obs.append(float(suit_id) / 3.0)
	
	# 2. Direction & distance to nearest enemy (3 floats)
	var enemy := unit._find_nearest_enemy()
	if enemy:
		var to_e := enemy.global_position - unit.global_position
		var dist_e := to_e.length()
		var dir_e := to_e.normalized() if dist_e > 0.001 else Vector2.ZERO
		obs.append(dir_e.x)
		obs.append(dir_e.y)
		obs.append(clampf(dist_e / 200.0, 0.0, 1.0))
	else:
		obs.append_array([0.0, 0.0, 1.0])
	
	# 3. Direction, distance & HP of lowest-HP ally (4 floats — crucial for Heart!)
	var ally := unit._find_lowest_hp_ally()
	if ally:
		var to_a := ally.global_position - unit.global_position
		var dist_a := to_a.length()
		var dir_a := to_a.normalized() if dist_a > 0.001 else Vector2.ZERO
		obs.append(dir_a.x)
		obs.append(dir_a.y)
		obs.append(clampf(dist_a / 200.0, 0.0, 1.0))
		obs.append(ally.hp / maxf(1.0, ally.max_hp))
	else:
		obs.append_array([0.0, 0.0, 1.0, 1.0])
		
	# 5. Tactical trigger flags & local crowd threat context
	var enemy_in_danger := 0.0
	var skill_target_valid := 0.0
	var crowd_ctx := _get_crowd_context(95.0)
	var enemies_near_count: int = int(crowd_ctx["count"])
	var retreat_dir: Vector2 = crowd_ctx["retreat_dir"]
	if enemy:
		var dist_e := unit.global_position.distance_to(enemy.global_position)
		enemy_in_danger = 1.0 if dist_e <= 42.0 else 0.0
		var is_ascended := unit.card_data != null and unit.card_data.ascended_form != CardData.AscendedForm.NONE
		match suit_id:
			CardData.Suit.SPADE:
				skill_target_valid = 1.0 if (dist_e > (20.0 if is_ascended else 45.0) and dist_e <= 145.0) else 0.0
			CardData.Suit.CLUB:
				skill_target_valid = 1.0 if dist_e <= (75.0 if is_ascended else 48.0) else 0.0
			CardData.Suit.DIAMOND:
				skill_target_valid = 1.0 if dist_e <= 165.0 else 0.0
	if suit_id == CardData.Suit.HEART:
		var injured := unit._find_lowest_hp_ally()
		if injured and injured.hp < injured.max_hp * 0.85 and unit.global_position.distance_to(injured.global_position) <= 90.0:
			skill_target_valid = 1.0
	
	obs.append(enemy_in_danger)
	obs.append(skill_target_valid)
	obs.append(1.0 if (unit.hp / maxf(1.0, unit.max_hp)) < 0.45 else 0.0) # Low HP panic flag
	
	# 4. Normalized arena position (-1 to +1 from center — stops wall hugging!)
	var arena_center := (unit.arena_min + unit.arena_max) * 0.5
	var half_size := (unit.arena_max - unit.arena_min) * 0.5
	var nx_obs := clampf((unit.global_position.x - arena_center.x) / maxf(1.0, half_size.x), -1.0, 1.0)
	var ny_obs := clampf((unit.global_position.y - arena_center.y) / maxf(1.0, half_size.y), -1.0, 1.0)
	# Keep RL policy from reversing due to sector boundary penalties inside multi-branch Castle Siege gates.
	if not unit.is_training_unit and unit.assigned_gate_id != "":
		nx_obs = clampf(nx_obs, -0.55, 0.55)
		ny_obs = clampf(ny_obs, -0.55, 0.55)
	obs.append(nx_obs)
	obs.append(ny_obs)
	
	# 5. Optional RaycastSensor2D rays if attached
	if ray_sensor:
		obs.append_array(ray_sensor.get_observation())

	# 6. Appended cluster & action-lock context (appended at tail to keep base indices aligned)
	obs.append(clampf(float(enemies_near_count) / 4.0, 0.0, 1.0))
	obs.append(1.0 if (unit.has_method("_is_action_locked") and unit._is_action_locked()) else 0.0)

	# 7. Stance & post-kill Order context (4 floats -> total 34 obs features; backward-compatible tail append)
	var is_def: float = 1.0 if unit.stance == BaseUnit.CombatStance.DEFENSE else 0.0
	var ord_active: float = 1.0 if unit.is_post_kill_order_active() else 0.0
	var ord_dx: float = 0.0
	var ord_dy: float = 0.0
	if ord_active > 0.5:
		var to_ord: Vector2 = unit.order_target_pos - unit.global_position
		if to_ord.length() > 1.0:
			var nd := to_ord.normalized()
			ord_dx = nd.x
			ord_dy = nd.y
	obs.append(is_def)
	obs.append(ord_active)
	obs.append(ord_dx)
	obs.append(ord_dy)

	# 8. Appended crowd-evasion direction vector (indices 25..26 -> 27 obs features; compatible with 25-input JSONs)
	obs.append(retreat_dir.x)
	obs.append(retreat_dir.y)
	
	return {"obs": obs}


func _get_crowd_context(radius: float = 95.0) -> Dictionary:
	var near_count := 0
	var repel := Vector2.ZERO
	if unit == null or not is_instance_valid(unit):
		return { "count": 0, "retreat_dir": Vector2.ZERO }
	for e_node in get_tree().get_nodes_in_group("enemies"):
		if e_node is Node2D and unit._is_enemy_visible_to_units(e_node):
			var away: Vector2 = unit.global_position - (e_node as Node2D).global_position
			var d := away.length()
			if d <= radius:
				near_count += 1
				var dir := away / maxf(1.0, d)
				repel += dir / maxf(24.0, d)
	var retreat_dir := repel.normalized() if repel.length_squared() > 0.0001 else Vector2.ZERO
	return { "count": near_count, "retreat_dir": retreat_dir }

# 2. ACTION SPACE (Continuous 2D move + Discrete Dash + Discrete Signature Skill)
func get_action_space() -> Dictionary:
	return {
		"move": { "size": 2, "action_type": "continuous" },
		"dash": { "size": 2, "action_type": "discrete" },
		"use_skill": { "size": 2, "action_type": "discrete" }
	}

# 3. APPLY ACTIONS FROM NEURAL NETWORK
func set_action(action) -> void:
	var move_vec := Vector2(action["move"][0], action["move"][1])
	unit.desired_move_dir = move_vec.limit_length(1.0)
	if action["dash"] == 1:
		unit.trigger_dash()
	if action["use_skill"] == 1:
		unit.trigger_skill()

# 4. SUIT-SPECIFIC REWARD SHAPING
func _physics_process(delta: float) -> void:
	if unit == null or unit.is_dead or unit.stationed_on_tower or not unit._is_combat_active():
		return

	# Live inference mode (when .json policy is loaded); run NN + raycasts at staggered 20Hz to eliminate CPU lag
	if not _policy_data.is_empty():
		var live_enemy := unit._find_nearest_enemy()
		if not unit.is_training_unit and live_enemy == null:
			var need_heal := false
			if suit_id == CardData.Suit.HEART:
				var injured := unit._find_lowest_hp_ally()
				need_heal = injured != null and injured.hp < injured.max_hp
			if not need_heal:
				_cached_move = Vector2.ZERO
				unit.desired_move_dir = Vector2.ZERO
				return
		var to_live := (live_enemy.global_position - unit.global_position) if live_enemy != null else Vector2.ZERO
		var live_dist := to_live.length()
		var live_dir := (to_live / live_dist) if live_dist > 0.001 else Vector2.ZERO
		if not unit.is_training_unit and unit.stance == BaseUnit.CombatStance.STAY and not unit.is_post_kill_order_active():
			if live_enemy == null or live_dist > BaseUnit.STAY_TRIGGER_RADIUS:
				_cached_move = Vector2.ZERO
				unit.desired_move_dir = Vector2.ZERO
				return
			# Enemy is really close: hold range if ranged, or step in closely for melee without dashing/blinking away
			if suit_id == CardData.Suit.DIAMOND or suit_id == CardData.Suit.HEART:
				_cached_move = Vector2.ZERO
			elif live_dist > unit.attack_range * 0.90:
				_cached_move = live_dir
			else:
				_cached_move = Vector2.ZERO
			unit.desired_move_dir = _cached_move
			if unit.skill_cooldown <= 0.0 and live_dist <= BaseUnit.STAY_TRIGGER_RADIUS and (suit_id == CardData.Suit.CLUB or suit_id == CardData.Suit.DIAMOND):
				unit.trigger_skill()
			return
		# Beyond RL training duel distance (>175px) in Castle Siege, march toward enemy using map pathfinding.
		if not unit.is_training_unit and unit.assigned_gate_id != "" and live_enemy != null:
			var chase_thresh := maxf(unit.attack_range + 45.0, 175.0)
			if live_dist > chase_thresh and unit.stance == BaseUnit.CombatStance.ATTACK:
				_cached_move = unit._steer_with_nav(live_enemy.global_position) if unit.has_method("_steer_with_nav") else live_dir
				unit.desired_move_dir = _cached_move
				return
		# Skip expensive raycasts & MLP pass while attack/skill animation locks movement anyway.
		if not unit.is_training_unit and unit.has_method("_is_action_locked") and unit._is_action_locked():
			return
		var tick_stride := 5 if (not unit.is_training_unit and Engine.time_scale > 1.5) else 4
		if (Engine.get_physics_frames() + _ai_tick_offset) % tick_stride == 0:
			var obs: Array = get_obs()["obs"]
			var action := _predict_action(obs)
			var nn_move := Vector2(action["move"][0], action["move"][1]).limit_length(1.0)
			if not unit.is_training_unit and live_enemy != null and unit.stance == BaseUnit.CombatStance.ATTACK:
				# Use A* pathfinding when moat/castle/obstacles block straight path to enemy
				if _cached_map == null or not is_instance_valid(_cached_map):
					_cached_map = get_tree().get_first_node_in_group("arena_map")
				var blocked_line := _cached_map != null and _cached_map.has_method("_has_clear_nav_line") and not bool(_cached_map.call("_has_clear_nav_line", unit.global_position, live_enemy.global_position))
				if blocked_line and unit.has_method("_steer_with_nav"):
					nn_move = unit._steer_with_nav(live_enemy.global_position)
					action["move"] = [nn_move.x, nn_move.y]
				# Fix trained policy left/right gate asymmetry & collapsed skill logits so melee units always contribute.
				elif suit_id == CardData.Suit.SPADE:
					if unit.skill_cooldown <= 0.0 and live_dist >= 44.0 and live_dist <= 168.0:
						action["use_skill"] = 1
					var hp_ratio := unit.hp / maxf(1.0, unit.max_hp)
					if live_dist > unit.attack_range * 0.90 and (hp_ratio >= 0.35 or unit.skill_cooldown <= 0.0):
						if nn_move.dot(live_dir) < 0.35 or nn_move.length() < 0.35:
							var flank_sign := 1.0 if (unit.get_instance_id() % 2 == 0) else -1.0
							var perp := Vector2(-live_dir.y, live_dir.x) * flank_sign
							var flank_weight := 0.28 if live_dist <= 90.0 else 0.12
							nn_move = (live_dir + perp * flank_weight).normalized()
							action["move"] = [nn_move.x, nn_move.y]
				elif suit_id == CardData.Suit.CLUB:
					if live_dist > unit.attack_range * 0.95 and (nn_move.dot(live_dir) < 0.20 or nn_move.length() < 0.30):
						nn_move = live_dir
						action["move"] = [nn_move.x, nn_move.y]
			elif not unit.is_training_unit and unit.stance == BaseUnit.CombatStance.DEFENSE:
				# Let BaseUnit defense positioning hold safe backline without NN dashing/charging into enemy mobs
				action["dash"] = 0
			_cached_move = nn_move
			set_action(action)
		else:
			unit.desired_move_dir = _cached_move
		return
	
	# 1. Anti-wall-camping penalty: mild outer border nudge only near actual edges
	var arena_center := (unit.arena_min + unit.arena_max) * 0.5
	var half_size := (unit.arena_max - unit.arena_min) * 0.5
	var nx := absf(unit.global_position.x - arena_center.x) / maxf(1.0, half_size.x)
	var ny := absf(unit.global_position.y - arena_center.y) / maxf(1.0, half_size.y)
	if nx > 0.94 or ny > 0.94:
		reward -= 0.018
	if unit._prop_unstick_timer > 0.0:
		reward -= 0.02
	
	# 2. Suit-specific positioning & directional progress shaping
	var enemy := unit._find_nearest_enemy()
	match suit_id:
		CardData.Suit.SPADE:
			# Assassin: reward closing distance into melee/blink range!
			if enemy:
				var to_e := enemy.global_position - unit.global_position
				var dist := to_e.length()
				var approach := unit.desired_move_dir.dot(to_e.normalized()) if dist > 1.0 else 0.0
				if dist <= 38.0:
					reward += 0.045
				elif dist <= 145.0:
					reward += 0.015 + maxf(0.0, approach) * 0.03
				else:
					reward += -0.02 + approach * 0.045
		
		CardData.Suit.CLUB:
			# Bruiser: reward frontlining right inside 38px attack range
			if enemy:
				var to_e := enemy.global_position - unit.global_position
				var dist := to_e.length()
				var approach := unit.desired_move_dir.dot(to_e.normalized()) if dist > 1.0 else 0.0
				if dist <= 35.0:
					reward += 0.045
				else:
					reward += -0.015 + approach * 0.045
		
		CardData.Suit.DIAMOND:
			# Marksman: sweet-spot strictly inside attack_range (75..130px inside 140px)
			if enemy:
				var to_e := enemy.global_position - unit.global_position
				var dist := to_e.length()
				var approach := unit.desired_move_dir.dot(to_e.normalized()) if dist > 1.0 else 0.0
				if dist >= 75.0 and dist <= 130.0:
					reward += 0.05
					if unit.desired_move_dir.length() < 0.25:
						reward += 0.015
				elif dist < 75.0:
					reward += -0.045 + (-approach) * 0.045 # Kite away from melee threats
				else:
					reward += -0.02 + approach * 0.045 # Approach into 130px firing range
		
		CardData.Suit.HEART:
			# Medic: stay close to injured teammates; poke safely from 60..82px when allies are healthy
			var ally := unit._find_lowest_hp_ally()
			if ally and ally.hp < ally.max_hp * 0.9:
				var to_a := ally.global_position - unit.global_position
				var dist_a := to_a.length()
				var approach_a := unit.desired_move_dir.dot(to_a.normalized()) if dist_a > 1.0 else 0.0
				if dist_a <= 75.0:
					reward += 0.045
				else:
					reward += -0.02 + approach_a * 0.04
			elif enemy:
				var to_e := enemy.global_position - unit.global_position
				var dist_e := to_e.length()
				var approach_e := unit.desired_move_dir.dot(to_e.normalized()) if dist_e > 1.0 else 0.0
				if dist_e >= 60.0 and dist_e <= 82.0:
					reward += 0.035
				elif dist_e > 82.0:
					reward += -0.01 + approach_e * 0.035
			if enemy:
				var to_e2 := enemy.global_position - unit.global_position
				if to_e2.length() < 48.0:
					var approach_e2 := unit.desired_move_dir.dot(to_e2.normalized()) if to_e2.length() > 1.0 else 0.0
					reward += -0.035 + (-approach_e2) * 0.035

	# 2b. Crowd caution & defensive spacing shaping when surrounded by 2+ enemies
	var crowd_ctx2 := _get_crowd_context(90.0)
	var near_c: int = int(crowd_ctx2["count"])
	var crowd_away: Vector2 = crowd_ctx2["retreat_dir"]
	if near_c >= 2 and crowd_away.length_squared() > 0.01:
		var hp_r := unit.hp / maxf(1.0, unit.max_hp)
		var retreat_align := unit.desired_move_dir.dot(crowd_away)
		if suit_id == CardData.Suit.DIAMOND or suit_id == CardData.Suit.HEART:
			reward += -0.032 * float(near_c - 1) + retreat_align * 0.055
		elif suit_id == CardData.Suit.SPADE and (hp_r < 0.60 or unit.skill_cooldown > 0.0):
			reward += -0.024 * float(near_c - 1) + retreat_align * 0.045
		elif suit_id == CardData.Suit.CLUB and near_c >= 3 and hp_r < 0.40:
			reward += retreat_align * 0.040

	# 3. Stance & post-kill Order reward shaping
	if unit.is_post_kill_order_active():
		var to_ord: Vector2 = unit.order_target_pos - unit.global_position
		var dist_ord := to_ord.length()
		if dist_ord <= 18.0:
			reward += 0.15
		else:
			var approach_ord := unit.desired_move_dir.dot(to_ord.normalized())
			reward += -0.015 + approach_ord * 0.06
	elif unit.stance == BaseUnit.CombatStance.DEFENSE and enemy:
		var atk_center := Vector2.ZERO
		var atk_cnt := 0
		for n in get_tree().get_nodes_in_group("player_units"):
			if n is BaseUnit and n != unit and not n.is_dead and n.stance == BaseUnit.CombatStance.ATTACK:
				atk_center += n.global_position
				atk_cnt += 1
		if atk_cnt > 0:
			var frontline := atk_center / float(atk_cnt)
			var self_d := unit.global_position.distance_to(enemy.global_position)
			var front_d := frontline.distance_to(enemy.global_position)
			if self_d >= front_d + 10.0 and self_d <= front_d + 60.0:
				reward += 0.045
			else:
				reward -= 0.045

func _predict_action(obs: Array) -> Dictionary:
	var x: Array[float] = []
	for v in obs:
		x.append(float(v))
	
	# Forward pass through hidden Linear + Tanh layers
	for layer in _policy_data["layers"]:
		var w: Array = layer["w"]
		var b: Array = layer["b"]
		var next_x: Array[float] = []
		for i in range(w.size()):
			var row: Array = w[i]
			var sum: float = float(b[i])
			for j in range(mini(x.size(), row.size())):
				sum += x[j] * float(row[j])
			next_x.append(tanh(sum))
		x = next_x
	
	# Forward pass through action head: [move_x, move_y, dash_0, dash_1, skill_0, skill_1]
	var hw: Array = _policy_data["head_w"]
	var hb: Array = _policy_data["head_b"]
	var out: Array[float] = []
	for i in range(hw.size()):
		var row: Array = hw[i]
		var sum: float = float(hb[i])
		for j in range(mini(x.size(), row.size())):
			sum += x[j] * float(row[j])
		out.append(sum)
	
	if out.size() < 4:
		return {"move": [0.0, 0.0], "dash": 0, "use_skill": 0}
		
	if out.size() >= 6:
		var raw6 := Vector2(clampf(out[0], -1.0, 1.0), clampf(out[1], -1.0, 1.0))
		_smooth_move = _smooth_move.lerp(raw6, 0.28)
		var out6 := Vector2.ZERO if _smooth_move.length() < 0.22 else _smooth_move
		return {
			"move": [out6.x, out6.y],
			"dash": 1 if out[3] > out[2] else 0,
			"use_skill": 1 if out[5] > out[4] else 0,
		}
	
	var raw4 := Vector2(clampf(out[0], -1.0, 1.0), clampf(out[1], -1.0, 1.0))
	_smooth_move = _smooth_move.lerp(raw4, 0.28)
	var out4 := Vector2.ZERO if _smooth_move.length() < 0.22 else _smooth_move
	return {
		"move": [out4.x, out4.y],
		"dash": 1 if out[2] > 0.0 else 0,
		"use_skill": 1 if out[3] > 0.0 else 0,
	}

func reward_kill() -> void:
	reward += 2.5

func reward_heal() -> void:
	reward += 0.8

func reward_damage(hp_ratio_lost: float) -> void:
	reward -= hp_ratio_lost * 1.5

func reward_skill_value(value_score: float) -> void:
	reward += value_score

func reward_skill_whiff(penalty: float = 0.6) -> void:
	reward -= penalty
	
func get_reward() -> float:
	return reward

func zero_reward() -> void:
	reward = 0.0
