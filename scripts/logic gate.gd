class_name LogicGate
extends Sprite2D

@export var logic_gate_data: LogicGateData = null

@export var placing_color: Color = Color(1, 1, 1, 0.5)
@export var overlapping_color: Color = Color(1, 0, 0, 0.5)

var is_placed: bool = false

var connected_lines: Array[Line2D]

@onready var node_2d: Node2D = $Node2D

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


func place() -> void:
	is_placed = true
	add_to_group("Logic gates")
	modulate = Color.WHITE
	z_index = 10
	node_2d.show()


func pick_up() -> void:
	is_placed = false
	remove_from_group("Logic gates")
	z_index = 100
	node_2d.hide()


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
