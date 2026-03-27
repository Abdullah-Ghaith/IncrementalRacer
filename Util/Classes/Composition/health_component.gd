extends Node2D
class_name HealthComponent

@export var MAX_HEALTH : float = 10.0 :
	set(value):
		MAX_HEALTH = value
		health += value
@export var parent = null

var health             : float

signal damaged(amount)
signal knockback_vector(kb_v)
signal died()

func _ready():
	health = MAX_HEALTH

func take_damage(attack: Attack) -> void:
	
	# Take Damage
	health -= attack.attack_damage
	damaged.emit(attack.attack_damage)

	# Emit knockback vector
	var dir: Vector2 = (parent.global_position - attack.attack_position).normalized()
	var knockback: Vector2 = dir * attack.knockback_force
	knockback_vector.emit(knockback)

	if health <= 0:
		_die()

func _die() -> void:
	died.emit()
