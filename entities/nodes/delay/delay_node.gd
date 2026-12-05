extends "../base_node.gd"


func _ready() -> void:
	set_slot(0,
		true, 0, SLOT_COLOR,
		true, 0, SLOT_COLOR,
		GRAPH_PORT_2, GRAPH_PORT_2
	)

	set_slot(1,
		true, 1, SLOT_COLOR_2,
		false, 0, SLOT_COLOR
	)

	$SpinBox.get_line_edit().focus_mode = FocusMode.FOCUS_CLICK


func _on_edit_button_pressed() -> void:
	print("test")
