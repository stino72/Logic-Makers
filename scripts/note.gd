extends TextEdit


func _input(_event: InputEvent) -> void:
	if not has_focus():
		return
	
	if Input.is_action_just_pressed("select all"):
		select_all()
	if Input.is_action_just_pressed("copy"):
		DisplayServer.clipboard_set(get_selected_text())
	if Input.is_action_just_pressed("paste"):
		insert_text(DisplayServer.clipboard_get(), get_caret_line(), get_caret_column())
	if Input.is_action_just_pressed("cut"):
		DisplayServer.clipboard_set(get_selected_text())
		remove_text(get_selection_from_line(), get_selection_from_column(), get_selection_to_line(), get_selection_to_column())


func _on_area_2d_mouse_exited() -> void:
	select(0, 0, 0, 0)
	release_focus()
	Global.is_editing_text = false


func _on_focus_entered() -> void:
	Global.is_editing_text = true


func _on_focus_exited() -> void:
	Global.is_editing_text = false
