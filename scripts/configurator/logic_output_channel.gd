class_name LogicOutputChannel
extends ConfigProperty

const DEFAULT = 0

@onready var option_button: OptionButton = $OptionButton

func _ready() -> void:
	Global.preview_changed.connect(_on_preview_changed)
	if option_button.selected == DEFAULT and Global.is_preview:
		hide()


func _on_preview_changed(preview: bool) -> void:
	var config: Configurator = get_parent().get_parent()
	if option_button.selected == DEFAULT and preview and not config.pinned:
		hide()
	else:
		show()
