class_name StarlingUIMainScoutScoutingTeleopRootPage
extends Control

@export var tab_container: TabContainer

@export_group("Pages", "teleop")
@export var teleop_page_1: StarlingUIMainScoutScoutingTeleopPage
@export var teleop_page_2: StarlingUIMainScoutScoutingTeleopPage
@export var teleop_page_3: StarlingUIMainScoutScoutingTeleopPage
@export var teleop_page_4: StarlingUIMainScoutScoutingTeleopPage
@export var teleop_page_5: StarlingUIMainScoutScoutingTeleopPage
@export var teleop_page_6: StarlingUIMainScoutScoutingTeleopPage

@onready var teleop_pages: Dictionary[int, StarlingUIMainScoutScoutingTeleopPage] = {
	1: teleop_page_1,
	2: teleop_page_2,
	3: teleop_page_3,
	4: teleop_page_4,
	5: teleop_page_5,
	6: teleop_page_6,
}


func start_scouting(scouting_data: StarlingScoutingDataRebuilt) -> void:
	tab_container.current_tab = 0
	for page: int in teleop_pages.keys():
		teleop_pages[page].start_scouting(scouting_data, page)
