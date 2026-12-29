extends Entity

@onready var player := get_node("../Player") as Entity
@onready var base_scale: Vector2 = $Sprite2D.scale
@onready var base_rotation: float = $Sprite2D.rotation

var target_position: Vector2 = Vector2.ZERO
var tween: Tween
var walking := false


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		return

	target_position = player.global_position + player.velocity.normalized() * 100.0

	var direction: Vector2 = global_position.direction_to(target_position)
	rotation = direction.angle()
	move_with_knockback(direction * 100.0, delta)

	var moving := not velocity.is_zero_approx()

	if not tween or not tween.is_valid() or moving != walking:
		walking = moving

		if walking:
			walk()
		else:
			idle()

	for i in get_slide_collision_count():
		var body := get_slide_collision(i).get_collider()
		if body == player and try_attack():
			player.take_damage(damage, global_position.direction_to(player.global_position), 100)
			break

@export_group("idle")

@export var idle_max_squish: float = 1.0
@export var idle_min_squish: float = 0.94
@export var idle_squish_time: float = 0.5

@export var idle_rotation_amount: float = 3.0
@export var idle_rotation_time: float = 1.8

func idle() -> void:
	if tween:
		tween.kill()

	tween = create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property($Sprite2D, "scale:y", base_scale.y * idle_min_squish, idle_squish_time)
	tween.parallel().tween_property($Sprite2D, "rotation", base_rotation + deg_to_rad(idle_rotation_amount), idle_rotation_time)

	tween.tween_property($Sprite2D, "scale:y", base_scale.y, idle_squish_time)
	tween.parallel().tween_property($Sprite2D, "rotation", base_rotation - deg_to_rad(idle_rotation_amount), idle_rotation_time)

@export_group("walk")

@export var walk_max_squish: float = 1.0
@export var walk_min_squish: float = 0.84

@export var walk_squish_time: float = 0.14

@export var walk_rotation_amount: float = 10.0
@export var walk_rotation_time: float = 0.24

func walk() -> void:
	if tween:
		tween.kill()

	tween = create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property($Sprite2D, "scale:y", base_scale.y * randf_range(walk_min_squish, walk_max_squish), walk_squish_time)
	tween.parallel().tween_property($Sprite2D, "rotation", base_rotation + deg_to_rad(walk_rotation_amount), walk_rotation_time)

	tween.tween_property($Sprite2D, "scale:y", base_scale.y, walk_squish_time)
	tween.parallel().tween_property($Sprite2D, "rotation", base_rotation - deg_to_rad(walk_rotation_amount), walk_rotation_time)