extends Node

const DEBUG_ICON = preload("uid://boucn6xfouoo6")

@export var scale: float = 2
@export var padding: float = 25

@onready var camera: Camera2D = $"../Camera2D"

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("export image"):
		export_image()


func export_image() -> void:
	var is_preview: bool = Global.is_preview
	Global.set_preview(true)
	
	await get_tree().process_frame
	
	var rect: Rect2
	for i: Node in get_tree().get_nodes_in_group("size markers"):
		if i is SizeMarker:
			if not i.active:
				continue
			rect = rect.expand(i.global_position)
			#var icon: Node2D = DEBUG_ICON.instantiate()
			#icon.global_position = i.global_position
			#get_parent().add_child(icon)
	
	rect.position -= Vector2(padding, padding)
	rect.size += Vector2(padding, padding) * 2
	
	var root: Window = get_tree().root
	var screen_size: Vector2 = root.size
	root.size = rect.size * scale
	root.content_scale_factor = scale
	
	var cam_pos: Vector2 = camera.global_position
	var cam_zoom: Vector2 = camera.zoom
	camera.position_smoothing_enabled = false
	camera.global_position = rect.get_center()
	camera.zoom = Vector2.ONE
	
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://local save files/Screenshot.png")
	
	Global.set_preview(is_preview)
	
	root.size = screen_size
	root.content_scale_factor = 1
	
	camera.global_position = cam_pos
	camera.zoom = cam_zoom
	await get_tree().process_frame
	camera.position_smoothing_enabled = true
