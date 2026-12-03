class_name StarlingScouter
extends RefCounted

const VERSION: int = 1

var uuid: String
var scouter_name: String


func _init():
	uuid = StarlingUUID.v4()


static func from_transfer_dict(data: Dictionary) -> StarlingScouter:
	if data.get("version", 0) != VERSION:
		push_error("cannot load scouter from datatype version " + str(data.get("version", 0)))
		return null

	var scouter: StarlingScouter = StarlingScouter.new()
	scouter.uuid = data.get("uuid", "")
	scouter.scouter_name = data.get("scouter_name", "")
	return scouter


func to_transfer_dict() -> Dictionary:
	return {
		"version": VERSION,
		"uuid": uuid,
		"scouter_name": scouter_name,
	}
