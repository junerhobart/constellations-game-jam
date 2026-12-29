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


func idle() -> void:
	if tween:
		tween.kill()

	tween = create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property($Sprite2D, "scale:y", base_scale.y * 0.9, 1.0)
	tween.parallel().tween_property($Sprite2D, "rotation", base_rotation + deg_to_rad(2), 2.0)

	tween.tween_property($Sprite2D, "scale:y", base_scale.y, 1.0)
	tween.parallel().tween_property($Sprite2D, "rotation", base_rotation - deg_to_rad(2), 2.0)


func walk() -> void:
	if tween:
		tween.kill()

	tween = create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property($Sprite2D, "scale:y", base_scale.y * 0.9, 0.2)
	tween.parallel().tween_property($Sprite2D, "rotation", base_rotation + deg_to_rad(8), 0.2)

	tween.tween_property($Sprite2D, "scale:y", base_scale.y, 0.2)
	tween.parallel().tween_property($Sprite2D, "rotation", base_rotation - deg_to_rad(8), 0.2)