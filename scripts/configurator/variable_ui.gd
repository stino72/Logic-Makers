class_name VariableUI
extends ConfigProperty

@export var name_label: Label

@export var line_edit: LineEdit
@export var slider: HSlider

@export var pin_button: Button

@export var min_value: float = -1000
@export var max_value: float = 1000
@export var default_value: float = 0

@export var high_precision_slider: bool = false

@export var variable_name: String = "Variable"

@export var is_delay: bool = false

var last_valid_text: String = ""

var pinned: bool = false

func _ready() -> void:
	name_label.text = variable_name
	
	slider.min_value = min_value
	slider.max_value = max_value
	
	slider.value =  default_value
	
	if high_precision_slider:
		slider.step = 0.01
	
	var prefix: String = "%3.1f" if not high_precision_slider else "%3.2f"
	line_edit.text = prefix % default_value
	
	Global.virtual_keyboard_text_changed.connect(_on_line_edit_text_changed)
	
	if is_delay:
		return
	
	Global.preview_changed.connect(_on_preview_changed)
	if slider.value == default_value and Global.is_preview and not pinned:
		hide()


func _on_line_edit_text_changed(new_text: String) -> void:
	if not line_edit.has_focus():
		return
	
	if Global.is_mobile:
		line_edit.text = new_text
	
	if new_text.is_empty():
		last_valid_text = ""
		return
	
	if (!new_text.is_valid_float() and new_text != "-" and new_text != "-." and new_text != ".") or new_text.length() > 5:
		var cursor_pos: int = line_edit.get_caret_column()
		line_edit.text = last_valid_text
		line_edit.set_caret_column(cursor_pos - 1)
		return
		
	last_valid_text = line_edit.text


func _on_line_edit_text_submitted(new_text: String) -> void:
	var value: float = new_text.to_float()
	value = clampf(value, min_value, max_value)
	slider.value = value
	var string: String = str(value)
	if high_precision_slider and string.find(".") == string.length() - 2:
		string += "0"
	
	line_edit.text = string
	last_valid_text = line_edit.text


func _on_slider_value_changed(value: float) -> void:
	var prefix: String = "%3.1f" if not high_precision_slider else "%3.2f"
	line_edit.text = prefix % value
	last_valid_text = line_edit.text


func _on_line_edit_focus_entered() -> void:
	line_edit.set_caret_column(line_edit.text.length())


func _on_line_edit_focus_exited() -> void:
	_on_line_edit_text_submitted(line_edit.text)


func _on_preview_changed(preview: bool) -> void:
	if pin_button:
		pin_button.visible = not preview
	
	var config: Configurator = get_parent().get_parent()
	if slider.value == default_value and preview and not config.pinned and not pinned:
		hide()
	else:
		show()


func _on_pin_button_toggled(toggled_on: bool) -> void:
	pinned = toggled_on
