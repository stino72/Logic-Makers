class_name VariableUI
extends ConfigProperty

signal set_value_changed(value: float)

@export var name_label: Label

@export var line_edit: LineEdit
@export var slider: HSlider

@export var pin_button: Button

@export var min_value: float = -1000
@export var max_value: float = 1000
@export var default_value: float = 0
@export var is_int: bool = false

@export var variable_name: String = "Variable"

@export var is_delay: bool = false

var last_valid_text: String = ""

var pinned: bool = false

var set_value = 0:
	set(i):
		set_value = i
		set_value_changed.emit(i)

func _ready() -> void:
	name_label.text = variable_name
	
	slider.min_value = min_value
	slider.max_value = max_value
	
	slider.value = default_value
	
	if is_delay:
		slider.step = 0.1
	elif is_int:
		slider.step = 1
	else:
		slider.step = 0.01
	
	var prefix: String = "%3.1f" if not is_int else "%0d"
	line_edit.text = prefix % default_value
	
	if is_delay:
		return
	
	Global.preview_changed.connect(_on_preview_changed)
	if slider.value == default_value and Global.is_preview and not pinned:
		hide()


func _on_line_edit_text_changed(new_text: String) -> void:
	if not line_edit.has_focus():
		return
	
	if new_text.is_empty():
		last_valid_text = ""
		return
	
	if (!new_text.is_valid_float() and new_text != "-" and new_text != "-." and new_text != "."):
		var cursor_pos: int = line_edit.get_caret_column()
		line_edit.text = last_valid_text
		line_edit.set_caret_column(cursor_pos - 1)
		return
		
	last_valid_text = line_edit.text


func _on_line_edit_text_submitted(new_text: String) -> void:
	var value: float = new_text.to_float()
	slider.value = value
	
	if is_int:
		@warning_ignore("narrowing_conversion")
		value = clampi(value, min_value, max_value)
		value = roundi(value)
		line_edit.text = "%0d" % value
	else:
		value = clampf(value, min_value, max_value)
		value = snappedf(value, 0.0001)
		line_edit.text = str(value)
	
	set_value = value
	last_valid_text = line_edit.text


func _on_slider_value_changed(value: float) -> void:
	if is_delay:
		line_edit.text = "%3.1f" % value
	elif is_int:
		line_edit.text = "%0d" % value
	else:
		line_edit.text = "%3.2f" % value
		if line_edit.text.ends_with("0"):
			line_edit.text = line_edit.text.erase(line_edit.text.length() - 1)
			
	set_value = value
	last_valid_text = line_edit.text


func _on_line_edit_focus_entered() -> void:
	line_edit.set_caret_column(line_edit.text.length())
	if Global.is_mobile:
		line_edit.caret_force_displayed = true


func _on_line_edit_focus_exited() -> void:
	_on_line_edit_text_submitted(line_edit.text)
	if Global.is_mobile:
		line_edit.caret_force_displayed = false


func _on_preview_changed(preview: bool) -> void:
	if pin_button:
		pin_button.visible = not preview
	
	var config: Configurator = get_parent().get_parent()
	if set_value == default_value and preview and not config.pinned and not pinned:
		hide()
	else:
		show()


func _on_pin_button_toggled(toggled_on: bool) -> void:
	pinned = toggled_on
