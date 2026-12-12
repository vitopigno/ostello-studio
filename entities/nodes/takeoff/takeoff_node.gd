extends "../base_node.gd"


func _ready() -> void:
	super._ready()

	set_slot(0,
		false, 0, SLOT_COLOR,
		true, 0, SLOT_COLOR,
		null, GRAPH_PORT_2
	)


func execute() -> void:
	get_tree().current_scene.drone.reset()
	get_tree().current_scene.drone.target_position.y = 0.75

	if Tello.has_connection:
		#Tello.send_command("battery?")
		await Tello.send_command("takeoff")
	else:
		await get_tree().create_timer(1.0).timeout
