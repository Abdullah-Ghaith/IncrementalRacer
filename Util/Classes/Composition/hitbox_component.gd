extends Area2D
class_name HitboxComponent


@export var health_component : HealthComponent

func take_damage(attack: Attack, source: Node):
	if health_component:
		health_component.take_damage(attack)
