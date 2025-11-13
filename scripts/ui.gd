extends CanvasLayer

func _ready() -> void:
	Global.preview_changed.connect(_on_preview_changed)
	if Global.is_preview:
		hide()


func _on_preview_changed(preview: bool) -> void:
	visible = not preview
