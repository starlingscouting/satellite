class_name StarlingUIMainScoutScoutingAutonPage
extends Control

@export var left_starting_zone_button: CheckBox
@export var fueled_from_outpost_button: CheckBox
@export var fueled_from_depot_button: CheckBox
@export var fueled_from_center_button: CheckBox
@export var scored_points_spinbox: SpinBox
@export var climb_level_slider: HSlider
@export var climb_level_label: Label

var auton_data: StarlingScoutingDataRebuilt.StarlingScoutingDataRebuiltAuto


func start_scouting(scouting_data: StarlingScoutingDataRebuilt) -> void:
	auton_data = scouting_data.auton_data
	
	left_starting_zone_button.button_pressed = auton_data.left_starting_zone
	
	fueled_from_outpost_button.button_pressed = auton_data.fueled_from_outpost
	fueled_from_depot_button.button_pressed = auton_data.fueled_from_depot
	fueled_from_center_button.button_pressed = auton_data.fueled_from_center
	
	scored_points_spinbox.value = auton_data.scored
	
	climb_level_slider.value = auton_data.climb_level
	climb_level_label.text = str("Level ", auton_data.climb_level)


func _on_left_starting_zone_toggled(toggled_on: bool) -> void:
	auton_data.left_starting_zone = toggled_on


func _on_fueled_from_outpost_toggled(toggled_on: bool) -> void:
	fueled_from_outpost_button.button_pressed = toggled_on


func _on_fueled_from_depot_toggled(toggled_on: bool) -> void:
	fueled_from_depot_button.button_pressed = toggled_on


func _on_fueled_from_center_toggled(toggled_on: bool) -> void:
	fueled_from_center_button.button_pressed = toggled_on


func _on_scored_points_changed(value: float) -> void:
	auton_data.scored = int(value)


func _on_climb_level_changed(value_changed: bool) -> void:
	if value_changed:
		auton_data.climb_level = int(climb_level_slider.value)
		climb_level_label.text = str("Level ", auton_data.climb_level)
