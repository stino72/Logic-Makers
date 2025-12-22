class_name InputDisplay
extends Control

const NULL_KEY_STRING = "-"

@export var icon: CompressedTexture2D
@export var input_name: String = "Input name"
@export var default_keybind: int = Key.KEY_NONE
@export var default_mouse_button: MouseButton

var waiting_for_input: bool = false

var current_key: int = Key.KEY_NONE
var current_key_is_mouse: bool = false

var allowed_keys: Array[Key] = [
	Key.KEY_A,
	Key.KEY_D,
	Key.KEY_E,
	Key.KEY_G,
	Key.KEY_H,
	Key.KEY_I,
	Key.KEY_J,
	Key.KEY_K,
	Key.KEY_L,
	Key.KEY_M,
	Key.KEY_N,
	Key.KEY_O,
	Key.KEY_P,
	Key.KEY_D,
	Key.KEY_Q,
	Key.KEY_S,
	Key.KEY_T,
	Key.KEY_U,
	Key.KEY_V,
	Key.KEY_W,
	Key.KEY_X,
	Key.KEY_Y,
	Key.KEY_Z,
	Key.KEY_1,
	Key.KEY_2,
	Key.KEY_3,
	Key.KEY_4,
	Key.KEY_5,
	Key.KEY_6,
	Key.KEY_7,
	Key.KEY_8,
	Key.KEY_9,
	Key.KEY_0,
	Key.KEY_SHIFT,
	Key.KEY_CTRL,
	Key.KEY_ALT,
	Key.KEY_SPACE,
	Key.KEY_MINUS,
	Key.KEY_EQUAL,
	Key.KEY_BRACKETLEFT,
	Key.KEY_BRACKETRIGHT,
	Key.KEY_SEMICOLON,
	Key.KEY_APOSTROPHE,
	Key.KEY_BACKSLASH,
	Key.KEY_COMMA,
	Key.KEY_PERIOD,
	Key.KEY_SLASH,
	Key.KEY_UP,
	Key.KEY_DOWN,
	Key.KEY_LEFT,
	Key.KEY_RIGHT,
	
	#Key.KEY_F1, # override for move mouse up
	#Key.KEY_F2, # override for move mouse down
	#Key.KEY_F3, # override for move mouse left
	#Key.KEY_F4, # override for move mouse right
]

var allowed_mouse_buttons: Array[MouseButton] = [
	MouseButton.MOUSE_BUTTON_LEFT,
	MouseButton.MOUSE_BUTTON_RIGHT,
]

@onready var output_icon: TextureRect = $"Panel/Panel2/Panel/output icon"
@onready var input_name_label: Label = $"Panel/Panel2/input name"

@onready var button: Button = $Panel/VSplitContainer/Control2/Button
@onready var input_icon: InputIcon = $"Panel/VSplitContainer/Control2/input icon"
@onready var mouse_input_icon: MouseInputIcon = $"Panel/VSplitContainer/Control2/mouse input icon"

@onready var toggle: CheckButton = $Panel/VSplitContainer/Control/toggle
@onready var mobile_input: LineEdit = $"mobile input"

func _ready() -> void:
	output_icon.texture = icon
	input_name_label.text = input_name
	
	#Global.virtual_keyboard_text_changed.connect(_on_virtual_keyboard_text_changed)


func set_input_icon(new_icon: CompressedTexture2D, new_input_name: String) -> void:
	output_icon.texture = new_icon
	input_name_label.text = new_input_name


func _input(event: InputEvent) -> void:
	if not waiting_for_input:
		return
	
	if event is InputEventKey:
		if not event.is_pressed() or event.is_echo() or Global.is_mobile:
			return
		
		if allowed_keys.has(event.keycode):
			set_icon(event.keycode)
			waiting_for_input = false
		
	elif event is InputEventMouseButton:
		if not event.pressed:
			return
		
		if allowed_mouse_buttons.has(event.button_index):
			set_icon(event.button_index)
			waiting_for_input = false


func set_icon(key) -> void:
	#print(key)
	if key == Key.KEY_NONE:
		return
	 
	current_key = key
	button.text = ""
	button.release_focus()
	
	var is_mouse: bool = key == 1 or key == 2
	
	if not is_mouse:
		input_icon.set_key.call_deferred(key)
		input_icon.show()
	else:
		mouse_input_icon.set_key.call_deferred(key)
		mouse_input_icon.show()
	
	await get_tree().process_frame
	button.disabled = false
	
	await get_tree().process_frame
	Global.is_editing_text = false


func is_default() -> bool:
	if toggle.button_pressed == true:
		return false
	elif current_key != default_keybind:
		return false
	return true


func _on_reset_button_pressed() -> void:
	button.text = NULL_KEY_STRING
	current_key = Key.KEY_NONE
	current_key_is_mouse = false
	input_icon.hide()
	mouse_input_icon.hide()
	Global.is_editing_text = false


func _on_button_pressed() -> void:
	button.text = "..."
	input_icon.hide()
	mouse_input_icon.hide()
	waiting_for_input = true
	button.disabled = true
	Global.is_editing_text = true
	if Global.is_mobile:
		mobile_input.text = ""
		mobile_input.grab_focus.call_deferred()


func _process(_delta: float) -> void:
	if not Global.is_mobile or not waiting_for_input:
		return
	
	if mobile_input.text != "":
		_on_virtual_keyboard_text_changed(mobile_input.text)


func _on_virtual_keyboard_text_changed(new_text: String) -> void:
	if not waiting_for_input: 
		return
	var key_code: Key = OS.find_keycode_from_string(new_text[0].to_lower())
	
	DisplayServer.virtual_keyboard_hide()
	if allowed_keys.has(key_code):
		set_icon(key_code)
		waiting_for_input = false
	else:
		mobile_input.text = ""
		DisplayServer.virtual_keyboard_show.call_deferred("")
