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

var _policy_data: Dictionary = {}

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

	var text := FileAccess.get_file_as_string(path)
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		_policy_data = parsed
		heuristic = "onnx"

var suit_id: int = 0

func _ready() -> void:
	super._ready()
	add_to_group("AGENT")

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
				reward += 0.25 * context_value * aggression_multiplier

func set_suit(new_suit: int) -> void:
	suit_id = new_suit

# 1. OBSERVATION SPACE (Ray Sensor floats + 9 normalized tactical floats)
func get_obs() -> Dictionary:
	var obs: Array[float] = []
	var stamina_ratio := 1.0
	var can_dash := 1.0
	var can_skill := 1.0
	var board := get_tree().get_first_node_in_group("board_manager") as ArenaBoardManager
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
		
	# 5. Tactical trigger flags (3 floats — tells the AI WHEN dash/skill are valid!)
	var enemy_in_danger := 0.0
	var skill_target_valid := 0.0
	if enemy:
		var dist_e := unit.global_position.distance_to(enemy.global_position)
		enemy_in_danger = 1.0 if dist_e <= 42.0 else 0.0
		match suit_id:
			CardData.Suit.SPADE:
				skill_target_valid = 1.0 if (dist_e > 45.0 and dist_e <= 145.0) else 0.0
			CardData.Suit.CLUB:
				skill_target_valid = 1.0 if dist_e <= 48.0 else 0.0
			CardData.Suit.DIAMOND:
				skill_target_valid = 1.0 if dist_e <= 165.0 else 0.0
	if suit_id == CardData.Suit.HEART:
		var injured := unit._find_lowest_hp_ally()
		if injured and injured.hp < injured.max_hp * 0.8 and unit.global_position.distance_to(injured.global_position) <= 88.0:
			skill_target_valid = 1.0
	
	obs.append(enemy_in_danger)
	obs.append(skill_target_valid)
	obs.append(1.0 if (unit.hp / maxf(1.0, unit.max_hp)) < 0.45 else 0.0) # Low HP panic flag
	
	# 4. Normalized arena position (-1 to +1 from center — stops wall hugging!)
	var arena_center := (unit.arena_min + unit.arena_max) * 0.5
	var half_size := (unit.arena_max - unit.arena_min) * 0.5
	obs.append(clampf((unit.global_position.x - arena_center.x) / maxf(1.0, half_size.x), -1.0, 1.0))
	obs.append(clampf((unit.global_position.y - arena_center.y) / maxf(1.0, half_size.y), -1.0, 1.0))
	
	# 5. Optional RaycastSensor2D rays if attached
	if ray_sensor:
		obs.append_array(ray_sensor.get_observation())
	
	return {"obs": obs}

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
	# Live inference mode (when .json policy is loaded)
	if not _policy_data.is_empty():
		var obs: Array = get_obs()["obs"]
		var action := _predict_action(obs)
		set_action(action)
		return
	
	if unit == null or unit.is_dead:
		return
	
	# 1. Anti-wall-camping penalty: penalize sitting on the outer 12% border
	var arena_center := (unit.arena_min + unit.arena_max) * 0.5
	var half_size := (unit.arena_max - unit.arena_min) * 0.5
	var nx := absf(unit.global_position.x - arena_center.x) / maxf(1.0, half_size.x)
	var ny := absf(unit.global_position.y - arena_center.y) / maxf(1.0, half_size.y)
	if nx > 0.88 or ny > 0.88:
		reward -= 0.04
	
	# 2. Suit-specific positioning & tactical shaping
	var enemy := unit._find_nearest_enemy()
	match suit_id:
		CardData.Suit.SPADE:
			# Assassin: reward closing distance into melee/blink range!
			if enemy:
				var dist := unit.global_position.distance_to(enemy.global_position)
				if dist <= 48.0:
					reward += 0.04 # Slashing in melee
				elif dist <= 145.0:
					reward += 0.015 # Stalking in Shadow Blink range
				else:
					reward -= 0.02 # Stop idling far away!
		
		CardData.Suit.CLUB:
			# Bruiser: reward frontlining right in enemy faces
			if enemy:
				var dist := unit.global_position.distance_to(enemy.global_position)
				if dist <= 45.0:
					reward += 0.04
				else:
					reward -= 0.015
		
		CardData.Suit.DIAMOND:
			# Marksman: sweet-spot kiting band (80px - 145px)
			if enemy:
				var dist := unit.global_position.distance_to(enemy.global_position)
				if dist >= 80.0 and dist <= 145.0:
					reward += 0.04
				elif dist < 50.0:
					reward -= 0.04 # Punish letting melee enemies touch you
				else:
					reward -= 0.01
		
		CardData.Suit.HEART:
			# Medic: stay close to injured teammates, away from enemies
			var ally := unit._find_lowest_hp_ally()
			if ally and ally.hp < ally.max_hp * 0.9:
				var dist_a := unit.global_position.distance_to(ally.global_position)
				if dist_a <= 75.0:
					reward += 0.045
				else:
					reward -= 0.02
			if enemy and unit.global_position.distance_to(enemy.global_position) < 45.0:
				reward -= 0.03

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
		return {
			"move": [clampf(out[0], -1.0, 1.0), clampf(out[1], -1.0, 1.0)],
			"dash": 1 if out[3] > out[2] else 0,
			"use_skill": 1 if out[5] > out[4] else 0,
		}
	
	# Print once every 2 seconds to see what raw logits your model actually outputs!
	if Engine.get_physics_frames() % 120 == 0:
		print("[%s] out=%s | skill_cd=%.1f" % [CardData.Suit.keys()[suit_id], out, unit.skill_cooldown])
	
	return {
		"move": [clampf(out[0], -1.0, 1.0), clampf(out[1], -1.0, 1.0)],
		"dash": 1 if out[2] > 0.0 else 0,
		"use_skill": 1 if out[3] > -0.2 else 0,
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
