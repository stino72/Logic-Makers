extends Node

enum SAVE_ERROR {
	save_completed,
	placing_gate,
	save_failed,
	nothing_to_save,
}

enum LOAD_ERROR {
	load_completed,
	file_doesnt_exist,
	is_preview,
	gates_left,
	connections_left,
	parse_error,
	invalid_file,
	old_version,
}

const LOGIC_GATE = preload("uid://1ujpgs4h8pjl")
const CONNECTION_LINE = preload("uid://dh1d5j1srfr60")
const CURRECT_SAVE_VERSION = 2

const FILES = [
	"logic gates/Boolean/OR gate.tres",
	"logic gates/Boolean/AND gate.tres",
	"logic gates/Boolean/XOR gate.tres",
	"logic gates/Boolean/NOR gate.tres",
	"logic gates/Arithmetics/Add gate.tres",
	"logic gates/Arithmetics/Subtract gate.tres",
	"logic gates/Arithmetics/Multiply gate.tres",
	"logic gates/Arithmetics/Divide gate.tres",
	"logic gates/Arithmetics/Modulo gate.tres",
	"logic gates/Arithmetics/Power Constant gate.tres",
	"logic gates/Arithmetics/Power X gate.tres",
	"logic gates/Functions/Absolute gate.tres",
	"logic gates/Functions/Sign gate.tres",
	"logic gates/Functions/Cos gate.tres",
	"logic gates/Functions/Sin gate.tres",
	"logic gates/Functions/Tan gate.tres",
	"logic gates/Functions/Sqrt gate.tres",
	"logic gates/Functions/ArcCos gate.tres",
	"logic gates/Functions/ArcSin gate.tres",
	"logic gates/Functions/ArcTan gate.tres",
	"logic gates/Functions/Ceil gate.tres",
	"logic gates/Functions/Round gate.tres",
	"logic gates/Functions/Floor gate.tres",
	"logic gates/Aggregate/Sum gate.tres",
	"logic gates/Aggregate/Product gate.tres",
	"logic gates/Aggregate/Minimum gate.tres",
	"logic gates/Aggregate/Maximum gate.tres",
	"logic gates/Comparison/Less than gate.tres",
	"logic gates/Comparison/Greater than gate.tres",
	"logic gates/Comparison/Equals gate.tres",
	"logic gates/Comparison/Not Equals gate.tres",
	"logic gates/Comparison/Less Equals gate.tres",
	"logic gates/Comparison/Greater Equals gate.tres",
	"logic gates/Other/Accumulator.tres",
	"logic gates/Other/Number Display.tres",
	"logic gates/Other/Randomizer.tres",
	"logic gates/sensors/Distance sensor.tres",
	"logic gates/sensors/Speed Sensor.tres",
	"logic gates/sensors/Altitude Sensor.tres",
	"logic gates/sensors/Angle Sensor.tres",
	"logic gates/sensors/Compass Sensor.tres",
	"logic gates/sensors/Gravity Sensor.tres",
	"Generic/Input.tres",
	"Generic/Output.tres",
	"Generic/Note.tres",
	"Generic/Comment.tres",
	"logic gates/Other/hue panel.tres",
	"logic gates/mechanical/hinge.tres",
	"logic gates/mechanical/servo.tres",
	"logic gates/mechanical/piston.tres",
	"logic gates/Arithmetics/Divide C0 C1 gate.tres",
	"logic gates/Functions/ATAN2 gate.tres",
	"logic gates/Functions/Log2 gate.tres",
	"logic gates/Functions/Log10 gate.tres",
	"logic gates/Functions/LogE gate.tres",
	"logic gates/sensors/Latitude Sensor.tres",
	"logic gates/sensors/Longitude Sensor.tres",
	"logic gates/RC/Radio Receiver.tres",
	"logic gates/RC/Radio Sender.tres",
	"logic gates/sensors/Aiming Sensor.tres",
]

