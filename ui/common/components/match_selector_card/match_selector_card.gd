class_name StarlingUIMatchSelectorCard
extends PanelContainer

signal pressed()

@export var team_slot_container: HBoxContainer
@export var team_slot_scene: PackedScene

@export var match_name_label: Label
@export var match_scouting_status_label: Label


func set_data(match_obj: StarlingMatch, team: int = -1) -> void:
	match_name_label.text = match_obj.match_name
	
	var total_red_teams: int = match_obj.red_alliance.teams.size()
	var total_blue_teams: int = match_obj.blue_alliance.teams.size()
	var total_teams: int = total_red_teams + total_blue_teams
	
	if team < 0:
		match_scouting_status_label.text = "%d of %d teams scouted" % [match_obj.scouting_records.size(), total_teams]
	else:
		match_scouting_status_label.text = "Scouted" if match_obj.scouting_records.has(team) else "Not scouted"
	
	for child: Node in team_slot_container.get_children():
		child.queue_free()
	
	for competing_team_number: int in match_obj.red_alliance.teams:
		var competing_team: StarlingTeam = StarlingSessionStorage.teams.get(competing_team_number)
		var team_slot_instance: StarlingUITeamSlot = team_slot_scene.instantiate()
		var team_index: int = match_obj.red_alliance.teams.find(competing_team_number)
		team_slot_instance.set_team(competing_team.team_number, StarlingEnums.AllianceColor.RED, team_index, total_teams - 1)
		if competing_team_number == team:
			team_slot_instance.set_highlighted(true)
		team_slot_container.add_child(team_slot_instance)
	
	for competing_team_number: int in match_obj.blue_alliance.teams:
		var competing_team: StarlingTeam = StarlingSessionStorage.teams.get(competing_team_number)
		var team_slot_instance: StarlingUITeamSlot = team_slot_scene.instantiate()
		var team_index: int = match_obj.blue_alliance.teams.find(competing_team_number) + total_red_teams
		team_slot_instance.set_team(competing_team.team_number, StarlingEnums.AllianceColor.BLUE, team_index, total_teams - 1)
		if competing_team_number == team:
			team_slot_instance.set_highlighted(true)
		team_slot_container.add_child(team_slot_instance)


func _on_button_pressed() -> void:
	pressed.emit()
