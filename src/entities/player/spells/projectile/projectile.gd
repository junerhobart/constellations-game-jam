class_name Projectile
extends Area2D

var direction: Vector2 = Vector2.ZERO
var speed: float = 150
var damage: int = 1
var spawn_position: Vector2 = Vector2.ZERO
var shooter: Node2D

func fire(start_position: Vector2, dir: Vector2) -> void:
	global_position = start_position
	spawn_position = start_position
	self.direction = dir

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

	if global_position.distance_to(spawn_position) > 1000:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body == shooter:
		return
	if body.has_method("take_damage"):
		body.take_damage(damage, direction, 100)
	queue_free()
