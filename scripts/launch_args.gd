extends Node


func _ready() -> void:
	if OS.get_name() == "Web":
		load_save_web()


func load_save_web() -> void:
	var input: String = JavaScriptBridge.eval("window.location.search", true)

	input = input.lstrip("?")
	input = input.replace("%22", "\"")
	input = input.replace("%20", " ")

	if input == null or input == "":
		return

	input = SaveManager.json_decompress(input)

	await get_tree().process_frame
	var error = await SaveManager.load_file(input)

	if error == SaveManager.LOAD_ERROR.load_completed:
		return

	Global.buildzone.ui.load_button.set_notification(error, true)
