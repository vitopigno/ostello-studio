extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%GraphEdit/StartNode.set_slot(
		0, false, 0, Color("fffff5"), true, 0, Color("fffff5")
	)

	%GraphEdit/EndNode.set_slot(
		0, true, 0, Color("fffff5"), false, 0, Color("fffff5")
	)
