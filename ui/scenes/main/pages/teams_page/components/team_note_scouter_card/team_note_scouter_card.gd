class_name StarlingUITeamNoteScouterCard
extends PanelContainer

signal pressed()

@export var scouter_icon_texturerect: TextureRect # Here because I plan to add changeable scouter pictures later.
@export var scouter_name_label: Label
@export var note_length_label: Label


func set_data(note: StarlingTeamNote) -> void:
	scouter_name_label.text = StarlingSessionStorage.scouters[note.author].scouter_name
	note_length_label.text = "Note length: " + str(note.note_content.length())


func _on_button_pressed() -> void:
	pressed.emit()
