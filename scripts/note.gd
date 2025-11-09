extends TextEdit


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("select all"):
		select_all()


func _on_area_2d_mouse_exited() -> void:
	select(0, 0, 0, 0)
	release_focus()
	Global.is_editing_text = false


func _on_focus_entered() -> void:
	Global.is_editing_text = true


func _on_focus_exited() -> void:
	Global.is_editing_text = false
