extends Node2D

const LOGIC_GATE = preload("uid://1ujpgs4h8pjl")
const CONNECTION_LINE = preload("uid://dh1d5j1srfr60")

var current_gate: LogicGate

var line_start: LogicGate
var line: ConnectionLine

@onready var highlight: Sprite2D = $Highlight

func _ready() -> void:
	current_gate = LOGIC_GATE.instantiate()
	add_child(current_gate, true)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("new gate") and current_gate == null:
		_ready()
	
	if current_gate == null:
		var over_lapping_gate: LogicGate = get_overlapping_gate()
		if not over_lapping_gate:
			highlight.hide()
			return
		
		highlight.show()
		highlight.position = over_lapping_gate.position
		
		if Input.is_action_just_pressed("place"):
			place_line(over_lapping_gate)
		
		if Input.is_action_just_pressed("pickup"):
			pick_up(over_lapping_gate)
	else:
		highlight.hide()
	
	if Input.is_action_just_pressed("place") and current_gate and not current_gate.is_overlaping():
		current_gate.place()
		current_gate = null


func place_line(gate: LogicGate) -> void:
	if line_start == null:
		line = CONNECTION_LINE.instantiate()
		add_child(line, true)
		line_start = gate
	else:
		line_start.connected_lines.append(line)
		gate.connected_lines.append(line)
		line.create_line(line_start, gate)
		line = null
		line_start = null


func get_overlapping_gate() -> LogicGate:
	var mouse_pos: Vector2 = get_global_mouse_position()
	for i: Node2D in get_tree().get_nodes_in_group("Logic gates"):
		if is_with_in(mouse_pos, [i.position - Vector2(128, 64), i.position + Vector2(128, 64)]):
			return i
	return null


func is_with_in(pos: Vector2, range_array: PackedVector2Array) -> bool:
	if pos.x < range_array[0].x or pos.x > range_array[1].x:
		return false
	elif pos.y < range_array[0].y or pos.y > range_array[1].y:
		return false
	return true


func pick_up(gate: LogicGate) -> void:
	current_gate = gate
	gate.remove_from_group("Logic gates")
	gate.is_placed = false
	gate.z_index = 100
