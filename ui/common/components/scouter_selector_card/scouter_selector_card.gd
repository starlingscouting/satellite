class_name StarlingUIScouterSelectorCard
extends PanelContainer

signal pressed()

@export var scouter_icon_texturerect: TextureRect
@export var scouter_name_label: Label


func set_data(scouter: StarlingScouter) -> void:
	scouter_name_label.text = scouter.scouter_name


func _on_button_pressed() -> void:
	pressed.emit()
