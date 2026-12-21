class_name StarlingRebuiltScoutingDataViewerNotesPage
extends VBoxContainer

@export var notes_textedit: TextEdit


func set_data(scouting_record: StarlingScoutingRecord) -> void:
	notes_textedit.text = scouting_record.notes
