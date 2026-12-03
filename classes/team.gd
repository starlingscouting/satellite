class_name StarlingTeam
extends RefCounted

const VERSION: int = 1

var team_number: int = 0
var team_name: String = ""
var location: String = ""
var avatar_image: Image
var notes: Array[StarlingTeamNote] = []


static func from_transfer_dict(data: Dictionary) -> StarlingTeam:
	if data.get("version", 0) != VERSION:
		push_error("cannot load team from datatype version " + str(data.get("version", 0)))
		return null

	var team: StarlingTeam = StarlingTeam.new()
	team.team_number = data.get("team_number", 0)
	team.team_name = data.get("team_name", "")
	team.location = data.get("location", "")
	team.avatar_image = data.get("avatar_image", Image.new())


	for note_data in data.get("notes", []):
		var note: StarlingTeamNote = StarlingTeamNote.from_transfer_dict(note_data)
		if note != null and note.author != null and note.content != null:
			team.notes.append(note)


	return team

func to_transfer_dict() -> Dictionary:
	var note_data_array: Array = []

	for note in notes:
		note_data_array.append(note.to_transfer_dict())
	
	var base64_avatar_image: String = ""

	if avatar_image:
		base64_avatar_image = Marshalls.raw_to_base64(avatar_image.save_png_to_buffer())

	return {
		"version": VERSION,
		"team_number": team_number,
		"team_name": team_name,
		"location": location,
		"avatar_image": base64_avatar_image,
		"notes": note_data_array,
	}


static func _get_team_key(number: int) -> String:
	return "frc" + str(number)
