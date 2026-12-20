class_name StarlingUILaunchpadScouterSelectPage
extends Control

signal scouter_selected

@export var confirm_selection_popup: StarlingUIAnchorConfirmPopup

@export var scouter_selector_card_scene: PackedScene
@export var scouter_list: VBoxContainer

var selecting_scouter: StarlingScouter


func set_data() -> void:
	for child: Node in scouter_list.get_children():
		child.queue_free()
	
	for scouter: StarlingScouter in StarlingSessionStorage.scouters.values():
		var scouter_card: StarlingUIScouterSelectorCard = scouter_selector_card_scene.instantiate()
		scouter_card.set_data(scouter)
		scouter_card.pressed.connect(_on_scouter_selected.bind(scouter, scouter_card))
		scouter_list.add_child(scouter_card)


func _on_scouter_selected(scouter: StarlingScouter, card: StarlingUIScouterSelectorCard) -> void:
	selecting_scouter = scouter
	confirm_selection_popup.show_popup(card)


func _on_scouter_confirmed() -> void:
	StarlingSessionConfig.active_scouter = selecting_scouter
	scouter_selected.emit()
