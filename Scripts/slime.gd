extends Node2D

const SPEED = 60
var direction = 1
var dying := false

@onready var hurt_sound: AudioStreamPlayer2D = $HurtSound

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if dying:
		return
	if $RayCastRight.is_colliding():
		direction = -1
		$AnimatedSprite2D.flip_h = true
	if $RayCastLeft.is_colliding():
		direction = 1
		$AnimatedSprite2D.flip_h = false
		
	position.x += direction * SPEED * delta

#func kill() -> void:
	#queue_free()



func _on_hit_area_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		_die()


func _die() -> void:
	if dying:
		return
	dying = true
	$RayCastRight.enabled = false
	$RayCastLeft.enabled = false
	# Stop the death scene from killing the player mid-animation.
	$AnimatedSprite2D/HitArea.set_deferred("monitoring", false)
	$AnimatedSprite2D/killzone.set_deferred("monitoring", false)
	hurt_sound.play()
	$AnimatedSprite2D.play("death")
	await $AnimatedSprite2D.animation_finished
	queue_free()
