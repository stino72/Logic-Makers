class_name ConfigProperty
extends Control

enum TYPE {
	INPUT,
	VARIABLE,
	DELAY,
	ENUM,
	TOGGLE,
	LOGIC_OUTPUT_CHANNEL,
}

@export var config_type: TYPE
