@tool
class_name StarlingUIOrbitIcons
extends Control

@export var icon_left: Control
@export var icon_right: Control

@export_group("Circle")
@export var circle_radius: float = 55.0
@export var line_color: Color = Color(0.9, 0.9, 0.9, 0.8)
@export var line_width: float = 3.0

@export_group("Orbit Ring")
@export var orbit_color: Color = Color(0.9, 0.9, 0.9, 0.4)
@export var orbit_width: float = 2.0
@export var orbit_padding: float = 15.0

@export_group("Orbit Trail")
@export var trail_enabled: bool = true
@export var trail_length: float = 0.075
@export var trail_segments: int = 64
@export var trail_opacity: float = 0.6

var time_elapsed: float = 0.0


func _process(delta: float) -> void:
	time_elapsed += delta
	if time_elapsed >= 360.0:
		time_elapsed = 0.0
	queue_redraw()


func _draw() -> void:
	if not icon_left or not icon_right:
		return
	
	var center_a: Vector2 = icon_left.position + (icon_left.size * 0.5)
	var center_b: Vector2 = icon_right.position + (icon_right.size * 0.5)
	
	_draw_orbit_ring(center_a, center_b)
	
	draw_circle(center_a, circle_radius, Color(0.188, 0.188, 0.188, 1.0))
	draw_circle(center_a, circle_radius, line_color, false, 4, true)
	draw_circle(center_b, circle_radius, Color(0.188, 0.188, 0.188, 1.0))
	draw_circle(center_b, circle_radius, line_color, false, 4, true)


func _draw_orbit_ring(a: Vector2, b: Vector2) -> void:
	var midpoint: Vector2 = (a + b) * 0.5
	var radius: float = midpoint.distance_to(a)
	
	draw_circle(midpoint, radius, orbit_color, false, 4)
	
	var dot_a_angle: float = time_elapsed
	var dot_a_pos: Vector2 = Vector2(cos(dot_a_angle), sin(dot_a_angle)) * radius
	
	var dot_b_angle: float = (time_elapsed - 0.75)
	var dot_b_pos: Vector2 = Vector2(cos(dot_b_angle), sin(dot_b_angle)) * radius
	
	var dot_c_angle: float = (time_elapsed - 1.5)
	var dot_c_pos: Vector2 = Vector2(cos(dot_c_angle), sin(dot_c_angle)) * radius
	
	if trail_enabled and trail_length > 0.0 and trail_opacity > 0.0:
		var total_arc: float = TAU * trail_length
		var step_angle: float = total_arc / float(trail_segments)
		
		for i in range(trail_segments):
			var t: float = float(i) / float(trail_segments)
			
			var seg_alpha: float = (t * t) * trail_opacity
			var seg_width: float = lerpf(1.0, 6.0 * 1.5, t)
			var seg_color: Color = Color(Color.WHITE, seg_alpha)
			
			var start_a: float = dot_a_angle - total_arc + (i * step_angle)
			var end_a: float = start_a + step_angle
			var p1_a: Vector2 = midpoint + Vector2.from_angle(start_a) * radius
			var p2_a: Vector2 = midpoint + Vector2.from_angle(end_a) * radius
			draw_line(p1_a, p2_a, seg_color, seg_width, true)
			
			var start_b: float = dot_b_angle - total_arc + (i * step_angle)
			var end_b: float = start_b + step_angle
			var p1_b: Vector2 = midpoint + Vector2.from_angle(start_b) * radius
			var p2_b: Vector2 = midpoint + Vector2.from_angle(end_b) * radius
			draw_line(p1_b, p2_b, seg_color, seg_width, true)
			
			var start_c: float = dot_c_angle - total_arc + (i * step_angle)
			var end_c: float = start_c + step_angle
			var p1_c: Vector2 = midpoint + Vector2.from_angle(start_c) * radius
			var p2_c: Vector2 = midpoint + Vector2.from_angle(end_c) * radius
			draw_line(p1_c, p2_c, seg_color, seg_width, true)
	
	draw_circle(dot_a_pos + midpoint, 6.0, Color.WHITE)
	draw_circle(dot_b_pos + midpoint, 6.0, Color.WHITE)
	draw_circle(dot_c_pos + midpoint, 6.0, Color.WHITE)
