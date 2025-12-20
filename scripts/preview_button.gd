extends QuickBarButton

func _ready() -> void:
	Global.preview_changed.connect(_on_preview_changed)


func _on_toggled(toggled_on: bool) -> void:
	Global.set_preview(toggled_on)


func _on_preview_changed(preview: bool) -> void:
	button_pressed = preview
