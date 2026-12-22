@tool
class_name StarlingUIMainTransferCameraPreviewOutline
extends Control

@export var corner_length: float = 20.0:
	set(new_length):
		corner_length = new_length
		queue_redraw()

@export var line_thickness: float = 3.0:
	set(new_thickness):
		line_thickness = new_thickness
		queue_redraw()

@export var corner_color: Color = Color.WHITE:
	set(new_color):
		corner_color = new_color
		queue_redraw()

@export var margin: float = -6.0:
	set(new_margin):
		margin = new_margin
		queue_redraw()

func _draw() -> void:
	var r: Rect2 = Rect2(Vector2(margin, margin), size - Vector2(margin * 2.0, margin * 2.0))
	var l: float = corner_length

	draw_polyline([
		r.position + Vector2(0, l),
		r.position,
		r.position + Vector2(l, 0)
	], corner_color, line_thickness)

	draw_polyline([
		Vector2(r.end.x, r.position.y) + Vector2(-l, 0),
		Vector2(r.end.x, r.position.y),
		Vector2(r.end.x, r.position.y) + Vector2(0, l)
	], corner_color, line_thickness)

	draw_polyline([
		Vector2(r.position.x, r.end.y) + Vector2(0, -l),
		Vector2(r.position.x, r.end.y),
		Vector2(r.position.x, r.end.y) + Vector2(l, 0)
	], corner_color, line_thickness)

	draw_polyline([
		r.end + Vector2(-l, 0),
		r.end,
		r.end + Vector2(0, -l)
	], corner_color, line_thickness)