#region Save
func save_to_disk(file_path: String) -> SAVE_ERROR:
	if Global.current_gate:
		return SAVE_ERROR.placing_gate
	if not has_objects_to_save():
		print("nothing to save")
		return SAVE_ERROR.nothing_to_save

	var save_file: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)

	if save_file.store_line(generate_save_file()) == true:
		print("Save completed")
		return SAVE_ERROR.save_completed
	else:
		print("Save Error")
		return SAVE_ERROR.save_failed


func save_to_web(file_name: String) -> SAVE_ERROR:
	if not has_objects_to_save():
		print("nothing to save")
		return SAVE_ERROR.nothing_to_save

	var data: PackedByteArray = generate_save_file().to_utf8_buffer()
	JavaScriptBridge.download_buffer(data, file_name, "application/json")
	return SAVE_ERROR.save_completed


func has_objects_to_save() -> bool:
	return Global.buildzone.logic_gate_group.get_child_count() > 0


func generate_save_file() -> String:
	var data: Dictionary[String, Variant] = {
		"v" = CURRECT_SAVE_VERSION,
		"l" = [],
		"c" = [],
	}

	var gate_nodes: Array[Node] = get_tree().get_nodes_in_group("Logic gates")
	for i: Node in gate_nodes:
		if i is LogicGate:
			print("saving logic gates (", gate_nodes.find(i) + 1, "/",gate_nodes.size(), ")")
			data["l"].append(save_logic_gate(i))

	var line_nodes: Array[Node] = get_tree().get_nodes_in_group("Connection line")
	for i: Node in line_nodes:
		if i is ConnectionLine:
			print("saving connection lines (", line_nodes.find(i) + 1, "/",line_nodes.size(), ")")
			data["c"].append(save_connection_line(i))

	return JSON.stringify(data, "", false)


func save_logic_gate(gate: LogicGate) -> Dictionary[String, Variant]:
	return {
		"n" = gate.name,
		"x" = int(floorf(gate.position.x / 128)),
		"y" = int(floorf(gate.position.y / 128)),
		"c" = Colors.TRAILMAKERS_COLORS.find(gate.gate_color),
		"d" = FILES.find(gate.logic_gate_data.resource_path.replace("res://resources/logic block data/", "")),
		"r" = gate.rot,
		"o" = save_configurator(gate.configurator),
		"t" = gate.note_text.text,
	}


func save_configurator(configurator: Configurator) -> Dictionary[String, Variant]:
	var data: Dictionary[String, Variant] = {
		"x" = snappedf(configurator.position.x, 0.01),
		"y" = snappedf(configurator.position.y, 0.01),
		"s" = int(configurator.visible),
		"p" = []
	}

	var config_nodes: Array[Node] = configurator.container.get_children()
	for i: Node in config_nodes:
		if i is ConfigProperty:
			data["p"].append(save_property(i))

	return data


func save_property(property: ConfigProperty) -> Dictionary[String, Variant]:
	prints(property.name, property.config_type)
	var data: Dictionary[String, Variant] = {
		"t" = property.config_type,
	}

	if property is InputUI:
		var property_data: Dictionary[String, Variant] = {
			"p" = {
				"i" = property.input_positive.current_key,
				"t" = int(property.input_positive.toggle.button_pressed),
			},
			"n" = {
				"i" = property.input_negative.current_key,
				"t" = int(property.input_negative.toggle.button_pressed),
			},
		}
		data.merge(property_data)

	elif property is VariableUI:
		var property_data: Dictionary[String, Variant] = {
			"v" = property.line_edit.text.to_float(),
		}
		data.merge(property_data)

	elif property is DelayUI:
		var property_data: Dictionary[String, Variant] = {
			"d" = property.delay.line_edit.text.to_float(),
			"u" = property.duration.line_edit.text.to_float(),
			"p" = property.pause.line_edit.text.to_float(),
		}
		data.merge(property_data)

	elif property is EnumUI:
		var property_data: Dictionary[String, Variant] = {
			"s" = property.option_button.selected,
		}
		data.merge(property_data)

	elif property is LogicOutputChannel:
		var property_data: Dictionary[String, Variant] = {
			"s" = property.option_button.selected,
		}
		data.merge(property_data)

	elif property is ToggleUI:
		var property_data: Dictionary[String, Variant] = {
			"s" = int(property.check_button.button_pressed),
		}
		data.merge(property_data)

	return data


