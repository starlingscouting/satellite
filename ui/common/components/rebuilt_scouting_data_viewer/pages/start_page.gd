class_name StarlingRebuiltScoutingDataViewerStartPage
extends VBoxContainer

@export var driver_station_option: OptionButton


func set_data(scouting_data: StarlingScoutingDataRebuilt) -> void:
	driver_station_option.selected = clampi(scouting_data.driver_station - 1, 0, 2)
