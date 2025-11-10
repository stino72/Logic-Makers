extends Button

@onready var button_icon: TextureRect = $icon

@onready var menu: NinePatchRect = $menu

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	menu.hide()


func _on_close_button_pressed() -> void:
	button_pressed = false


func _on_toggled(toggled_on: bool) -> void:
	menu.visible = toggled_on
	var mat: ShaderMaterial = button_icon.material
	mat.set_shader_parameter("modulate", toggled_on)
