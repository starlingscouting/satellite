extends Node

const VERSION: int = 1

var teams: Dictionary[int, StarlingTeam] = {}
var matches: Dictionary[StarlingMatchIdentifier, StarlingMatch] = {}
var scouters: Dictionary[String, StarlingScouter] = {}


func from_transfer_dict(data: Dictionary) -> void:
	if data.get("version", 0) != VERSION:
		push_error("cannot load storage from datatype version " + str(data.get("version", 0)))
		return

	var team_data_array: Array[Dictionary] = data.get("teams", [])
	var match_data_array: Array[Dictionary] = data.get("matches", [])
	var scouter_data_array: Array[Dictionary] = data.get("scouters", [])

	for team_data: Dictionary in team_data_array:
		var team: StarlingTeam = StarlingTeam.from_transfer_dict(team_data)
		if team:
			if teams.has(team.team_number):
				# TODO: merge
				pass
			else:
				teams.set(team.team_number, team)
	
	for match_data: Dictionary in match_data_array:
		var match_obj: StarlingMatch = StarlingMatch.from_transfer_dict(match_data)
		if match_obj:
			if match_obj.match_identifier:
				if matches.has(match_obj.match_identifier):
					# TODO: merge
					pass
				else:
					matches.set(match_obj.match_identifier, match_obj)
	
	for scouter_data: Dictionary in scouter_data_array:
		var scouter: StarlingScouter = StarlingScouter.from_transfer_dict(scouter_data)
		if scouter:
			if scouters.has(scouter.uuid):
				if scouters[scouter.uuid].scouter_name == scouter.scouter_name:
					# TODO: merge
					pass
				else:
					continue
			else:
				scouters.set(scouter.uuid, scouter)
		else:
			push_error("failed to import scouter: " + scouter_data.get("uuid", "(unknown uuid)"))
	
	validate_storage()


func validate_storage() -> void:
	var invalid_teams: Array[int] = []
	for team_number: int in teams.keys():
		var team: StarlingTeam = teams.get(team_number)
		if team == null or not team.validate_team():
			invalid_teams.append(team_number)
	
	for invalid_team: int in invalid_teams:
		teams.erase(invalid_team)
	
	var invalid_match_identifiers: Array[StarlingMatchIdentifier] = []
	for match_identifier: StarlingMatchIdentifier in matches.keys():
		if not match_identifier.validate_match_identifier():
			invalid_match_identifiers.append(match_identifier)
	
	for invalid_match_identifier: StarlingMatchIdentifier in invalid_match_identifiers:
		matches.erase(invalid_match_identifier)

	var invalid_matches: Array[StarlingMatchIdentifier] = []
	for match_identifier: StarlingMatchIdentifier in matches.keys():
		var match_obj: StarlingMatch = matches.get(match_identifier)
		if match_obj == null or not match_obj.validate_match():
			invalid_matches.append(match_identifier)
	
	for invalid_match: StarlingMatchIdentifier in invalid_matches:
		matches.erase(invalid_match)
	
	var invalid_scouters: Array[String] = []
	for scouter_uuid: String in scouters.keys():
		var scouter: StarlingScouter = scouters.get(scouter_uuid)
		if scouter == null or not scouter.validate_scouter():
			invalid_scouters.append(scouter_uuid)
	
	for invalid_scouter: String in invalid_scouters:
		scouters.erase(invalid_scouter)