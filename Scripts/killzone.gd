extends Area2D


func _on_body_entered(body):
	if body.name == "Player" and body.has_method("die"):
		body.die()


# Kept as a safety net for any timer that still gets started.
func _on_timer_timeout() -> void:
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://Scenes/youdied.tscn")
