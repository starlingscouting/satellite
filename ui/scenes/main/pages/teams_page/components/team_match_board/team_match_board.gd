class_name StarlingUITeamMatchBoard
extends PanelContainer

@export var match_list: VBoxContainer
@export var match_selector_card_scene: PackedScene
@export var rebuilt_scouting_data_viewer_window: StarlingRebuiltScoutingDataViewer


func populate_list(team: StarlingTeam) -> void:
	for child: Node in match_list.get_children():
		child.queue_free()
	
	for match_obj: StarlingMatch in StarlingSessionStorage.matches.values():
		if match_obj.contains_team(team):
			var match_card: StarlingUIMatchSelectorCard = match_selector_card_scene.instantiate()
			match_card.set_data(match_obj, team.team_number)
			match_card.pressed.connect(_on_match_card_pressed.bind(match_obj, team))
			match_list.add_child(match_card)


func _on_match_card_pressed(match_obj: StarlingMatch, team: StarlingTeam) -> void:
	var scouting_record: StarlingScoutingRecord = match_obj.scouting_records.get(team.team_number)
	if scouting_record:
		rebuilt_scouting_data_viewer_window.set_data(scouting_record)
		rebuilt_scouting_data_viewer_window.popup_centered()
