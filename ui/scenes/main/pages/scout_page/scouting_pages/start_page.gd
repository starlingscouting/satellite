class_name StarlingUIMainScoutScoutingStartPage
extends Control

@export var driver_station_spinbox: SpinBox

var scouting_data: StarlingScoutingDataRebuilt


func start_scouting(new_scouting_data: StarlingScoutingDataRebuilt) -> void:
	scouting_data = new_scouting_data
	scouting_data.driver_station = max(1, scouting_data.driver_station)
	driver_station_spinbox.value = scouting_data.driver_station - 1
	driver_station_spinbox.value_changed.connect(_on_driver_station_changed)


func _on_driver_station_changed(new_value: float) -> void:
	driver_station_spinbox.value = int(new_value)
