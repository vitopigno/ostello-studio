extends "../base_node.gd"


func _ready() -> void:
	super._ready()

	set_slot(0,
		true, 0, SLOT_COLOR,
		false, 0, SLOT_COLOR,
		GRAPH_PORT_2
	)


func execute() -> void:
	print("test")

	await super.execute()

	Tello.send_command("land")
