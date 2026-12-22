class_name StarlingUIMainScoutScoutingPage
extends Control

@export var tab_container: TabContainer

@export_group("Pages", "page")
@export var page_start: StarlingUIMainScoutScoutingStartPage
@export var page_auton: StarlingUIMainScoutScoutingAutonPage
@export var page_teleop_root: StarlingUIMainScoutScoutingTeleopRootPage
@export var page_end: StarlingUIMainScoutScoutingEndPage

var scouting_record: StarlingScoutingRecord
var rebuilt_scouting_data: StarlingScoutingDataRebuilt


func start_scouting(scouting_match: StarlingMatch, scouting_team: StarlingTeam) -> void:	
	scouting_record = StarlingScoutingRecord.new()
	scouting_record.scouted_match = scouting_match.match_name
	scouting_record.scouted_team = scouting_team.team_number
	
	rebuilt_scouting_data = StarlingScoutingDataRebuilt.new()
	scouting_record.scouting_data = rebuilt_scouting_data
	
	scouting_match.scouting_records.set(scouting_team.team_number, scouting_record)
	
	page_start.start_scouting(rebuilt_scouting_data)
	page_auton.start_scouting(rebuilt_scouting_data)
	page_teleop_root.start_scouting(rebuilt_scouting_data)
	page_end.start_scouting(rebuilt_scouting_data)
	
	tab_container.current_tab = 0


func _on_notes_text_changed() -> void:
	scouting_record.notes = page_end.notes_content
