extends "../base_node.gd"


func _ready() -> void:
	super._ready()

	set_slot(0,
		true, 0, SLOT_COLOR,
		true, 0, SLOT_COLOR,
		GRAPH_PORT_2, GRAPH_PORT_2
	)

	set_slot(1,
		true, 1, SLOT_COLOR_2,
		false, 0, SLOT_COLOR
	)

	$DirectionButton.select(data.get("direction", 0))


func execute() -> bool:
	#get_tree().current_scene.drone.target_position += [
	#	Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.BACK, Vector3.FORWARD
	#][$DirectionButton.selected].rotated(Vector3.UP, get_tree().current_scene.drone.target_rotation.y) * ($AmountBox.value / 100.0)

	if Tello.has_connection:
		var command: String = "flip %s" % ["l", "r", "f", "b"][$DirectionButton.selected]

		var was_successful: bool = await Tello.send_command(command)
		return was_successful
	else:
		await get_tree().create_timer(2.5).timeout
		return true


func _on_direction_button_item_selected(index: int) -> void:
	data.direction = index
