extends Node3D


const LERP_SPEED: float = 1.0

var target_position: Vector3 = Vector3.ZERO
var target_rotation: Vector3 = Vector3.ZERO

@onready var grid: MeshInstance3D = get_node(^"../Grid")


func reset() -> void:
	target_position = Vector3.ZERO
	target_rotation = Vector3.ZERO

	position = Vector3.ZERO
	rotation = Vector3.ZERO


func _process(delta: float) -> void:
	position = position.lerp(target_position, LERP_SPEED * delta)
	rotation = Vector3(
		lerp_angle(rotation.x, target_rotation.x, LERP_SPEED * delta),
		lerp_angle(rotation.y, target_rotation.y, LERP_SPEED * delta),
		lerp_angle(rotation.z, target_rotation.z, LERP_SPEED * delta),
	)

	grid.mesh.material.set_shader_parameter(&"highlight_pos", position)
