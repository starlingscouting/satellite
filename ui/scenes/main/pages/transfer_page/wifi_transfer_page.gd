class_name StarlingUIMainTransferWifiTransferPage
extends Control

enum Page {
	INITIALIZING, 
	SCANNING,
	SELECT_STATION,
	TRANSFERRING,
}

signal transfer_complete(received_data: Dictionary)

@export var network_transfer_manager: StarlingNetworkTransferManager
@export var station_selector_card_scene: PackedScene
@export var station_list: VBoxContainer

@export_group("Pages", "page")
@export var page_initializing: Control
@export var page_scanning: Control
@export var page_select_station: Control
@export var page_transferring: Control

var device_discovered: bool = false:
	set(new_value):
		if not device_discovered and new_value and is_node_ready():
			_switch_to_page(Page.SELECT_STATION)
		device_discovered = new_value

@onready var pages: Dictionary[Page, Control] = {
	Page.INITIALIZING: page_initializing,
	Page.SCANNING: page_scanning,
	Page.SELECT_STATION: page_select_station,
	Page.TRANSFERRING: page_transferring,
}


func init_transfer() -> void:
	device_discovered = false
	_switch_to_page(Page.INITIALIZING)
	network_transfer_manager.start_satellite()


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_station_discovered(station: Dictionary) -> void:
	var station_card: StarlingUIStationSelectorCard = station_selector_card_scene.instantiate()
	station_card.set_data(station["name"])
	station_card.pressed.connect(_on_station_selected.bind(station))
	station_list.add_child(station_card)
	device_discovered = true


func _on_station_selected(station: Dictionary) -> void:
	network_transfer_manager.connect_to_station(station["ip"], station["port"])


func _on_found_stations(stations: Array[Dictionary]) -> void:
	for child: Control in station_list.get_children():
		child.queue_free()
	
	for station: Dictionary in stations:
		var station_card: StarlingUIStationSelectorCard = station_selector_card_scene.instantiate()
		station_card.set_data(station.get("name", "Unknown"))
		station_card.pressed.connect(_on_station_selected.bind(station))
		station_list.add_child(station_card)
		device_discovered = true


func _on_scanning() -> void:
	_switch_to_page(Page.SCANNING)


func _on_handshake_completed(_peer_info: Dictionary) -> void:
	_switch_to_page(Page.TRANSFERRING)


func _on_transfer_completed(_peer_info: Dictionary, received_data: Dictionary) -> void:
	StarlingSessionStorage.from_transfer_dict(received_data)
	transfer_complete.emit(received_data)
