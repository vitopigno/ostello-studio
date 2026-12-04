extends GraphEdit


func _ready() -> void:
	connection_request.connect(_on_connection_request)
	#connection_to_empty.connect(_on_connection_to_empty)
	disconnection_request.connect(_on_disconnection_request)


func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	connect_node(from_node, from_port, to_node, to_port)


func _on_disconnection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	disconnect_node(from_node, from_port, to_node, to_port)
