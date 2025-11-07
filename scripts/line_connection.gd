class_name LineConnection
extends Sprite2D

var dir: Vector2

var connected_lines: Array[ConnectionLine]

@onready var start_point: Marker2D = $"start point"
@onready var line_connection_area: Area2D = $"line connection area"

func _ready() -> void:
	dir = global_position.direction_to(start_point.global_position)
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	line_connection_area.mouse_entered.connect(buildzone._on_line_connection_mouse_entered.bind(self))
	line_connection_area.mouse_exited.connect(buildzone._on_line_connection_mouse_exited.bind(self))
	
	Global.preview_changed.connect(_on_preview_changed)
	if Global.is_preview:
		hide()

func _on_preview_changed(preview: bool) -> void:
	visible = !preview
