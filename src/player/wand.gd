extends Sprite2D
var mouse_pos: Vector2 = Vector2.ZERO
@onready var player: CharacterBody2D = get_parent()


func _process(_delta: float) -> void:
	var direction := player.get_local_mouse_position().normalized()

	rotation = direction.angle() + PI / 2
	position = direction * 25

const PROJECTILE_SCENE: PackedScene = preload(
    "res://src/player/spells/projectile/projectile.tscn"
)
@export var projectile_speed := 500.0

func _input(event: InputEvent) -> void:
	#TODO: Remove this debug
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var projectile := PROJECTILE_SCENE.instantiate()
			get_tree().current_scene.add_child(projectile)
			projectile.fire(global_position, player.get_local_mouse_position().normalized())
