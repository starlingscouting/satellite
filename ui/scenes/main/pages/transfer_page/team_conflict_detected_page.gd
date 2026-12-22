class_name StarlingUIMainTransferTeamConflictResolverPage
extends Control

signal team_selected(selected: int)

@export_group("Station", "station")
@export var station_team_icon_rect: TextureRect
@export var station_team_name_label: Label
@export var station_team_number_label: Label
@export var station_team_location_label: Label
@export var station_team_note_count_label: Label
@export_group("Satellite", "satellite")
@export var satellite_team_icon_rect: TextureRect
@export var satellite_team_name_label: Label
@export var satellite_team_number_label: Label
@export var satellite_team_location_label: Label
@export var satellite_team_note_count_label: Label

var active_station_team: StarlingTeam
var active_satellite_team: StarlingTeam


func set_data(station_team: StarlingTeam, satellite_team: StarlingTeam) -> void:
	active_station_team = station_team
	active_satellite_team = satellite_team

	if station_team.avatar_image and not station_team.avatar_image.is_empty():
		var icon_texture: ImageTexture = ImageTexture.create_from_image(station_team.avatar_image)
		if icon_texture:
			station_team_icon_rect.texture = icon_texture
	
	if satellite_team.avatar_image and not satellite_team.avatar_image.is_empty():
		var icon_texture: ImageTexture = ImageTexture.create_from_image(satellite_team.avatar_image)
		if icon_texture:
			satellite_team_icon_rect.texture = icon_texture
	
	station_team_name_label.text = station_team.team_name
	satellite_team_name_label.text = satellite_team.team_name
	
	station_team_number_label.text = str(station_team.team_number)
	satellite_team_number_label.text = str(satellite_team.team_number)

	station_team_location_label.text = station_team.location
	satellite_team_location_label.text = satellite_team.location

	station_team_note_count_label.text = str(station_team.notes.size()) + " notes"
	satellite_team_note_count_label.text = str(satellite_team.notes.size()) + " notes"


func _on_select_station_team_pressed() -> void:
	team_selected.emit(1)


func _on_select_satellite_team_pressed() -> void:
	team_selected.emit(2)