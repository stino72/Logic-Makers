class_name InputIcon
extends Panel

@export var default_pos = 12

var size_override: Dictionary[Key, int] = {
	Key.KEY_SHIFT : 46,
	Key.KEY_SPACE : 46,
	Key.KEY_APOSTROPHE : 46, # bug fix for normal trailmakers
}

var text_override: Dictionary[Key, String] = {
	Key.KEY_CTRL : "[font_size=13]C[font_size=9]trl",
	Key.KEY_ALT : "[font_size=9]ALT",
	Key.KEY_SPACE : "[img]res://textures/keybind icons/space.png",
	Key.KEY_MINUS : "-",
	Key.KEY_EQUAL : "=",
	Key.KEY_BRACKETLEFT : "{",
	Key.KEY_BRACKETRIGHT : "}",
	Key.KEY_SEMICOLON : ";",
	Key.KEY_APOSTROPHE : "[font_size=12]Quote",
	Key.KEY_BACKSLASH : "%c" % 92,
	Key.KEY_COMMA : ",",
	Key.KEY_PERIOD : ".",
	Key.KEY_SLASH : "/",
	Key.KEY_UP : "[img=24x24]res://textures/keybind icons/up.png",
	Key.KEY_DOWN : "[img=24x24]res://textures/keybind icons/down.png",
	Key.KEY_LEFT : "[img=24x24]res://textures/keybind icons/left.png",
	Key.KEY_RIGHT : "[img=24x24]res://textures/keybind icons/right.png",
}

@onready var label: RichTextLabel = %Label

func set_key(new_key: Key) -> void:
	print(new_key)
	if text_override.has(new_key):
		label.text = "[b]" + text_override[new_key]
	else:
		label.text = "[b]" + OS.get_keycode_string(new_key)
	
	
	if size_override.has(new_key):
		size.x = size_override[new_key]
	else:
		size.x = 24 
	
	position.x = default_pos + 12 - size.x / 2
	
	prints(position.x, default_pos, size.x)
