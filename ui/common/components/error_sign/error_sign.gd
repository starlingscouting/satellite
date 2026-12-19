@tool
class_name StarlingUIErrorSign
extends Control

@export var sign_color: Color = Color(0.75, 0.0, 0.0, 1.0):
	set(new_color):
		sign_color = new_color
		queue_redraw()
@export var line_width: float = 8.0:
	set(new_width):
		line_width = new_width
		queue_redraw()
@export var padding: float = 12.0:
	set(new_padding):
		padding = new_padding
		queue_redraw()
@export var pulse_speed: float = 2.5:
	set(new_speed):
		pulse_speed = new_speed
		queue_redraw()

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta * pulse_speed
	modulate.a = lerp(0.3, 1.0, ((sin(_time) + 1.0) * 0.5))


func _draw() -> void:
	var c: Vector2 = size / 2.0
	var r: float = min(size.x, size.y) / 2.0 - padding
	var t: float = (line_width / 2.0) * sqrt(2.0)
	
	var points: PackedVector2Array = PackedVector2Array([
		c + Vector2(-r, -r - t),
		c + Vector2(0, -t),c + Vector2(r, -r - t),
		c + Vector2(r + t, -r),
		c + Vector2(t, 0),
		c + Vector2(r + t, r),
		c + Vector2(r, r + t),
		c + Vector2(0, t),
		c + Vector2(-r, r + t),
		c + Vector2(-r - t, r),
		c + Vector2(-t, 0),
		c + Vector2(-r - t, -r)
	])
	
	draw_colored_polygon(points, sign_color)
