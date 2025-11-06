class_name Configurator
extends TextureRect

signal closed

@export var logic_gate: LogicGate

var mouse_overlapping_bar: bool = false

var dragging: bool = false

var drag_pos: Vector2

@onready var container: VBoxContainer = $VBoxContainer
@onready var name_label: Label = $"name label"

@onready var line: Line2D = $Line2D

@onready var line_marker_1: Marker2D = $"line marker 1"
@onready var line_marker_2: Marker2D = $"line marker 2"

func _ready() -> void:
	var children: Array[Node] = container.get_children()
	for i: int in children.size():
		var configue_ui: Control = children[i]
		configue_ui.visibility_changed.connect(_on_configue_ui_visibility_changed)
		
	update_line()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("place") and mouse_overlapping_bar:
		dragging = true
		drag_pos = get_local_mouse_position()
	
	if Input.is_action_just_released("place"):
		dragging = false
	
	if dragging:
		position = get_parent().get_local_mouse_position() - drag_pos
		update_line()


func update_configurator() -> void:
	name_label.text = logic_gate.logic_gate_data.name
	
	var children: Array[Node] = container.get_children()
	var ui_size: float = 0
	for i: int in children.size():
		var configue_ui: Control = children[i]
		if not configue_ui.visible:
			continue
		ui_size += configue_ui.size.y + container.get_theme_constant("separation")
	
	size.y = ui_size + 24


func update_line() -> void:
	var dist_1: float = line_marker_1.global_position.distance_squared_to(logic_gate.global_position)
	var dist_2: float = line_marker_2.global_position.distance_squared_to(logic_gate.global_position)
	
	var pos_menu: Vector2 = line_marker_1.position if dist_1 < dist_2 else line_marker_2.position
	var pos_gate: Vector2 = line.to_local(logic_gate.global_position)
	
	var diff: Vector2 = pos_gate - pos_menu
	
	var pos_center: Vector2 = Vector2(pos_gate.x - diff.y * signf(diff.x) * signf(diff.y), 0)
	
	line.set_point_position(0, pos_menu)
	line.set_point_position(1, pos_center)
	line.set_point_position(2, pos_gate)


func _on_configue_ui_visibility_changed() -> void:
	update_configurator()


func _on_bar_mouse_entered() -> void:
	mouse_overlapping_bar = true


func _on_bar_mouse_exited() -> void:
	mouse_overlapping_bar = false


func _on_close_button_pressed() -> void:
	closed.emit()
	hide()
