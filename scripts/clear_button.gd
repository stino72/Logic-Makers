extends QuickBarButton


func _on_pressed() -> void:
	Global.notif.show_notifcation("Clear All", "Are you sure you want to delete everything?")
	Global.notif.show_option_1("Yes", true, Global.buildzone.clear)
	Global.notif.show_option_2("No")
