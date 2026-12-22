class_name StarlingUITeamNotesBoardEditor
extends Control

signal going_back()

@export var note_text_field: TextEdit

var active_note: StarlingTeamNote


func set_data(note: StarlingTeamNote, is_author) -> void:
	active_note = note
	note_text_field.text = note.note_content
	note_text_field.editable = is_author


func _on_back_pressed() -> void:
	going_back.emit()


func _on_save_pressed() -> void:
	if note_text_field.text.is_empty():
		StarlingSessionStorage.teams[active_note.team_number].notes.erase(active_note)
		going_back.emit()
		return
	active_note.note_content = note_text_field.text
	going_back.emit()
