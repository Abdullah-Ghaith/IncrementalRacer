## res://Objects/Car/car.gd
## Player vehicle. Physics driven by a VehicleData resource —
## swap the resource to change vehicle type, no code changes needed.
class_name player_car extends CharacterBody2D

const DRIFT_TRANSITION_TIME_S := 0.6
const DEAD_VELOCITY           := 50.0
const STEER_COYOTE_TIME       := 0.25
const ENGINE_BOOST_DECAY      := 5.0

@onready var car_sprite:    Sprite2D  = $CarSprite
@onready var car_shadow:    Sprite2D  = $CarSprite/CarShadow
@onready var drift_handler: Node2D    = $DriftHandler
@onready var hitbox: CollisionShape2D = $Hitbox
@onready var _tilemap: TileMapLayer = get_tree().get_first_node_in_group("tilemap")


@export var vehicle_data: VehicleData

# Runtime state
var heading:          Vector2 = Vector2.ZERO
var acceleration:     Vector2 = Vector2.ZERO
var engine_boost:     float   = 0.0
var steer_direction:  float   = 0.0
var drift_state:      Enums.DriftState = Enums.DriftState.NEUTRAL
var steer_coyote_timer: float  = 0.0
var steering_active:  bool    = false
var engine_power:     float   = 0.0
var _surface_resistance: float = 1.0  # 1.0 = normal, higher = more resistance


# Working copies of steerable angles (modified during drift)
var _base_steering_angle: float = 0.0

# Boost transition tracking (fixes the emit-every-frame bug)
var _was_boosting: bool = false

var drift_tween: Tween = null

func _ready() -> void:
	assert(vehicle_data != null, "player_car: vehicle_data not assigned!")
	engine_power = vehicle_data.base_engine_power
	_base_steering_angle = vehicle_data.base_steering_angle
	
	drift_handler.drift_boost.connect(_handle_drift_boost)


func _physics_process(delta: float) -> void:
	_surface_resistance = _sample_surface_resistance()
	acceleration = Vector2.ZERO
	_get_input(delta)
	_apply_friction(delta)
	_tick_boost(delta)
	_calculate_steering(delta)
	velocity += acceleration * delta
	move_and_slide()
	hitbox.global_position = global_position
	car_sprite.global_position = global_position

# ── Input ─────────────────────────────────────────────────────────

func _get_input(delta: float) -> void:
	var turn := Input.get_axis("steer_left", "steer_right")
	steer_direction = turn * deg_to_rad(_base_steering_angle)
	var turning := turn != 0.0

	# Coyote time for steering
	if turning:
		steer_coyote_timer = STEER_COYOTE_TIME
	else:
		steer_coyote_timer = max(steer_coyote_timer - delta, 0.0)
	steering_active = steer_coyote_timer > 0.0

	# Drift FSM
	var prev_state := drift_state
	if Input.is_action_pressed("drift") and steering_active:
		drift_state = Enums.DriftState.DRIFTING
	elif Input.is_action_just_released("drift") or not steering_active:
		drift_state = Enums.DriftState.NEUTRAL
	if drift_state != prev_state:
		EventBus.drift_state_changed.emit(drift_state)

	# Gas / brake
	if Input.is_action_pressed("accelerate"):
		acceleration = transform.x * engine_power
	if Input.is_action_pressed("brake"):
		acceleration = transform.x * vehicle_data.braking

# ── Physics ───────────────────────────────────────────────────────

func _apply_friction(delta: float) -> void:
	if acceleration == Vector2.ZERO and velocity.length() < DEAD_VELOCITY:
		velocity = Vector2.ZERO
		return
	var f := vehicle_data.drift_friction if Input.is_action_pressed("drift") else vehicle_data.friction
	var friction_force := velocity * f * _surface_resistance * delta
	var drag_force     := velocity * velocity.length() * vehicle_data.drag * delta
	acceleration += drag_force + friction_force

func _calculate_steering(delta: float) -> void:
	var rear  := position - transform.x * vehicle_data.wheel_base / 2.0
	var front := position + transform.x * vehicle_data.wheel_base / 2.0
	rear  += velocity * delta
	front += velocity.rotated(steer_direction) * delta
	var new_heading := rear.direction_to(front)
	heading = new_heading

	var traction: float
	if drift_state == Enums.DriftState.DRIFTING:
		traction = vehicle_data.drift_traction
		if drift_tween == null or not drift_tween.is_valid():
			drift_tween = create_tween()
			drift_tween.tween_property(
				self, "_base_steering_angle",
				vehicle_data.drift_steering_angle,
				DRIFT_TRANSITION_TIME_S
			).set_ease(Tween.EASE_OUT)
	else:
		_base_steering_angle = vehicle_data.base_steering_angle
		traction = vehicle_data.traction_fast if velocity.length() > vehicle_data.slip_speed else vehicle_data.traction_slow

	var d := new_heading.dot(velocity.normalized())
	if d > 0:
		velocity = lerp(velocity, new_heading * velocity.length(), traction * delta)
	elif Input.is_action_pressed("brake") and d < 0:
		velocity = lerp(velocity, -new_heading * min(velocity.length(), vehicle_data.max_speed_reverse), traction * delta)

	rotation = new_heading.angle()

# ── Boost ─────────────────────────────────────────────────────────

func _tick_boost(delta: float) -> void:
	var currently_boosting := engine_boost > 0.0
	if currently_boosting:
		engine_power = vehicle_data.base_engine_power + engine_boost
		engine_boost = max(engine_boost - ENGINE_BOOST_DECAY, 0.0)
	else:
		engine_power = vehicle_data.base_engine_power

	# Emit boost_end only on the falling edge (not every frame)
	if _was_boosting and not currently_boosting:
		EventBus.drift_boost_end.emit()
	_was_boosting = currently_boosting

func _handle_drift_boost(drift_level: Enums.DriftLevel) -> void:
	engine_boost += vehicle_data.drift_level_boosts.get(drift_level, 0.0)
	engine_power += engine_boost

# ── Used by drift_boost.gd visual effect ────────────────

func get_drift_level_boosts() -> Array[float]:
	return vehicle_data.get_drift_level_boosts()

# ── Used for surface resistance ────────────────
func _sample_surface_resistance() -> float:
	if _tilemap == null:
		return 1.0
	var map_coords : Vector2i = _tilemap.local_to_map(_tilemap.to_local(global_position))
	var tile_data : TileData = _tilemap.get_cell_tile_data(map_coords)
	if tile_data == null:
		return 1.0  # off the map, no resistance
	return tile_data.get_custom_data("Resistance")
