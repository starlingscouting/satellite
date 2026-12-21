class_name StarlingUIMainScoutPage
extends PanelContainer

enum Page {
	MATCH_SELECTION,
	TEAM_SELECTION,
	SCOUTING,
}

@export_group("Pages", "page")
@export var page_match_selection: StarlingUIMainScoutMatchSelectionPage
@export var page_team_selection: StarlingUIMainScoutTeamSelectionPage
@export var page_scouting: Control

var active_scouting_match: StarlingMatch
var active_scouting_team: StarlingTeam

@onready var pages: Dictionary[Page, Control] = {
	Page.MATCH_SELECTION: page_match_selection,
	Page.TEAM_SELECTION: page_team_selection,
	Page.SCOUTING: page_scouting,
}


func start_scouting() -> void:
	page_match_selection.populate_list()
	_switch_to_page(Page.MATCH_SELECTION)


func _on_match_selected(match_obj: StarlingMatch) -> void:
	active_scouting_match = match_obj
	page_team_selection.populate_list(active_scouting_match)
	_switch_to_page(Page.TEAM_SELECTION)


func _on_team_selected(team: StarlingTeam) -> void:
	active_scouting_team = team


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		if page != null:
			page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true
