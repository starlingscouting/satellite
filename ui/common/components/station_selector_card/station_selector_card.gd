class_name StarlingUIStationSelectorCard
extends PanelContainer

signal pressed()

@export var station_label: Label


func set_data(station_name: String) -> void:
	station_label.text = station_name


func _on_button_pressed() -> void:
	pressed.emit()
