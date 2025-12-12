class_name Notifcation
extends CanvasLayer

@onready var menu: NinePatchRect = $"Notifcation container/menu"

@onready var notifcation_container: Control = $"Notifcation container"

@onready var title_label: RichTextLabel = $"Notifcation container/menu/title"
@onready var message_label: RichTextLabel = $"Notifcation container/menu/message"

@onready var option_1: Button = $"Notifcation container/menu/HBoxContainer/option 1"
@onready var option_2: Button = $"Notifcation container/menu/HBoxContainer/option 2"
@onready var loading_bar: ProgressBar = $"Notifcation container/menu/loading bar"

func _ready() -> void:
	notifcation_container.hide()
	Global.notif = self


func set_message_size(size: float) -> void:
	menu.scale = Vector2.ONE * size


func show_notifcation(title: String, message: String) -> void:
	option_1.hide()
	option_2.hide()
	loading_bar.hide()
	notifcation_container.show()
	
	title_label.text = "[color=0d1c2e]" + title
	message_label.text = message


func hide_notifcation() -> void:
	notifcation_container.hide()


func show_option_1(text: String, close_on_pressed: bool = true, callable: Callable = _empty, ...args: Array) -> void:
	option_1.text = text
	option_1.show()
	await option_1.pressed
	
	if args:
		callable.call(args)
	else:
		callable.call()
	
	if close_on_pressed:
		notifcation_container.hide()


func show_option_2(text: String, close_on_pressed: bool = true, callable: Callable = _empty, ...args: Array) -> void:
	option_2.text = text
	option_2.show()
	await option_2.pressed
	
	if args:
		callable.call(args)
	else:
		callable.call()
	
	if close_on_pressed:
		notifcation_container.hide()


func show_loading_bar(max_value = 100, min_value = 0, value = 0) -> void:
	loading_bar.show()
	loading_bar.min_value = min_value
	loading_bar.max_value = max_value
	loading_bar.value = value


func update_loading_bar(value) -> void:
	loading_bar.value = value


func _empty() -> void:
	pass
