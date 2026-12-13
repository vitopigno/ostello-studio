extends Panel


const NODES: Dictionary[String, Array] = {
	"BASE": ["land", "input"],
	"MOVEMENT": ["move", "rotate", "flip"],
	"TIME": ["delay"],
}


func _ready() -> void:
	for header: String in NODES:
		var new_header: Control = %HeaderTemplate.duplicate()
		new_header.get_node(^"Header").text = header
		new_header.show()
		%NodesContainer.add_child(new_header)

		var new_grid: GridContainer = %GridTemplate.duplicate()

		for node: String in NODES[header]:
			var new_node_button: Button = %NodeButtonTemplate.duplicate()
			new_node_button.text = node.capitalize()
			new_node_button.pressed.connect(_add_node.bind(node))
			new_node_button.show()
			new_grid.add_child(new_node_button)

		new_grid.show()
		%NodesContainer.add_child(new_grid)


func _add_node(type: StringName) -> void:
	var graph_edit: GraphEdit = get_tree().current_scene.graph_edit
	var new_graph_node: GraphNode = graph_edit._load_node(type)
	graph_edit.add_child(new_graph_node)
	new_graph_node.position_offset = (graph_edit.scroll_offset + graph_edit.size / 2.0
		- new_graph_node.size / 2.0
	)
