class_name LogicGateData
extends Resource

@export var name: String = "block Name"
@export var texture: CompressedTexture2D
@export var base: CompressedTexture2D = preload("uid://828oryhq741e")

@export var color_able: bool = true
@export var color_override: Color = Color.WHITE

@export var size: LogicGate.LOGIC_BLOCK_SIZES = LogicGate.LOGIC_BLOCK_SIZES.SIZE_1X2
@export var can_rotate: bool = false
@export var connection_mode: LineConnection.CONNECTION_MODE

@export var uses_logic_output_channels: bool = false

@export_group("Configurator")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var configurator: bool = true

@export_subgroup("Input")
@export_range(0, 2) var input_count: int = 2
@export var default_input_positive: int = 0
@export var default_input_negative: int = 0
@export_subgroup("")

@export var variables: Array[VariableSettings] = []
@export var has_timing_settings: bool = true
@export var enums: Array[EnumSettings]
@export var has_output_channels: bool = true
@export var toggles: Array[ToggleSettings] = []

@export_group("Note")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var Note: bool = false
@export var header: String = "Note"
