class_name StarlingTeam
extends RefCounted

const VERSION: int = 3

var team_number: int = 0
var team_name: String = ""
var location: String = ""
var avatar_image: Image
var notes: Dictionary[String, StarlingTeamNote] = {}


static func from_tba_dict(simple_data: Dictionary) -> StarlingTeam:
	var team: StarlingTeam = StarlingTeam.new()
	
	team.team_number = simple_data.get("team_number", 0)
	team.team_name = simple_data.get("nickname", "")
	var city = simple_data.get("city", "")
	var state_prov = simple_data.get("state_prov", "")
	var country = simple_data.get("country", "")
	var location_parts: Array[String] = [city, state_prov, country]
	var valid_location_parts: Array[String] = location_parts.filter(
		func (p: String) -> bool:
			return not p.strip_edges().is_empty()
	)
	team.location = ", ".join(valid_location_parts)
	
	return team


static func from_transfer_dict(data: Dictionary) -> StarlingTeam:
	if data.get("version", 0) != VERSION:
		push_error("cannot load team from datatype version " + str(data.get("version", 0)))
		return null

	var team: StarlingTeam = StarlingTeam.new()
	team.team_number = data.get("team_number", 0)
	team.team_name = data.get("team_name", "")
	team.location = data.get("location", "")
	var avatar_image_data: PackedByteArray = data.get("avatar_image")
	if avatar_image_data:
		team.avatar_image = Image.new()
		team.avatar_image.load_webp_from_buffer(avatar_image_data)
	
	for note_data in data.get("notes", []):
		var note: StarlingTeamNote = StarlingTeamNote.from_transfer_dict(note_data)
		if note != null:
			team.notes.set(note.uuid, note)
	
	return team

func to_transfer_dict() -> Dictionary:
	var note_data_array: Array = []
	
	for note: StarlingTeamNote in notes.values():
		note_data_array.append(note.to_transfer_dict())
	
	var avatar_image_data: PackedByteArray
	
	if avatar_image:
		var image: Image = avatar_image.duplicate()
		if image.get_width() > 256 or image.get_height() > 256:
			image.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		avatar_image_data = avatar_image.save_webp_to_buffer(false, 0.85)
	
	return {
		"version": VERSION,
		"team_number": team_number,
		"team_name": team_name,
		"location": location,
		"avatar_image": avatar_image_data,
		"notes": note_data_array,
	}


static func _get_team_key(number: int) -> String:
	return "frc" + str(number)


func validate_team() -> bool:
	if team_number <= 0:
		push_warning("team number " + str(team_number) + " is invalid.")
		return false
	
	if team_name.is_empty():
		push_warning("team number " + str(team_number) + " does not have a name. a default has been set.")
		team_name = "Team " + str(team_number)	
	
	for note_uuid: String in notes.keys():
		var note: StarlingTeamNote = notes[note_uuid]
		if (
			note == null
			or note.author.is_empty()
			or not StarlingSessionStorage.scouters.has(note.author)
			or note.team_number != team_number
		):
			notes.erase(note_uuid)
	
	return true
