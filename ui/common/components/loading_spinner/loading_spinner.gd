@tool
class_name StarlingUILoadingSpinner
extends Control

@export_group("Settings") 
@export var rotations_per_second: float = 0.8:
	set(new_rps):
		rotations_per_second = new_rps
		queue_redraw()
@export_subgroup("Ring")
@export var ring_radius: float = 40.0:
	set(new_radius):
		ring_radius = new_radius
		queue_redraw()
@export var ring_thickness: float = 4.0:
	set(new_thickness):
		ring_thickness = new_thickness
		queue_redraw()
@export var ring_color: Color = Color("b7b7b7ff"):
	set(new_color):
		ring_color = new_color
		queue_redraw()
@export_subgroup("Orb")
@export var orb_color: Color = Color("#FFFFFF"):
	set(new_color):
		orb_color = new_color
		queue_redraw()
@export var orb_radius: float = 8.0:
	set(new_radius):
		orb_radius = new_radius
		queue_redraw()
@export_subgroup("Trail")
@export var trail_enabled: bool = true:
	set(new_value):
		trail_enabled = new_value
		queue_redraw()
@export_range(0.0, 1.0) var trail_length: float = 0.15:
	set(new_length):
		trail_length = new_length
		queue_redraw()
@export_range(4, 64) var trail_segments: int = 24:
	set(new_count):
		trail_segments = new_count
		queue_redraw()
@export_range(0.0, 1.0) var trail_opacity: float = 0.6:
	set(new_opacity):
		trail_opacity = new_opacity
		queue_redraw()


var previous_angle: float = 0.0
var current_angle: float = 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	
	previous_angle = current_angle
	current_angle += fmod(TAU * rotations_per_second * delta, TAU)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size / 2.0
	
	draw_arc(center, ring_radius, 0.0, TAU, 64, ring_color, ring_thickness, true)
	
	if trail_enabled and trail_length > 0.0 and trail_opacity > 0.0:
		var total_arc: float = TAU * trail_length
		var step_angle: float = total_arc / float(trail_segments)
		
		for i in range(trail_segments):
			var t: float = float(i) / float(trail_segments)
			
			var seg_alpha: float = (t * t) * trail_opacity * orb_color.a
			var seg_width: float = lerpf(1.0, orb_radius * 1.5, t)
			var seg_color: Color = Color(orb_color, seg_alpha)
			
			var start_a: float = current_angle - total_arc + (i * step_angle)
			var end_a: float = start_a + step_angle
			
			var p1: Vector2 = center + Vector2.from_angle(start_a) * ring_radius
			var p2: Vector2 = center + Vector2.from_angle(end_a) * ring_radius
			
			draw_line(p1, p2, seg_color, seg_width, true)
	
	var orb_x: float = center.x + cos(current_angle) * ring_radius
	var orb_y: float = center.y + sin(current_angle) * ring_radius
	var orb_position: Vector2 = Vector2(orb_x, orb_y)
	
	draw_line(center, orb_position, ring_color - Color(0, 0, 0, 0.5), ring_thickness / 2.0)
	draw_circle(center, ring_thickness, ring_color - Color(0, 0, 0, 0.4), true, -1.0, true)
	draw_circle(orb_position, orb_radius, orb_color, true, -1.0, true)
