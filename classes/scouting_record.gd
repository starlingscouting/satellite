class_name StarlingScoutingRecord
extends RefCounted

const VERSION: int = 1

## The UUID of the scouter who created this record.
var scouter: String

## The UUID of the match that was scouted.
var scouted_match: String

## The number of the team that was scouted.
var scouted_team: int

## The scouting data.
var scouting_data: StarlingScoutingData

## Notes about the scouting record.
var notes: String = ""


func from_transfer_dict(data: Dictionary) -> StarlingScoutingRecord:
    if data.get("version", 0) != VERSION:
        push_error("cannot load scouting record from datatype version " + str(data.get("version", 0)))
        return null

    var record: StarlingScoutingRecord = StarlingScoutingRecord.new()
    record.scouter = data.get("scouter", "")
    record.scouted_match = data.get("scouted_match", "")
    record.scouted_team = data.get("scouted_team", 0)

    match data.get("scouting_data", {}).get("game", ""):
        "rebuilt":
            record.scouting_data = StarlingScoutingDataRebuilt.from_transfer_dict(data.get("scouting_data", {}))

    record.notes = data.get("notes", "")
    return record


func to_transfer_dict() -> Dictionary:
    return {
        "version": VERSION,
        "scouter": scouter,
        "scouted_match": scouted_match,
        "scouted_team": scouted_team,
        "scouting_data": scouting_data.to_transfer_dict(),
        "notes": notes,
    }