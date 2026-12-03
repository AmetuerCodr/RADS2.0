extends Node2D

@onready var sound: AudioStreamPlayer2D = $FireSound


func _ready() -> void:
	# Loop the whoosh while the player stands near the trap.
	(sound.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD


func _on_proximity_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		sound.play()


func _on_proximity_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		sound.stop()
