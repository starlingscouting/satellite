class_name StarlingUIMatchTeamBoard
extends PanelContainer

@export var match_team_card_list: VBoxContainer
@export var match_team_card_scene: PackedScene
@export var rebuilt_scouting_data_viewer_window: StarlingRebuiltScoutingDataViewer


func populate_list(match: StarlingMatch) -> void:
	for child: Node in match_team_card_list.get_children():
		child.queue_free()
	
	for team_obj: StarlingTeam in StarlingSessionStorage.teams.values():
		if match.contains_team(team_obj):
			var team_card_instance: StarlingUIMatchTeamCard = match_team_card_scene.instantiate()
			team_card_instance.set_data(team_obj, match)
			team_card_instance.pressed.connect(_on_team_card_pressed.bind(match, team_obj))
			match_team_card_list.add_child(team_card_instance)


func _on_team_card_pressed(match_obj: StarlingMatch, team: StarlingTeam) -> void:
	var scouting_record: StarlingScoutingRecord = match_obj.scouting_records.get(team.team_number)
	if scouting_record:
		rebuilt_scouting_data_viewer_window.set_data(scouting_record)
		rebuilt_scouting_data_viewer_window.popup_centered()