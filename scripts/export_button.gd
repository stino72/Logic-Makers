extends Button

var selected_path: String = ""

@onready var panel: Panel = $Panel
@onready var menu: NinePatchRect = $menu
@onready var button_icon: TextureRect = $icon
@onready var location_edit: LineEdit = $"menu/save button/VBoxContainer/location edit"

@onready var name_edit: LineEdit = $"menu/save button/VBoxContainer/name edit"

func _ready() -> void:
	selected_path = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	location_edit.text = selected_path.get_base_dir()


func _on_toggled(toggled_on: bool) -> void:
	menu.visible = toggled_on
	var mat: ShaderMaterial = button_icon.material
	mat.set_shader_parameter("modulate", toggled_on)


func _on_mouse_entered() -> void:
	panel.show()


func _on_mouse_exited() -> void:
	panel.hide()


func _on_location_button_pressed() -> void:
	if OS.get_name() == "Web":
		return
	
	DisplayServer.file_dialog_show("Export Image", selected_path, name_edit.text, 
	false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, ["*.png"], set_file_location)


func set_file_location(status: bool, selected_paths: PackedStringArray, _selected_filter_index: int) -> void:
	if status:
		selected_path = selected_paths[0]
		location_edit.text = selected_path.get_base_dir()
		name_edit.text = selected_path.get_file()
		print(selected_paths[0])


func _on_save_button_pressed() -> void:
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	if OS.get_name() == "Web":
		return
	else:
		buildzone.image_export_manager.export_image(selected_path)


func _on_location_edit_text_changed(_new_text: String) -> void:
	location_edit.text = selected_path.get_base_dir()
