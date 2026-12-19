@tool
class_name StarlingUIAnchorPopup
extends PopupPanel

enum Placement {
	ABOVE_LEFT,
	ABOVE_CENTER,
	ABOVE_RIGHT,
	BELOW_LEFT,
	BELOW_CENTER,
	BELOW_RIGHT,
}

@export_multiline var popup_message: String = "Popup text":
	set(new_msg):
		popup_message = new_msg
		if is_node_ready():
			popup_message_label.text = popup_message if not popup_message.is_empty() else ""

@export var placement: Placement = Placement.ABOVE_RIGHT
@export var gap: float = 8.0
@export var screen_margin: float = 8.0
@export var auto_flip_vertical: bool = true

@export_custom(PROPERTY_HINT_LINK, "suffix:px") var minimum_popup_size: Vector2i = Vector2i(300, 150)

@export_group("Tail", "tail")
@export var tail_show: bool = true
@export var tail_width: float = 16.0
@export var tail_height: float = 8.0
@export var tail_corner_padding: float = 16.0

@export_group("Animation", "animate")
@export var animate_enabled: bool = true
@export var animate_duration: float = 0.16
@export var animate_slide_offset: float = 8.0

var _tween: Tween
var _is_closing: bool = false

@onready var popup_message_label: Label = %PopupMessage
@onready var content_margin: MarginContainer = %ContentMargin
@onready var tail: Polygon2D = %Tail

func _ready() -> void:
	popup_message_label.text = popup_message


func show_popup(target: Control = null) -> void:
	var anchor: Control = target if target != null else (get_parent() as Control)
	if anchor == null:
		push_warning("StarlingUIAnchorConfirmPopup: no valid control target provided or found.")
		return
	
	var is_above: bool = placement in [
		Placement.ABOVE_LEFT,
		Placement.ABOVE_CENTER,
		Placement.ABOVE_RIGHT,
	]
	
	_apply_tail_margin(is_above)
	reset_size()
	var popup_size: Vector2i = minimum_popup_size.max(get_contents_minimum_size())
	var anchor_rect: Rect2 = anchor.get_global_rect()
	var view_size: Vector2 = anchor.get_viewport().get_visible_rect().size
	
	var final_above: bool = is_above
	var pos_y: float = _calc_y(anchor_rect, popup_size.y, is_above)
	if auto_flip_vertical:
		if is_above and pos_y < screen_margin:
			final_above = false
			pos_y = _calc_y(anchor_rect, popup_size.y, false)
		elif not is_above and pos_y + popup_size.y > view_size.y - screen_margin:
			final_above = true
			pos_y = _calc_y(anchor_rect, popup_size.y, true)
	
	if final_above != is_above:
		_apply_tail_margin(final_above)
		reset_size()
		popup_size = minimum_popup_size.max(get_contents_minimum_size())
	
	var pos_x: float = 0.0
	match placement:
		Placement.ABOVE_LEFT, Placement.BELOW_LEFT:
			pos_x = anchor_rect.position.x
		Placement.ABOVE_CENTER, Placement.BELOW_CENTER:
			pos_x = anchor_rect.get_center().x - (popup_size.x / 2.0)
		Placement.ABOVE_RIGHT, Placement.BELOW_RIGHT:
			pos_x = anchor_rect.end.x - popup_size.x
	
	pos_x = clamp(pos_x, screen_margin, max(screen_margin, view_size.x - popup_size.x - screen_margin))
	pos_y = clamp(pos_y, screen_margin, max(screen_margin, view_size.y - popup_size.y - screen_margin))
	
	var tip_x: float = _update_tail(anchor_rect, pos_x, popup_size, final_above)
	
	popup(Rect2i(Vector2i(int(pos_x), int(pos_y)), popup_size))
	_animate_open(is_above, tip_x)


func hide_popup() -> void:
	if not animate_enabled or _is_closing:
		hide()
		return
	
	if _tween and _tween.is_valid():
		_tween.kill()
	_is_closing = true
	
	var fade_time: float = animate_duration * 0.75
	_tween = create_tween()\
			.set_parallel(true)\
			.set_trans(Tween.TRANS_CUBIC)\
			.set_ease(Tween.EASE_IN)
	_tween.tween_property(content_margin, "scale", Vector2(0.95, 0.95), fade_time)
	_tween.tween_property(content_margin, "modulate:a", 0.0, fade_time)
	_tween.tween_property(tail, "modulate:a", 0.0, fade_time)
	_tween.chain().tween_callback(func():
		_is_closing = false
		hide()
	)


func _animate_open(is_above: bool, tail_tip_x: float) -> void:
	if not animate_enabled:
		content_margin.modulate.a = 1.0
		tail.modulate.a = 1.0
		content_margin.scale = Vector2.ONE
		tail.scale = Vector2.ONE
		return
	
	if _tween and _tween.is_valid():
		_tween.kill()
	_is_closing = false
	
	var popup_size: Vector2 = Vector2(size)
	var pivot_y: float = popup_size.y if is_above else 0.0
	content_margin.pivot_offset = Vector2(tail_tip_x, pivot_y)
	
	var start_y: float = animate_slide_offset if is_above else -animate_slide_offset
	content_margin.position = Vector2(0, start_y)
	content_margin.scale = Vector2(0.92, 0.92)
	content_margin.modulate.a = 0.0
	tail.modulate.a = 0.0
	
	_tween = create_tween()\
			.set_parallel(true)\
			.set_trans(Tween.TRANS_CUBIC)\
			.set_ease(Tween.EASE_OUT)
	_tween.tween_property(content_margin, "position:y", 0.0, animate_duration)
	_tween.tween_property(content_margin, "scale", Vector2.ONE, animate_duration)
	_tween.tween_property(content_margin, "modulate:a", 1.0, animate_duration)
	_tween.tween_property(tail, "modulate:a", 1.0, animate_duration)


func _apply_tail_margin(is_above: bool) -> void:
	var pad: int = int(tail_height) if tail_show else 0
	content_margin.add_theme_constant_override("margin_top", 0 if is_above else pad)
	content_margin.add_theme_constant_override("margin_bottom", pad if is_above else 0)
	tail.visible = tail_show


func _calc_y(anchor_rect: Rect2, height: float, above: bool) -> float:
	if above:
		return anchor_rect.position.y - height - gap
	return anchor_rect.end.y + gap


func _update_tail(anchor_rect: Rect2, popup_x: float, popup_size: Vector2, is_above: bool) -> float:
	if not tail_show:
		return 0.0
	
	var local_target_x: float = anchor_rect.get_center().x - popup_x
	var min_x: float = tail_corner_padding + (tail_width / 2.0)
	var max_x: float = max(min_x, popup_size.x - tail_corner_padding - (tail_width / 2.0))
	var tip_x: float = clamp(local_target_x, min_x, max_x)
	
	var half_width: float = tail_width / 2.0
	if is_above:
		var base_y: float = popup_size.y - tail_height
		tail.polygon = PackedVector2Array([
			Vector2(tip_x - half_width, base_y),
			Vector2(tip_x + half_width, base_y),
			Vector2(tip_x, popup_size.y)
		])
	else:
		tail.polygon = PackedVector2Array([
			Vector2(tip_x - half_width, tail_height),
			Vector2(tip_x + half_width, tail_height),
			Vector2(tip_x, 0.0)
		])
		
	return tip_x
