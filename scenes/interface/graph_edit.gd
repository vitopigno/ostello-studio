extends GraphEdit


const SAVE_FILE: String = "user://save.json"


func _ready() -> void:
	connection_request.connect(_on_connection_request)
	#connection_to_empty.connect(_on_connection_to_empty)
	disconnection_request.connect(_on_disconnection_request)

	load_save()


func store_save() -> void:
	var save_graph: FileAccess = FileAccess.open(SAVE_FILE, FileAccess.WRITE)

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


func load_save() -> void:
	if not FileAccess.file_exists(SAVE_FILE):
		print("No save file found.")
		return

	var save_graph: FileAccess = FileAccess.open(SAVE_FILE, FileAccess.READ)

	# clear graphedit
	for c in get_children():
		if c is GraphNode:
			c.free()

	var save_data: Dictionary = JSON.parse_string(save_graph.get_as_text())

	for node: Dictionary in save_data.get("nodes", []):
		var graph_node_instance = load("res://entities/nodes/%s/%s_node.tscn" % [
			node.type, node.type
		]).instantiate()
		#graph_node_instance.set_size(Vector2(float(node["size_x"]), float(node["size_y"])))
		graph_node_instance.data = node.data
		add_child(graph_node_instance)
		graph_node_instance.name = node.name
		graph_node_instance.position_offset = Vector2(node.offset_x, node.offset_y)

	for conn: Dictionary in save_data.get("connections", []):
		connect_node(conn.from_node, conn.from_port, conn.to_node, conn.to_port)


func get_connection_list_from_port(node: StringName, port: int) -> Array[Dictionary]:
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


func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	connect_node(from_node, from_port, to_node, to_port)


func _on_disconnection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	disconnect_node(from_node, from_port, to_node, to_port)
