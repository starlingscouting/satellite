class_name StarlingUILaunchpad
extends Control

enum Page {
	START,
	WIFI_TRANSFER,
}

@export_group("Pages", "page")
@export var page_start: Control
@export var page_wifi_transfer: StarlingUILaunchpadWifiTransferPage

@onready var pages: Dictionary[Page, Control] = {
	Page.START: page_start,
	Page.WIFI_TRANSFER: page_wifi_transfer,
}


func _ready() -> void:
	_switch_to_page(Page.START)


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_wifi_method_selected() -> void:
	_switch_to_page(Page.WIFI_TRANSFER)
	page_wifi_transfer.start_transfer_process()
