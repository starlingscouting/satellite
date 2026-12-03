class_name StarlingUILaunchpadWifiTransferPage
extends Control

enum Page {
	STATION_SELECTION,
}

@export_group("Pages", "page")
@export var page_station_selection: Control

@onready var pages: Dictionary[Page, Control] = {
	Page.STATION_SELECTION: page_station_selection,
}


func start_transfer_process() -> void:
	_switch_to_page(Page.STATION_SELECTION)


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true