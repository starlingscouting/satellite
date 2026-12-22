class_name StarlingUIMainTransferMatchConflictResolverPage
extends Control

signal match_selected(selected: int)

@export var team_slot_scene: PackedScene

@export_group("Station", "station")
@export var station_match_name_label: Label
@export var station_team_slot_container: HBoxContainer
@export var station_match_winner_label: Label
@export_group("Satellite", "satellite")
@export var satellite_match_name_label: Label
@export var satellite_team_slot_container: HBoxContainer
@export var satellite_match_winner_label: Label

var active_station_match: StarlingMatch
var active_satellite_match: StarlingMatch


func set_data(station_match: StarlingMatch, satellite_match: StarlingMatch) -> void:
	active_station_match = station_match
	active_satellite_match = satellite_match

	station_match_name_label.text = station_match.match_name
	satellite_match_name_label.text = satellite_match.match_name

	for child: Node in station_team_slot_container.get_children():
		child.queue_free()

	for child: Node in satellite_team_slot_container.get_children():
		child.queue_free()

	var total_station_red_teams: int = station_match.red_alliance.teams.size()
	var total_station_blue_teams: int = station_match.blue_alliance.teams.size()
	var total_station_teams: int = total_station_red_teams + total_station_blue_teams

	for team: int in station_match.red_alliance.teams:
		var team_slot: StarlingUITeamSlot = team_slot_scene.instantiate()
		team_slot.set_team(team, StarlingEnums.AllianceColor.RED, station_match.red_alliance.teams.find(team), total_station_teams - 1)
		station_team_slot_container.add_child(team_slot)
	
	for team: int in station_match.blue_alliance.teams:
		var team_slot: StarlingUITeamSlot = team_slot_scene.instantiate()
		team_slot.set_team(team, StarlingEnums.AllianceColor.BLUE, station_match.blue_alliance.teams.find(team), total_station_teams - 1)
		station_team_slot_container.add_child(team_slot)
	
	var total_satellite_red_teams: int = satellite_match.red_alliance.teams.size()
	var total_satellite_blue_teams: int = satellite_match.blue_alliance.teams.size()
	var total_satellite_teams: int = total_satellite_red_teams + total_satellite_blue_teams

	for team: int in satellite_match.red_alliance.teams:
		var team_slot: StarlingUITeamSlot = team_slot_scene.instantiate()
		team_slot.set_team(team, StarlingEnums.AllianceColor.RED, satellite_match.red_alliance.teams.find(team), total_satellite_teams - 1)
		satellite_team_slot_container.add_child(team_slot)
	
	for team: int in satellite_match.blue_alliance.teams:
		var team_slot: StarlingUITeamSlot = team_slot_scene.instantiate()
		team_slot.set_team(team, StarlingEnums.AllianceColor.BLUE, satellite_match.blue_alliance.teams.find(team), total_satellite_teams - 1)
		satellite_team_slot_container.add_child(team_slot)
	
	station_match_winner_label.text = "Winner: RED" if station_match.winning_alliance == StarlingEnums.AllianceColor.RED else "Winner: BLUE"
	satellite_match_winner_label.text = "Winner: RED" if satellite_match.winning_alliance == StarlingEnums.AllianceColor.RED else "Winner: BLUE"


func _on_select_station_match_pressed() -> void:
	match_selected.emit(1)


func _on_select_satellite_match_pressed() -> void:
	match_selected.emit(2)