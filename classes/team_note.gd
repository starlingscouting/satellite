class_name StarlingTeamNote
extends RefCounted

const VERSION: int = 1

## The UUID of the author's scouter object.
var author: String

## The contents of the team note.
var note_content: String

## The team number that the note is about.
var team_number: int


static func from_transfer_dict(data: Dictionary) -> StarlingTeamNote:
	if data.get("version", 0) != VERSION:
		push_error("cannot load team note from datatype version " + str(data.get("version", 0)))
		return null

	var note: StarlingTeamNote = StarlingTeamNote.new()
	note.author = data.get("author", "")
	note.note_content = data.get("note_content", "")
	note.team_number = data.get("team_number", 0)
	return note


func to_transfer_dict() -> Dictionary:
	return {
		"version": VERSION,
		"author": author,
		"note_content": note_content,
		"team_number": team_number,
	}


func validate_team_note() -> bool:
	if author.is_empty(): return false
	if not StarlingSessionStorage.scouters.has(author): return false
	if team_number <= 0: return false
	if not StarlingSessionStorage.teams.has(team_number): return false
	return true