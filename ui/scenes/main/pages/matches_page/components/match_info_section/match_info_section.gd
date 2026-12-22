class_name StarlingUIMatchInfoSection
extends MarginContainer

@export var match_name_label: Label
@export var match_team_board: StarlingUIMatchTeamBoard


func set_data(match: StarlingMatch) -> void:
	match_name_label.text = match.match_name
	match_team_board.populate_list(match)
