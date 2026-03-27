## res://data/vehicles/vehicle_data.gd
class_name VehicleData
extends Resource

## Unique key used in SaveData.unlocked_vehicles and as dictionary key
@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""                 # shown in garage UI

# --- Movement ---
@export var wheel_base: float = 45.0
@export var base_steering_angle: float = 15.0
@export var drift_steering_angle: float = 40.0
@export var base_engine_power: float = 1160.0
@export var friction: float = -55.0
@export var drift_friction: float = -75.0
@export var drag: float = -0.06
@export var braking: float = -450.0
@export var max_speed_reverse: float = 250.0
@export var slip_speed: float = 400.0
@export var traction_fast: float = 2.5
@export var traction_slow: float = 10.0
@export var drift_traction: float = 0.3
@export var drift_level_boosts: Dictionary = {
	Enums.DriftLevel.LEVEL_0: 0.0,
	Enums.DriftLevel.LEVEL_1: 250.0,
	Enums.DriftLevel.LEVEL_2: 550.0,
	Enums.DriftLevel.LEVEL_3: 800.0,
}

# --- Durability ---
@export var max_hp: int = 3                          # hits before destruction
@export var base_armor: int = 0                      # flat damage reduction

# --- Capacity ---
@export var pizza_capacity: int = 3                  # max pizzas carriable


# --- Unlock ---
@export var unlock_cost: int = 0                     # 0 = starter vehicle
@export var unlock_condition: StringName = &""       # objective id, or blank if purchasable

# --- Assets ---
@export var engine_sound: AudioStream

## Returns drift boost thresholds as a flat Array[float] for use in boost
## visual effects (e.g. drift_boost.gd colour/stretch ramps).
func get_drift_level_boosts() -> Array[float]:
	var result: Array[float] = []
	for val in drift_level_boosts.values():
		result.append(float(val))
	return result
