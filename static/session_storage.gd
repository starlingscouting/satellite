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


func validate_storage(erase_invalid: bool = true) -> void:
	var invalid_teams: Array[int] = []

	for team_number: int in teams.keys():
		if team_number <= 0:
			push_warning("team number " + str(team_number) + " is not a valid team number.")
			invalid_teams.append(team_number)
			continue
		
		var team: StarlingTeam = teams.get(team_number)
		if not team:
			push_warning("team number " + str(team_number) + " does not have a team object assigned to it.")
			if erase_invalid:
				invalid_teams.append(team_number)
			continue
		
		if team.team_name.is_empty():
			push_warning("team number " + str(team_number) + " is missing a name. a default has been set.")
			team.team_name = "Team " + str(team_number)
		
		for note: StarlingTeamNote in team.notes:
			if note.author.is_empty():
				push_warning("team number " + str(team_number) + " contains a note without an author.")
				if erase_invalid:
					team.notes.erase(note)
				continue

			if not scouters.has(note.author):
				push_warning("team number " + str(team_number) + " contains a note whose author does not exist.")
				if erase_invalid:
					team.notes.erase(note)
				continue
			
			if note.team_number != team_number:
				push_warning("team number " + str(team_number) + " contains a note that does not belong to it.")
				if erase_invalid:
					team.notes.erase(note)
				else:
					team.notes.