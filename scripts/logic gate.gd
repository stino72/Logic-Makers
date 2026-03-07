class_name LogicGate
extends Sprite2D

const POWER_ICON = preload("uid://ydwi72obyabx")

const INPUT_UI = preload("uid://8rohxm4sqc41")
const VARIABLE_UI = preload("uid://bfdukp5p7n62o")
const DELAY_UI = preload("uid://c12x4w7qes2e5")
const ENUM_UI = preload("uid://dx28bdiv2anp1")
const LOGIC_OUTPUT_CHANNEL = preload("uid://cle4uvk52rcku")
const TOGGLE_UI = preload("uid://bew55ip7a8yco")

const LINE_CONNECTER_POS_1X1 = [
	Vector2.INF,
	Vector2.INF,
	Vector2(-64, -96),
	Vector2.INF,
	Vector2.INF,
	Vector2(-64, 96),
	Vector2(-160, 0),
	Vector2.INF,
	Vector2.INF,
	Vector2(32, 0),
	Vector2.INF,
	Vector2.INF,
]

const LINE_CONNECTER_POS_1X2 = [
	Vector2(0, -96),
	Vector2(64, -96),
	Vector2(-64, -96),
	Vector2(0, 96),
	Vector2(64, 96),
	Vector2(-64, 96),
	Vector2(-160, 0),
	Vector2.INF,
	Vector2.INF,
	Vector2(160, 0),
	Vector2.INF,
	Vector2.INF,
]

const LINE_CONNECTER_POS_2X2 = [
	Vector2(0, -224),
	Vector2(64, -224),
	Vector2(-64, -224),
	Vector2(0, 96),
	Vector2(64, 96),
	Vector2(-64, 96),
	Vector2(-160, 0),
	Vector2(-160, -64),
	Vector2(-160, -128),
	Vector2(160, 0),
	Vector2(160, -64),
	Vector2(160, -128),
]

const SIZE_MARKERS_POS_1X1 = [
	Vector2(-128, 64),
	Vector2(0, 64),
	Vector2(-128, -64),
	Vector2(0, -64),
]
 
const SIZE_MARKERS_POS_1X2 = [
	Vector2(-128, 64),
	Vector2(128, 64),
	Vector2(-128, -64),
	Vector2(128, -64),
]

const SIZE_MARKERS_POS_2X2 = [
	Vector2(-128, 64),
	Vector2(128, 64),
	Vector2(-128, -192),
	Vector2(128, -192),
]

enum LOGIC_BLOCK_SIZES {
	SIZE_1X1,
	SIZE_1X2,
	SIZE_2X2,
}

@export var logic_gate_data: LogicGateData = null
@export var gate_color: Color = Colors.TRAILMAKERS_COLORS[8]

@export var placing_color: Color = Color(1, 1, 1, 0.5)
@export var overlapping_color: Color = Color(1, 0, 0, 0.5)

var uses_logic_output_Channels: bool = false

var mouse_off_set: Vector2 = Vector2.ZERO
var mouse_off_set_rotation: Vector2 = Vector2.ZERO

var is_placed: bool = false

var show_configurator: bool = false:
	set(i):
		show_configurator = i
		configurator.visible = i

var line_connections: Array[LineConnection]

var has_configurator: bool = true
var color_able: bool = true
var can_rotate: bool = false

var rot: int = 0

@onready var line_group: Node2D = %g
@onready var size_markers_group: Node2D = $"size markers group"
@onready var area_2d: Area2D = $Area2D
@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D

@onready var base: Sprite2D = $base

@onready var configurator: Configurator = $"configurator anchor/configurator"
@onready var configurator_anchor: Node2D = $"configurator anchor"

@onready var note_panel: Panel = $"note panel"
@onready var note_name: RichTextLabel = $"note panel/Panel2/note name"
@onready var note_text: TextEdit = $"note panel/note text"

func _ready() -> void:
	collision_shape.shape = collision_shape.shape.duplicate()
	
	for i: Node in line_group.get_children():
		if i is LineConnection:
			line_connections.append(i)
	
	set_logic_gate_data(logic_gate_data)
	
	configurator.hide()


