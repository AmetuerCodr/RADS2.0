extends Node2D

const SPEED = 60
var direction = 1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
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
		queue_free()
