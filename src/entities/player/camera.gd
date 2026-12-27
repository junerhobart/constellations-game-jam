extends Camera2D

@onready var player: CharacterBody2D = get_parent()
@onready var bounds := get_parent().get_parent().get_node("Bounds") as Control

@export var arena_view_ratio: float = 0.75
@export var border_padding: int = 64

var base_zoom := 2

func _ready() -> void:
	top_level = true
	_update_camera_bounds()

func _process(delta: float) -> void:
	var padding := Vector2.ONE * border_padding
	var min_bounds := Vector2(limit_left, limit_top) + padding
	var max_bounds := Vector2(limit_right, limit_bottom) - padding

	var target := player.global_position.clamp(min_bounds, max_bounds)
	var speed := global_position.distance_to(target) * 2.0

	var edge_distance := minf(
        minf(global_position.x - limit_left, limit_right - global_position.x),
        minf(global_position.y - limit_top, limit_bottom - global_position.y)
    )
	var edge_proximity := 1.0 - clampf(edge_distance / 300.0, 0.0, 1.0)
	zoom = Vector2.ONE * base_zoom * lerpf(1.0, 1.6, edge_proximity)

	global_position = global_position.lerp(target, 1.0 - exp(-speed * delta))

func _update_camera_bounds() -> void:
	var rect := bounds.get_global_rect()
	var viewport_size := get_viewport_rect().size

	var target_width := rect.size.x * arena_view_ratio
	var target_height := rect.size.y * arena_view_ratio
	var zoom_factor: float = max(viewport_size.x / target_width, viewport_size.y / target_height)
	zoom = Vector2(zoom_factor, zoom_factor)

	limit_left = int(rect.position.x) - border_padding
	limit_top = int(rect.position.y) - border_padding
	limit_right = int(rect.end.x) + border_padding
	limit_bottom = int(rect.end.y) + border_padding

	base_zoom = max(viewport_size.x / target_width, viewport_size.y / target_height)
	zoom = Vector2.ONE * base_zoom