func set_logic_gate_data(data: LogicGateData) -> void:
	note_text.text = ""
	
	logic_gate_data = data
	texture = data.texture
	base.texture = data.base
	
	has_configurator = data.configurator
	
	if not has_configurator:
		show_configurator = false
	
	color_able = data.color_able
	
	if not color_able:
		set_color(data.color_override) 
	else:
		if not Colors.TRAILMAKERS_COLORS.has(gate_color) and gate_color != Colors.BLACK_OVERRIDE:
			set_color(Color.WHITE)
	
	can_rotate = data.can_rotate
	
	note_panel.visible = data.Note
	note_name.text = "[b]" + data.header
	
	uses_logic_output_Channels = data.uses_logic_output_channels
	
	set_size(data.size)
	
	set_connection_mode(data.connection_mode)
	
	for i: Node in configurator.container.get_children():
		i.hide()
		i.queue_free()
	
	setup_configure()
	
	await get_tree().process_frame
	if not can_rotate:
		rotate_gate(0)


func set_connection_mode(connection_mode: LineConnection.CONNECTION_MODE) -> void:
	for i: LineConnection in line_group.get_children():
		i.connection_mode = connection_mode
		i.set_connection_icon()


func setup_configure() -> void:
	if logic_gate_data.input_count > 0:
		var input: InputUI = INPUT_UI.instantiate()
		configurator.container.add_child(input, true)
		if logic_gate_data.input_count != 2:
			input.input_negative.hide()
			input.input_positive.set_input_icon(POWER_ICON, "Power")
		input.input_positive.default_keybind = logic_gate_data.default_input_positive
		input.input_negative.default_keybind = logic_gate_data.default_input_negative
		input.update_icons()
	
	for i: VariableSettings in logic_gate_data.variables: 
		var variable: VariableUI = VARIABLE_UI.instantiate()
		variable.variable_name = i.variable_name
		variable.default_value = i.default_value
		variable.min_value = i.min_value
		variable.max_value = i.max_value
		variable.is_int = i.is_int
		configurator.container.add_child(variable, true)
	
	if logic_gate_data.has_timing_settings:
		configurator.container.add_child(DELAY_UI.instantiate(), true)
	
	for i: EnumSettings in logic_gate_data.enums:
		var enum_ui: EnumUI = ENUM_UI.instantiate()
		enum_ui.enum_name = i.enum_name
		enum_ui.options = i.options
		enum_ui.default = i.default
		enum_ui.pinned = i.pinned
		configurator.container.add_child(enum_ui, true)
	
	if logic_gate_data.has_output_channels:
		var logic_output_channel: LogicOutputChannel = LOGIC_OUTPUT_CHANNEL.instantiate()
		logic_output_channel.logic_gate = self
		configurator.container.add_child(logic_output_channel, true)
	
	for i: ToggleSettings in logic_gate_data.toggles:
		var toggle: ToggleUI = TOGGLE_UI.instantiate()
		toggle.toggle_name = i.toggle_name
		toggle.toggle_default = i.toggle_default
		configurator.container.add_child(toggle, true)
	
	configurator.update_configurator()


func _process(_delta: float) -> void:
	if is_placed:
		return
	
	position = (get_global_mouse_position() + mouse_off_set + mouse_off_set_rotation).snappedf(128)
	if rotation != 0:
		position += Vector2.ONE * 63.999
	
	modulate = overlapping_color if is_overlaping() else placing_color
	
	for i: LineConnection in line_group.get_children():
		i.update_lines()


func place() -> void:
	is_placed = true
	add_to_group("Logic gates")
	modulate = Color.WHITE
	z_index = 10
	line_group.show()
	note_text.focus_mode = Control.FOCUS_ALL
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	area_2d.mouse_entered.connect(buildzone._on_logic_gate_mouse_entered.bind(self))
	area_2d.mouse_exited.connect(buildzone._on_logic_gate_mouse_exited.bind(self))


func set_color(color: Color) -> void:
	if color == Color.BLACK:
		color = Colors.BLACK_OVERRIDE
	
	gate_color = color
	base.self_modulate = gate_color
	for i: LineConnection in line_group.get_children():
		for j: ConnectionLine in i.connected_lines:
			j.update_color()


