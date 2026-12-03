class_name StarlingMatchIdentifier
extends RefCounted

enum CompLevel {
    QUALIFICATION,
    # All playoff bracket matches (except for Final) are considered SEMIFINAL by FRC.
    SEMIFINAL,
    FINAL,
}

const VERSION: int = 1

var comp_level: CompLevel
var match_number: int


static func from_transfer_dict(data: Dictionary) -> StarlingMatchIdentifier:
    if data.get("version", 0) != VERSION:
        push_error("cannot load match identifier from datatype version " + str(data.get("version", 0)))
        return null
    
    var match_identifier: StarlingMatchIdentifier = StarlingMatchIdentifier.new()
    match_identifier.comp_level = data.get("comp_level", CompLevel.QUALIFICATION)
    match_identifier.match_number = data.get("match_number", 0)
    return match_identifier


func to_transfer_dict() -> Dictionary:
    return {
        "version": VERSION,
        "comp_level": comp_level,
        "match_number": match_number,
    }


func validate_match_identifier() -> bool:
    if comp_level == null: return false
    if match_number <= 0: return false
    return true