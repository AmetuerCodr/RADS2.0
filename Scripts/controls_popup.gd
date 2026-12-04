extends Control
## Controls overlay shared by the main menu and the pause menu.
## Instance it in a menu, then connect any button to open().

const FONT := preload("res://Assets/Fonts/Aileron-Regular.otf")

const CONTROLS_TEXT := """PLAYER CONTROLS

A  ->  Left        D  ->  Right        Space Bar  ->  Jump

Jump on top of moving enemies to eliminate them.
Hit them before they hit you... or you will die.

P.S. don't touch any radiation containers"""

var _back: Button


func _ready() -> void:
	visible = false
	_build()


func open() -> void:
	visible = true
	_back.grab_focus()


func close() -> void:
	visible = false


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.031, 0.071, 0.129, 0.92)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.043, 0.086, 0.152, 0.98)
	style.border_color = Color(0.207, 0.878, 0.425, 1)
	style.set_border_width_all(3)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 32)
	margin.add_theme_constant_override("margin_bottom", 32)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 28)
	margin.add_child(column)

	var label := Label.new()
	label.text = CONTROLS_TEXT
	label.custom_minimum_size = Vector2(720, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_constant_override("line_spacing", 10)
	column.add_child(label)

	_back = Button.new()
	_back.text = "Back"
	_back.custom_minimum_size = Vector2(0, 64)
	_back.add_theme_font_override("font", FONT)
	_back.add_theme_font_size_override("font_size", 24)
	_back.pressed.connect(close)
	column.add_child(_back)
