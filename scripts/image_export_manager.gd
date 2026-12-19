class_name ImageExportManager
extends Node

const IMAGE_SCALE = 2

const DEBUG_ICON = preload("uid://boucn6xfouoo6")

@export var padding: float = 25

@onready var camera: Camera2D = $"../Camera2D"
@onready var ui: CanvasLayer = $"../ui"

@onready var build_zone: BuildZone = $".."

func export_image_web(file_name: String) -> void:
	var image: Image = await get_image()

	if image == null:
		return

	var data: PackedByteArray = image.save_png_to_buffer()
	JavaScriptBridge.download_buffer(data, file_name, "image/png")


func export_image_app(path: String) -> void:
	var image: Image = await get_image()

	if image == null:
		return

	image.save_png(path)


func get_image() -> Image:
	if not SaveManager.has_objects_to_save():
		return null

	var is_preview: bool = Global.is_preview
	Global.set_preview(true)

	ui.hide()

	await get_tree().process_frame
	await get_tree().process_frame

	var rect: Rect2 = Rect2(build_zone.logic_gate_group.get_child(0).global_position, Vector2.ZERO)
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
	root.size = rect.size * IMAGE_SCALE
	root.content_scale_factor = IMAGE_SCALE

	var cam_pos: Vector2 = camera.global_position
	var cam_zoom: Vector2 = camera.zoom
	camera.position_smoothing_enabled = false
	camera.global_position = rect.get_center()
	camera.zoom = Vector2.ONE

	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()

	Global.set_preview(is_preview)

	ui.show()

	root.size = screen_size
	root.content_scale_factor = 1

	camera.global_position = cam_pos
	camera.zoom = cam_zoom
	await get_tree().process_frame
	camera.position_smoothing_enabled = true

	return image
