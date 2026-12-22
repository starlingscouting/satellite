class_name StarlingUIMainScoutScoutingEndPage
extends Control

signal finish_scouting

@export var fouls_spinbox: SpinBox
@export var climb_level_slider: HSlider
@export var climb_level_label: Label
@export var notes_edit: TextEdit

var scouting_data: StarlingScoutingDataRebuilt

var notes_content: String:
	get:
		return notes_edit.text


func start_scouting(new_scouting_data: StarlingScoutingDataRebuilt) -> void:
	scouting_data = new_scouting_data
	
	fouls_spinbox.value = scouting_data.fouls
	climb_level_slider.value = scouting_data.final_climb_level
	climb_level_label.text = str("Level ", scouting_data.final_climb_level)


func _on_fouls_changed(value: float) -> void:
	scouting_data.fouls = int(value)


func _on_climb_level_changed(value_changed: bool) -> void:
	if value_changed:
		scouting_data.final_climb_level = int(climb_level_slider.value)
		climb_level_label.text = str("Level ", scouting_data.final_climb_level)


func _on_finish_pressed() -> void:
	finish_scouting.emit()
