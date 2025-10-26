extends Sprite2D

var dir: Vector2

@onready var start_point: Marker2D = $"start point"

func _ready() -> void:
	dir = global_position.direction_to(start_point.global_position)


func _on_area_2d_mouse_entered() -> void:
	print("entered ", name)


func _on_area_2d_mouse_exited() -> void:
	print("exited ", name)
