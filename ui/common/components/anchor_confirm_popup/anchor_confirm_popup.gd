@tool
class_name StarlingUIAnchorConfirmPopup
extends StarlingUIAnchorPopup

signal confirmed
signal cancelled

@export var confirm_button_text: String = "Confirm":
	set(new_text):
		confirm_button_text = new_text
		if is_node_ready():
			confirm_button.text = confirm_button_text if not confirm_button_text.is_empty() else ""
@export var cancel_button_text: String = "Cancel":
	set(new_text):
		cancel_button_text = new_text
		if is_node_ready():
			cancel_button.text = cancel_button_text if not cancel_button_text.is_empty() else ""

@onready var confirm_button: Button = %Confirm
@onready var cancel_button: Button = %Cancel

func _ready() -> void:
	popup_message_label.text = popup_message
	confirm_button.text = confirm_button_text
	cancel_button.text = cancel_button_text
	
	confirm_button.pressed.connect(func() -> void: confirmed.emit())
	cancel_button.pressed.connect(func() -> void: cancelled.emit())
