class_name StarlingScoutingDataRebuilt
extends StarlingScoutingData

const VERSION: int = 1

var auton_data: StarlingScoutingDataRebuiltAuto = StarlingScoutingDataRebuiltAuto.new()
var teleop_data: Dictionary[int, StarlingScoutingDataRebuiltTeleop] = {
    1: StarlingScoutingDataRebuiltTeleop.new(),
    2: StarlingScoutingDataRebuiltTeleop.new(),
    3: StarlingScoutingDataRebuiltTeleop.new(),
    4: StarlingScoutingDataRebuiltTeleop.new(),
    5: StarlingScoutingDataRebuiltTeleop.new(),
}

var driver_station: int = 1
var fouls: int = 0
var final_climb_level: int = 0


static func from_transfer_dict(data: Dictionary) -> StarlingScoutingDataRebuilt:
    if data.get("version", 0) != VERSION:
        push_error("cannot load rebuilt scouting data from datatype version " + str(data.get("version", 0)))
        return null

    var rebuilt_data: StarlingScoutingDataRebuilt = StarlingScoutingDataRebuilt.new()
    rebuilt_data.auton_data = StarlingScoutingDataRebuiltAuto.from_transfer_dict(data.get("auton_data", {}))
    for phase_number: int in data.get("teleop_data", {}):
        rebuilt_data.teleop_data[phase_number] = StarlingScoutingDataRebuiltTeleop.from_transfer_dict(data["teleop_data"][phase_number])
    rebuilt_data.driver_station = data.get("driver_station", 1)
    rebuilt_data.fouls = data.get("fouls", 0)
    rebuilt_data.final_climb_level = data.get("final_climb_level", 0)
    return rebuilt_data


func to_transfer_dict() -> Dictionary:
    var teleop_data_dict: Dictionary[int, Dictionary] = {}

    for phase_number: int in teleop_data:
        teleop_data_dict[phase_number] = teleop_data[phase_number].to_transfer_dict()
    
    var auton_data_dict: Dictionary = auton_data.to_transfer_dict()

    return {
        "version": VERSION,
        "game": "rebuilt",
        "auton_data": auton_data_dict,
        "teleop_data": teleop_data_dict,
        "driver_station": driver_station,
        "fouls": fouls,
        "final_climb_level": final_climb_level,
    }


class StarlingScoutingDataRebuiltAuto:
    const VERSION: int = 1

    var left_starting_zone: bool = false
    var fueled_from_outpost: bool = false
    var fueled_from_depot: bool = false
    var fueled_from_center: bool = false
    var scored: int = 0
    var climb_level: int = 0


    static func from_transfer_dict(data: Dictionary) -> StarlingScoutingDataRebuiltAuto:
        if data.get("version", 0) != VERSION:
            push_error("cannot load rebuilt auto scouting data from datatype version " + str(data.get("version", 0)))
            return null

        var auton_data: StarlingScoutingDataRebuiltAuto = StarlingScoutingDataRebuiltAuto.new()
        auton_data.left_starting_zone = data.get("left_starting_zone", false)
        auton_data.fueled_from_outpost = data.get("fueled_from_outpost", false)
        auton_data.fueled_from_depot = data.get("fueled_from_depot", false)
        auton_data.fueled_from_center = data.get("fueled_from_center", false)
        auton_data.scored = data.get("scored", 0)
        auton_data.climb_level = data.get("climb_level", 0)
        return auton_data


    func to_transfer_dict() -> Dictionary:
        return {
            "version": VERSION,
            "left_starting_zone": left_starting_zone,
            "fueled_from_outpost": fueled_from_outpost,
            "fueled_from_depot": fueled_from_depot,
            "fueled_from_center": fueled_from_center,
            "scored": scored,
            "climb_level": climb_level,
        }

class StarlingScoutingDataRebuiltTeleop:
    const VERSION: int = 1

    var active_hub: StarlingEnums.AllianceColor

    var entered_center_through_bump: bool = false
    var exited_center_through_bump: bool = false
    var entered_center_through_trench: bool = false
    var exited_center_through_trench: bool = false

    var got_stuck: bool = false
    var got_unstuck: bool = false

    var fueled_from_outpost: bool = false
    var fueled_from_depot: bool = false
    var fueled_from_center: bool = false

    var scored: int = 0
    var scored_while_still: bool = false
    var scored_while_moving: bool = false

    var played_defense: bool = false


    static func from_transfer_dict(data: Dictionary) -> StarlingScoutingDataRebuiltTeleop:
        if data.get("version", 0) != VERSION:
            push_error("cannot load rebuilt teleop scouting data from datatype version " + str(data.get("version", 0)))
            return null
        
        var teleop_data: StarlingScoutingDataRebuiltTeleop = StarlingScoutingDataRebuiltTeleop.new()
        teleop_data.active_hub = data["active_hub"]
        teleop_data.entered_center_through_bump = data.get("entered_center_through_bump", false)
        teleop_data.exited_center_through_bump = data.get("exited_center_through_bump", false)
        teleop_data.entered_center_through_trench = data.get("entered_center_through_trench", false)
        teleop_data.exited_center_through_trench = data.get("exited_center_through_trench", false)
        teleop_data.got_stuck = data.get("got_stuck", false)
        teleop_data.got_unstuck = data.get("got_unstuck", false)
        teleop_data.fueled_from_outpost = data.get("fueled_from_outpost", false)
        teleop_data.fueled_from_depot = data.get("fueled_from_depot", false)
        teleop_data.fueled_from_center = data.get("fueled_from_center", false)
        teleop_data.scored = data.get("scored", 0)
        teleop_data.scored_while_still = data.get("scored_while_still", false)
        teleop_data.scored_while_moving = data.get("scored_while_moving", false)
        teleop_data.played_defense = data.get("played_defense", false)
        return teleop_data


    func to_transfer_dict() -> Dictionary:
        return {
            "version": VERSION,
            "active_hub": active_hub,
            "entered_center_through_bump": entered_center_through_bump,
            "exited_center_through_bump": exited_center_through_bump,
            "entered_center_through_trench": entered_center_through_trench,
            "exited_center_through_trench": exited_center_through_trench,
            "got_stuck": got_stuck,
            "got_unstuck": got_unstuck,
            "fueled_from_outpost": fueled_from_outpost,
            "fueled_from_depot": fueled_from_depot,
            "fueled_from_center": fueled_from_center,
            "scored": scored,
            "scored_while_still": scored_while_still,
            "scored_while_moving": scored_while_moving,
            "played_defense": played_defense,
        }


func validate_rebuilt_scouting_data() -> bool:
    if auton_data == null: return false
    if teleop_data[1] == null: return false
    if teleop_data[2] == null: return false
    if teleop_data[3] == null: return false
    if teleop_data[4] == null: return false
    if teleop_data[5] == null: return false
    return true