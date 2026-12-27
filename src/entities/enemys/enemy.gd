extends Entity
@onready var player := get_node("../Player") as Entity
var target_position: Vector2 = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or player.is_queued_for_deletion():
		return

	target_position = player.global_position + player.velocity.normalized() * 100.0

	var direction: Vector2 = global_position.direction_to(target_position)
	rotation = direction.angle()
	move_with_knockback(direction * 100.0, delta)

	for i in get_slide_collision_count():
		var body := get_slide_collision(i).get_collider()
		if body == player and try_attack():
			player.take_damage(damage, global_position.direction_to(player.global_position), 100)
			break
