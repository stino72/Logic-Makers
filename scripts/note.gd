extends TextEdit

var overlapping: bool = false

func _input(event: InputEvent) -> void:
	if Global.is_mobile:
		return
	if not has_focus():
		return
	elif event is InputEventMouseMotion:
		return
	elif event is InputEventMouseButton and event.pressed == false:
		return
	elif event is InputEventKey and Global.is_editing_text:
		return
	elif Input.is_action_just_pressed("new gate") and Global.is_editing_text == false:
		release_focus()
	
	if not overlapping:
		release_focus()


func _on_focus_entered() -> void:
	Global.is_editing_text = true
	print("focused")
	DisplayServer.virtual_keyboard_show("text")


func _on_focus_exited() -> void:
	print("lost focus")
	Global.is_editing_text = false


func _on_area_2d_mouse_entered() -> void:
	overlapping = true


func _on_area_2d_mouse_exited() -> void:
	overlapping = false
