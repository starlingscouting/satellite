class_name StarlingRebuiltScoutingDataViewerAutoPage
extends VBoxContainer

@export var left_starting_position_button: CheckBox
@export var fueled_from_outpost_button: CheckBox
@export var fueled_from_depot_button: CheckBox
@export var fueled_from_center_button: CheckBox
@export var scored_spinbox: SpinBox
@export var climb_level_spinbox: SpinBox


func set_data(scouting_data: StarlingScoutingDataRebuilt) -> void:
	left_starting_position_button.button_pressed = scouting_data.auton_data.left_starting_zone
	fueled_from_outpost_button.button_pressed = scouting_data.auton_data.fueled_from_outpost
	fueled_from_depot_button.button_pressed = scouting_data.auton_data.fueled_from_depot
	fueled_from_center_button.button_pressed = scouting_data.auton_data.fueled_from_center
	scored_spinbox.value = scouting_data.auton_data.scored
	climb_level_spinbox.value = scouting_data.auton_data.climb_level