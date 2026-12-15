extends AIController2D

@onready var unit: BaseUnit = get_parent()
@onready var ray_sensor: RaycastSensor2D = $RaycastSensor2D

var suit_id: int = 0

func _ready() -> void:
	super._ready()
	add_to_group("AGENT") # Required by godot_rl_agents Sync node!

func set_suit(new_suit: int) -> void:
	suit_id = new_suit

# 1. OBSERVATION SPACE (Ray Sensor floats + 8 normalized tactical floats)
func get_obs() -> Dictionary:
	var obs: Array[float] = []
	
	# Append all RaycastSensor2D values (automatically normalized by plugin)
	if ray_sensor:
		obs.append_array(ray_sensor.get_observation())
	
	# Self state (4 floats)
	obs.append(unit.hp / maxf(1.0, unit.max_hp))
	obs.append(1.0 if unit.dash_cooldown <= 0.0 else 0.0)
	obs.append(float(suit_id) / 3.0)
	obs.append(clampf(unit.attack_range / 150.0, 0.0, 1.0))
	
	# Relative direction to nearest enemy (2 floats)
	var enemy := unit._find_nearest_enemy()
	if enemy:
		var rel_enemy := (enemy.global_position - unit.global_position) / 320.0
		obs.append(clampf(rel_enemy.x, -1.0, 1.0))
		obs.append(clampf(rel_enemy.y, -1.0, 1.0))
	else:
		obs.append_array([0.0, 0.0])
	
	# Relative direction to lowest-HP ally (2 floats - crucial for Heart Phoenix!)
	var ally := unit._find_lowest_hp_ally()
	if ally:
		var rel_ally := (ally.global_position - unit.global_position) / 320.0
		obs.append(clampf(rel_ally.x, -1.0, 1.0))
		obs.append(clampf(rel_ally.y, -1.0, 1.0))
	else:
		obs.append_array([0.0, 0.0])
	
	return { "obs": obs }

# 2. ACTION SPACE (Continuous 2D movement + Discrete Dash trigger)
func get_action_space() -> Dictionary:
	return {
		"move": { "size": 2, "action_type": "continuous" },
		"dash": { "size": 2, "action_type": "discrete" }
	}

# 3. APPLY ACTIONS FROM NEURAL NETWORK (OR HUMAN MODE)
func set_action(action) -> void:
	var move_vec := Vector2(action["move"][0], action["move"][1])
	unit.desired_move_dir = move_vec.limit_length(1.0)
	if action["dash"] == 1:
		unit.trigger_dash()

# 4. SUIT-SPECIFIC REWARD SHAPING (Used during RL training)
func _physics_process(_delta: float) -> void:
	reward -= 0.005 # Small step penalty
	var enemy := unit._find_nearest_enemy()
	if enemy:
		var dist := unit.global_position.distance_to(enemy.global_position)
		match suit_id:
			CardData.Suit.CLUB: # Bruiser wants close combat
				if dist < 45.0: reward += 0.02
			CardData.Suit.DIAMOND: # Marksman wants long range (90..150px)
				if dist >= 90.0 and dist <= 150.0: reward += 0.03
				elif dist < 45.0: reward -= 0.05
			CardData.Suit.HEART: # Medic stays near allies
				var ally := unit._find_lowest_hp_ally()
				if ally and unit.global_position.distance_to(ally.global_position) < 60.0:
					reward += 0.02

func reward_kill() -> void:
	reward += 1.0

func reward_heal() -> void:
	reward += 0.6

func reward_damage(hp_fraction: float) -> void:
	reward -= 2.5 * hp_fraction
