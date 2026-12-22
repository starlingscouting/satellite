class_name StarlingUIMainTransferPage
extends PanelContainer

signal going_back()

enum Page {
	TRANSFER_METHOD,
	TRANSFER_DIRECTION,
	WIFI_TRANSFER,
	QR_TRANSFER_INCOMING,
	QR_TRANSFER_OUTGOING,
	TEAM_CONFLICT_RESOLVER,
	MATCH_CONFLICT_RESOLVER,
	SCOUTING_RECORD_CONFLICT_RESOLVER,
	ERROR,
}

enum TransferMethod {
	QR_CODE,
	BLUETOOTH,
	WIFI,
	FILE,
}

@export var transfer_manager: StarlingTransferManager

@export_group("Pages", "page")
@export var page_transfer_method: StarlingUIMainTransferTransferMethodPage
@export var page_transfer_direction: StarlingUIMainTransferTransferDirectionPage
@export var page_wifi_transfer: StarlingUIMainTransferWifiTransferPage
@export var page_qr_transfer_incoming: StarlingUIMainTransferQRTransferIncomingPage
@export var page_qr_transfer_outgoing: StarlingUIMainTransferQRTransferOutgoingPage
@export var page_team_conflict_resolver: StarlingUIMainTransferTeamConflictResolverPage
@export var page_match_conflict_resolver: StarlingUIMainTransferMatchConflictResolverPage
@export var page_scouting_record_conflict_resolver: StarlingUIMainTransferScoutingRecordConflictResolverPage
@export var page_error: StarlingUIMainTransferErrorPage

var transfer_method: TransferMethod
var transfer_ongoing: bool = false

@onready var pages: Dictionary[Page, Control] = {
	Page.TRANSFER_METHOD: page_transfer_method,
	Page.TRANSFER_DIRECTION: page_transfer_direction,
	Page.WIFI_TRANSFER: page_wifi_transfer,
	Page.QR_TRANSFER_INCOMING: page_qr_transfer_incoming,
	Page.QR_TRANSFER_OUTGOING: page_qr_transfer_outgoing,
	Page.TEAM_CONFLICT_RESOLVER: page_team_conflict_resolver,
	Page.MATCH_CONFLICT_RESOLVER: page_match_conflict_resolver,
	Page.SCOUTING_RECORD_CONFLICT_RESOLVER: page_scouting_record_conflict_resolver,
	Page.ERROR: page_error,
}


func start_transfer() -> void:
	_switch_to_page(Page.TRANSFER_METHOD)


func error(message: String) -> void:
	page_error.set_data(message)
	_switch_to_page(Page.ERROR)


func _hide_all_pages() -> void:
	for page: Control in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages[page].visible = true


func _on_transfer_method_selected(method: StarlingUIMainTransferPage.TransferMethod) -> void:
	transfer_method = method
	match transfer_method:
		TransferMethod.QR_CODE:
			_switch_to_page(Page.TRANSFER_DIRECTION)
		TransferMethod.BLUETOOTH:
			pass
		TransferMethod.WIFI:
			_switch_to_page(Page.WIFI_TRANSFER)
			page_wifi_transfer.init_transfer()
		TransferMethod.FILE:
			_switch_to_page(Page.TRANSFER_METHOD)


func _on_transfer_direction_selected(direction: int) -> void:
	match direction:
		1:
			match transfer_method:
				TransferMethod.QR_CODE:
					_switch_to_page(Page.QR_TRANSFER_INCOMING)
					page_qr_transfer_incoming.init_transfer()
				TransferMethod.FILE:
					pass
		2:
			match transfer_method:
				TransferMethod.QR_CODE:
					_switch_to_page(Page.QR_TRANSFER_OUTGOING)
					page_qr_transfer_outgoing.begin_transfer()
				TransferMethod.FILE:
					pass


func _on_back_pressed() -> void:
	# TODO: ensure transfer is stopped before going back
	page_wifi_transfer.network_transfer_manager.reset()
	going_back.emit()


func _on_qr_transfer_from_satellite_data_received(data: Dictionary) -> void:
	# TODO: switch to loading screen
	transfer_manager.load_incoming_data(data)


func _on_wifi_data_received(incoming: Dictionary) -> void:
	transfer_manager.load_incoming_data(incoming)
	going_back.emit()


func _on_wifi_error(message: String) -> void:
	error(message)


func _on_team_conflict() -> void:
	_switch_to_page(Page.TEAM_CONFLICT_RESOLVER)


func _on_match_conflict() -> void:
	_switch_to_page(Page.MATCH_CONFLICT_RESOLVER)


func _on_scouting_record_conflict() -> void:
	_switch_to_page(Page.SCOUTING_RECORD_CONFLICT_RESOLVER)


func _on_error_validation_complete() -> void:
	_on_back_pressed()


func _on_wifi_transfer_complete(incoming_data: Dictionary) -> void:
	transfer_manager.load_incoming_data(incoming_data)
	page_wifi_transfer.network_transfer_manager.reset()


func _on_transfer_complete() -> void:
	going_back.emit()
