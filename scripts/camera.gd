extends Camera2D

@export var pan_speed_pc: float = -5
@export var pan_speed_mobile: float = -5

@export var zoom_speed_pc: float = 0.05
@export var zoom_speed_mobile: float = 0.001

@export var min_zoom = 0.375
@export var max_zoom_pc = 1
@export var max_zoom_Mobile = 2

@onready var input_blocker: Control = $"../input blocker"
@onready var build_zone: BuildZone = $".."

@onready var mobile_manager: MobileManager = $"../Mobile manager"
@onready var onscreen_output: Output = $"../OnscreenOutput"

func _input(event: InputEvent) -> void:
	if Global.is_mobile:
		input_mobile(event)
	else:
		input_pc(event)


func input_mobile(event: InputEvent) -> void:
	if event is InputEventScreenPinch:
		if event.relative > 150: # ignore large inputs
			return
		
		zoom_camera(event.relative * zoom_speed_mobile)
		return
	
	if event is InputEventSingleScreenDrag:
		if build_zone.current_gate:
			return
		
		if event.relative.length() > 150: # ignore large inputs
			onscreen_output.print(event.relative.length())
			return
		
		position = get_screen_center_position() + event.relative * pan_speed_mobile * pow(zoom.x, -1)


func input_pc(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_action_pressed("pickup"):
		position = get_screen_center_position() + event.relative * pan_speed_pc * pow(zoom.x, -1)


func _process(_delta: float) -> void:
	if Global.is_mobile:
		return
	
	if Input.is_action_just_pressed("pickup"):
		Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		input_blocker.mouse_default_cursor_shape = Control.CURSOR_DRAG
	if Input.is_action_just_released("pickup"):
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		input_blocker.mouse_default_cursor_shape = Control.CURSOR_ARROW
	
	if Input.is_action_just_released("zoom in"):
		zoom_camera(zoom_speed_pc)
	if Input.is_action_just_released("zoom out"):
		zoom_camera(-zoom_speed_pc)
	
	if Input.is_action_just_pressed("center camera") and not Global.is_editing_text:
		position = Vector2.ZERO


func zoom_camera(zoom_amount: float) -> void:
	zoom += Vector2(zoom_amount, zoom_amount)
	zoom = zoom.clampf(min_zoom, max_zoom_Mobile if Global.is_mobile else max_zoom_pc)