func set_size(size: LOGIC_BLOCK_SIZES) -> void:
	match size:
		LOGIC_BLOCK_SIZES.SIZE_1X1:
			offset = Vector2(-64, 0)
			base.offset = Vector2(-64, 0)
			collision_shape.position = Vector2(-64, 0)
			collision_shape.shape.size = Vector2(127, 127)
			set_line_connction_pos(LINE_CONNECTER_POS_1X1)
			set_size_markers_pos(SIZE_MARKERS_POS_1X1)
			mouse_off_set = Vector2(64, 0)
		LOGIC_BLOCK_SIZES.SIZE_1X2:
			offset = Vector2.ZERO
			base.offset = Vector2.ZERO
			collision_shape.position = Vector2.ZERO
			collision_shape.shape.size = Vector2(255, 127)
			set_line_connction_pos(LINE_CONNECTER_POS_1X2)
			set_size_markers_pos(SIZE_MARKERS_POS_1X2)
			mouse_off_set = Vector2.ZERO
		LOGIC_BLOCK_SIZES.SIZE_2X2:
			offset = Vector2(0, -64)
			base.offset = Vector2(0, -64)
			collision_shape.position = Vector2(0, -64)
			collision_shape.shape.size = Vector2(255, 255)
			set_line_connction_pos(LINE_CONNECTER_POS_2X2)
			set_size_markers_pos(SIZE_MARKERS_POS_2X2)
			mouse_off_set = Vector2(0, 64)
	
	if not is_placed:
		return
	
	finalize_changes()


func rotate_gate(rotation_index: int) -> void:
	rot = rotation_index
	
	match rotation_index:
		0: # 0 degrees
			flip_h = false
			base.flip_v = false
			rotation = 0
			position = position.snappedf(128)
			mouse_off_set_rotation = Vector2.ZERO
		1: # 90 degrees
			flip_h = false
			base.flip_v = true
			rotation = PI * 0.5
			position = position.snappedf(128) + Vector2.ONE * 63.999
			mouse_off_set_rotation = Vector2(-64, -64)
		2: # 180 degrees
			flip_h = true
			base.flip_v = false
			rotation = 0
			position = position.snappedf(128)
			mouse_off_set_rotation = Vector2.ZERO
		3: # 270 degrees
			flip_h = true
			base.flip_v = true
			rotation = PI * 0.5
			position = position.snappedf(128) + Vector2.ONE * 63.999
	
	if not is_placed:
		return
	
	configurator_anchor.global_rotation = 0
	
	for i: LineConnection in line_connections:
		i.update_direction()
		i.update_lines()
	
	finalize_changes()


func finalize_changes() -> void:
	configurator.update_line()
	
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	if area_2d.has_overlapping_areas():
		pick_up()
		var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
		buildzone.current_gate = self


func set_line_connction_pos(pos: PackedVector2Array) -> void:
	for i: int in line_connections.size():
		if pos[i] == Vector2.INF:
			line_connections[i].hide()
			line_connections[i].disabled = true
			line_connections[i].delete_lines()
			continue
		
		if not Global.is_preview:
			line_connections[i].show()
		line_connections[i].disabled = false
		line_connections[i].position = pos[i]
		line_connections[i].update_lines()


func set_size_markers_pos(pos: PackedVector2Array) -> void:
	var markers: Array[Node] = size_markers_group.get_children()
	for i: int in size_markers_group.get_child_count():
		if markers[i] is Marker2D:
			markers[i].position = pos[i]


func pick_up() -> void:
	is_placed = false
	remove_from_group("Logic gates")
	z_index = 100
	line_group.hide()
	note_text.focus_mode = Control.FOCUS_NONE
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	area_2d.mouse_entered.disconnect(buildzone._on_logic_gate_mouse_entered)
	area_2d.mouse_exited.disconnect(buildzone._on_logic_gate_mouse_exited)


func delete() -> void:
	for i: LineConnection in line_group.get_children():
		i.delete_lines()
	queue_free()


func is_overlaping() -> bool:
	return area_2d.has_overlapping_areas()


func _on_configurator_closed() -> void:
	show_configurator = false
