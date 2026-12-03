class_name StarlingUILaunchpadWifiTransferStationSelectionPage
extends Control

signal station_selected(station_id: String)

enum Page {
	WAITING,
	LIST,
}

@export_group("Pages", "page")
@export var page_waiting: Control
@export var page_list: Control

@onready var pages: Dictionary[Page, Control] = {
	Page.WAITING: page_waiting,
	Page.LIST: page_list,
}


func start_station_selection() -> void:
	_switch_to_page(Page.WAITING)
	StarlingNetworkTransferManager.init_transfer({}, 5.0)
	var found_stations: Array[Dictionary] = await StarlingNetworkTransferManager.stations_found


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true