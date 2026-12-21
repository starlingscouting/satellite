class_name StarlingUICreateTeamWindow
extends Window

signal team_created()

@export var team_name_edit: LineEdit
@export var team_number_edit: LineEdit
@export var team_location_edit: LineEdit

var number_regex: RegEx = RegEx.new()
var old_number_text: String = ""


func _ready() -> void:
	number_regex.compile("^([1-9][0-9]*)?$")


func create_team() -> void:
	var team: StarlingTeam = StarlingTeam.new()
	team.team_name = team_name_edit.text
	team.team_number = int(team_number_edit.text) if team_number_edit.text != "" else 0
	team.location = team_location_edit.text
	StarlingSessionStorage.teams.set(team.team_number, team)
	team_created.emit()
	hide()


func _on_team_number_edit(new_text: String) -> void:
	if number_regex.search(new_text):
		old_number_text = new_text
	else:
		var pos: int = team_number_edit.caret_column
		team_number_edit.text = old_number_text
		team_number_edit.caret_column = max(0, pos - 1)
