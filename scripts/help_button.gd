extends QuickBarButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.mobile_set.connect(_on_mobile_set)


func _on_mobile_set(mobile: bool) -> void:
	visible = !mobile
