class_name StarlingUICreateMatchWindow
extends Window

signal match_created

@export var comp_level_option: OptionButton
@export var match_number_spinbox: SpinBox

@export var red_1_team_number_edit: LineEdit
@export var red_2_team_number_edit: LineEdit
@export var red_3_team_number_edit: LineEdit
@export var blue_1_team_number_edit: LineEdit
@export var blue_2_team_number_edit: LineEdit
@export var blue_3_team_number_edit: LineEdit

var number_regex: RegEx = RegEx.new()

@onready var red_team_number_edits: Array[LineEdit] = [
	red_1_team_number_edit,
	red_2_team_number_edit,
	red_3_team_number_edit,
]

@onready var blue_team_number_edits: Array[LineEdit] = [
	blue_1_team_number_edit,
	blue_2_team_number_edit,
	blue_3_team_number_edit,
]


func _ready() -> void:
	number_regex.compile("^([1-9][0-9]*)?$")
	
	for edit: LineEdit in red_team_number_edits + blue_team_number_edits:
		edit.set_meta("old_text", "")
		edit.text_changed.connect(_on_team_number_edit.bind(edit))


func create_match() -> void:
	var match_obj: StarlingMatch = StarlingMatch.new()
	var match_identifier: StarlingMatchIdentifier = StarlingMatchIdentifier.new()
	
	match comp_level_option.selected:
		0:
			match_identifier.comp_level = StarlingMatchIdentifier.CompLevel.QUALIFICATION
		1:
			match_identifier.comp_level = StarlingMatchIdentifier.CompLevel.SEMIFINAL
		2:
			match_identifier.comp_level = StarlingMatchIdentifier.CompLevel.FINAL
	
	match_identifier.match_number = int(match_number_spinbox.value)
	
	match_obj.match_identifier = match_identifier
	
	match_obj.red_alliance = StarlingMatchAlliance.new()
	match_obj.blue_alliance = StarlingMatchAlliance.new()
	
	for edit: LineEdit in red_team_number_edits:
		print(edit.text)
		var team_num: int = int(edit.text)
		print(team_num)
		if team_num <= 0:
			return
		if not StarlingSessionStorage.teams.has(team_num):
			create_team(team_num)
		match_obj.red_alliance.teams.append(team_num)
	
	for edit: LineEdit in blue_team_number_edits:
		var team_num: int = int(edit.text)
		if team_num <= 0:
			return
		if not StarlingSessionStorage.teams.has(team_num):
			create_team(team_num)
		match_obj.blue_alliance.teams.append(team_num)
	
	StarlingSessionStorage.matches.set(match_obj.match_name, match_obj)
	
	#match_created.emit()
	
	print(match_obj.red_alliance.teams.size())
	print(match_obj.blue_alliance.teams.size())


func create_team(team_number: int) -> void:
	var team: StarlingTeam = StarlingTeam.new()
	team.team_name = "Unnamed team"
	team.team_number = team_number
	team.location = ""
	StarlingSessionStorage.teams.set(team.team_number, team)
	print("created team ", team_number)


func _on_team_number_edit(new_text: String, team_number_edit: LineEdit) -> void:
	if number_regex.search(new_text):
		team_number_edit.set_meta("old_text", new_text)
	else:
		var pos: int = team_number_edit.caret_column
		team_number_edit.text = team_number_edit.get_meta("old_text", "")
		team_number_edit.caret_column = max(0, pos - 1)
