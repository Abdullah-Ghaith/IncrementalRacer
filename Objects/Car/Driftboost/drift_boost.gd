## res://Objects/Car/DriftBoost/drift_boost.gd
## Visual boost flame effect. Spawned by drift_handler.gd.
## Receives a direct car reference instead of traversing the scene tree.
class_name DriftBoost extends AnimatedSprite2D

const COLOR_TWEEN_DURATION  := 0.15  # seconds
const COLOR_UPDATE_PERIOD   := 0.1   # seconds
const SHINY_FACTOR          := 1.4

const BOOST_COLOR_RAMP: Array[Color] = [
	Color.WHITE,                       # LEVEL_0
	Color(2.007, 0.355, 0.0, 1.0),   # LEVEL_1
	Color(0.665, 1.5, 2.521, 1.0),   # LEVEL_2
	Color(0.343, 1.726, 1.058, 1.0), # LEVEL_3
]

const BOOST_STRETCH_RAMP: Array[float] = [
	0.0,   # LEVEL_0
	3.0,   # LEVEL_1
	4.0,   # LEVEL_2
	5.0,   # LEVEL_3
]

## Set by drift_handler.gd before adding to tree — no tree traversal needed.
var car: player_car = null
## Set by drift_handler.gd — the bumper marker this effect is parented to.
var bumper_marker: Marker2D = null

var _boost_thresholds: Array[float] = []
var _last_boost    := -1.0
var _color_tween:    Tween = null
var _color_cooldown: float = 0.0

func _ready() -> void:
	assert(car != null, "drift_boost: car reference not set before adding to tree!")
	set_as_top_level(true)
	set_z_index(-1)
	_boost_thresholds = car.get_drift_level_boosts()
	EventBus.drift_boost_end.connect(_handle_drift_boost_end)

func _physics_process(delta: float) -> void:
	# Follow the bumper marker in world space
	if bumper_marker:
		global_position = bumper_marker.global_position
	rotation = car.rotation

	var curr_boost := car.engine_boost

	_color_cooldown -= delta
	if _color_cooldown <= 0.0:
		_update_boost_color(curr_boost)
		_last_boost = curr_boost
		_color_cooldown = COLOR_UPDATE_PERIOD

	_update_boost_stretch(curr_boost)

# ── Color ─────────────────────────────────────────────────────────

func _update_boost_color(boost: float) -> void:
	var target := _get_color_from_boost(boost)
	if _color_tween and _color_tween.is_valid():
		_color_tween.kill()
	_color_tween = create_tween()
	_color_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_color_tween.tween_property(self, "modulate", target, COLOR_TWEEN_DURATION)

func _get_color_from_boost(boost: float) -> Color:
	for i in range(_boost_thresholds.size() - 1):
		if boost >= _boost_thresholds[i] and boost <= _boost_thresholds[i + 1]:
			var t := inverse_lerp(_boost_thresholds[i], _boost_thresholds[i + 1], boost)
			return BOOST_COLOR_RAMP[i].lerp(BOOST_COLOR_RAMP[i + 1], t)
	return BOOST_COLOR_RAMP.back()

# ── Stretch ───────────────────────────────────────────────────────

func _update_boost_stretch(boost: float) -> void:
	scale.x = _get_stretch_from_boost(boost)

func _get_stretch_from_boost(boost: float) -> float:
	for i in range(_boost_thresholds.size() - 1):
		if boost >= _boost_thresholds[i] and boost <= _boost_thresholds[i + 1]:
			var t := inverse_lerp(_boost_thresholds[i], _boost_thresholds[i + 1], boost)
			return lerpf(BOOST_STRETCH_RAMP[i], BOOST_STRETCH_RAMP[i + 1], t)
	return BOOST_STRETCH_RAMP.back()

# ── Lifecycle ─────────────────────────────────────────────────────

func _handle_drift_boost_end() -> void:
	queue_free()
