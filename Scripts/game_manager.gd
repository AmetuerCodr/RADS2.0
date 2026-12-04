extends Node

@export var boss_gated_portal: NodePath

var score = 0

signal on_medkit_collected(amount: float)


func _ready() -> void:
	var portal = _gated_portal()
	if portal:
		portal.visible = false
		portal.set_deferred("monitoring", false)


func _on_boss_defeated() -> void:
	var portal = _gated_portal()
	if portal:
		portal.visible = true
		portal.set_deferred("monitoring", true)


func _gated_portal():
	if boss_gated_portal.is_empty():
		return null
	return get_node_or_null(boss_gated_portal)


func add_point():
	score += 1
	print(score)


func collect_medkit(amount: float) -> void:
	on_medkit_collected.emit(amount)
