extends HSlider

const DRAGGING_STYLE_BOX = preload("uid://d1jk8247qeys2")
const GRABBER_DRAGGING = preload("uid://bthskl2e0cadw")

func _on_drag_started() -> void:
	add_theme_stylebox_override("grabber_area_highlight", DRAGGING_STYLE_BOX)
	add_theme_icon_override("grabber_highlight", GRABBER_DRAGGING)


func _on_drag_ended(_value_changed: bool) -> void:
	remove_theme_icon_override("grabber_highlight")
	remove_theme_stylebox_override("grabber_area_highlight")