func save_connection_line(line: ConnectionLine) -> Dictionary[String, Variant]:
	return {
		"s" = Global.buildzone.logic_gate_group.get_path_to(line.start_point),
		"e" = Global.buildzone.logic_gate_group.get_path_to(line.end_point),
	}
#endregion


#region Load
func load_from_disk(path: String) -> LOAD_ERROR:
	if not FileAccess.file_exists(path):
		print("file: ", path, " doesn't exist")
		return LOAD_ERROR.file_doesnt_exist

	var save_file = FileAccess.open(path, FileAccess.READ)
	var file: String = save_file.get_as_text()

	return await load_file(file)


func load_file(save_file: String) -> LOAD_ERROR:
	if Global.is_preview:
		return LOAD_ERROR.is_preview

	Global.buildzone.clear()

	await get_tree().physics_frame
	await get_tree().physics_frame

	if Global.buildzone.logic_gate_group.get_child_count() != 0:
		printerr("Build zone is not cleared, there are gates left")
		return LOAD_ERROR.gates_left
	if Global.buildzone.connection_line_group.get_child_count() != 0:
		printerr("Build zone is not cleared, there are connections left")
		return LOAD_ERROR.connections_left

	var json: JSON = JSON.new()
	var parse_result = json.parse(save_file)
	if not parse_result == OK:
		printerr("JSON Parse Error: ", json.get_error_message())
		return LOAD_ERROR.parse_error

	if json.data is not Dictionary:
		printerr("Json file invalid")
		return LOAD_ERROR.parse_error

	var data: Dictionary = json.data as Dictionary

	if data.keys() != ["v", "l", "c"]:
		printerr("Json file invalid")
		return LOAD_ERROR.invalid_file

	for i: Dictionary in data["l"]:
		load_logic_gate(i, data["v"])

	for i: Dictionary in data["c"]:
		load_connection_line(i, data["v"])

	if data["v"] != CURRECT_SAVE_VERSION:
		return LOAD_ERROR.old_version

	return LOAD_ERROR.load_completed


func load_logic_gate(data: Dictionary, version: int) -> void:
	var new_gate: LogicGate = LOGIC_GATE.instantiate()
	new_gate.position = Vector2(data["x"] * 128, data["y"] * 128)
	new_gate.logic_gate_data = load("res://resources/logic block data/" + FILES[data["d"]])

	Global.buildzone.logic_gate_group.add_child(new_gate, true)
	new_gate.name = data["n"]
	new_gate.place()

	if new_gate.logic_gate_data.color_able:
		var color: int = data["c"]
		color = 53 if color == -1 else color
		new_gate.set_color(Colors.TRAILMAKERS_COLORS[color])

	if data.has("r"):
		new_gate.rotate_gate(data["r"])

	load_configuator_data(new_gate, data["o"], data["d"], version)

	new_gate.note_text.text = data["t"]


func load_configuator_data(gate: LogicGate, data: Dictionary, gate_id: int, version: int) -> void:
	var configurator: Configurator = gate.configurator
	configurator.position = Vector2(data["x"], data["y"])
	gate.show_configurator = bool(data["s"])
	configurator.update_line()

	var properties: Array = data["p"]
	if configurator.container.get_child_count() != properties.size() and version == CURRECT_SAVE_VERSION:
		printerr("data doesn't match amount required")
		return

	var config_properties: Array[Node] = configurator.container.get_children()

	#for i: int in properties.size():
		#if config_properties[i] is ConfigProperty:
			#load_property(config_properties[i], properties[i])

	var data_index: int = 0
	for i: Node in config_properties:
		if i is ConfigProperty:
			if properties.size() <= data_index:
				print("out of bounds, index: ", data_index)
				break

			if await load_property(i, properties[data_index]) == true:
				data_index += 1

	if version != CURRECT_SAVE_VERSION:
		load_corrections(gate, data, gate_id, version)


