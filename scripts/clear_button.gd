extends QuickBarButton


func _on_pressed() -> void:
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	Global.notif.show_notifcation("Clear All", "Are you sure you want to delete everything?")
	Global.notif.show_option_1("Yes", true, buildzone.clear)
	Global.notif.show_option_2("No")
