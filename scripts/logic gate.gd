class_name LogicGate
extends Sprite2D

const INPUT_UI = preload("uid://8rohxm4sqc41")
const VARIABLE_UI = preload("uid://bfdukp5p7n62o")
const DELAY_UI = preload("uid://c12x4w7qes2e5")
const ENUM_UI = preload("uid://dx28bdiv2anp1")
const TOGGLE_UI = preload("uid://bew55ip7a8yco")

@export var logic_gate_data: LogicGateData = null
@export var gate_color: Color = Colors.TRAILMAKERS_COLORS[8]

@export var placing_color: Color = Color(1, 1, 1, 0.5)
@export var overlapping_color: Color = Color(1, 0, 0, 0.5)

var is_placed: bool = false

var show_configurator: bool = false:
	set(i):
		show_configurator = i
		configurator.visible = i

@onready var node_2d: Node2D = $Node2D
@onready var area_2d: Area2D = $Area2D
@onready var base: Sprite2D = $base

@onready var configurator: Configurator = $configurator

func _ready() -> void:
	texture = logic_gate_data.texture
	modulate = placing_color
	z_index = 100
	node_2d.hide()
	
	setup_configure()
	
	configurator.hide()


func setup_configure() -> void:
	if logic_gate_data.input_count > 0:
		var input: InputUI = INPUT_UI.instantiate()
		configurator.container.add_child(input, true)
		input.input_negative.visible = true if logic_gate_data.input_count == 2 else false
	
	for i: VariableSettings in logic_gate_data.variables:
		var variable: VariableUI = VARIABLE_UI.instantiate()
		variable.variable_name = i.variable_name
		variable.default_value = i.default_value
		variable.min_value = i.min_value
		variable.max_value = i.max_value
		configurator.container.add_child(variable, true)
	
	if logic_gate_data.has_timing_settings:
		configurator.container.add_child(DELAY_UI.instantiate(), true)
	
	if logic_gate_data.mode_enum:
		var enum_ui: EnumUI = ENUM_UI.instantiate()
		enum_ui.enum_name = logic_gate_data.mode_enum.enum_name
		enum_ui.options = logic_gate_data.mode_enum.options
		enum_ui.default = logic_gate_data.mode_enum.default
		configurator.container.add_child(enum_ui, true)
	
	for i: ToggleSettings in logic_gate_data.toggles:
		var toggle: ToggleUI = TOGGLE_UI.instantiate()
		toggle.toggle_name = i.toggle_name
		toggle.toggle_default = i.toggle_default
		configurator.container.add_child(toggle, true)
	
	configurator.update_configurator()


func _process(_delta: float) -> void:
	if is_placed:
		return
	
	position = get_global_mouse_position().snappedf(128)
	
	modulate = overlapping_color if is_overlaping() else placing_color
	
	for i: LineConnection in node_2d.get_children():
		for j: ConnectionLine in i.connected_lines:
			j.upate_line()


func place() -> void:
	is_placed = true
	add_to_group("Logic gates")
	modulate = Color.WHITE
	z_index = 10
	node_2d.show()
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	area_2d.mouse_entered.connect(buildzone._on_logic_gate_mouse_entered.bind(self))
	area_2d.mouse_exited.connect(buildzone._on_logic_gate_mouse_exited.bind(self))


func set_color(color: Color) -> void:
	if color == Color.BLACK:
		color = Colors.BLACK_OVERRIDE
	
	gate_color = color
	base.self_modulate = gate_color
	for i: LineConnection in node_2d.get_children():
		for j: ConnectionLine in i.connected_lines:
			j.update_color()


func set_logic_gate_data(data: LogicGateData) -> void:
	logic_gate_data = data
	texture = logic_gate_data.texture
	
	for i: Node in configurator.container.get_children():
		i.queue_free()
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	setup_configure()


func pick_up() -> void:
	is_placed = false
	remove_from_group("Logic gates")
	z_index = 100
	node_2d.hide()
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	area_2d.mouse_entered.disconnect(buildzone._on_logic_gate_mouse_entered)
	area_2d.mouse_exited.disconnect(buildzone._on_logic_gate_mouse_exited)


func delete() -> void:
	for i: LineConnection in node_2d.get_children():
		var lines: Array[ConnectionLine] = i.connected_lines.duplicate()
		for j: ConnectionLine in lines:
			j.delete()
	queue_free()


func is_overlaping() -> bool:
	for i: Node2D in get_tree().get_nodes_in_group("Logic gates"):
		if i.position.is_equal_approx(position):
			return true
		elif (i.position + Vector2(128, 0)).is_equal_approx(position):
			return true
		elif (i.position - Vector2(128, 0)).is_equal_approx(position):
			return true
	return false


func is_overlaping_point(off_set: Vector2) -> bool:
	for i: Node2D in get_tree().get_nodes_in_group("Logic gates"):
		if i.position.is_equal_approx(position + off_set):
			return true
	return false


func _on_configurator_closed() -> void:
	show_configurator = false
