extends Control


var _is_saving: bool = false
var _save_path: String = ""

@onready var graph_edit: GraphEdit = %GraphEdit
@onready var file_dialog: FileDialog = $FileDialog
@onready var drone: Node3D = %World/Drone


func _ready() -> void:
	file_dialog.file_selected.connect(_on_file_selected)

	graph_edit.load_project(graph_edit.BLANK_PROJECT)

	Tello.state_received.connect(_on_state_received)

	if not OS.has_feature("editor"):
		$Startup/Icon/AnimationPlayer.play(&"logo")


func _on_new_project_button_pressed() -> void:
	graph_edit.load_project(graph_edit.BLANK_PROJECT)
	_save_path = ""


func _on_open_project_button_pressed() -> void:
	_is_saving = false
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.popup_centered()


func _on_save_project_button_pressed() -> void:
	if _save_path.is_empty():
		_is_saving = true
		file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
		file_dialog.popup_centered()
	else:
		graph_edit.save_project(_save_path)


func _on_file_selected(path: String) -> void:
	if _is_saving:
		graph_edit.save_project(path)
	else:
		graph_edit.load_project(path)

	_save_path = path


func _on_start_project_button_pressed() -> void:
	graph_edit.run_project()


func _on_stop_project_button_pressed() -> void:
	# TODO: Move this in its own function, refine the stopping logic, maybe by using
	# a custom await that can be interrupted instead of an get_tree().create_timer().
	graph_edit.halt_execution = true
	for command: Array in Tello._commands:
		Tello.emit_signal("command_%d_finished" % command[1], false)
	Tello._commands.clear()
	Tello._is_waiting = false

	if Tello.has_connection:
		if Input.is_key_pressed(KEY_CTRL):
			Tello.send_command("emergency", true)
		else:
			Tello.send_command("land", true)


func _on_connect_button_pressed() -> void:
	Tello.try_connection()


func _on_state_received(state: Dictionary) -> void:
	$%BatteryLabel.text = "Battery: %s%%" % state.get("bat", "???")
