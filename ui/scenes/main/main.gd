class_name StarlingUIMain
extends Control

enum Page {
	HOME,
	SCOUT,
	TEAMS,
	MATCHES,
	TRANSFER,
	SETTINGS,
}

@export var scouter_name_label: Label

@export_group("Pages", "page")
@export var page_home: StarlingUIMainHomePage
@export var page_scout: StarlingUIMainScoutPage
@export var page_teams: StarlingUIMainTeamsPage
@export var page_matches: Control
@export var page_transfer: Control
@export var page_settings: Control


@onready var pages: Dictionary[Page, Control] = {
	Page.HOME: page_home,
	Page.SCOUT: page_scout,
	Page.TEAMS: page_teams,
	Page.MATCHES: page_matches,
	Page.TRANSFER: page_transfer,
}


func _ready() -> void:
	_switch_to_page(Page.HOME)
	var active_scouter: StarlingScouter = StarlingSessionConfig.active_scouter
	var scouter_name: String = "Unknown scouter"
	if active_scouter != null:
		scouter_name = active_scouter.scouter_name
	scouter_name_label.text = scouter_name


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		if page != null:
			page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages.get(page).visible = true


func _on_home_going_to_scout() -> void:
	_switch_to_page(Page.SCOUT)
	page_scout.start_scouting()


func _on_home_going_to_teams() -> void:
	_switch_to_page(Page.TEAMS)
	page_teams.populate_teams_list()


func _on_home_going_to_matches() -> void:
	_switch_to_page(Page.MATCHES)
	page_matches.populate_matches_list()


func _on_home_going_to_transfer() -> void:
	_switch_to_page(Page.TRANSFER)
	page_transfer.start_transfer()


func _on_scout_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_teams_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_matches_going_back() -> void:
	_switch_to_page(Page.HOME)


func _on_transfer_going_back() -> void:
	_switch_to_page(Page.HOME)
