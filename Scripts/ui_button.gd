extends Button

@export_file("*.tscn") var target_scene: String

const HOVER_SFX := preload("res://Assets/brackeys_platformer_assets/sounds/tap.wav")

var _hover_player: AudioStreamPlayer


func _ready() -> void:
	_hover_player = AudioStreamPlayer.new()
	_hover_player.stream = HOVER_SFX
	_hover_player.volume_db = -8.0
	add_child(_hover_player)
	mouse_entered.connect(_play_hover)
	pressed.connect(_on_pressed)


func _play_hover() -> void:
	_hover_player.play()


func _on_pressed() -> void:
	if target_scene.is_empty():
		push_warning("Button '%s' has no target_scene set." % name)
		return
	get_tree().change_scene_to_file(target_scene)
