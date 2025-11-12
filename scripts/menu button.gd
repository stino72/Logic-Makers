class_name QuickBarButton
extends Button

@export var panel: Panel
@export var button_icon: TextureRect
@export var menu: NinePatchRect
@export var close_button: Button

@export var other_buttons: Array[QuickBarButton]

func _init() -> void:
	await ready
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	toggled.connect(_on_button_toggled)
	pressed.connect(_on_button_pressed)
	if not menu:
		return
	menu.hide()
	close_button.pressed.connect(_on_close_button_pressed)


func _on_button_pressed() -> void:
	if toggle_mode and not button_pressed:
		return
	
	for i: QuickBarButton in other_buttons:
		if i.toggle_mode:
			i.button_pressed = false


func _on_button_toggled(toggled_on: bool) -> void:
	if not menu:
		return
	menu.visible = toggled_on
	var mat: ShaderMaterial = button_icon.material
	mat.set_shader_parameter("modulate", toggled_on)


func _on_close_button_pressed() -> void:
	button_pressed = false


func _on_mouse_entered() -> void:
	panel.show()


func _on_mouse_exited() -> void:
	panel.hide()
