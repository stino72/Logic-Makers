class_name SaveManager
extends Node

enum SAVE_ERROR {
	save_completed,
	placing_gate,
	save_failed,
	nothing_to_save,
}

const LOGIC_GATE = preload("uid://1ujpgs4h8pjl")
const CONNECTION_LINE = preload("uid://dh1d5j1srfr60")

const UIDS = [
	"uid://whj06o8sp1ef",
	"uid://bcc3a8d7jnpl4",
	"uid://08b67gqc6kqj",
	"uid://cli7wn3vruidi",
	"uid://c1thnhyag7l3e",
	"uid://dcnwlimb64srs",
	"uid://di06ac5653tky",
	"uid://b43fge4p28600",
	"uid://cx3broq52cr3n",
	"uid://ybto1ynv6dyf",
	"uid://54pemat5oh0b",
	"uid://b11pecdcmbaeg",
	"uid://ddavv2gbrkdvx",
	"uid://cigtwijdu72j6",
	"uid://ccalfd6mpcrny",
	"uid://uqs3gocnaf73",
	"uid://cpnqloynwevr2",
	"uid://cb5kx8rxst0w1",
	"uid://bfxo7kxyjffca",
	"uid://tg1orjddsokk",
	"uid://dajpe8hbq3imb",
	"uid://ceev6bauifn10",
	"uid://bmebpw5u5ou5x",
	"uid://c3vyslir1txna",
	"uid://dubf03ukmo4ts",
	"uid://brchtujdmm238",
	"uid://ct0ai1r2yol2e",
	"uid://dp6nk3nklxjlp",
	"uid://xf7xll3bq781",
	"uid://rkn8uxe11r8s",
	"uid://ccbya8jm7m1l4",
	"uid://qojlxyu35jxn",
	"uid://d3kp318i4jl3l",
	"uid://dne58hq70pyfk",
	"uid://bj20qj2e4tvjp",
	"uid://b5ct5m4ipyrbf",
	"uid://ctg4v4sm8f2kr",
	"uid://cjgjqahvfkwb3",
	"uid://e206rnr8ce3t",
	"uid://dyqyx835a7jw2",
	"uid://bvsccp8reyjtu",
	"uid://cmetqfike2jgs",
	"uid://whj06o8sp1ef",
	"uid://bcc3a8d7jnpl4",
	"uid://08b67gqc6kqj",
	"uid://cli7wn3vruidi",
	"uid://c1thnhyag7l3e",
	"uid://dcnwlimb64srs",
	"uid://di06ac5653tky",
	"uid://b43fge4p28600",
	"uid://cx3broq52cr3n",
	"uid://ybto1ynv6dyf",
	"uid://54pemat5oh0b",
	"uid://b11pecdcmbaeg",
	"uid://ddavv2gbrkdvx",
	"uid://cigtwijdu72j6",
	"uid://ccalfd6mpcrny",
	"uid://uqs3gocnaf73",
	"uid://cpnqloynwevr2",
	"uid://cb5kx8rxst0w1",
	"uid://bfxo7kxyjffca",
	"uid://tg1orjddsokk",
	"uid://dajpe8hbq3imb",
	"uid://ceev6bauifn10",
	"uid://bmebpw5u5ou5x",
	"uid://c3vyslir1txna",
	"uid://dubf03ukmo4ts",
	"uid://brchtujdmm238",
	"uid://ct0ai1r2yol2e",
	"uid://dp6nk3nklxjlp",
	"uid://xf7xll3bq781",
	"uid://rkn8uxe11r8s",
	"uid://ccbya8jm7m1l4",
	"uid://qojlxyu35jxn",
	"uid://d3kp318i4jl3l",
	"uid://dne58hq70pyfk",
	"uid://bj20qj2e4tvjp",
	"uid://b5ct5m4ipyrbf",
	"uid://ctg4v4sm8f2kr",
	"uid://cjgjqahvfkwb3",
	"uid://e206rnr8ce3t",
	"uid://dyqyx835a7jw2",
	"uid://bvsccp8reyjtu",
	"uid://cmetqfike2jgs",
	"uid://dqain7d7711fw",
	"uid://dr55lla3iaf5m",
	"uid://bydo412jgdddr",
	"uid://n16b767hgwxs",
]

