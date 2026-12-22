class_name StarlingUIMainTransferErrorPage
extends Control

signal validation_complete()

@export var error_description: Label


func set_data(message: String) -> void:
	error_description.text = message


func _on_validate_pressed() -> void:
	StarlingSessionStorage.validate_storage()
	validation_complete.emit()


func _on_relaunch_pressed() -> void:
	StarlingSessionStorage.relaunch()
	get_tree().change_scene_to_file("res://ui/scenes/launchpad/launchpad.tscn")
