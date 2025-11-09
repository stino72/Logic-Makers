extends Control


func _ready() -> void:
	Global.preview_changed.connect(_on_preview_changed)
	visible = Global.is_preview


func _on_preview_changed(perview: bool) -> void:
	visible = perview
