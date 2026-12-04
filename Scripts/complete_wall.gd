extends StaticBody2D

var triggered := false


func _on_trigger_body_entered(body: Node2D) -> void:
	if triggered or body.name != "Player":
		return
	triggered = true
	var hud = get_tree().get_first_node_in_group("run_hud")
	if hud and hud.has_method("finish"):
		hud.finish()
