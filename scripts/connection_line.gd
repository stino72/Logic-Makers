class_name ConnectionLine
extends Line2D

var start_point: LineConnection
var end_point: LineConnection

@onready var arrow_head: Sprite2D = $"Arrow head"

func create_line(start: LineConnection, end: LineConnection) -> void:
	start_point = start
	end_point = end
	
	update_color() 
	
	start.connected_lines.append(self)
	end.connected_lines.append(self)
	
	start.set_marker()
	end.set_marker()
	
	upate_line()


func upate_line() -> void:
	clear_points()
	
	var start_pos: Vector2 = start_point.global_position
	var end_pos: Vector2 = end_point.global_position
	
	var flip: bool = roundf(end_point.dir.abs().x)
	
	match end_point.dir.round():
		Vector2.DOWN when start_pos.y > end_pos.y:
			flip = !flip
		Vector2.UP when start_pos.y < end_pos.y:
			flip = !flip
		Vector2.RIGHT when start_pos.x > end_pos.x:
			flip = !flip
		Vector2.LEFT when start_pos.x < end_pos.x:
			flip = !flip 
	
	var center_pos: Vector2 = Vector2(start_pos.x, end_pos.y) if flip else Vector2(end_pos.x, start_pos.y)
	
	add_point(start_point.start_point.global_position)
	add_point(start_pos)
	add_point(center_pos)
	add_point(end_pos + Vector2(0, 0.001))
	add_point(end_point.global_position.lerp(end_point.start_point.global_position, 0.3))
	
	arrow_head.global_position = end_pos
	arrow_head.look_at(end_point.start_point.global_position)


func update_color() -> void:
	self_modulate = start_point.owner.gate_color
	arrow_head.self_modulate = start_point.owner.gate_color


func delete() -> void:
	start_point.connected_lines.remove_at(start_point.connected_lines.find(self)) 
	end_point.connected_lines.remove_at(end_point.connected_lines.find(self))
	
	start_point.set_marker()
	end_point.set_marker()
	queue_free()
