class_name StarlingUITeamMatchBoard
extends PanelContainer

@export var team_match_card_list: VBoxContainer
@export var team_match_card_scene: PackedScene
@export var rebuilt_scouting_data_viewer_window: StarlingRebuiltScoutingDataViewer


func populate_list(team: StarlingTeam) -> void:
	for child: Node in team_match_card_list.get_children():
		child.queue_free()
	
	for match_obj: StarlingMatch in StarlingSessionStorage.matches.values():
		if match_obj.contains_team(team):
			var match_card_instance: StarlingUITeamMatchCard = team_match_card_scene.instantiate()
			match_card_instance.set_data(match_obj, team)
			match_card_instance.pressed.connect(_on_match_card_pressed.bind(match_obj, team))
			team_match_card_list.add_child(match_card_instance)


func _on_match_card_pressed(match_obj: StarlingMatch, team: StarlingTeam) -> void:
	var scouting_record: StarlingScoutingRecord = match_obj.scouting_records.get(team.team_number)
	if scouting_record:
		rebuilt_scouting_data_viewer_window.set_data(scouting_record)
		rebuilt_scouting_data_viewer_window.popup_centered()