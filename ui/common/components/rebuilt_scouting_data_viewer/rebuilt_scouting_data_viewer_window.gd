class_name StarlingRebuiltScoutingDataViewer
extends Window

enum Page {
	START,
	AUTO,
	TELEOP_1,
	TELEOP_2,
	TELEOP_3,
	TELEOP_4,
	TELEOP_5,
	TELEOP_6,
	END,
	NOTES,
}

@export var page_label: Label
@export var previous_button: Button
@export var next_button: Button

@export var start_page: StarlingRebuiltScoutingDataViewerStartPage
@export var auto_page: StarlingRebuiltScoutingDataViewerAutoPage
@export var teleop_page_1: StarlingRebuiltScoutingDataViewerTeleopPage
@export var teleop_page_2: StarlingRebuiltScoutingDataViewerTeleopPage
@export var teleop_page_3: StarlingRebuiltScoutingDataViewerTeleopPage
@export var teleop_page_4: StarlingRebuiltScoutingDataViewerTeleopPage
@export var teleop_page_5: StarlingRebuiltScoutingDataViewerTeleopPage
@export var teleop_page_6: StarlingRebuiltScoutingDataViewerTeleopPage
@export var end_page: StarlingRebuiltScoutingDataViewerEndPage
@export var notes_page: StarlingRebuiltScoutingDataViewerNotesPage

var current_page: Page = Page.START

@onready var pages: Dictionary[Page, Control] = {
	Page.START: start_page,
	Page.AUTO: auto_page,
	Page.TELEOP_1: teleop_page_1,
	Page.TELEOP_2: teleop_page_2,
	Page.TELEOP_3: teleop_page_3,
	Page.TELEOP_4: teleop_page_4,
	Page.TELEOP_5: teleop_page_5,
	Page.TELEOP_6: teleop_page_6,
	Page.END: end_page,
	Page.NOTES: notes_page,
}


func _ready() -> void:
	_switch_to_page(Page.START)


func set_data(scouting_record: StarlingScoutingRecord) -> void:
	if not scouting_record.scouting_data is StarlingScoutingDataRebuilt:
		push_error("REBUILT data viewer was called on record that does not contain REBUILT data.")
		hide()
		return
	
	start_page.set_data(scouting_record.scouting_data)
	auto_page.set_data(scouting_record.scouting_data)
	teleop_page_1.set_data(scouting_record.scouting_data, 1)
	teleop_page_2.set_data(scouting_record.scouting_data, 2)
	teleop_page_3.set_data(scouting_record.scouting_data, 3)
	teleop_page_4.set_data(scouting_record.scouting_data, 4)
	teleop_page_5.set_data(scouting_record.scouting_data, 5)
	teleop_page_6.set_data(scouting_record.scouting_data, 6)
	end_page.set_data(scouting_record.scouting_data)
	notes_page.set_data(scouting_record)
	_switch_to_page(Page.START)


func _hide_all_pages() -> void:
	for page in pages.values():
		page.visible = false


func _switch_to_page(page: Page) -> void:
	_hide_all_pages()
	pages.get(page).visible = true
	current_page = page
	page_label.text = "Page %d / %d" % [int(current_page) + 1, Page.size()]
	
	if current_page == 0:
		previous_button.disabled = true
	else:
		previous_button.disabled = false

	if current_page == Page.size() - 1:
		next_button.disabled = true
	else:
		next_button.disabled = false


func _on_previous_pressed() -> void:
	var prev_index: int = clampi(int(current_page) - 1, 0, Page.NOTES)
	_switch_to_page(prev_index as Page)


func _on_next_pressed() -> void:
	var next_index: int = clampi(int(current_page) + 1, 0, Page.size() - 1)
	_switch_to_page(next_index as Page)
