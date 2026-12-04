extends Control

@onready var overlay: Control = $Overlay
@onready var pause_button: Button = $PauseButton
@onready var resume_button: Button = $Overlay/Center/Column/Resume
@onready var controls_menu: Control = $ControlsMenu


func _ready() -> void:
	overlay.visible = false
	pause_button.visible = true


func resume() -> void:
	get_tree().paused = false
	controls_menu.close()
	overlay.visible = false
	pause_button.visible = true


func pause() -> void:
	get_tree().paused = true
	overlay.visible = true
	pause_button.visible = false
	resume_button.grab_focus()


func testEsc() -> void:
	if Input.is_action_just_pressed("escape"):
		if get_tree().paused:
			resume()
		else:
			pause()


func _on_pause_pressed() -> void:
	pause()


func _on_resume_pressed() -> void:
	resume()


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().quit()


func _process(_delta: float) -> void:
	testEsc()
