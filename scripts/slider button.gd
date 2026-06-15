extends Button

@export var enabled_texture: CompressedTexture2D
@export var disabled_texture: CompressedTexture2D

@export var slider: HSlider
@export var change_amount: float = 0.1

func _ready() -> void:
	icon = disabled_texture


func _on_mouse_entered() -> void:
	icon = enabled_texture


func _on_mouse_exited() -> void:
	icon = disabled_texture


func _on_pressed() -> void:
	slider.value += change_amount
