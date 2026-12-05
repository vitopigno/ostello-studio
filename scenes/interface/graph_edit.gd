extends GraphEdit


func _ready() -> void:
	connection_request.connect(_on_connection_request)
	#connection_to_empty.connect(_on_connection_to_empty)
	disconnection_request.connect(_on_disconnection_request)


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
