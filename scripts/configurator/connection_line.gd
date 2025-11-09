class_name ToggleUI
extends ConfigProperty

var toggle_name: String = "Toggle"
var toggle_default: bool = false

var is_mouse_overlapping: bool = false

@onready var label: Label = $Label
@onready var check_button: CheckButton = $CheckButton

func _ready() -> void:
	label.text = toggle_name
	check_button.button_pressed = toggle_default
	
	Global.preview_changed.connect(_on_preview_changed)
	if check_button.button_pressed == toggle_default and Global.is_preview:
		hide()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("place") and is_mouse_overlapping:
		check_button.button_pressed = !check_button.button_pressed


func _on_mouse_entered() -> void:
	is_mouse_overlapping = true


func _on_mouse_exited() -> void:
	is_mouse_overlapping = false


func _on_preview_changed(preview: bool) -> void:
	var config: Configurator = get_parent().get_parent()
	if check_button.button_pressed == toggle_default and preview and not config.pinned:
		hide()
	else:
		show()
