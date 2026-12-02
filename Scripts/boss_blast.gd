extends Node2D

var radius := 12.0


func _ready() -> void:
	z_index = 6
	var tween := create_tween()
	tween.tween_method(_set_radius, 12.0, 120.0, 0.4)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)


func _set_radius(value: float) -> void:
	radius = value
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius * 0.5, Color(0.46, 0.79, 0.92, 0.25))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(0.31, 0.51, 0.87, 0.95), 5.0)
