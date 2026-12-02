extends Area2D

const SPEED := 170.0

var direction := Vector2.RIGHT
var damage := 15


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(4.0).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	global_position += direction * SPEED * delta


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		var bar := body.get_node_or_null("Healthbar") as ProgressBar
		if bar:
			bar.value = maxf(0.0, bar.value - damage)
	queue_free()
