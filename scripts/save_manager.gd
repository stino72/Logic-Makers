class_name SaveManager
extends Node

const LOGIC_GATE = preload("uid://1ujpgs4h8pjl")
const CONNECTION_LINE = preload("uid://dh1d5j1srfr60")

@onready var build_zone: BuildZone = $".."

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("save"):
		if build_zone.current_gate:
			return
		save()
	elif Input.is_action_just_pressed("load"):
		load_file("res://local save files/test_logic_save_file.json")

#region Save
func save() -> void:
	var save_file: FileAccess = FileAccess.open("res://local save files/test_logic_save_file.json", FileAccess.WRITE)
	
	var data: Dictionary[String, Array] = {
		"logic_gates" = [],
		"connection_lines" = [],
	}
	
	var gate_nodes: Array[Node] = get_tree().get_nodes_in_group("Logic gates")
	for i: Node in gate_nodes:
		if i is LogicGate:
			print("saving logic gates (", gate_nodes.find(i) + 1, "/",gate_nodes.size(), ")")
			data["logic_gates"].append(save_logic_gate(i))
	
	var line_nodes: Array[Node] = get_tree().get_nodes_in_group("Connection line")
	for i: Node in line_nodes:
		if i is ConnectionLine:
			print("saving connection lines (", line_nodes.find(i) + 1, "/",line_nodes.size(), ")")
			data["connection_lines"].append(save_connection_line(i))
	
	if save_file.store_line(JSON.stringify(data, "\t", false)) == true:
		print("Save completed")
	else:
		print("Save Error")


func save_logic_gate(gate: LogicGate) -> Dictionary[String, Variant]:
	return {
		"name" = gate.name,
		"pos_x" = gate.position.x / 128,
		"pos_y" = gate.position.y / 128,
		"color" = Colors.TRAILMAKERS_COLORS.find(gate.gate_color),
		"data" = gate.logic_gate_data.resource_path,
		"configurator" = save_configurator(gate.configurator),
	}


func save_configurator(configurator: Configurator) -> Dictionary[String, Variant]:
	var data: Dictionary[String, Variant] = {
		"pos_x" = snappedf(configurator.position.x, 0.01),
		"pos_y" = snappedf(configurator.position.y, 0.01),
		"shown" = configurator.visible,
		"properties" = []
	}
	
	var config_nodes: Array[Node] = configurator.container.get_children()
	for i: Node in config_nodes:
		if i is ConfigProperty:
			data["properties"].append(save_property(i))
	
	return data


func save_property(property: ConfigProperty) -> Dictionary[String, Variant]:
	var data: Dictionary[String, Variant] = {
		"type" = property.config_type,
	}
	
	if property is InputUI:
		var property_data: Dictionary[String, Variant] = {
			"positive" = {
				"input" = property.input_positive.current_key,
				"toggle" = property.input_positive.toggle.button_pressed,
			},
			"negative" = {
				"input" = property.input_negative.current_key,
				"toggle" = property.input_negative.toggle.button_pressed,
			},
		}
		data.merge(property_data)
		
	elif property is VariableUI:
		var property_data: Dictionary[String, Variant] = {
			"value" = property.line_edit.text,
		}
		data.merge(property_data)
		
	elif property is DelayUI:
		var property_data: Dictionary[String, Variant] = {
			"delay" = property.delay.line_edit.text,
			"duration" = property.duration.line_edit.text,
			"pause" = property.pause.line_edit.text,
		}
		data.merge(property_data)
		
	elif property is EnumUI:
		var property_data: Dictionary[String, Variant] = {
			"selected" = property.option_button.selected,
		}
		data.merge(property_data)
		
	elif property is ToggleUI:
		var property_data: Dictionary[String, Variant] = {
			"toggled" = property.check_button.button_pressed,
		}
		data.merge(property_data)
		
	return data


func save_connection_line(line: ConnectionLine) -> Dictionary[String, Variant]:
	return {
		"start" = build_zone.logic_gate_group.get_path_to(line.start_point),
		"end" = build_zone.logic_gate_group.get_path_to(line.end_point),
	}
#endregion


func load_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		print("file: ", path, " doesn't exist")
		return
	
	build_zone.clear()
	
	var save_file = FileAccess.open(path, FileAccess.READ)
	var file: String = save_file.get_as_text()
	var json: JSON = JSON.new()
	
	var parse_result = json.parse(file)
	if not parse_result == OK:
		print("JSON Parse Error: ", json.get_error_message(), " in ", path, " at line ", json.get_error_line())
		return
	
	for i: Dictionary in json.data["logic_gates"]:
		load_logic_gate(i)
	
	for i: Dictionary in json.data["connection_lines"]:
		load_connection_line(i)


func load_logic_gate(data: Dictionary) -> void:
	var new_gate: LogicGate = LOGIC_GATE.instantiate()
	new_gate.position = Vector2(data["pos_x"] * 128, data["pos_y"] * 128)
	new_gate.logic_gate_data = load(str(data["data"]))
	
	build_zone.logic_gate_group.add_child(new_gate, true)
	new_gate.name = data["name"]
	new_gate.place()
	
	var color: int = data["color"]
	color = 53 if color == -1 else color
	new_gate.set_color(Colors.TRAILMAKERS_COLORS[color])
	
	load_configuator_data(new_gate, data["configurator"])


func load_configuator_data(gate: LogicGate, data: Dictionary) -> void:
	var configurator: Configurator = gate.configurator
	configurator.position = Vector2(data["pos_x"], data["pos_y"])
	configurator.visible = data["shown"]
	configurator.update_line()
	
	var properties: Array = data["properties"]
	if configurator.container.get_child_count() != properties.size():
		printerr("data doesn't match amount required")
		return
	
	var config_properties: Array[Node] = configurator.container.get_children()
	
	for i: int in properties.size():
		if config_properties[i] is ConfigProperty:
			load_property(config_properties[i], properties[i])


func load_property(property: ConfigProperty, data: Dictionary) -> void:
	if property.config_type != data["type"]:
		printerr("data doesn't match type")
		return
	
	if property is InputUI:
		var positive_data: Dictionary = data["positive"]
		property.input_positive.set_icon(positive_data["input"])
		property.input_positive.toggle.button_pressed = positive_data["toggle"]
		
		var negative_data: Dictionary = data["negative"]
		property.input_negative.set_icon(negative_data["input"])
		property.input_negative.toggle.button_pressed = negative_data["toggle"]
		
	elif property is VariableUI:
		property._on_line_edit_text_submitted(data["value"])
		
	elif property is DelayUI:
		property.delay._on_line_edit_text_submitted(data["delay"])
		property.duration._on_line_edit_text_submitted(data["duration"])
		property.pause._on_line_edit_text_submitted(data["pause"])
		
	elif property is EnumUI:
		property.option_button.selected = data["selected"]
		
	elif property is ToggleUI:
		property.check_button.button_pressed = data["toggled"]


func load_connection_line(data: Dictionary) -> void:
	var line: ConnectionLine = CONNECTION_LINE.instantiate()
	build_zone.connection_line_group.add_child(line, true)
	line.create_line(build_zone.logic_gate_group.get_node(data["start"]), build_zone.logic_gate_group.get_node(data["end"]))
	pass
