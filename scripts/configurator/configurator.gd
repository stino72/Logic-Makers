class_name Configurator
extends TextureRect

signal closed

@export var logic_gate: LogicGate

var mouse_overlapping_bar: bool = false

var dragging: bool = false

var drag_pos: Vector2

var pinned: bool = false

@onready var container: VBoxContainer = $VBoxContainer
@onready var name_label: Label = $"name label"

@onready var line: Line2D = $Line2D

@onready var line_marker_1: Marker2D = $"line marker 1"
@onready var line_marker_2: Marker2D = $"line marker 2"

@onready var close_button: Button = $"bar/Close button"
@onready var pin_button: Button = $"bar/pin button"

@onready var marker_tl: SizeMarker = $tl
@onready var marker_tr: SizeMarker = $tr
@onready var marker_bl: SizeMarker = $"buttom snap/bl"
@onready var marker_br: SizeMarker = $"buttom snap/br"

func _ready() -> void:
	update_line.call_deferred()
	
	Global.preview_changed.connect(_on_preview_changed)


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
	
	size.y = ui_size + 34


func update_line() -> void:
	var logic_gate_pos: Vector2 = logic_gate.global_position + logic_gate.offset
	var dist_1: float = line_marker_1.global_position.distance_squared_to(logic_gate_pos)
	var dist_2: float = line_marker_2.global_position.distance_squared_to(logic_gate_pos)
	
	var pos_menu: Vector2 = line_marker_1.position if dist_1 < dist_2 else line_marker_2.position
	var pos_gate: Vector2 = line.to_local(logic_gate_pos)
	
	var diff: Vector2 = pos_gate - pos_menu
	
	var diff_sign: float = signf(diff.x) * signf(diff.y)
	
	line.set_point_position(0, pos_menu)
	line.set_point_position(3, pos_gate)
	
	if absf(diff.y) < absf(diff.x):
		var pos_center: Vector2 = Vector2(pos_gate.x - diff.y * diff_sign, 0)
		
		line.set_point_position(1, pos_center)
		line.set_point_position(2, pos_gate)
	else:
		line.set_point_position(1, pos_menu + Vector2(diff.x * 0.3, diff.x * 0.3 * diff_sign))
		line.set_point_position(2, pos_gate - Vector2(diff.x * 0.7, diff.x * 0.7 * diff_sign))


func _on_preview_changed(preview: bool) -> void:
	update_configurator.call_deferred()
	close_button.visible = not preview
	pin_button.visible = not preview


func _on_bar_mouse_entered() -> void:
	mouse_overlapping_bar = true


func _on_bar_mouse_exited() -> void:
	mouse_overlapping_bar = false


func _on_close_button_pressed() -> void:
	closed.emit()
	hide()


func _on_pin_button_toggled(toggled_on: bool) -> void:
	pinned = toggled_on


func _on_visibility_changed() -> void:
	if not marker_tl:
		await ready
	
	marker_tl.active = visible
	marker_tr.active = visible
	marker_bl.active = visible
	marker_br.active = visible
