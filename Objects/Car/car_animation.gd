## res://Objects/Car/car_animation.gd
extends Node2D

@onready var player: player_car = get_owner()

func _ready() -> void:
	%AnimationTree.active = true
	%HitFlashAnimationPlayer.active = true
	EventBus.player_damaged.connect(hit_flash)
	EventBus.player_destroyed.connect(_reset_animation_state)

func hit_flash(amount: int, _source: String) -> void:
	%HitFlashAnimationPlayer.play("hit_flash")

func _reset_animation_state() -> void:
	%HitFlashAnimationPlayer.play("RESET")

func _physics_process(_delta: float) -> void:
	%AnimationTree.set("parameters/blend_position", player.heading.normalized())
