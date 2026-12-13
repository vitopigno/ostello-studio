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

	$AmountBox.get_line_edit().focus_mode = FocusMode.FOCUS_CLICK
	$AmountBox.value = data.get("amount", 90)


func execute() -> bool:
	if $AmountBox.value == 0:
		return true

	get_tree().current_scene.drone.target_rotation.y -= deg_to_rad($AmountBox.value)

	if Tello.has_connection:
		var command: String = "cw" if $AmountBox.value > 0 else "ccw"
		command += " %d" % absi($AmountBox.value)

		var was_successful: bool = await Tello.send_command(command)
		return was_successful
	else:
		await get_tree().create_timer(2.5).timeout
		return true


func _on_amount_box_value_changed(value: float) -> void:
	data.amount = value
