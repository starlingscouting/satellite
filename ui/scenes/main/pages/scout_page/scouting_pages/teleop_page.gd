class_name StarlingUIMainScoutScoutingTeleopPage
extends Control

@export_group("Values")
@export_subgroup("Active Hub", "active_hub")
@export var active_hub_red_button: Button
@export var active_hub_blue_button: Button
@export_subgroup("Entered From", "entered_from")
@export var entered_from_bump_button: Button
@export var entered_from_trench_button: Button
@export_subgroup("Exited From", "exited_from")
@export var exited_from_bump_button: Button
@export var exited_from_trench_button: Button
@export_subgroup("Fueled From", "fueled_from")
@export var fueled_from_outpost_button: Button
@export var fueled_from_depot_button: Button
@export var fueled_from_center_button: Button
@export_subgroup("Scored", "scored")
@export var scored_while_still_button: Button
@export var scored_while_moving_button: Button
@export var scored_points_spinbox: SpinBox
@export_subgroup("Issues", "issues")
@export var issues_got_stuck_button: Button
@export var issues_got_unstuck_button: Button
@export_subgroup("Other")
@export var played_defense_button: Button

var teleop_data: StarlingScoutingDataRebuilt.StarlingScoutingDataRebuiltTeleop


func start_scouting(scouting_data: StarlingScoutingDataRebuilt, shift: int) -> void:
	teleop_data = scouting_data.teleop_data[shift]
	
	match teleop_data.active_hub:
		StarlingEnums.AllianceColor.RED:
			active_hub_red_button.button_pressed = true
			active_hub_blue_button.button_pressed = false
		StarlingEnums.AllianceColor.BLUE:
			active_hub_red_button.button_pressed = false
			active_hub_blue_button.button_pressed = true
	
	entered_from_bump_button.button_pressed = teleop_data.entered_center_through_bump
	entered_from_trench_button.button_pressed = teleop_data.entered_center_through_trench
	exited_from_bump_button.button_pressed = teleop_data.exited_center_through_bump
	exited_from_trench_button.button_pressed = teleop_data.exited_center_through_trench
	
	fueled_from_outpost_button.button_pressed = teleop_data.fueled_from_outpost
	fueled_from_depot_button.button_pressed = teleop_data.fueled_from_depot
	fueled_from_center_button.button_pressed = teleop_data.fueled_from_center
	
	scored_while_still_button.button_pressed = teleop_data.scored_while_still
	scored_while_moving_button.button_pressed = teleop_data.scored_while_moving
	scored_points_spinbox.value = teleop_data.scored
	
	issues_got_stuck_button.button_pressed = teleop_data.got_stuck
	issues_got_unstuck_button.button_pressed = teleop_data.got_unstuck
	
	played_defense_button.button_pressed = teleop_data.played_defense


func _on_red_hub_toggled(toggled_on: bool) -> void:
	teleop_data.red_hub_active = toggled_on


func _on_blue_hub_toggled(toggled_on: bool) -> void:
	teleop_data.blue_hub_active = toggled_on


func _on_entered_from_bump_toggled(toggled_on: bool) -> void:
	teleop_data.entered_center_through_bump = toggled_on


func _on_entered_from_trench_toggled(toggled_on: bool) -> void:
	teleop_data.entered_center_through_trench = toggled_on


func _on_exited_from_bump_toggled(toggled_on: bool) -> void:
	teleop_data.exited_center_through_bump = toggled_on


func _on_exited_from_trench_toggled(toggled_on: bool) -> void:
	teleop_data.exited_center_through_trench = toggled_on


func _on_fueled_from_outpost_toggled(toggled_on: bool) -> void:
	teleop_data.fueled_from_outpost = toggled_on


func _on_fueled_from_depot_toggled(toggled_on: bool) -> void:
	teleop_data.fueled_from_depot = toggled_on


func _on_fueled_from_center_toggled(toggled_on: bool) -> void:
	teleop_data.fueled_from_center = toggled_on


func _on_scored_while_still_toggled(toggled_on: bool) -> void:
	teleop_data.scored_while_still = toggled_on


func _on_scored_while_moving_toggled(toggled_on: bool) -> void:
	teleop_data.scored_while_moving = toggled_on


func _on_scored_points_value_changed(value: float) -> void:
	teleop_data.scored = int(value)


func _on_got_stuck_toggled(toggled_on: bool) -> void:
	teleop_data.got_stuck = toggled_on


func _on_got_unstuck_toggled(toggled_on: bool) -> void:
	teleop_data.got_unstuck = toggled_on


func _on_played_defense_toggled(toggled_on: bool) -> void:
	teleop_data.played_defense = toggled_on
