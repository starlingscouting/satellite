class_name StarlingUIMainScoutMatchSelectionPage
extends MarginContainer

signal match_selected(match_obj: StarlingMatch)

@export var match_selector_card_scene: PackedScene
@export var match_list: VBoxContainer
@export var create_match_window: StarlingUICreateMatchWindow


func populate_list() -> void:
	for child: Node in match_list.get_children():
		child.queue_free()
	
	for match_obj: StarlingMatch in StarlingSessionStorage.matches.values():
		var unscouted_teams: Array[int] = []
		for team: int in match_obj.red_alliance.teams:
			print("team ", team)
			if not match_obj.scouting_records.has(team):
				unscouted_teams.append(team)
		for team: int in match_obj.blue_alliance.teams:
			print("team ", team)
			if not match_obj.scouting_records.has(team):
				unscouted_teams.append(team)
		if unscouted_teams.size() <= 0:
			print("fully scouted match: ", match_obj.match_name)
			continue
		var match_card: StarlingUIMatchSelectorCard = match_selector_card_scene.instantiate()
		match_card.set_data(match_obj)
		match_card.pressed.connect(_on_match_selected.bind(match_obj))
		match_list.add_child(match_card)


func _on_match_selected(match_obj: StarlingMatch) -> void:
	match_selected.emit(match_obj)
