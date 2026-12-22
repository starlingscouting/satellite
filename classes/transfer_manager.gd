class_name StarlingTransferManager
extends Node

signal team_conflict()
signal match_conflict()
signal scouting_record_conflict()

signal transfer_complete

@export var team_conflict_resolver: StarlingUIMainTransferTeamConflictResolverPage
@export var match_conflict_resolver: StarlingUIMainTransferMatchConflictResolverPage
@export var scouting_record_conflict_resolver: StarlingUIMainTransferScoutingRecordConflictResolverPage


func load_incoming_data(incoming: Dictionary) -> void:
	var conflicting_data = StarlingSessionStorage.from_transfer_dict(incoming)
	
	var conflicting_teams: Dictionary[StarlingTeam, StarlingTeam] = conflicting_data.get("teams", {})
	var conflicting_matches: Dictionary[StarlingMatch, StarlingMatch] = conflicting_data.get("matches", {})
	var conflicting_scouting_records: Dictionary[StarlingScoutingRecord, StarlingScoutingRecord] = conflicting_data.get("scouting_records", {})

	var teams_to_keep: Array[StarlingTeam] = []
	var teams_to_overwrite: Array[StarlingTeam] = []
	var matches_to_keep: Array[StarlingMatch] = []
	var matches_to_overwrite: Array[StarlingMatch] = []
	var scouting_records_to_keep: Array[StarlingScoutingRecord] = []
	var scouting_records_to_overwrite: Array[StarlingScoutingRecord] = []

	for team: StarlingTeam in conflicting_teams.keys():
		team_conflict_resolver.set_data(team, conflicting_teams[team])
		team_conflict.emit()
		var resolver_response: int = await team_conflict_resolver.team_selected
		match resolver_response:
			1:
				teams_to_keep.append(team)
			2:
				teams_to_overwrite.append(conflicting_teams[team])
			_:
				push_error("unexpected response from team resolver: ", resolver_response)
	
	for match_obj: StarlingMatch in conflicting_matches.keys():
		match_conflict_resolver.set_data(match_obj, conflicting_matches[match_obj])
		match_conflict.emit()
		var resolver_response: int = await match_conflict_resolver.match_selected
		match resolver_response:
			1:
				matches_to_keep.append(match_obj)
			2:
				matches_to_overwrite.append(conflicting_matches[match_obj])
			_:
				push_error("unexpected response from match resolver: ", resolver_response)
	
	for scouting_record: StarlingScoutingRecord in conflicting_scouting_records.keys():
		scouting_record_conflict_resolver.set_data(scouting_record, conflicting_scouting_records[scouting_record])
		scouting_record_conflict.emit()
		var resolver_response: int = await scouting_record_conflict_resolver.record_selected # TODO: await conflict resolver response
		match resolver_response:
			1:
				scouting_records_to_keep.append(scouting_record)
			2:
				scouting_records_to_overwrite.append(conflicting_scouting_records[scouting_record])
			_:
				push_error("unexpected response from scouting record resolver: ", resolver_response)

	var data_to_load: Dictionary
	
	data_to_load.set("version", StarlingSessionStorage.VERSION)

	data_to_load.set("teams", [])
	data_to_load.set("matches", [])
	data_to_load.set("scouters", [])

	for team: StarlingTeam in teams_to_keep:
		data_to_load["teams"].append(team.to_transfer_dict())

	for match_obj: StarlingMatch in matches_to_keep:
		for scouting_record: StarlingScoutingRecord in scouting_records_to_overwrite:
			if scouting_record.scouted_match == match_obj.match_name:
				match_obj.scouting_records.set(scouting_record.scouted_team, scouting_record)
		
		data_to_load["matches"].append(match_obj.to_transfer_dict())
	
	for team: StarlingTeam in teams_to_overwrite:
		data_to_load["teams"].append(team.to_transfer_dict())
	
	for match_obj: StarlingMatch in matches_to_overwrite:
		for scouting_record: StarlingScoutingRecord in scouting_records_to_keep:
			if scouting_record.scouted_match == match_obj.match_name:
				match_obj.scouting_records.set(scouting_record.scouted_team, scouting_record)
		
		data_to_load["matches"].append(match_obj.to_transfer_dict())
	
	StarlingSessionStorage.from_transfer_dict(data_to_load, StarlingSessionStorage.ConflictResolutionMode.OVERWRITE_EXISTING)

	transfer_complete.emit()


static func from_save_file() -> Error:
	return await from_file("user://starling_temporary_storage.strl")


static func to_save_file() -> Error:
	return to_file("user://starling_temporary_storage.strl")


static func from_file(path: String, transfer_manager: StarlingTransferManager = null, as_init: bool = false) -> Error:
	if not FileAccess.file_exists(path):
		printerr("file does not exist.")
		return Error.ERR_FILE_NOT_FOUND
	
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		printerr("failed to open file for loading: ", FileAccess.get_open_error())
		return Error.ERR_FILE_CANT_OPEN
	
	var session_storage: Dictionary = file.get_var()

	if path == "user://starling_temporary_storage.strl" or as_init:
		StarlingSessionStorage.from_transfer_dict(session_storage)
	else:
		await transfer_manager.load_incoming_data(session_storage)

	return OK


static func to_file(path: String) -> Error:
	var session_storage: Dictionary = StarlingSessionStorage.to_transfer_dict()
	if session_storage.is_empty():
		printerr("could not create save file content.")
		return Error.ERR_INVALID_DATA


	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		printerr("failed to open file for saving: ", FileAccess.get_open_error())
		return Error.ERR_FILE_CANT_OPEN
	
	file.store_var(session_storage)

	return OK
