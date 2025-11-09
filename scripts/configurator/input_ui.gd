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
