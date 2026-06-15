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
	"Arithmetics Divide (C0/C1)": preload("uid://cjsfg41tg7788"),
	"Functions Absolute": preload("uid://b11pecdcmbaeg"),
	"Functions Sign": preload("uid://ddavv2gbrkdvx"),
	"Functions Cos": preload("uid://cigtwijdu72j6"),
	"Functions Sin": preload("uid://ccalfd6mpcrny"),
	"Functions Tan": preload("uid://uqs3gocnaf73"),
	"Functions Square Root": preload("uid://cpnqloynwevr2"),
	"Functions ArcCos": preload("uid://cb5kx8rxst0w1"),
	"Functions ArcSin": preload("uid://bfxo7kxyjffca"),
	"Functions ArcTan": preload("uid://tg1orjddsokk"),
	"Functions Ceil": preload("uid://dajpe8hbq3imb"),
	"Functions Rounding": preload("uid://ceev6bauifn10"),
	"Functions Floor": preload("uid://bmebpw5u5ou5x"),
	"Functions ArcTan2": preload("uid://cguibympchv07"),
	"Functions Log 2": preload("uid://bcs5mw1c35h85"),
	"Functions Ln (LogE)": preload("uid://1s6ffqylpgwy"),
	"Functions Log10": preload("uid://c06n8gp38fsy0"),
	"Aggregate Sum ( ∑ )": preload("uid://c3vyslir1txna"),
	"Aggregate Product ( ∏ )": preload("uid://dubf03ukmo4ts"),
	"Aggregate Minimum ( ^ )": preload("uid://brchtujdmm238"),
	"Aggregate Maximum ( v )": preload("uid://ct0ai1r2yol2e"),
	"Comparison Less Than": preload("uid://dp6nk3nklxjlp"),
	"Comparison Greater Than": preload("uid://xf7xll3bq781"),
	"Comparison Equals": preload("uid://rkn8uxe11r8s"),
	"Comparison Not Equals": preload("uid://ccbya8jm7m1l4"),
	"Comparison Less Equals": preload("uid://qojlxyu35jxn"),
	"Comparison Greater Equals": preload("uid://d3kp318i4jl3l"),
	"RC Radio Sender": preload("uid://cubcltywskb1m"),
	"RC Radio Receiver": preload("uid://bt75ef4t1sq4w"),
	"Other Accumulator": preload("uid://dne58hq70pyfk"),
	"Other Number Display": preload("uid://bj20qj2e4tvjp"),
	"Other Randomizer": preload("uid://b5ct5m4ipyrbf"),
	"Other Hue Light Panel": preload("uid://duosogmvsypcq"),
	"Sensors Distance Sensor": preload("uid://ctg4v4sm8f2kr"),
	"Sensors Speed Sensor": preload("uid://cjgjqahvfkwb3"),
	"Sensors Altitude Sensor": preload("uid://e206rnr8ce3t"),
	"Sensors Angle Sensor": preload("uid://dyqyx835a7jw2"),
	"Sensors Compass Sensor": preload("uid://bvsccp8reyjtu"),
	"Sensors Gravity Sensor": preload("uid://cmetqfike2jgs"),
	"Sensors Position Sensor (Latitude)": preload("uid://cn8whsbgl6cdk"),
	"Sensors Position Sensor (Longitude)": preload("uid://1dvbpd5wdcvn"),
	"Sensors Aiming Sensor": preload("uid://ddej0la7bed5u"),
	"Mechanical Steering Hinge": preload("uid://dvbqjsj48a0sq"),
	"Mechanical Rotating Servo": preload("uid://d2aredftoj6yy"),
	"Mechanical Piston": preload("uid://cf7adxjhv2d2b"),
	"Generic Input": preload("uid://dqain7d7711fw"),
	"Generic Output": preload("uid://dr55lla3iaf5m"),
	"Generic Note": preload("uid://bydo412jgdddr"),
	"Generic Comment": preload("uid://n16b767hgwxs"),
}

@export var editmode: bool = false

var scale: float = 1 

func _ready() -> void:
	add_submenu_node_item("Boolean", $Boolean, 1)
	add_submenu_node_item("Arithmetics", $Arithmetics, 2)
	add_submenu_node_item("Comparison", $Comparison, 3)
	add_submenu_node_item("Functions", $Functions, 4)
	add_submenu_node_item("Aggregate", $Aggregate, 5)
	add_submenu_node_item("RC", $RC, 11)
	add_submenu_node_item("Other", $Other, 6)
	add_separator("", 7)
	add_submenu_node_item("Sensors", $Sensors, 8)
	add_submenu_node_item("Mechanical", $Mechanical, 9)
	add_submenu_node_item("Generic", $Generic, 10)
	
	for i: PopupMenu in get_children():
		i.index_pressed.connect(_on_index_pressed.bind(i))
	
	# generates the Dictionary for "BLOCKS"
	#for i: PopupMenu in get_children():
		#for j: int in i.item_count: 
			#print("	" + "%c" % 34 + i.name + " " + i.get_item_text(j) + "%c" % 34 + ": null,")
		
	#for i: String in BLOCKS:
		#var node_path: String = BLOCKS[i].resource_path
		#print("	" + "%c" % 34 + node_path.replace("res://resources/logic block data/", "") + "%c" % 34 + ",")


func set_popup_size(popup_size: float) -> void:
	content_scale_factor = popup_size
	for i: Node in get_children():
		i.content_scale_factor = popup_size


func toggle_menu() -> void:
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	buildzone.menus.block_edit_menu.hide()
	
	if not visible:
		popup(Rect2i(get_tree().root.get_mouse_position(), Vector2i(int(200 * scale), 0)))
		set_popup_size(scale)
	else: 
		hide()


func _on_index_pressed(index: int, menu: PopupMenu) -> void:
	var key: String = menu.name + " " + menu.get_item_text(index)
	var data: LogicGateData = BLOCKS[key]
	if data == null:
		return
	
	if editmode:
		var block_edit_menu: BlockEditMenu = get_parent()
		block_edit_menu.editing_gate.set_logic_gate_data(data)
	else:
		var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
		
		if Global.is_mobile:
			await get_tree().process_frame
			await get_tree().process_frame
		
		buildzone.new_gate(data)
