extends Camera2D

@export var pan_speed: float = 5

@export var min_zoom = 0.375
@export var max_zoom = 1

@onready var input_blocker: Control = $"../input blocker"
@onready var build_zone: BuildZone = $".."

@onready var mobile_manager: MobileManager = $"../Mobile manager"

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and is_valid_input():
		position = get_screen_center_position() + event.relative * -1 * pan_speed * pow(zoom.x, -1)


func is_valid_input() -> bool:
	if Input.is_action_pressed("pickup"):
		return true
	elif not Global.is_mobile:
		return false
	elif Input.is_action_pressed("mobile press") and not build_zone.current_gate and mobile_manager.get_pressed_element() == null:
		return true
	return false

func _process(_delta: float) -> void:
	if Global.is_mobile:
		return
	
	if Input.is_action_just_pressed("pickup"):
		Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		input_blocker.mouse_default_cursor_shape = Control.CURSOR_DRAG
	if Input.is_action_just_released("pickup"):
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		input_blocker.mouse_default_cursor_shape = Control.CURSOR_ARROW
	
	var zoom_amount: float
	if Input.is_action_just_released("zoom in"):
		zoom_amount = 0.05
	if Input.is_action_just_released("zoom out"):
		zoom_amount = -0.05
	
	zoom += Vector2(zoom_amount, zoom_amount)
	zoom = zoom.clampf(min_zoom, max_zoom)
	
	if Input.is_action_just_pressed("center camera") and not Global.is_editing_text:
		position = Vector2.ZERO


func _on_v_slider_value_changed(value: float) -> void:
	value *= -1
	zoom = Vector2(value, value)
