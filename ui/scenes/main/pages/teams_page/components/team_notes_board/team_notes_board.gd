class_name StarlingUITeamNotesBoard
extends PanelContainer

enum Page {
	SCOUTER_SELECTOR,
	NOTE_EDITOR,
}

@export var scouter_selector_list: VBoxContainer
@export var scouter_selector_card: PackedScene

@export_group("Pages", "page")
@export var page_scouter_selector: Control
@export var page_note_editor: StarlingUITeamNotesBoardEditor

@onready var pages: Dictionary[Page, Control] = {
	Page.SCOUTER_SELECTOR: page_scouter_selector,
	Page.NOTE_EDITOR: page_note_editor,
}

var team: StarlingTeam


func _ready() -> void:
	_switch_to_page(Page.SCOUTER_SELECTOR)


func populate_list(new_team: StarlingTeam) -> void:
	team = new_team

	for child: Node in scouter_selector_list.get_children():
		child.queue_free()
	
	for note: StarlingTeamNote in team.notes.values():
		var card_instance: StarlingUITeamNoteScouterCard = scouter_selector_card.instantiate()
		card_instance.set_data(note)
		card_instance.pressed.connect(_on_note_pressed.bind(
			note, note.author == StarlingSessionConfig.active_scouter.uuid
		))
		scouter_selector_list.add_child(card_instance)


func _on_note_pressed(note: StarlingTeamNote, is_author: bool) -> void:
	page_note_editor.set_data(note, is_author)
	_switch_to_page(Page.NOTE_EDITOR)


func _hide_all_pages() -> void:
	for page_control: Control in pages.values():
		page_control.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages.get(page).visible = true


func _on_note_editor_going_back() -> void:
	_switch_to_page(Page.SCOUTER_SELECTOR)
	populate_list(team)


func _on_new_note_pressed() -> void:
	var note: StarlingTeamNote = StarlingTeamNote.new()
	note.author = StarlingSessionConfig.active_scouter.uuid
	note.team_number = team.team_number
	
	team.notes.set(note.uuid, note)
	
	_on_note_pressed(note, true)
