class_name StarlingUIMainTeamsPage
extends PanelContainer

signal going_back()

@export var teams_list: VBoxContainer
@export var team_selector_card_scene: PackedScene
@export var team_info_section: StarlingUITeamInfoSection


func _ready() -> void:
	team_info_section.visible = false
	populate_teams_list()


func populate_teams_list() -> void:
	for child: Node in teams_list.get_children():
		child.queue_free()
	
	for team: StarlingTeam in StarlingSessionStorage.teams.values():
		var team_selector_card_instance: StarlingUITeamSelectorCard = team_selector_card_scene.instantiate()
		team_selector_card_instance.set_data(team)
		team_selector_card_instance.pressed.connect(_on_team_selected.bind(team))
		teams_list.add_child(team_selector_card_instance)


func _on_back_pressed() -> void:
	going_back.emit()


func _on_team_selected(team: StarlingTeam) -> void:
	team_info_section.set_data(team)
	team_info_section.visible = true


func _on_create_team_window_team_created() -> void:
	team_info_section.visible = false
	populate_teams_list()
