## res://Objects/Car/Skidmark/skid_mark.gd
class_name Skid extends Line2D

@onready var flame_particles: GPUParticles2D = $GPUParticles2D

const MAX_SKID_POINTS := 100

var active: bool = true
var drift_level: Enums.DriftLevel = Enums.DriftLevel.LEVEL_0:
	set(value):
		drift_level = value
		_apply_drift_level_visuals(value)

func _ready() -> void:
	set_as_top_level(true)
	set_z_index(0)

func _physics_process(_delta: float) -> void:
	if active:
		add_point(get_parent().global_position)
		if points.size() > MAX_SKID_POINTS:
			remove_point(0)
		flame_particles.global_position = get_parent().global_position
		flame_particles.emitting = true
	else:
		if not points.is_empty():
			remove_point(0)
		else:
			queue_free()
		flame_particles.emitting = false

func deactivate() -> void:
	active = false

## Override to tint skid marks / particles per drift level.
func _apply_drift_level_visuals(_level: Enums.DriftLevel) -> void:
	pass # TODO: set particle colour based on level
