class_name StarlingUILaunchpadWifiTransferStationSelectionPage
extends Control

signal station_selected(station_id: String)

enum Page {
	WAITING,
	LIST,
}

@export var station_selector_list: VBoxContainer
@export var station_selector_card_scene: PackedScene

@export_group("Pages", "page")
@export var page_waiting: Control
@export var page_list: Control

@onready var pages: Dictionary[Page, Control] = {
	Page.WAITING: page_waiting,
	Page.LIST: page_list,
}


func start_station_selection() -> void:
	_switch_to_page(Page.WAITING)
	StarlingNetworkTransferManager.init_transfer({ "type": "init" }, 5.0)
	var found_stations: Array[Dictionary] = await StarlingNetworkTransferManager.stations_found
	for child: Node in station_selector_list.get_children():
		child.queue_free()
	
	for station: Dictionary in found_stations:
		var station_card_instance: StarlingUIStationSelectorCard = station_selector_card_scene.instantiate()
		station_card_instance.set_data(station["station_name"])
		station_card_instance.pressed.connect(_on_station_selected.bind(station))
		station_selector_list.add_child(station_card_instance)


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_station_selected(station: Dictionary) -> void:
	StarlingNetworkTransferManager.select_station(station["station_id"])
	_switch_to_page(Page.WAITING)
