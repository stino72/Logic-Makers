class_name ConfigProperty
extends Control

enum TYPE {
	INPUT,
	VARIABLE,
	DELAY,
	ENUM,
	TOGGLE,
}

@export var config_type: TYPE
