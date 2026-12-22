class_name StarlingUIMainScoutScoutingPage
extends Control

enum Page {
	START,
	AUTON,
	TELEOP_1,
	TELEOP_2,
	TELEOP_3,
	TELEOP_4,
	TELEOP_5,
	END,
}

@export_group("Pages", "page")
@export var page_start: StarlingUIMainScoutScoutingStartPage
@export var page_auton: Control
@export var page_teleop_1: Control
@export var page_teleop_2: Control
@export var page_teleop_3: Control
@export var page_teleop_4: Control
@export var page_teleop_5: Control
@export var page_end: Control

var scouting_record: StarlingScoutingRecord
var rebuilt_scouting_data: StarlingScoutingDataRebuilt

@onready var pages: Dictionary[Page, Control] = {
	Page.START: page_start,
	Page.AUTON: page_auton,
	Page.TELEOP_1: page_teleop_1,
	Page.TELEOP_2: page_teleop_2,
	Page.TELEOP_3: page_teleop_3,
	Page.TELEOP_4: page_teleop_4,
	Page.TELEOP_5: page_teleop_5,
	Page.END: page_end,
}


func start_scouting(scouting_match: StarlingMatch, scouting_team: StarlingTeam) -> void:
	scouting_record = StarlingScoutingRecord.new()
	rebuilt_scouting_data = StarlingScoutingDataRebuilt.new()
	scouting_record.scouted_match = scouting_match.match_name
	scouting_record.scouted_team = scouting_team.team_number
	scouting_record.scouting_data = rebuilt_scouting_data
	_switch_to_page(Page.START)


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		if page != null:
			page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true
