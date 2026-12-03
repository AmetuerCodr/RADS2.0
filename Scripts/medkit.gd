extends Area2D

@onready var game_manager = %GameManager
@onready var pickup_sound: AudioStreamPlayer = $PickupSound

var collected := false


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not collected:
		collected = true
		game_manager.add_point()
		game_manager.collect_medkit(50.0)
		set_deferred("monitoring", false)
		pickup_sound.play()
		# Keep the medkit alive until the chime finishes, then remove it.
		await pickup_sound.finished
		queue_free()
