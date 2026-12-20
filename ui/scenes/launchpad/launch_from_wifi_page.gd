class_name StarlingUILaunchpadLaunchFromWifiPage
extends Control

enum Page {
	SCANNING,
	SELECT_STATION,
	TRANSFERRING,
}

@export var station_selector_card_scene: PackedScene
@export var station_list: VBoxContainer

@export_group("Pages", "page")
@export var page_scanning: Control
@export var page_select_station: Control
@export var page_transferring: Control

var device_discovered: bool = false:
	set(new_value):
		if not device_discovered and new_value and is_node_ready():
			_switch_to_page(Page.SELECT_STATION)
		device_discovered = new_value

@onready var pages: Dictionary[Page, Control] = {
	Page.SCANNING: page_scanning,
	Page.SELECT_STATION: page_select_station,
	Page.TRANSFERRING: page_transferring,
}


func init_transfer() -> void:
	device_discovered = false
	_switch_to_page(Page.SCANNING)
	StarlingNetworkTransferManager.station_found.connect(_on_station_discovered)
	StarlingNetworkTransferManager.start_scan()


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_station_discovered(station: Dictionary) -> void:
	var station_card: StarlingUIStationSelectorCard = station_selector_card_scene.instantiate()
	station_card.set_data(station["station_name"])
	station_card.pressed.connect(_on_station_selected.bind(station))
	station_list.add_child(station_card)
	device_discovered = true


func _on_station_selected(station: Dictionary) -> void:
	print("discovered ", station["station_name"])
	pass
