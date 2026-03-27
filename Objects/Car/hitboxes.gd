## res://Objects/Car/hitboxes.gd
extends Node

@onready var player: player_car = get_parent()
@onready var _curr_hitbox: CollisionShape2D = player.get_node("CurrHitbox")

func enable_only_hitbox(hitbox_name: StringName) -> void:
	if _curr_hitbox:
		_curr_hitbox.queue_free()

	var template: CollisionShape2D = get_node(hitbox_name)
	assert(template != null, "hitboxes: no child named '%s'" % hitbox_name)

	var new_hitbox: CollisionShape2D = template.duplicate()
	new_hitbox.name = "CurrHitbox"
	player.add_child(new_hitbox)
	_curr_hitbox = new_hitbox
