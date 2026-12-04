extends "../base_node.gd"


func _ready() -> void:
	set_slot(0,
		true, 0, SLOT_COLOR,
		true, 0, SLOT_COLOR
	)


func _on_edit_button_pressed() -> void:
	print("test")
