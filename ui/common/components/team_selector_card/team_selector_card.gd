class_name StarlingUITeamSelectorCard
extends PanelContainer

signal pressed()

@export var team_icon_texturerect: TextureRect
@export var team_name_label: Label
@export var team_number_label: Label


func set_data(team: StarlingTeam) -> void:
	team_name_label.text = team.team_name
	team_number_label.text = str(team.team_number)
	
	if team.avatar_image and not team.avatar_image.is_empty():
		var icon_texture: ImageTexture = ImageTexture.create_from_image(team.avatar_image)
		if icon_texture:
			team_icon_texturerect.texture = icon_texture


func _on_button_pressed() -> void:
	pressed.emit()
