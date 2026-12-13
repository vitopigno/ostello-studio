extends GraphNode


const SLOT_COLOR: Color = Color("fffff5")
const SLOT_COLOR_2: Color = Color("#433bff")

const GRAPH_PORT_2: Texture2D = preload("res://assets/textures/graph_port_2.svg")

var type: StringName
var data: Dictionary = {}


func _ready() -> void:
	type = scene_file_path.split("/")[-2]


func execute() -> bool:
	await get_tree().create_timer(0.5).timeout
	return true
