class_name StarlingUILaunchpadWifiTransferPage
extends Control

enum Page {
	STATION_SELECTION,
	WAITING,
}

@export_group("Pages", "page")
@export var page_station_selection: StarlingUILaunchpadWifiTransferStationSelectionPage
@export var page_waiting: Control

@onready var pages: Dictionary[Page, Control] = {
	Page.STATION_SELECTION: page_station_selection,
	Page.WAITING: page_waiting,
}


func start_transfer_process() -> void:
	_switch_to_page(Page.STATION_SELECTION)
	StarlingNetworkTransferManager.state_changed.connect(_on_network_transfer_state_changed)
	page_station_selection.start_station_selection()


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_network_transfer_state_changed(state: StarlingNetworkTransferManager.State) -> void:
	if state == StarlingNetworkTransferManager.State.TRANSFERRING:
		pass