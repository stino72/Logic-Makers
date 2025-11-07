class_name MouseInputIcon
extends TextureRect

func set_key(key: MouseButton) -> void:
	flip_h = false if key == MouseButton.MOUSE_BUTTON_LEFT else true
