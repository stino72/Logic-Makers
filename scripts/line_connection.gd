class_name LineConnection
extends Sprite2D

enum CONNECTION_MODE {
	input_and_output,
	only_input,
	only_output,
}

var connection_mode: CONNECTION_MODE = CONNECTION_MODE.input_and_output

var dir: Vector2

var disabled: bool = false

var connected_lines: Array[ConnectionLine]

@onready var start_point: Marker2D = $"start point"
@onready var line_connection_area: Area2D = $"line connection area"

@onready var arrow_2: Sprite2D = $arrow2

@onready var marker: SizeMarker = $marker

func _ready() -> void:
	update_direction()
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	line_connection_area.mouse_entered.connect(buildzone._on_line_connection_mouse_entered.bind(self))
	line_connection_area.mouse_exited.connect(buildzone._on_line_connection_mouse_exited.bind(self))
	
	Global.preview_changed.connect(_on_preview_changed)
	if Global.is_preview:
		hide()


func set_marker() -> void:
	marker.active = true if connected_lines.size() > 0 else false


func update_direction() -> void:
	dir = global_position.direction_to(start_point.global_position)


func update_lines() -> void:
	for i: ConnectionLine in connected_lines:
		i.upate_line()
	
	set_marker()


func delete_lines() -> void:
	var lines: Array[ConnectionLine] = connected_lines.duplicate()
	for i: ConnectionLine in lines:
		i.delete()
	
	set_marker()


func set_connection_icon() -> void:
	match connection_mode:
		CONNECTION_MODE.input_and_output:
			arrow_2.show()
			offset.y = -6
		CONNECTION_MODE.only_input:
			arrow_2.hide()
			flip_v = true
			offset.y = -4
		CONNECTION_MODE.only_output:
			arrow_2.hide()
			flip_v = false
			offset.y = 4


func _on_preview_changed(preview: bool) -> void:
	if disabled:
		return
	visible = !preview
