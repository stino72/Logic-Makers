extends QuickBarButton

const EMPTY_FILE_NAME_MESSAGE = "File name can not be empty"
const INVALID_CHAR_MESSAGE = "File name has invalid characters"
const NOTHING_TO_SAVE_MESSAGE = "Nothing to Save"
const VALID_FILE_NAME = "File name is valid"

const URL = "https://logicmakers.stino72.nl/?"

var last_text_mobile: String = ""
var share_link = URL

@onready var line_edit: LineEdit = $"menu/save button/VBoxContainer/LineEdit"
@onready var info_label: Label = $"menu/save button/VBoxContainer/info label"
@onready var save_button: Button = $"menu/save button/VBoxContainer/save button"
@onready var share_link_line: LineEdit = $"menu/save button/VBoxContainer/share link"

func _ready() -> void:
	toggle_mode = true if OS.get_name() == "Web" else false


func _process(_delta: float) -> void:
	line_edit.caret_column = Global.clamp_caret(line_edit.caret_column, line_edit.text)
	if Global.is_mobile and menu.visible:
		if line_edit.text != last_text_mobile:
			_on_line_edit_text_changed(line_edit.text)
			last_text_mobile = line_edit.text


func _on_toggled(toggled_on: bool) -> void:
	if OS.get_name() != "Web" or toggled_on == false:
		return

	line_edit.text = Global.loaded_file_name
	is_file_name_valid(line_edit.text)

	if SaveManager.has_objects_to_save():
		var save: String = SaveManager.generate_save_file()
		save = SaveManager.json_compress(save)
		save = save.replace(" ", "%20")

		share_link = URL + save
	else:
		share_link = URL

	share_link_line.text = share_link



func _on_save_button_pressed() -> void:
	if OS.get_name() != "Web":
		return

	if is_file_name_valid(line_edit.text):
		var error: SaveManager.SAVE_ERROR = SaveManager.save_to_web(line_edit.text)
		if error == SaveManager.SAVE_ERROR.save_completed:
			button_pressed = false
			Global.loaded_file_name = line_edit.text

		set_notification(error)


func _on_line_edit_text_changed(new_text: String) -> void:
	var caret_pos: int = line_edit.caret_column
	new_text = Global.add_extension(new_text, "json")
	line_edit.text = new_text
	line_edit.caret_column = Global.clamp_caret(caret_pos, new_text)
	if is_file_name_valid(new_text):
		Global.loaded_file_name = line_edit.text


func is_file_name_valid(file_name: String) -> bool:
	if file_name == "":
		info_label.text = EMPTY_FILE_NAME_MESSAGE
		save_button.disabled = true
		return false

	if not file_name.is_valid_filename():
		info_label.text = INVALID_CHAR_MESSAGE
		save_button.disabled = true
		return false

	if not SaveManager.has_objects_to_save():
		info_label.text = NOTHING_TO_SAVE_MESSAGE
		save_button.disabled = true
		return false

	info_label.text = VALID_FILE_NAME
	save_button.disabled = false
	return true


func _on_pressed() -> void:
	if OS.get_name() == "Web":
		return

	if not SaveManager.has_objects_to_save():
		Global.notif.show_notifcation("Save", "[b]Save Failed: [/b] Nothing to save")
		Global.notif.show_option_1("Ok")
		return

	DisplayServer.file_dialog_show("Load file",
	Global.loaded_file_path, Global.loaded_file_name,
	false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, ["*.json"], saved_file)


func saved_file(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int) -> void:
	if status:
		var path: String = selected_paths[0]
		if not path.ends_with(".json"):
			path += ".json"

		var error: SaveManager.SAVE_ERROR = SaveManager.save_to_disk(path)
		if error == SaveManager.SAVE_ERROR.save_completed:
			Global.loaded_file_name = path.get_file()
			Global.loaded_file_path = path.get_base_dir()

		set_notification(error)


func set_notification(error: SaveManager.SAVE_ERROR) -> void:
	match error:
		SaveManager.SAVE_ERROR.save_completed:
			Global.notif.show_notifcation("Save", "Save completed")
		SaveManager.SAVE_ERROR.placing_gate:
			Global.notif.show_notifcation("Save", "[b]Save Failed:[/b] Can't save while placing a gate")
		SaveManager.SAVE_ERROR.save_failed:
			Global.notif.show_notifcation("Save", "[b]Save Failed:[/b] Store file error")
		SaveManager.SAVE_ERROR.nothing_to_save:
			Global.notif.show_notifcation("Save", "[b]Save Failed:[/b] Nothing to save")

	Global.notif.show_option_1("Ok")


func _on_line_edit_text_submitted(_new_text: String) -> void:
	Global.is_editing_text = false


func _on_line_edit_focus_exited() -> void:
	Global.is_editing_text = false
	if Global.is_mobile:
		line_edit.caret_force_displayed = false


func _on_line_edit_focus_entered() -> void:
	Global.is_editing_text = true
	if Global.is_mobile:
		line_edit.caret_force_displayed = true
		line_edit.caret_column = line_edit.text.length() - 5


func _on_share_link_text_changed(_new_text: String) -> void:
	share_link_line.text = share_link


func _on_copy_button_pressed() -> void:
	DisplayServer.clipboard_set(share_link)
