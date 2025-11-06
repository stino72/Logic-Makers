extends Button

const CROSS_BIG = preload("uid://dsua1kmuuao33")
const CROSS = preload("uid://rp0hnf76g4m1")

func _on_mouse_entered() -> void:
	icon = CROSS_BIG


func _on_mouse_exited() -> void:
	icon = CROSS
