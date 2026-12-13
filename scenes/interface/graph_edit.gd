extends GraphEdit


const BLANK_PROJECT: String = "res://assets/blank2.tello"

var halt_execution: bool = false


func _ready() -> void:
	connection_request.connect(_on_connection_request)
	#connection_to_empty.connect(_on_connection_to_empty)
	disconnection_request.connect(_on_disconnection_request)
	delete_nodes_request.connect(_on_delete_nodes_request)


func save_project(file_path: String) -> void:
	var save_graph: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)

	var node_data: Array[Dictionary] = []

	for c in get_children():
		if c is GraphNode:
			node_data.append({
				"name": c.name,
				"offset_x": c.position_offset.x,
				"offset_y": c.position_offset.y,
				"type": c.type,
				"data": c.data
			})

	var data: Dictionary = {
		"connections": get_connection_list(), "nodes": node_data
	}

	save_graph.store_string(JSON.stringify(data))


func load_project(file_path: String) -> void:
	if not FileAccess.file_exists(file_path):
		print("No save file found.")
		return

	_clear_graph()

	var save_graph: FileAccess = FileAccess.open(file_path, FileAccess.READ)
	var save_data: Dictionary = JSON.parse_string(save_graph.get_as_text())

	for node: Dictionary in save_data.get("nodes", []):
		var new_graph_node: GraphNode = _load_node(node.type)
		new_graph_node.data = node.data
		# NOTE: In case we'll have text boxes or other resizable nodes.
		#new_graph_node.set_size(Vector2(float(node["size_x"]), float(node["size_y"])))

		add_child(new_graph_node)

		new_graph_node.name = node.name
		new_graph_node.position_offset = Vector2(node.offset_x, node.offset_y)

	for conn: Dictionary in save_data.get("connections", []):
		connect_node(conn.from_node, conn.from_port, conn.to_node, conn.to_port)


func run_project() -> void:
	var nodes: Array[GraphNode] = [get_node("TakeoffNode")]

	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED

	while not nodes.is_empty():
		var node: GraphNode = nodes.pop_front()

		node.selected = true
		var was_successful: bool = await node.execute()

		if not was_successful or halt_execution:
			halt_execution = false
			break

		for conn: Dictionary in _get_connection_list_from_port(node.name, 0):
			if conn.type == "left":
				nodes.push_back(get_node(NodePath(conn.node)))
				break

	# Bring state back to normal.
	for child: Control in get_children():
		if child is GraphNode:
			child.selected = false

	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_ENABLED


func _get_connection_list_from_port(node: StringName, port: int) -> Array[Dictionary]:
	var node_connections: Array[Dictionary] = get_connection_list_from_node(node)
	var result: Array[Dictionary] = []
	for connection in node_connections:
		var dict = {}
		if connection["from_node"] == node and connection["from_port"] == port:
			dict["node"] = connection["to_node"]
			dict["port"] = connection["to_port"]
			dict["type"] = "left"
			result.push_back(dict)
		elif connection["to_node"] == node and connection["to_port"] == port:
			dict["node"] = connection["from_node"]
			dict["port"] = connection["from_port"]
			dict["type"] = "right"
			result.push_back(dict)
	return result


func _load_node(node_type: StringName) -> GraphNode:
	return load("res://entities/nodes/%s/%s_node.tscn" % [
			node_type, node_type
	]).instantiate()


func _clear_graph() -> void:
	for c: Node in get_children():
		if c is GraphNode:
			c.free()

	clear_connections()


func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	# Only allow single connections (eg. a node can only connect to one other node,
	# but a node can receive multiple connections).
	if get_node(NodePath(from_node)).get_output_port_type(from_port) == 0:
		for conn: Dictionary in _get_connection_list_from_port(from_node, from_port):
			if conn.type == "left":
				return

	connect_node(from_node, from_port, to_node, to_port)


func _on_disconnection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	disconnect_node(from_node, from_port, to_node, to_port)


func _on_delete_nodes_request(nodes: Array[StringName]) -> void:
	# Takeoff and Land nodes cannot be deleted.
	for node: StringName in nodes:
		if node in ["TakeoffNode"]:
			continue
		get_node(NodePath(node)).queue_free()
