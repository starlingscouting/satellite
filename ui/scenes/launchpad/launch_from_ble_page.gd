class_name StarlingUILaunchpadLaunchFromBlePage
extends Control

signal transfer_complete
signal transfer_error(message: String)

enum Page {
	SCANNING,
	SELECT_STATION,
	TRANSFERRING,
}

@export var ble_central_manager: StarlingBleCentralManager
@export var station_selector_card_scene: PackedScene
@export var station_list: VBoxContainer

@export_group("Pages", "page")
@export var page_scanning: Control
@export var page_select_station: Control
@export var page_transferring: Control

@onready var pages: Dictionary[Page, Control] = {
	Page.SCANNING: page_scanning,
	Page.SELECT_STATION: page_select_station,
	Page.TRANSFERRING: page_transferring,
}


func init_transfer() -> void:
	pass


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_ble_error(message: String) -> void:
	transfer_error.emit(message)
	ble_central_manager.queue_free()


func _on_connected(id: String) -> void:
	pass # Replace with function body.


func _on_device_discovered(id: String, name: String, rssi: int) -> void:
	pass # Replace with function body.


func _on_disconnected(id: String) -> void:
	pass # Replace with function body.


func _on_notification_received(device_id: String, char_uuid: String, data: PackedByteArray) -> void:
	pass # Replace with function body.


func _on_read_completed(device_id: String, char_uuid: String, data: PackedByteArray) -> void:
	pass # Replace with function body.
