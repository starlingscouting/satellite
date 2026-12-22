class_name StarlingUIMainScoutTeamSelectionPage
extends MarginContainer

signal team_selected(team: StarlingTeam)

@export var team_selector_card_scene: PackedScene
@export var team_list: VBoxContainer


func populate_list(match_obj: StarlingMatch) -> void:
	for child: Node in team_list.get_children():
		child.queue_free()
	
	for team_num: int in match_obj.red_alliance.teams:
		if team_num in match_obj.scouting_records.keys():
			continue
		var team: StarlingTeam = StarlingSessionStorage.teams.get(team_num)
		var team_card: StarlingUITeamSelectorCard = team_selector_card_scene.instantiate()
		team_card.set_data(team)
		team_card.pressed.connect(_on_team_selected.bind(team))
		team_list.add_child(team_card)
	
	for team_num: int in match_obj.blue_alliance.teams:
		if team_num in match_obj.scouting_records.keys():
			continue
		var team: StarlingTeam = StarlingSessionStorage.teams.get(team_num)
		var team_card: StarlingUITeamSelectorCard = team_selector_card_scene.instantiate()
		team_card.set_data(team)
		team_card.pressed.connect(_on_team_selected.bind(team))
		team_list.add_child(team_card)


func _on_team_selected(team: StarlingTeam) -> void:
	print("team ", team.team_number, " selected")
	team_selected.emit(team)
