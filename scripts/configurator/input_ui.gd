class_name InputUI
extends ConfigProperty

@onready var input_negative: InputDisplay = $"HBoxContainer/input Negative"
@onready var input_positive: InputDisplay = $"HBoxContainer/input Positive"

func _ready() -> void:
	Global.preview_changed.connect(_on_preview_changed)
	if input_positive.is_default() and input_negative.is_default() and Global.is_preview:
		hide()


func _on_preview_changed(perview: bool) -> void:
	var config: Configurator = get_parent().get_parent()
	if input_positive.is_default() and input_negative.is_default() and perview and not config.pinned:
		hide()
	else:
		show()


func update_icons() -> void:
	await get_tree().process_frame
	var config: Configurator = get_parent().get_parent()
	var vis: bool = config.visible
	config.show()
	input_negative.set_icon(input_negative.default_keybind)
	input_positive.set_icon(input_positive.default_keybind)
	config.set_visible.call_deferred(vis)
