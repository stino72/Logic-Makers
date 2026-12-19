class_name DelayUI
extends ConfigProperty

@onready var delay_slider: HSlider = $"VBoxContainer/Delay slider/background/Panel2/Slider"
@onready var durration_slider: HSlider = $"VBoxContainer/Duration slider/background/Panel2/Slider"
@onready var duration_line_edit: LineEdit = $"VBoxContainer/Duration slider/background/LineEdit"

@onready var pause_line_edit: LineEdit = $"VBoxContainer/Pause slider/background/LineEdit"
@onready var pause_slider: HSlider = $"VBoxContainer/Pause slider/background/Panel2/Slider"

@onready var delay: VariableUI = $"VBoxContainer/Delay slider"
@onready var duration: VariableUI = $"VBoxContainer/Duration slider"
@onready var pause: VariableUI = $"VBoxContainer/Pause slider"

@onready var select: Select = $"VBoxContainer/Pause slider/background/Panel2/Slider/select"


func _ready() -> void:
	select.active = false

	Global.preview_changed.connect(_on_preview_changed)
	if delay.set_value == 0 and duration.set_value == 0 and Global.is_preview:
		hide()

	set_pause_active(false)


func _on_duration_slider_set_value_changed(value: float) -> void:
	if not pause_line_edit or not pause_slider:
		return

	set_pause_active(value != 0.0)


func set_pause_active(state: bool) -> void:
	pause.modulate = Color.WHITE if state else Color(1.0, 1.0, 1.0, 0.498)
	pause_line_edit.editable = state
	pause_slider.editable = state
	select.active = state


func _on_preview_changed(preview: bool) -> void:
	var config: Configurator = get_parent().get_parent()
	if delay.set_value == 0 and duration.set_value == 0 and preview and not config.pinned:
		hide()
	else:
		show()
