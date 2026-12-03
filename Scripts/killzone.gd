extends Area2D

@onready var timer: Timer = $Timer

func _on_body_entered(body):
	if body.name == "Player":
		Engine.time_scale = 0.5
		print("You Died")
		timer.start()
	



func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().change_scene_to_file("res://Scenes/youdied.tscn")