@onready var build_zone: BuildZone = $".."

#region Save
func save_to_disk(file_path: String) -> SAVE_ERROR:
	if build_zone.current_gate:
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
	return true if build_zone.logic_gate_group.get_child_count() > 0 else false


func generate_save_file() -> String:
	var data: Dictionary[String, Variant] = {
		"v" = 1,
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
		"x" = gate.position.x / 128,
		"y" = gate.position.y / 128,
		"c" = Colors.TRAILMAKERS_COLORS.find(gate.gate_color),
		"d" = UIDS.find(ResourceUID.path_to_uid(gate.logic_gate_data.resource_path)),
		"o" = save_configurator(gate.configurator),
		"t" = gate.note_text.text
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
		
	elif property is ToggleUI:
		var property_data: Dictionary[String, Variant] = {
			"s" = int(property.check_button.button_pressed),
		}
		data.merge(property_data)
		
	return data


func save_connection_line(line: ConnectionLine) -> Dictionary[String, Variant]:
	return {
		"s" = build_zone.logic_gate_group.get_path_to(line.start_point),
		"e" = build_zone.logic_gate_group.get_path_to(line.end_point),
	}
#endregion


#region Load
func load_from_disk(path: String) -> void:
	if not FileAccess.file_exists(path):
		print("file: ", path, " doesn't exist")
		return
	
	var save_file = FileAccess.open(path, FileAccess.READ)
	var file: String = save_file.get_as_text()
	
	load_file(file)


func load_file(save_file: String) -> void:
	if Global.is_preview:
		return
	
	build_zone.clear()
	
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	if build_zone.logic_gate_group.get_child_count() != 0:
		printerr("Build zone is not cleared, there are gates left")
	if build_zone.connection_line_group.get_child_count() != 0:
		printerr("Build zone is not cleared, there are connections left")
	
	var json: JSON = JSON.new()
	var parse_result = json.parse(save_file)
	if not parse_result == OK:
		printerr("JSON Parse Error: ", json.get_error_message())
		return
	
	for i: Dictionary in json.data["l"]:
		load_logic_gate(i)
	
	for i: Dictionary in json.data["c"]:
		load_connection_line(i)


func load_logic_gate(data: Dictionary) -> void:
	var new_gate: LogicGate = LOGIC_GATE.instantiate()
	new_gate.position = Vector2(data["x"] * 128, data["y"] * 128)
	new_gate.logic_gate_data = load(UIDS[data["d"]])
	
	build_zone.logic_gate_group.add_child(new_gate, true)
	new_gate.name = data["n"]
	new_gate.place()
	
	if new_gate.logic_gate_data.color_able:
		var color: int = data["c"]
		color = 53 if color == -1 else color
		new_gate.set_color(Colors.TRAILMAKERS_COLORS[color])
	
	load_configuator_data(new_gate, data["o"])
	
	new_gate.note_text.text = data["t"]


func load_configuator_data(gate: LogicGate, data: Dictionary) -> void:
	var configurator: Configurator = gate.configurator
	configurator.position = Vector2(data["x"], data["y"])
	gate.show_configurator = bool(data["s"])
	configurator.update_line()
	
	var properties: Array = data["p"]
	if configurator.container.get_child_count() != properties.size():
		printerr("data doesn't match amount required")
		return
	
	var config_properties: Array[Node] = configurator.container.get_children()
	
	for i: int in properties.size():
		if config_properties[i] is ConfigProperty:
			load_property(config_properties[i], properties[i])


func load_property(property: ConfigProperty, data: Dictionary) -> void:
	if property.config_type != data["t"]:
		printerr("data doesn't match type")
		return
	
	if property is InputUI:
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
		
	elif property is ToggleUI:
		property.check_button.button_pressed = bool(data["s"])


func load_connection_line(data: Dictionary) -> void:
	var line: ConnectionLine = CONNECTION_LINE.instantiate()
	build_zone.connection_line_group.add_child(line, true)
	line.create_line(build_zone.logic_gate_group.get_node(data["s"]), build_zone.logic_gate_group.get_node(data["e"]))
	pass
#endregion
