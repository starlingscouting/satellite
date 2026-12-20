class_name StarlingUILaunchpad
extends Control

enum Page {
	LAUNCH_SOURCE,
	LOADING,
	LAUNCH_FROM_QR,
	LAUNCH_FROM_BLE,
	LAUNCH_FROM_WIFI,
	LAUNCH_FROM_FILE,
	SCOUTER_SELECT,
}

@export_group("Pages", "page")
@export var page_launch_source: StarlingUILaunchpadLaunchSourcePage
@export var page_loading: StarlingUILaunchpadLoadingPage
@export var page_launch_from_qr: Control
@export var page_launch_from_ble: Control
@export var page_launch_from_wifi: StarlingUILaunchpadLaunchFromWifiPage
@export var page_launch_from_file: StarlingUILaunchpadLaunchFromFilePage
@export var page_scouter_select: StarlingUILaunchpadScouterSelectPage

@onready var pages: Dictionary[Page, Control] = {
	Page.LAUNCH_SOURCE: page_launch_source,
	Page.LOADING: page_loading,
	Page.LAUNCH_FROM_QR: page_launch_from_qr,
	Page.LAUNCH_FROM_BLE: page_launch_from_ble,
	Page.LAUNCH_FROM_WIFI: page_launch_from_wifi,
	Page.LAUNCH_FROM_FILE: page_launch_from_file,
	Page.SCOUTER_SELECT: page_scouter_select,
}


func _ready() -> void:
	_switch_to_page(Page.LAUNCH_SOURCE)
	page_loading.set_process(false)


func _on_launch_source_selected(source: int) -> void:
	match source:
		1:
			_switch_to_page(Page.LAUNCH_FROM_QR)
		2:
			_switch_to_page(Page.LAUNCH_FROM_BLE)
		3:
			_switch_to_page(Page.LAUNCH_FROM_WIFI)
			page_launch_from_wifi.init_transfer()
		4:
			_switch_to_page(Page.LAUNCH_FROM_FILE)


func _to_dashboard() -> void:
	_switch_to_page(Page.LOADING)
	page_loading.start_loading()


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_initial_transfer_complete() -> void:
	page_scouter_select.set_data()
	_switch_to_page(Page.SCOUTER_SELECT)


func _on_scouter_selected() -> void:
	_to_dashboard()
