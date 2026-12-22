class_name StarlingUIMainTransferTransferMethodPage
extends Control

signal method_selected(method: StarlingUIMainTransferPage.TransferMethod)


func _on_qr_button_pressed() -> void:
	method_selected.emit(StarlingUIMainTransferPage.TransferMethod.QR_CODE)


func _on_bt_button_pressed() -> void:
	method_selected.emit(StarlingUIMainTransferPage.TransferMethod.BLUETOOTH)


func _on_wifi_button_pressed() -> void:
	method_selected.emit(StarlingUIMainTransferPage.TransferMethod.WIFI)


func _on_file_button_pressed() -> void:
	method_selected.emit(StarlingUIMainTransferPage.TransferMethod.FILE)

