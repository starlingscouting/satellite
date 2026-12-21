class_name StarlingMatch
extends RefCounted

const VERSION: int = 3

var match_identifier: StarlingMatchIdentifier

var match_name: String:
	get:
		if match_identifier != null:
			var comp_level_str: String = ""
			match match_identifier.comp_level:
				StarlingMatchIdentifier.CompLevel.QUALIFICATION:
					comp_level_str = "Qual "
				StarlingMatchIdentifier.CompLevel.SEMIFINAL:
					comp_level_str = "Semi "
				StarlingMatchIdentifier.CompLevel.FINAL:
					comp_level_str = "Final "
			return comp_level_str + str(match_identifier.match_number)
		else:
			return ""
	set(new_name):
		var parts: PackedStringArray = new_name.split(" ")
		var comp_level: StarlingMatchIdentifier.CompLevel
		match parts[0]:
			"Qual":
				comp_level = StarlingMatchIdentifier.CompLevel.QUALIFICATION
			"Semi":
				comp_level = StarlingMatchIdentifier.CompLevel.SEMIFINAL
			"Final":
				comp_level = StarlingMatchIdentifier.CompLevel.FINAL
		var match_number: int = int(parts[1])
		if match_identifier != null and (match_identifier.comp_level != comp_level or match_identifier.match_number != match_number):
			push_error("cannot set match name to something that does not match the identifier.")
			return
		var new_match_identifier: StarlingMatchIdentifier = StarlingMatchIdentifier.new()
		new_match_identifier.comp_level = comp_level
		new_match_identifier.match_number = match_number
		match_identifier = new_match_identifier
		match_name = new_name

var red_alliance: StarlingMatchAlliance
var blue_alliance: StarlingMatchAlliance
var winning_alliance: StarlingEnums.AllianceColor
var start_timestamp: int
var end_timestamp: int
var scouting_records: Dictionary[int, StarlingScoutingRecord] = {}


static func from_tba_dict(data: Dictionary) -> StarlingMatch:
	if data.get("version", 0) != VERSION:
		push_error("cannot load match from datatype version " + str(data.get("version", 0)))
		return null
	
	var match_obj: StarlingMatch = StarlingMatch.new()
	
	if data.get("winning_alliance") == "blue":
		match_obj.winning_alliance = StarlingEnums.AllianceColor.BLUE
	else:
		match_obj.winning_alliance = StarlingEnums.AllianceColor.RED
	
	var alliances_data: Dictionary = data.get("alliances", {})
	if alliances_data.has("red"):
		var alliance_data: Dictionary = alliances_data["red"]
		match_obj.red_alliance = StarlingMatchAlliance.from_tba_dict(alliance_data)
	if alliances_data.has("blue"):
		var alliance_data: Dictionary = alliances_data["blue"]
		match_obj.blue_alliance = StarlingMatchAlliance.from_tba_dict(alliance_data)
	
	return match_obj


static func from_transfer_dict(data: Dictionary) -> StarlingMatch:
	var match_obj: StarlingMatch = StarlingMatch.new()
	
	match_obj.match_name = data.get("match_name", "")

	match_obj.winning_alliance = data.get("winning_alliance", StarlingEnums.AllianceColor.RED)
	match_obj.start_timestamp = data.get("start_timestamp", 0)
	match_obj.end_timestamp = data.get("end_timestamp", 0)
	
	var red_alliance_data: Dictionary = data.get("red_alliance", {})
	if not red_alliance_data.is_empty():
		match_obj.red_alliance = StarlingMatchAlliance.from_transfer_dict(red_alliance_data)
	var blue_alliance_data: Dictionary = data.get("blue_alliance", {})
	if not blue_alliance_data.is_empty():
		match_obj.blue_alliance = StarlingMatchAlliance.from_transfer_dict(blue_alliance_data)
	
	var scouting_records_data: Dictionary = data.get("scouting_records", {})
	print("keys: ", scouting_records_data.keys())

	if not scouting_records_data.is_empty():
		for scouting_record_team_number: int in scouting_records_data.keys():
			var scouting_record_data: Dictionary = scouting_records_data[scouting_record_team_number]
			var scouting_record: StarlingScoutingRecord = StarlingScoutingRecord.from_transfer_dict(scouting_record_data)
			if scouting_record.scouted_match:
				match_obj.scouting_records.set(scouting_record_team_number, scouting_record)
			else:
				printerr("failed to import scouting record for team ", str(scouting_record_team_number), " in match ", match_obj.match_name)
				continue
	
	print("scouting records: ", str(match_obj.scouting_records.keys().size()))
	return match_obj


func to_transfer_dict() -> Dictionary:
	var scouting_records_data: Dictionary[int, Dictionary] = {}

	for scouting_record_team_number: int in scouting_records.keys():
		var scouting_record: StarlingScoutingRecord = scouting_records[scouting_record_team_number]
		var scouting_record_data: Dictionary = scouting_record.to_transfer_dict()
		scouting_records_data.set(scouting_record_team_number, scouting_record_data)

	return {
		"version": VERSION,
		"match_name": match_name,
		"red_alliance": red_alliance.to_transfer_dict() if red_alliance != null else {},
		"blue_alliance": blue_alliance.to_transfer_dict() if blue_alliance != null else {},
		"winning_alliance": winning_alliance,
		"start_timestamp": start_timestamp,
		"end_timestamp": end_timestamp,
		"scouting_records": scouting_records_data,
	}


func contains_team(team: StarlingTeam) -> bool:
	if (
		red_alliance.teams.has(team.team_number) or
		blue_alliance.teams.has(team.team_number)
	):
		return true
	return false


func validate_match() -> bool:
	if not red_alliance.validate_match_alliance(): return false
	if not blue_alliance.validate_match_alliance(): return false

	var invalid_scouting_records: Array[int] = []

	for scouting_record_team_number: int in scouting_records.keys():
		if scouting_record_team_number <= 0:
			invalid_scouting_records.append(scouting_record_team_number)
			continue
		if not StarlingSessionStorage.teams.has(scouting_record_team_number):
			invalid_scouting_records.append(scouting_record_team_number)
			continue
		var scouting_record: StarlingScoutingRecord = scouting_records.get(scouting_record_team_number)
		if scouting_record == null or not scouting_record.validate_scouting_record():
			invalid_scouting_records.append(scouting_record_team_number)
			continue
	
	for invalid_scouting_record: int in invalid_scouting_records:
		scouting_records.erase(invalid_scouting_record)

	return true
