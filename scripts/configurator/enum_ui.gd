class_name EnumUI
extends ConfigProperty

var enum_name: String = "enum"
var options: Array[String] = ["empty", "option 2", "option 3"]
var default: int = 0
var pinned: bool

@onready var option_button: OptionButton = $OptionButton
@onready var label: Label = $Label

func _ready() -> void:
	label.text = enum_name
	
	for i: String in options:
		option_button.add_item(i)
	
	option_button.selected = default
	
	Global.preview_changed.connect(_on_preview_changed)
	if option_button.selected == default and not pinned and Global.is_preview:
		hide()


func _on_preview_changed(preview: bool) -> void:
	var config: Configurator = get_parent().get_parent()
	if option_button.selected == default and not pinned and preview and not config.pinned:
		hide()
	else:
		show()
