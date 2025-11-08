class_name InputUI
extends ConfigProperty

@onready var input_negative: InputDisplay = $"HBoxContainer/input Negative"
@onready var input_positive: InputDisplay = $"HBoxContainer/input Positive"

func _ready() -> void:
	Global.preview_changed.connect(_on_preview_changed)
	if input_positive.is_default() and input_negative.is_default() and Global.is_preview:
		hide()


func _on_preview_changed(perview: bool) -> void:
	if input_positive.is_default() and input_negative.is_default() and perview:
		hide()
	else:
		show()
