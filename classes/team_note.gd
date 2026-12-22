class_name StarlingTeamNote
extends RefCounted

const VERSION: int = 2

var uuid: String
var author: String
var note_content: String:
	set(new_content):
		note_content = new_content
		updated_timestamp = Time.get_unix_time_from_system()
var team_number: int
var created_timestamp: float
var updated_timestamp: float


func _init() -> void:
	uuid = StarlingUUID.v4()
	
	var now: float = Time.get_unix_time_from_system()
	
	created_timestamp = now
	updated_timestamp = now


static func from_transfer_dict(data: Dictionary) -> StarlingTeamNote:
	if data.get("version", 0) != VERSION:
		push_error("cannot load team note from datatype version " + str(data.get("version", 0)))
		return null

	var note: StarlingTeamNote = StarlingTeamNote.new()
	note.uuid = data.get("uuid")
	note.author = data.get("author", "")
	note.note_content = data.get("note_content", "")
	note.team_number = data.get("team_number", 0)
	note.created_timestamp = data.get("created_timestamp", 0)
	note.updated_timestamp = data.get("updated_timestamp", 0)
	return note


func to_transfer_dict() -> Dictionary:
	return {
		"version": VERSION,
		"uuid": uuid,
		"author": author,
		"note_content": note_content,
		"team_number": team_number,
		"created_timestamp": created_timestamp,
		"updated_timestamp": updated_timestamp,
	}


func validate_team_note() -> bool:
	if uuid.is_empty(): return false
	if author.is_empty(): return false
	if not StarlingSessionStorage.scouters.has(author): return false
	if team_number <= 0: return false
	if not StarlingSessionStorage.teams.has(team_number): return false
	if created_timestamp <= 0: return false
	if updated_timestamp < created_timestamp: updated_timestamp = Time.get_unix_time_from_system()
	return true
