extends Sprite2D
@onready var player: CharacterBody2D = get_parent()
@onready var grip_x := position.x
@onready var rest_angle := rotation_degrees


func _process(_delta: float) -> void:
	_aim()

func _aim() -> void:
	var direction := player.get_local_mouse_position().normalized()
	flip_h = direction.x < 0.0
	var side := -1.0 if flip_h else 1.0
	position.x = grip_x * side
	var lean := clampf(direction.y * 15.0, -4.0, 12.0)
	rotation_degrees = (rest_angle + lean) * side

# ========================================================================================================
#      												DEBUG
# ========================================================================================================

const PROJECTILE_SCENE: PackedScene = preload(
    "res://src/player/spells/projectile/projectile.tscn"
)
@export var projectile_speed := 500.0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_aim()
			var tip := to_global(Vector2(-4.0 if flip_h else 4.0, get_rect().position.y))
			var direction := tip.direction_to(get_global_mouse_position())
			if direction.is_zero_approx() or projectile_speed <= 0.0:
				return

			var projectile := PROJECTILE_SCENE.instantiate() as Projectile
			projectile.shooter = player
			get_tree().current_scene.add_child(projectile)
			projectile.speed = projectile_speed
			projectile.fire(tip, direction)
