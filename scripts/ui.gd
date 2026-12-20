class_name UI
extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var control: Control = $Control
@onready var load_button: LoadButton = $"Control/HBoxContainer/load button"

func _ready() -> void:
	#Global.preview_changed.connect(_on_preview_changed)
	#if Global.is_preview:
		#hide()
	animation_player.play("startup")


func set_ui_size(size: float) -> void:
	control.scale = Vector2.ONE * size


func _on_preview_changed(preview: bool) -> void:
	visible = not preview
