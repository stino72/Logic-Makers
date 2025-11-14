extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	Global.preview_changed.connect(_on_preview_changed)
	if Global.is_preview:
		hide()
	animation_player.play("startup")


func _on_preview_changed(preview: bool) -> void:
	visible = not preview
