class_name AttackArea extends Area2D

@export var DAMAGE_AMOUNT : float = 1
@export var DAMAGE_COOLDOWN: float = 1.2 # Seconds (prevent multi-hit)

var _cooldown := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	_cooldown = max(_cooldown - delta, 0.0)

func _on_body_entered(body: Node2D) -> void:
	if _cooldown > 0.0:
		return
	if body is player_car:
		EventBus.player_damaged.emit(DAMAGE_AMOUNT, "drone")

	_cooldown = DAMAGE_COOLDOWN

func _on_area_entered(area: Node2D) -> void:
	if area is HitboxComponent:
		var attack = Attack.new()
		attack.attack_damage   = DAMAGE_AMOUNT
		attack.attack_position = self.global_position
