class_name StarlingUIMainHomePage
extends PanelContainer

signal going_to_scout
signal going_to_teams
signal going_to_matches
signal going_to_transfer
signal going_to_settings

var quit_failure_active: bool = false


func _on_scout_pressed() -> void:
	going_to_scout.emit()


func _on_teams_pressed() -> void:
	going_to_teams.emit()


func _on_matches_pressed() -> void:
	going_to_matches.emit()


func _on_transfer_pressed() -> void:
	going_to_transfer.emit()


func _on_settings_pressed() -> void:
	going_to_settings.emit()


func _on_quit_dialog_confirmed() -> void:
	if StarlingTransferManager.to_save_file() == OK or quit_failure_active:
		get_tree().quit()
	else:
		quit_failure_active = true
		OS.alert("Failed to save data to file. Press Quit again to exit without saving.", "Starling Satellite")
