class_name StarlingUIMainTransferScoutingRecordConflictResolverPage
extends Control

signal record_selected(selected: int)

@export var rebuilt_scouting_data_viewer: StarlingRebuiltScoutingDataViewer

@export_group("Station", "station")
@export var station_match_name_label: Label
@export var station_scouted_team_slot: StarlingUITeamSlot
@export_group("Satellite", "satellite")
@export var satellite_match_name_label: Label
@export var satellite_scouted_team_slot: StarlingUITeamSlot

var active_station_record: StarlingScoutingRecord
var active_satellite_record: StarlingScoutingRecord


func set_data(station_record: StarlingScoutingRecord, satellite_record: StarlingScoutingRecord) -> void:
	active_station_record = station_record
	active_satellite_record = satellite_record

	station_match_name_label.text = station_record.scouted_match
	satellite_match_name_label.text = satellite_record.scouted_match
	station_scouted_team_slot.set_team(station_record.scouted_team, StarlingEnums.AllianceColor.NEUTRAL, 0, 0)
	satellite_scouted_team_slot.set_team(satellite_record.scouted_team, StarlingEnums.AllianceColor.NEUTRAL, 0, 0)


func _on_view_station_record_pressed() -> void:
	rebuilt_scouting_data_viewer.set_data(active_station_record)
	rebuilt_scouting_data_viewer.popup_centered()


func _on_view_satellite_record_pressed() -> void:
	rebuilt_scouting_data_viewer.set_data(active_satellite_record)
	rebuilt_scouting_data_viewer.popup_centered()


func _on_select_station_record_pressed() -> void:
	record_selected.emit(1)


func _on_select_satellite_record_pressed() -> void:
	record_selected.emit(2)