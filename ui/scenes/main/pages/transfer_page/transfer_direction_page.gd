class_name StarlingUIMainTransferTransferDirectionPage
extends Control

signal direction_selected(direction: int)


func _on_from_satellite_button_pressed() -> void:
	direction_selected.emit(1)


func _on_to_satellite_button_pressed() -> void:
	direction_selected.emit(2)
