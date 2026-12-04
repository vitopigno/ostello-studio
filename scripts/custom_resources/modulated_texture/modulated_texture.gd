@tool
@icon("./icon.svg")

class_name ModulatedTexture
extends Texture2D
## A Texture2D that applies a specified color to another base texture, at runtime.


## The base texture to use.
@export var base_texture: Texture2D = null
## The color to apply to the base texture.
@export var modulate: Color = Color.WHITE


func _draw(to_canvas_item: RID, pos: Vector2, from_modulate: Color, transpose: bool) -> void:
	if base_texture == null:
		return

	base_texture.draw(to_canvas_item, pos, from_modulate * modulate, transpose)


func _draw_rect(to_canvas_item: RID, rect: Rect2, tile: bool, from_modulate: Color, transpose: bool) -> void:
	if base_texture == null:
		return

	base_texture.draw_rect(to_canvas_item, rect, tile, from_modulate * modulate, transpose)


func _draw_rect_region(to_canvas_item: RID, rect: Rect2, src_rect: Rect2, from_modulate: Color, transpose: bool, clip_uv: bool) -> void:
	if base_texture == null:
		return

	base_texture.draw_rect_region(to_canvas_item, rect, src_rect, from_modulate * modulate, transpose, clip_uv)


func _get_height() -> int:
	if base_texture == null:
		return 0

	return base_texture.get_height()


func _get_width() -> int:
	if base_texture == null:
		return 0

	return base_texture.get_width()


func _has_alpha() -> bool:
	if base_texture == null:
		return false

	return base_texture.has_alpha()


func _is_pixel_opaque(x: int, y: int) -> bool:
	if base_texture == null or base_texture.get_width() * base_texture.get_height() == 0:
		return true

	return base_texture.get_image().get_pixel(x, y).a8 != 0
