class_name LogicGateData
extends Resource

@export var name: String = "block Name"
@export var texture: CompressedTexture2D

@export_group("configurator")
@export var connection_mode: LineConnection.CONNECTION_MODE
@export_range(0, 2) var input_count: int = 2
@export var variables: Array[VariableSettings] = []
@export var has_timing_settings: bool = true
@export var mode_enum: EnumSettings
@export var toggles: Array[ToggleSettings] = []
