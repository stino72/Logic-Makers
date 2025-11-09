class_name DelayUI
extends ConfigProperty

@onready var delay_slider: HSlider = $"VBoxContainer/delay slider/background/Slider"
@onready var durration_slider: HSlider = $"VBoxContainer/Duration slider/background/Slider"

@onready var pause_line_edit: LineEdit = $"VBoxContainer/Pause slider/background/LineEdit"
@onready var pause_slider: HSlider = $"VBoxContainer/Pause slider/background/Slider"

@onready var delay: VariableUI = $"VBoxContainer/delay slider"
@onready var duration: VariableUI = $"VBoxContainer/Duration slider"
@onready var pause: VariableUI = $"VBoxContainer/Pause slider"

@onready var select: Select = $"VBoxContainer/Pause slider/background/Slider/select"


func _ready() -> void:
	select.active = false
	
	Global.preview_changed.connect(_on_preview_changed)
	if delay_slider.value == 0 and durration_slider.value == 0 and Global.is_preview:
		hide()


func _on_slider_value_changed(value: float) -> void:
	if not pause_line_edit or not pause_slider:
		return
	
	if value == 0:
		pause.modulate = Color(1.0, 1.0, 1.0, 0.498)
		pause_line_edit.editable = false
		pause_slider.editable = false
		select.active = false
	else:
		pause.modulate = Color.WHITE
		pause_line_edit.editable = true
		pause_slider.editable = true
		select.active = true


func _on_preview_changed(preview: bool) -> void:
	var config: Configurator = get_parent().get_parent()
	if delay_slider.value == 0 and durration_slider.value == 0 and preview and not config.pinned:
		hide()
	else:
		show()
