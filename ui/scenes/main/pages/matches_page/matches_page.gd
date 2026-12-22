class_name StarlingUIMainMatchesPage
extends PanelContainer

signal going_back

@export var matches_list: VBoxContainer
@export var match_selector_card_scene: PackedScene
@export var match_info_section: Node


func _ready() -> void:
	match_info_section.visible = false
	populate_matches_list()


func populate_matches_list() -> void:
	for child: Node in matches_list.get_children():
		child.queue_free()
	
	for match: StarlingMatch in StarlingSessionStorage.matches.values():
		var match_selector_card_instance: StarlingUIMatchSelectorCard = match_selector_card_scene.instantiate()
		match_selector_card_instance.set_data(match)
		match_selector_card_instance.pressed.connect(_on_match_selected.bind(match))
		matches_list.add_child(match_selector_card_instance)


func _on_back_pressed() -> void:
	going_back.emit()


func _on_match_selected(match: StarlingMatch) -> void:
	match_info_section.set_data(match)
	match_info_section.visible = true
