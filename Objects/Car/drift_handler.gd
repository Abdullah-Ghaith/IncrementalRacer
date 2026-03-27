## res://Objects/Car/drift_handler.gd
## Tracks drift timing, determines drift level, manages skid marks
## and drift boost visual spawning. All signals go through EventBus.
extends Node2D

const MINIMUM_DRIFT_BUILD_VEL := 100.0

@onready var left_wheel:  Marker2D = $"../BackLeftWheel"
@onready var right_wheel: Marker2D = $"../BackRightWheel"
@onready var wheels: Array[Marker2D] = [left_wheel, right_wheel]

@onready var back_left_bumper:  Marker2D = %BackLeftBumper
@onready var back_right_bumper: Marker2D = %BackRightBumper
@onready var bumper_sides: Array[Marker2D] = [back_left_bumper, back_right_bumper]

@onready var skid_mark_scene:  PackedScene = preload("res://Objects/Car/Skidmark/skid_mark.tscn")
@onready var drift_boost_scene: PackedScene = preload("res://Objects/Car/DriftBoost/drift_boost.tscn")

@onready var player: player_car = get_parent()

## Emitted locally to player_car — not on EventBus (internal car event).
signal drift_boost(drift_level: Enums.DriftLevel)

var drift_state:      Enums.DriftState = Enums.DriftState.NEUTRAL
var curr_drift_time:  float = 0.0
var curr_drift_level: Enums.DriftLevel = Enums.DriftLevel.LEVEL_0

const DRIFT_LEVEL_TIMES := {
	Enums.DriftLevel.LEVEL_0: { "lower": 0.0,  "upper": 1.0  },
	Enums.DriftLevel.LEVEL_1: { "lower": 1.0,  "upper": 2.0  },
	Enums.DriftLevel.LEVEL_2: { "lower": 2.0,  "upper": 3.5  },
	Enums.DriftLevel.LEVEL_3: { "lower": 3.5,  "upper": INF  },
}

func _ready() -> void:
	EventBus.drift_state_changed.connect(_handle_drift_state_changed)

func _physics_process(delta: float) -> void:
	if drift_state != Enums.DriftState.DRIFTING:
		return

	if player.velocity.length() >= MINIMUM_DRIFT_BUILD_VEL:
		curr_drift_time += delta

	curr_drift_level = _determine_drift_level(curr_drift_time)

	for wheel in wheels:
		for child in wheel.get_children():
			if child is Skid:
				child.drift_level = curr_drift_level

# ── Helpers ───────────────────────────────────────────────────────

func _determine_drift_level(drift_time: float) -> Enums.DriftLevel:
	for lvl in DRIFT_LEVEL_TIMES:
		var bounds: Dictionary = DRIFT_LEVEL_TIMES[lvl]
		if drift_time > bounds["lower"] and drift_time < bounds["upper"]:
			return lvl
	return Enums.DriftLevel.LEVEL_0

func _handle_drift_state_changed(new_state: Enums.DriftState) -> void:
	if drift_state == Enums.DriftState.NEUTRAL and new_state == Enums.DriftState.DRIFTING:
		_begin_drift()
	elif drift_state == Enums.DriftState.DRIFTING and new_state == Enums.DriftState.NEUTRAL:
		_end_drift()
	drift_state = new_state

func _begin_drift() -> void:
	for wheel in wheels:
		var skid = skid_mark_scene.instantiate()
		wheel.add_child(skid)

func _end_drift() -> void:
	# Award boost
	drift_boost.emit(curr_drift_level)
	curr_drift_time = 0.0

	# Deactivate skid marks
	for wheel in wheels:
		for child in wheel.get_children():
			if child is Skid:
				child.deactivate()

	# Spawn boost flames — pass car reference directly, no tree traversal
	if curr_drift_level != Enums.DriftLevel.LEVEL_0:
		EventBus.drift_boost_start.emit()
		for bumper in bumper_sides:
			var boost_fx: DriftBoost = drift_boost_scene.instantiate()
			boost_fx.car = player          # ← inject reference before add_child
			boost_fx.bumper_marker = bumper
			bumper.add_child(boost_fx)
