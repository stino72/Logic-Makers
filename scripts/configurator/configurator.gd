extends Panel

@onready var container: VBoxContainer = $VBoxContainer

func _ready() -> void:
	var children: Array[Node] = container.get_children()
	for i: int in children.size():
		var configue_ui: Control = children[i]
		configue_ui.visibility_changed.connect(_on_configue_ui_visibility_changed)
	
	update_configurator()


func update_configurator() -> void:
	var children: Array[Node] = container.get_children()
	var ui_size: float = 0
	for i: int in children.size():
		var configue_ui: Control = children[i]
		if not configue_ui.visible:
			continue
		ui_size += configue_ui.size.y + container.get_theme_constant("separation")
	
	size.y = ui_size


func _on_configue_ui_visibility_changed() -> void:
	update_configurator()
