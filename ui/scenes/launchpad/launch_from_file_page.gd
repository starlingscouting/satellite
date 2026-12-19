class_name StarlingUILaunchpadLaunchFromFilePage
extends Control

signal transfer_complete

@export var transfer_manager: StarlingTransferManager


func _on_file_dialog_file_selected(path: String) -> void:
	await StarlingTransferManager.from_file(path, transfer_manager, true)
	StarlingSessionStorage.validate_storage()
	transfer_complete.emit()
