extends Node

signal preview_changed(preview: bool)

signal virtual_keyboard_text_changed(new_text: String)

var is_preview: bool = false

var is_editing_text: bool = false

var loaded_file_path: String = "res://local save files/"
var loaded_file_name: String = "Logic.json"

var notif: Notifcation = null

var is_mobile = false

func _ready() -> void:
	if not OS.get_name() == "Web":
		get_tree().call_group("sub viewports", "set_msaa_2d", Viewport.MSAA_2X)
		get_tree().call_group("sub viewports", "set_screen_space_aa", Viewport.SCREEN_SPACE_AA_FXAA)
		get_tree().root.msaa_2d = Viewport.MSAA_2X
		get_tree().root.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle preview"):
		set_preview(!is_preview)


func set_preview(state: bool) -> void:
	is_preview = state
	preview_changed.emit(is_preview)


func add_extension(file_name: String, extension: String) -> String:
	var e: String = file_name.get_extension()
	
	if e == extension:
		return file_name
	elif e:
		return file_name.replace(e, extension)
	
	if not file_name.ends_with("."):
		file_name += "."
	
	file_name += extension
	
	return file_name


func clamp_caret(caret_colum: int, file_name: String) -> int:
	var l: int = file_name.get_extension().length() + 1
	
	return clampi(caret_colum, 0, file_name.length() - l)


func _on_virtual_keyboard_text_entered(text: String) -> void:
	#print(text)
	virtual_keyboard_text_changed.emit(text)
