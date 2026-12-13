extends "../base_node.gd"


func _ready() -> void:
	super._ready()

	set_slot(0,
		false, 0, SLOT_COLOR_2,
		true, 1, SLOT_COLOR_2,
		GRAPH_PORT_2, null
	)

	$LineEdit.text = data.get("value", "")


func execute() -> bool:
	return await super.execute()

	#await get_tree().create_timer($LineEdit.value).timeout


func _on_time_box_value_changed(value: float) -> void:
	data.value = value
