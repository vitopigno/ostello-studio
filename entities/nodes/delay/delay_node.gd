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

	$TimeBox.get_line_edit().focus_mode = FocusMode.FOCUS_CLICK
	$TimeBox.value = data.get("delay", 1.0)


func execute() -> void:
	super.execute()

	await get_tree().create_timer($TimeBox.value).timeout


func _on_time_box_value_changed(value: float) -> void:
	data.delay = value
