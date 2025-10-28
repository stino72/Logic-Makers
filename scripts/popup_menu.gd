class_name BlockMenu
extends PopupMenu

const BLOCKS = {
	"Boolean OR": preload("uid://whj06o8sp1ef"),
	"Boolean AND": preload("uid://bcc3a8d7jnpl4"),
	"Boolean XOR": preload("uid://08b67gqc6kqj"),
	"Boolean NOR": preload("uid://cli7wn3vruidi"),
	"Arithmetics Add ( + )": preload("uid://c1thnhyag7l3e"),
	"Arithmetics Subtract ( - )": preload("uid://dcnwlimb64srs"),
	"Arithmetics Multiply ( x )": preload("uid://di06ac5653tky"),
	"Arithmetics Divide ( ÷ )": preload("uid://b43fge4p28600"),
	"Arithmetics Modulo (%)": preload("uid://cx3broq52cr3n"),
	"Arithmetics Power (x^Constant)": preload("uid://ybto1ynv6dyf"),
	"Arithmetics Power (Constant^x)": preload("uid://54pemat5oh0b"),
	"Functions Absolute": null,
	"Functions Sign": null,
	"Functions Cos": null,
	"Functions Sin": null,
	"Functions Tan": null,
	"Functions Square Root": null,
	"Functions ArcCos": null,
	"Functions ArcSin": null,
	"Functions ArcTan": null,
	"Functions Ceil": null,
	"Functions Rounding": null,
	"Functions Floor": null,
	"Aggregate Sum ( ∑ )": preload("uid://c3vyslir1txna"),
	"Aggregate Product ( ∏ )": preload("uid://dubf03ukmo4ts"),
	"Aggregate Minimum ( ∧ )": preload("uid://brchtujdmm238"),
	"Aggregate Maximum ( ∨ )": preload("uid://ct0ai1r2yol2e"),
	"Comparison Less Than": null,
	"Comparison Greater Than": null,
	"Comparison Equals": null,
	"Comparison Not Equals": null,
	"Comparison Less Equals": null,
	"Comparison Greater Equals": null,
	"Other Accumulator": null,
	"Other Number Display": null,
	"Other Randomizer": null,
}

func _ready() -> void:
	add_submenu_node_item("Boolean", $Boolean, 1)
	add_submenu_node_item("Arithmetics", $Arithmetics, 2)
	add_submenu_node_item("Comparison", $Comparison, 3)
	add_submenu_node_item("Functions", $Functions, 4)
	add_submenu_node_item("Aggregate", $Aggregate, 5)
	add_submenu_node_item("Other", $Other, 6)
	
	for i: PopupMenu in get_children():
		i.index_pressed.connect(_on_index_pressed.bind(i))
	
	# generates the Dictionary for "BLOCKS"
	#for i: PopupMenu in get_children():
		#for j: int in i.item_count:
			#print("	" + "%c" % 34 + i.name + " " + i.get_item_text(j) + "%c" % 34 + ": null,")


func toggle_menu() -> void:
	position = position + Vector2i(get_mouse_position())
	if not visible:
		popup(Rect2i(position, Vector2i(200, 0)))
	else:
		hide()


func _on_index_pressed(index: int, menu: PopupMenu) -> void:
	var key: String = menu.name + " " + menu.get_item_text(index)
	var data: LogicGateData = BLOCKS[key]
	if data == null:
		return
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	buildzone.new_gate(data)
