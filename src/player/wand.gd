extends Sprite2D
var mouse_pos: Vector2 = Vector2.ZERO
@onready var player: CharacterBody2D = get_parent()


func _process(_delta: float) -> void:
	var direction := player.get_local_mouse_position().normalized()

	rotation = direction.angle() + PI / 2
	position = direction * 25
