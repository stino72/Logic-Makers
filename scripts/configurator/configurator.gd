class_name Configurator
extends TextureRect

signal closed

var mouse_overlapping_bar: bool = false

var dragging: bool = false

var drag_pos: Vector2

@onready var container: VBoxContainer = $VBoxContainer

func _ready() -> void:
	var children: Array[Node] = container.get_children()
	for i: int in children.size():
		var configue_ui: Control = children[i]
		configue_ui.visibility_changed.connect(_on_configue_ui_visibility_changed)
	
	update_configurator()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("place") and mouse_overlapping_bar:
		dragging = true
		drag_pos = get_local_mouse_position()
	
	if Input.is_action_just_released("place"):
		dragging = false
	
	if dragging:
		position = get_parent().get_local_mouse_position() - drag_pos


func update_configurator() -> void:
	var children: Array[Node] = container.get_children()
	var ui_size: float = 0
	for i: int in children.size():
		var configue_ui: Control = children[i]
		if not configue_ui.visible:
			continue
		ui_size += configue_ui.size.y + container.get_theme_constant("separation")
	
	size.y = ui_size + 12


func _on_configue_ui_visibility_changed() -> void:
	update_configurator()


func _on_bar_mouse_entered() -> void:
	mouse_overlapping_bar = true


func _on_bar_mouse_exited() -> void:
	mouse_overlapping_bar = false


func _on_close_button_pressed() -> void:
	closed.emit()
	hide()
