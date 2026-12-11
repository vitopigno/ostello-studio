extends "../base_node.gd"


func _ready() -> void:
	super._ready()

	set_slot(0,
		false, 0, SLOT_COLOR,
		true, 0, SLOT_COLOR,
		null, GRAPH_PORT_2
	)


func execute() -> void:
	await super.execute()

	#Tello.send_command("command")
	Tello.send_command("takeoff")
