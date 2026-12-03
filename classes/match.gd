class_name StarlingMatch
extends RefCounted

const VERSION: int = 2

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
var red_alliance: StarlingMatchAlliance
var blue_alliance: StarlingMatchAlliance
var winning_alliance: StarlingEnums.AllianceColor
var start_timestamp: int
var end_timestamp: int
var scouting_records: Dictionary[int, StarlingScoutingRecord] = {}


static func from_transfer_dict(data: Dictionary) -> StarlingMatch:
	var match_obj: StarlingMatch = StarlingMatch.new()
	
	var match_identifier_data: Dictionary = data.get("match_identifier", {})
	if not match_identifier_data.is_empty():
		match_obj.match_identifier = StarlingMatchIdentifier.from_transfer_dict(match_identifier_data)
	else:
		return

	match_obj.winning_alliance = data.get("winning_alliance", StarlingEnums.AllianceColor.RED)
	match_obj.start_timestamp = data.get("start_timestamp", 0)
	match_obj.end_timestamp = data.get("end_timestamp", 0)
	
	var red_alliance_data: Dictionary = data.get("red_alliance", {})
	if not red_alliance_data.is_empty():
		match_obj.red_alliance = StarlingMatchAlliance.from_transfer_dict(red_alliance_data)
	var blue_alliance_data: Dictionary = data.get("blue_alliance", {})
	if not blue_alliance_data.is_empty():
		match_obj.blue_alliance = StarlingMatchAlliance.from_transfer_dict(blue_alliance_data)
	
	return match_obj


func to_transfer_dict() -> Dictionary:
	return {
		"version": VERSION,
		"match_identifier": match_identifier.to_transfer_dict() if match_identifier != null else {},
		"red_alliance": red_alliance.to_transfer_dict() if red_alliance != null else {},
		"blue_alliance": blue_alliance.to_transfer_dict() if blue_alliance != null else {},
		"winning_alliance": winning_alliance,
		"start_timestamp": start_timestamp,
		"end_timestamp": end_timestamp,
	}


func contains_team(team: StarlingTeam) -> bool:
	if (
		red_alliance.teams.has(team) or
		blue_alliance.teams.has(team)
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