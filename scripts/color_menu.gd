extends PopupMenu

@onready var block_edit_menu: BlockEditMenu = $".."

@onready var color_button_container: GridContainer = $"Color button Container"

func _ready() -> void:
	var buttons: Array[Node] = color_button_container.get_children()
	for i: int in buttons.size():
		var button: Button = buttons[i]
		var panel: Panel = button.get_child(0)
		var style_box: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
		style_box.bg_color = Colors.TRAILMAKERS_COLORS[i]
		panel.remove_theme_stylebox_override("panel")
		panel.add_theme_stylebox_override("panel", style_box)
		
		button.pressed.connect(_on_button_pressed.bind(i))
		
		button.mouse_entered.connect(_on_button_mouse_entered.bind(button))
		button.mouse_exited.connect(_on_button_mouse_exited.bind(button))


func _on_button_pressed(id: int) -> void:
	block_edit_menu.editing_gate.set_color(Colors.TRAILMAKERS_COLORS[id])
	block_edit_menu.hide()


func set_border_width(button: Button, width: int) -> void:
	var panel: Panel = button.get_child(0)
	var style_box: StyleBoxFlat = panel.get_theme_stylebox("panel")
	style_box.border_width_top = width
	style_box.border_width_bottom = width
	style_box.border_width_left = width
	style_box.border_width_right = width


func _on_button_mouse_entered(button: Button) -> void:
	set_border_width(button, 4)


func _on_button_mouse_exited(button: Button) -> void:
	set_border_width(button, 1)
