extends Camera3D


var PAN_SENSITIVITY: float = 0.0250
var ROT_SENSITIVITY: float = 0.0075

@onready var pivot: Node3D = get_parent()


func _input(event: InputEvent) -> void:
	if Input.is_action_pressed(&"camera_pan") and event is InputEventMouseMotion:
		var cam_basis: Basis = global_transform.basis
		var right: Vector3 = cam_basis.x
		var up: Vector3 = cam_basis.y

		var movement: Vector3 = -right * event.screen_relative.x * PAN_SENSITIVITY
		movement -= up * -event.screen_relative.y *  PAN_SENSITIVITY

		pivot.global_translate(movement)

	if Input.is_action_pressed(&"camera_rotate") and event is InputEventMouseMotion:
		pivot.rotation.x -= event.screen_relative.y * ROT_SENSITIVITY
		# Prevent the camera from rotating too far up or down.
		pivot.rotation.x = clampf(pivot.rotation.x, -PI / 2.0, PI / 2.0)
		pivot.rotation.y += -event.screen_relative.x * ROT_SENSITIVITY
