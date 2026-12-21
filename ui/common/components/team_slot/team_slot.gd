class_name StarlingUITeamSlot
extends PanelContainer

@export var team_number_label: Label


func set_team(team: int, alliance: StarlingEnums.AllianceColor, index: int = 0, end_index: int = 5) -> void:
	var base_style: StyleBoxFlat = get_theme_stylebox("panel")
	var current_style: StyleBoxFlat = base_style.duplicate()
	
	team_number_label.text = str(team)
	if alliance == StarlingEnums.AllianceColor.RED:
		current_style.bg_color = Color(0.627, 0.0, 0.0, 1.0)
	elif alliance == StarlingEnums.AllianceColor.BLUE:
		current_style.bg_color = Color(0.0, 0.412, 1.0, 1.0)
	elif alliance == StarlingEnums.AllianceColor.NEUTRAL:
		current_style.bg_color = Color(0.353, 0.345, 0.345, 1.0)
	
	if index == 0:
		current_style.set_corner_radius(CORNER_TOP_LEFT, 8)
		current_style.set_corner_radius(CORNER_BOTTOM_LEFT, 8)
	if index == end_index:
		current_style.set_corner_radius(CORNER_TOP_RIGHT, 8)
		current_style.set_corner_radius(CORNER_BOTTOM_RIGHT, 8)
	
	add_theme_stylebox_override("panel", current_style)


func set_highlighted(enabled: bool) -> void:
	var bold_font_variation: FontVariation = FontVariation.new()
	bold_font_variation.variation_embolden = 0.5 if enabled else 0.0
	team_number_label.add_theme_font_override("font", bold_font_variation)
