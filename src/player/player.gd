extends CharacterBody2D
@export var speed := 200.0

@onready var bounds = get_parent().get_node("Bounds") as Control

@onready var capsule := $CollisionShape2D.shape as CapsuleShape2D
@onready var player_margins := Vector2(capsule.radius, capsule.height / 2.0)

func _process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()

	var rect := bounds.get_global_rect()

	position.x = clamp(
		global_position.x,
		rect.position.x + player_margins.x,
		rect.end.x - player_margins.x
	)
	position.y = clamp(
		global_position.y,
		rect.position.y + player_margins.y,
		rect.end.y - player_margins.y
	)

	if get_local_mouse_position().normalized().x < 0:
		$Sprite2D.flip_h = true
	else:
		$Sprite2D.flip_h = false
