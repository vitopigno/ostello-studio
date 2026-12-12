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

	set_slot(2,
		true, 1, SLOT_COLOR_2,
		false, 0, SLOT_COLOR
	)

	$TypeButton.select(data.get("type", 0))

	$AmountBox.get_line_edit().focus_mode = FocusMode.FOCUS_CLICK
	$AmountBox.value = data.get("amount", 20)


func execute() -> void:
	get_tree().current_scene.drone.target_position += [
		Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.BACK, Vector3.FORWARD
	][$TypeButton.selected].rotated(Vector3.UP, get_tree().current_scene.drone.target_rotation.y) * ($AmountBox.value / 100.0)

	if Tello.has_connection:
		var command: String = ["up", "down", "left", "right", "forward", "back"][$TypeButton.selected]
		command += " %d" % $AmountBox.value

		var okay: bool = await Tello.send_command(command)
		print(okay)
	else:
		await get_tree().create_timer(2.5).timeout


func _on_amount_box_value_changed(value: float) -> void:
	data.amount = value


func _on_type_button_item_selected(index: int) -> void:
	data.type = index
