class_name StarlingUITeamInfoSection
extends MarginContainer

@export var team_icon_texturerect: TextureRect
@export var team_name_label: Label
@export var team_number_label: Label
@export var team_location_label: Label
@export var team_match_board: StarlingUITeamMatchBoard
@export var team_notes_board: StarlingUITeamNotesBoard


func set_data(team: StarlingTeam) -> void:
	team_name_label.text = team.team_name
	team_number_label.text = str(team.team_number)
	team_location_label.text = team.location
	
	if team.avatar_image and not team.avatar_image.is_empty():
		var icon_texture: ImageTexture = ImageTexture.create_from_image(team.avatar_image)
		if icon_texture:
			team_icon_texturerect.texture = icon_texture
	
	team_match_board.populate_list(team)
	team_notes_board.populate_list(team)
