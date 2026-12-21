class_name StarlingRebuiltScoutingDataViewerEndPage
extends VBoxContainer

@export var final_climb_level_spinbox: SpinBox
@export var fouls_spinbox: SpinBox


func set_data(scouting_data: StarlingScoutingDataRebuilt) -> void:
	final_climb_level_spinbox.value = scouting_data.final_climb_level
	fouls_spinbox.value = scouting_data.fouls
