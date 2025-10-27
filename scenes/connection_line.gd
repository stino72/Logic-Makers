class_name ConnectionLine
extends Line2D

var start_gate: LogicGate
var end_gate: LogicGate

func create_line(start: LineConnection, end: LineConnection) -> void:
	print("create_line")
	
	var start_pos: Vector2 = start.global_position
	var end_pos: Vector2 = end.global_position
	
	var flip: bool = roundf(end.dir.abs().x)
	
	print(end.dir)
	
	var center_pos: Vector2 = Vector2(start_pos.x, end_pos.y) if flip else Vector2(end_pos.x, start_pos.y)
	
	add_point(start.start_point.global_position)
	add_point(start_pos)
	add_point(center_pos)
	add_point(end_pos)
	add_point(end.start_point.global_position)
	
	print(points)
