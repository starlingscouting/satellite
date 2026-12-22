extends Node

## Modes for resolving conflict when using [method from_transfer_dict()].
enum ConflictResolutionMode {
	## The calling [StarlingTransferManager] will prompt the user to resolve a conflict if one exists.
	PROMPT,
	## If a conflict exists, the incoming data will overwrite the existing data.
	OVERWRITE_EXISTING,
}

const VERSION: int = 1

var teams: Dictionary[int, StarlingTeam] = {}
var matches: Dictionary[String, StarlingMatch] = {}
var scouters: Dictionary[String, StarlingScouter] = {}


## Loads data into storage. Returns conflicting data (which is empty if [param conflict_resolution_mode] is not set to [code]PROMPT[/code])
func from_transfer_dict(data: Dictionary, conflict_resolution_mode: ConflictResolutionMode = ConflictResolutionMode.PROMPT) -> Dictionary[String, Dictionary]:
	assert(data.get("version", 0) == VERSION, "cannot load storage from datatype version " + str(data.get("version", 0)))

	var team_data_array: Array = data.get("teams", [])
	var match_data_array: Array = data.get("matches", [])
	var scouter_data_array: Array = data.get("scouters", [])

	var conflicting_teams: Dictionary[StarlingTeam, StarlingTeam] = {}
	var conflicting_matches: Dictionary[StarlingMatch, StarlingMatch] = {}
	var conflicting_scouting_records: Dictionary[StarlingScoutingRecord, StarlingScoutingRecord] = {}

	for team_data: Dictionary in team_data_array:
		var team: StarlingTeam = StarlingTeam.from_transfer_dict(team_data)
		if team:
			if teams.has(team.team_number):
				var existing_team: StarlingTeam = teams[team.team_number]
				if team.team_name != existing_team.team_name:
					if conflict_resolution_mode == ConflictResolutionMode.OVERWRITE_EXISTING:
						existing_team.team_name = team.team_name
					elif conflict_resolution_mode == ConflictResolutionMode.PROMPT:
						conflicting_teams.set(existing_team, team)
						continue
				if team.location != existing_team.location:
					if conflict_resolution_mode == ConflictResolutionMode.OVERWRITE_EXISTING:
						existing_team.location = team.location
					elif conflict_resolution_mode == ConflictResolutionMode.PROMPT:
						conflicting_teams.set(existing_team, team)
						continue
				if team.avatar_image != existing_team.avatar_image:
					if conflict_resolution_mode == ConflictResolutionMode.OVERWRITE_EXISTING:
						existing_team.avatar_image = team.avatar_image
					elif conflict_resolution_mode == ConflictResolutionMode.PROMPT:
						conflicting_teams.set(existing_team, team)
						continue
				
				for note: StarlingTeamNote in team.notes.values():
					var matching_note: StarlingTeamNote
					for existing_note: StarlingTeamNote in existing_team.notes.values():
						if (
							note.author == existing_note.author
							and note.team_number == existing_note.team_number
							and note.note_content == existing_note.note_content
						):
							matching_note = existing_note
							break
					if matching_note:
						continue
					existing_team.notes.set(note.uuid, note)
			else:
				teams.set(team.team_number, team)
	
	for match_data: Dictionary in match_data_array:
		var match_obj: StarlingMatch = StarlingMatch.from_transfer_dict(match_data)
		if match_obj:
			if match_obj.match_identifier:
				if matches.has(match_obj.match_name):
					var existing_match: StarlingMatch = matches[match_obj.match_name]
					var existing_scouting_records: Array[int] = existing_match.scouting_records.keys()
					var scouting_records: Array[int] = match_obj.scouting_records.keys()

					for record: int in scouting_records:
						if existing_scouting_records.has(record):
							if existing_match.scouting_records[record].to_transfer_dict() != match_obj.scouting_records[record].to_transfer_dict():
								if conflict_resolution_mode == ConflictResolutionMode.OVERWRITE_EXISTING:
									existing_match.scouting_records[record] = match_obj.scouting_records[record]
								elif conflict_resolution_mode == ConflictResolutionMode.PROMPT:
									conflicting_scouting_records.set(existing_match.scouting_records[record], match_obj.scouting_records[record])
									continue
						else:
							existing_match.scouting_records.set(record, match_obj.scouting_records[record])
				else:
					matches.set(match_obj.match_name, match_obj)
	
	for scouter_data: Dictionary in scouter_data_array:
		var scouter: StarlingScouter = StarlingScouter.from_transfer_dict(scouter_data)
		if scouter:
			if not scouters.has(scouter.uuid):
				scouters.set(scouter.uuid, scouter)
		else:
			push_error("failed to import scouter: " + scouter_data.get("uuid", "(unknown uuid)"))

	validate_storage()

	return {
		"teams": conflicting_teams,
		"matches": conflicting_matches,
		"scouting_records": conflicting_scouting_records,
	}


## Returns storage as transfer dictionary.
func to_transfer_dict() -> Dictionary:
	var team_data_array: Array[Dictionary] = []
	
	for team: StarlingTeam in teams.values():
		if not team.validate_team(): continue
		team_data_array.append(team.to_transfer_dict())
	
	var match_data_array: Array[Dictionary] = []

	for match_obj: StarlingMatch in matches.values():
		if not match_obj.validate_match(): continue
		if not match_obj.match_identifier.validate_match_identifier(): continue
		match_data_array.append(match_obj.to_transfer_dict())
	
	var scouter_data_array: Array[Dictionary] = []

	for scouter: StarlingScouter in scouters.values():
		if not scouter.validate_scouter(): continue
		scouter_data_array.append(scouter.to_transfer_dict())
	
	return {
		"version": VERSION,
		"teams": team_data_array,
		"matches": match_data_array,
		"scouters": scouter_data_array,
	}


## Removes invalid data from storage.
func validate_storage() -> void:
	var invalid_teams: Array[int] = []
	for team_number: int in teams.keys():
		var team: StarlingTeam = teams.get(team_number)
		if team == null or not team.validate_team():
			invalid_teams.append(team_number)
	
	for invalid_team: int in invalid_teams:
		teams.erase(invalid_team)

	var invalid_matches: Array[String] = []
	for match_name: String in matches.keys():
		var match_obj: StarlingMatch = matches.get(match_name)
		if match_obj == null or not match_obj.validate_match():
			invalid_matches.append(match_name)
	
	for invalid_match: String in invalid_matches:
		matches.erase(invalid_match)
	
	var invalid_scouters: Array[String] = []
	for scouter_uuid: String in scouters.keys():
		var scouter: StarlingScouter = scouters.get(scouter_uuid)
		if scouter == null or not scouter.validate_scouter():
			invalid_scouters.append(scouter_uuid)
	
	for invalid_scouter: String in invalid_scouters:
		scouters.erase(invalid_scouter)


## !! Clears all data in session storage.
func relaunch() -> void:
	teams.clear()
	matches.clear()
	scouters.clear()


func _on_satellite_wifi_exchange(from_satellite_dict: Dictionary) -> Dictionary:
	from_transfer_dict(from_satellite_dict)
	return to_transfer_dict()