func load_property(property: ConfigProperty, data: Dictionary) -> bool:
	if property.config_type != data["t"]:
		printerr("data doesn't match type")
		return false

	if property is InputUI:
		await get_tree().process_frame
		property.input_positive.input_icon.hide()
		property.input_positive.mouse_input_icon.hide()
		property.input_positive.button.text = InputDisplay.NULL_KEY_STRING
		property.input_negative.input_icon.hide()
		property.input_negative.mouse_input_icon.hide()
		property.input_negative.button.text = InputDisplay.NULL_KEY_STRING

		var positive_data: Dictionary = data["p"]
		property.input_positive.set_icon(positive_data["i"])
		property.input_positive.toggle.button_pressed = bool(positive_data["t"])

		var negative_data: Dictionary = data["n"]
		property.input_negative.set_icon(negative_data["i"])
		property.input_negative.toggle.button_pressed = bool(negative_data["t"])

	elif property is VariableUI:
		property._on_line_edit_text_submitted(str(data["v"]))

	elif property is DelayUI:
		property.delay._on_line_edit_text_submitted(str(data["d"]))
		property.duration._on_line_edit_text_submitted(str(data["u"]))
		property.pause._on_line_edit_text_submitted(str(data["p"]))

	elif property is EnumUI:
		property.option_button.selected = data["s"]

	elif property is LogicOutputChannel:
		property.option_button.selected = data["s"]

	elif property is ToggleUI:
		property.check_button.button_pressed = bool(data["s"])

	return true


const HINGE_HOLD_PROPERTY_ID = 7
func load_corrections(gate: LogicGate, data: Dictionary, gate_id: int, _version: int) -> void:
	match FILES[gate_id]:
		"logic gates/mechanical/hinge.tres":
			if data["p"][HINGE_HOLD_PROPERTY_ID]["s"] == 1:
				gate.configurator.container.get_children()[HINGE_HOLD_PROPERTY_ID].option_button.selected = 2


func load_connection_line(data: Dictionary, _version: int) -> void:
	var line: ConnectionLine = CONNECTION_LINE.instantiate()
	Global.buildzone.connection_line_group.add_child(line, true)
	line.create_line(Global.buildzone.logic_gate_group.get_node(data["s"]), Global.buildzone.logic_gate_group.get_node(data["e"]))
	pass
#endregion


func json_compress(json: String) -> String:
	json = json.substr(1, json.length() - 3
)

	var regex := RegEx.new()
	regex.compile('"(.)":')
	json = regex.sub(json, "$1", true)

	json = json.replace(".0,", ",")

	regex.compile('},{(?=(?:[^"]*"[^"]*")*[^"]*$)')
	json = regex.sub(json, ";", true)

	json = json.replace("/g/t", "@")
	json = json.replace("/g/r", "~")
	json = json.replace("/g/b", "$")
	json = json.replace("/g/l", "`")

	regex.compile(',([a-z])(?=(?:[^"]*"[^"]*")*[^"]*$)')

	var out: String = ""
	var last: int = 0
	for f in regex.search_all(json):
		out += json.substr(last, f.get_start() - last)
		out += f.get_string(1).to_upper()
		last = f.get_end()

	return out + json.substr(last)


func json_decompress(json: String) -> String:
	var regex := RegEx.new()
	regex.compile('([A-Z])(?=(?:[^"]*"[^"]*")*[^"]*$)')

	var out: String = ""
	var last: int = 0
	for f in regex.search_all(json):
		out += json.substr(last, f.get_start() - last)
		out += "," + f.get_string(1).to_lower()
		last = f.get_end()

	json = out + json.substr(last)

	json = json.replace("`", "/g/l")
	json = json.replace("$", "/g/b")
	json = json.replace("~", "/g/r")
	json = json.replace("@", "/g/t")

	regex.compile(';(?=(?:[^"]*"[^"]*")*[^"]*$)')
	json = regex.sub(json, "},{", true)

	regex.compile('([a-z])(?=(?:[^"]*"[^"]*")*[^"]*$)')
	json = regex.sub(json, '"$1":', true)

	return "{" + json + "]}"
