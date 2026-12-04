extends Control

const SAVE_PATH := "user://highscore.cfg"
const START_ACTIONS := ["Left", "Right", "Jump", "Crouch"]

@onready var time_value: Label = %TimeValue
@onready var completion: Control = %Completion
@onready var final_time: Label = %FinalTime
@onready var best_time: Label = %BestTime
@onready var status: Label = %Status

var elapsed := 0.0
var best := -1.0
var running := false
var finished := false


func _ready() -> void:
	best = _load_best()


func _unhandled_input(event: InputEvent) -> void:
	if running or finished or get_tree().paused:
		return
	for action in START_ACTIONS:
		if event.is_action_pressed(action):
			running = true
			return


func _process(delta: float) -> void:
	if not running or finished or get_tree().paused:
		return
	elapsed += delta
	time_value.text = _format_time(elapsed)


func finish() -> void:
	if finished:
		return
	finished = true
	time_value.text = _format_time(elapsed)

	var new_best := best < 0.0 or elapsed < best
	if new_best:
		best = elapsed
		_save_best(best)

	final_time.text = _format_time(elapsed)
	best_time.text = _format_time(best)
	if new_best:
		status.text = "NEW HIGH SCORE!"
		status.modulate = Color(0.45, 1.0, 0.62)
	else:
		status.text = "+%s SLOWER THAN BEST" % _format_time(elapsed - best)
		status.modulate = Color(1.0, 0.72, 0.4)

	completion.visible = true

	# Freeze the run and stop Esc from bringing the pause menu back over this.
	var pause_menu := get_parent().get_node_or_null("Pause Menu") as Control
	if pause_menu:
		pause_menu.visible = false
		pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = true


func _on_play_again_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")


func _format_time(seconds: float) -> String:
	var minutes := int(seconds / 60.0)
	return "%02d:%05.2f" % [minutes, fmod(seconds, 60.0)]


func _load_best() -> float:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return -1.0
	var saved := float(config.get_value("score", "best_time", -1.0))
	return saved if saved > 0.0 else -1.0


func _save_best(value: float) -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("score", "best_time", value)
	config.save(SAVE_PATH)
