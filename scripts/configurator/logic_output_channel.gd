class_name LogicOutputChannel
extends ConfigProperty

const DEFAULT = 0

@onready var option_button: OptionButton = $OptionButton

var logic_gate: LogicGate = null

func _ready() -> void:
	Global.preview_changed.connect(_on_preview_changed)
	if show_output_channel() and Global.is_preview:
		hide()


func _on_preview_changed(preview: bool) -> void:
	var config: Configurator = get_parent().get_parent()
	if not show_output_channel() and preview and not config.pinned:
		hide()
	else:
		show()


func show_output_channel() -> bool:
	for i: LineConnection in logic_gate.line_connections:
		for j: ConnectionLine in i.connected_lines:
			if j.start_point.owner != logic_gate:
				continue
			var gate: LogicGate = j.end_point.owner
			if gate.uses_logic_output_Channels:
				return true
	return false
