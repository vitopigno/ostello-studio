extends "../base_node.gd"


func _ready() -> void:
	super._ready()

	set_slot(0,
		true, 0, SLOT_COLOR,
		false, 0, SLOT_COLOR,
		GRAPH_PORT_2
	)


func execute() -> void:
	get_tree().current_scene.drone.target_position.y = 0.0

	if Tello.has_connection:
		await Tello.send_command("land")
	else:
		await get_tree().create_timer(1.0).timeout
