class_name StarlingRebuiltScoutingDataViewerTeleopPage
extends VBoxContainer

@export var page_label: Label
@export var red_hub_button: CheckBox
@export var blue_hub_button: CheckBox
@export var entered_center_from_bump_button: CheckBox
@export var exited_center_from_bump_button: CheckBox
@export var entered_center_from_trench_button: CheckBox
@export var exited_center_from_trench_button: CheckBox
@export var fueled_from_outpost_button: CheckBox
@export var fueled_from_depot_button: CheckBox
@export var fueled_from_center_button: CheckBox
@export var scored_while_still_button: CheckBox
@export var scored_while_moving_button: CheckBox
@export var scored_spinbox: SpinBox
@export var got_stuck_button: CheckBox
@export var got_unstuck_button: CheckBox


func set_data(scouting_data: StarlingScoutingDataRebuilt, phase: int) -> void:
	var phase_data := scouting_data.teleop_data[phase]
	page_label.text = "Teleop phase " + str(phase)
	red_hub_button.button_pressed = phase_data.red_hub_active
	blue_hub_button.button_pressed = phase_data.blue_hub_active
	entered_center_from_bump_button.button_pressed = phase_data.entered_center_through_bump
	exited_center_from_bump_button.button_pressed = phase_data.exited_center_through_bump
	entered_center_from_trench_button.button_pressed = phase_data.entered_center_through_trench
	exited_center_from_trench_button.button_pressed = phase_data.exited_center_through_trench
	fueled_from_outpost_button.button_pressed = phase_data.fueled_from_outpost
	fueled_from_depot_button.button_pressed = phase_data.fueled_from_depot
	fueled_from_center_button.button_pressed = phase_data.fueled_from_center
	scored_while_still_button.button_pressed = phase_data.scored_while_still
	scored_while_moving_button.button_pressed = phase_data.scored_while_moving
	scored_spinbox.value = phase_data.scored
	got_stuck_button.button_pressed = phase_data.got_stuck
	got_unstuck_button.button_pressed = phase_data.got_unstuck
