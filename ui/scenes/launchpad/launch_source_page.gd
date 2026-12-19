class_name StarlingUILaunchpadLaunchSourcePage
extends Control

signal launch_source_selected(source: int)


func _on_start_from_qr_code_pressed() -> void:
	launch_source_selected.emit(1)


func _on_start_from_ble_pressed() -> void:
	launch_source_selected.emit(2)


func _on_start_from_wifi_pressed() -> void:
	launch_source_selected.emit(3)


func _on_start_from_file_pressed() -> void:
	launch_source_selected.emit(4)
