extends Panel

var last_valid_text: String = ""

var min_value: float = -1000
var max_value: float = 1000
var default_value: float = 0

var high_precision_slider: bool = false

var variable_name: String = "Variable"

@onready var name_label: Label = $"Panel/name Label"

@onready var line_edit: LineEdit = $LineEdit
@onready var slider: HSlider = $Slider

func _ready() -> void:
	name_label.text = variable_name
	
	slider.min_value = min_value
	slider.max_value = max_value
	slider.value = default_value
	
	if high_precision_slider:
		slider.step = 0.01
	
	line_edit.text = str(default_value)


func _on_line_edit_text_changed(new_text: String) -> void:
	if new_text.is_empty():
		last_valid_text = ""
		return
	
	if (!new_text.is_valid_float() and new_text != "-" and new_text != "-.") or new_text.length() > 5:
		var cursor_pos: int = line_edit.get_caret_column()
		line_edit.text = last_valid_text
		line_edit.set_caret_column(cursor_pos - 1)
		return
		
	last_valid_text = line_edit.text


func _on_line_edit_text_submitted(new_text: String) -> void:
	var value: float = new_text.to_float()
	value = clampf(value, min_value, max_value)
	slider.value = value
	line_edit.text = str(value)
	last_valid_text = line_edit.text


func _on_slider_value_changed(value: float) -> void:
	var prefix: String = "%4.1f" if not high_precision_slider else "%3.2f"
	line_edit.text = prefix % value
	last_valid_text = line_edit.text
