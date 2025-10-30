class_name LogicGate
extends Sprite2D

@export var logic_gate_data: LogicGateData = null
@export var gate_color: Color = Colors.TRAILMAKERS_COLORS[8]

@export var placing_color: Color = Color(1, 1, 1, 0.5)
@export var overlapping_color: Color = Color(1, 0, 0, 0.5)

var is_placed: bool = false

@onready var node_2d: Node2D = $Node2D
@onready var area_2d: Area2D = $Area2D
@onready var base: Sprite2D = $base

func _ready() -> void:
	texture = logic_gate_data.texture
	modulate = placing_color
	z_index = 100
	node_2d.hide()


func _process(_delta: float) -> void:
	if is_placed:
		return
	
	position = get_global_mouse_position().snappedf(128)
	
	modulate = overlapping_color if is_overlaping() else placing_color
	
	for i: LineConnection in node_2d.get_children():
		for j: ConnectionLine in i.connected_lines:
			j.upate_line()


func place() -> void:
	is_placed = true
	add_to_group("Logic gates")
	modulate = Color.WHITE
	z_index = 10
	node_2d.show()
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	area_2d.mouse_entered.connect(buildzone._on_logic_gate_mouse_entered.bind(self))
	area_2d.mouse_exited.connect(buildzone._on_logic_gate_mouse_exited.bind(self))


func set_color(color: Color) -> void:
	if color == Color.BLACK:
		color = Colors.BLACK_OVERRIDE
	
	gate_color = color
	base.self_modulate = gate_color
	for i: LineConnection in node_2d.get_children():
		for j: ConnectionLine in i.connected_lines:
			j.update_color()


func set_logic_gate_data(data: LogicGateData) -> void:
	texture = data.texture


func pick_up() -> void:
	is_placed = false
	remove_from_group("Logic gates")
	z_index = 100
	node_2d.hide()
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	area_2d.mouse_entered.disconnect(buildzone._on_logic_gate_mouse_entered)
	area_2d.mouse_exited.disconnect(buildzone._on_logic_gate_mouse_exited)


func delete() -> void:
	for i: LineConnection in node_2d.get_children():
		var lines: Array[ConnectionLine] = i.connected_lines.duplicate()
		for j: ConnectionLine in lines:
			j.delete()
	queue_free()


func is_overlaping() -> bool:
	for i: Node2D in get_tree().get_nodes_in_group("Logic gates"):
		if i.position.is_equal_approx(position):
			return true
		elif (i.position + Vector2(128, 0)).is_equal_approx(position):
			return true
		elif (i.position - Vector2(128, 0)).is_equal_approx(position):
			return true
	return false


func is_overlaping_point(off_set: Vector2) -> bool:
	for i: Node2D in get_tree().get_nodes_in_group("Logic gates"):
		if i.position.is_equal_approx(position + off_set):
			return true
	return false
