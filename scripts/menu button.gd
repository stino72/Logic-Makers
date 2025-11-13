class_name QuickBarButton
extends Button

@export var panel: Panel
@export var button_icon: TextureRect
@export var menu: NinePatchRect
@export var close_button: Button

@export var other_buttons: Array[QuickBarButton]

var overlapping_button: bool = false
var overlapping_menu: bool = false

func _init() -> void:
	await ready
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	toggled.connect(_on_button_toggled)
	pressed.connect(_on_button_pressed)
	if not menu:
		return
	menu.mouse_entered.connect(_on_menu_mouse_entered)
	menu.mouse_exited.connect(_on_menu_mouse_exited)
	menu.hide()
	close_button.pressed.connect(_on_close_button_pressed)


func _input(event: InputEvent) -> void:
	if not menu:
		return
	elif menu.visible == false:
		return
	elif event is InputEventMouseMotion:
		return
	elif event is InputEventMouseButton and event.pressed == false:
		return
	elif Input.is_action_just_pressed("new gate") and Global.is_editing_text == false:
		menu.hide()
		button_pressed = false
	
	if not overlapping_button and not overlapping_menu:
		menu.hide()
		button_pressed = false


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
	overlapping_button = true
	panel.show()


func _on_mouse_exited() -> void:
	overlapping_button = false
	panel.hide()


func _on_menu_mouse_entered() -> void:
	overlapping_menu = true


func _on_menu_mouse_exited() -> void:
	overlapping_menu = false
