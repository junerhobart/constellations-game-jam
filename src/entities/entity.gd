class_name Entity
extends CharacterBody2D

const KNOCKBACK_DURATION := 0.2

@export var health := 5
@export var damage := 1
@export var attack_cooldown := 1.0
@export var knockback_resistance := 1.0

var _attack_timer: SceneTreeTimer
var _knockback_velocity := Vector2.ZERO
var _knockback_deceleration := 0.0
@onready var old_scale: float = $Sprite2D.scale.x

func try_attack() -> bool:
	if health <= 0 or is_queued_for_deletion():
		return false
	if _attack_timer and _attack_timer.time_left > 0.0:
		return false

	_attack_timer = get_tree().create_timer(attack_cooldown, false, true)
	return true

func move_with_knockback(movement: Vector2, delta: float) -> void:
	var next_velocity := _knockback_velocity.move_toward(Vector2.ZERO, _knockback_deceleration * delta)
	velocity = movement + (_knockback_velocity + next_velocity) * 0.5
	_knockback_velocity = next_velocity
	move_and_slide()

func take_damage(num: int, knockback_direction: Vector2, knockback_strength: float) -> void:
	health -= num
	if health <= 0:
		queue_free()
		return

	var distance := knockback_strength * knockback_resistance
	_knockback_velocity = knockback_direction.normalized() * (2.0 * distance / KNOCKBACK_DURATION)
	_knockback_deceleration = _knockback_velocity.length() / KNOCKBACK_DURATION

	$Sprite2D.scale.x *= 0.8
	$Sprite2D.modulate = Color.RED

	await get_tree().create_timer(0.2).timeout

	$Sprite2D.modulate = Color.WHITE
	$Sprite2D.scale.x = old_scale
