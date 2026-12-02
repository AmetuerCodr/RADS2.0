extends Label

var _next_glitch := 0.0


func _ready() -> void:
	_next_glitch = randf_range(1.0, 3.0)


func _process(delta: float) -> void:
	_next_glitch -= delta
	if _next_glitch > 0.0:
		return
	_next_glitch = randf_range(2.0, 5.0)
	pivot_offset = size / 2.0

	var tween := create_tween()
	for i in 4:
		tween.tween_property(self, "rotation", randf_range(-0.02, 0.02), 0.04)
		tween.parallel().tween_property(self, "modulate", Color(1.0, randf_range(0.5, 0.95), randf_range(0.5, 0.95)), 0.04)
	tween.tween_property(self, "rotation", 0.0, 0.05)
	tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.08)
