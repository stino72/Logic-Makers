class_name ConnectionLine
extends Line2D

var start_gate: LogicGate
var end_gate: LogicGate

func create_line(start: LogicGate, end: LogicGate, fliped: bool = false) -> void:
	print("create_line")
	
	var start_pos: Vector2 = start.position
	var end_pos: Vector2 = end.position
	
	var center_pos: Vector2 = Vector2(start_pos.y, end_pos.x) if fliped else Vector2(start_pos.x, end_pos.y)
	
	add_point(start_pos)
	add_point(center_pos)
	add_point(end_pos)
	
	print(points)
