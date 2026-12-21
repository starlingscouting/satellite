class_name StarlingMatchAlliance
extends RefCounted

const VERSION: int = 1

## Points scored by the alliance.
var score: int

## List of team numbers in the alliance.
var teams: Array[int] = []


## Creates a StarlingMatchAlliance based on data from The Blue Alliance.
static func from_tba_dict(data: Dictionary) -> StarlingMatchAlliance:
	var alliance: StarlingMatchAlliance = StarlingMatchAlliance.new()
	alliance.score = data.get("score", -1)
	
	for team_key: String in data.get("team_keys", []):
		var team_number: int = int(team_key.trim_prefix("frc"))
		if team_number:
			alliance.teams.append(team_number)
	
	return alliance


## Creates a StarlingMatchAlliance based on transfer data.
static func from_transfer_dict(data: Dictionary) -> StarlingMatchAlliance:
	var alliance: StarlingMatchAlliance = StarlingMatchAlliance.new()
	alliance.score = data.get("score", -1)
	for team_number: int in data.get("team_numbers", []):		
		if team_number:
			alliance.teams.append(team_number)
	return alliance


## Converts this StarlingMatchAlliance to transfer data.
func to_transfer_dict() -> Dictionary:
	var team_numbers: Array[int] = []
	for team_number in teams:
		team_numbers.append(team_number)
	return {
		"version": VERSION,
		"score": score,
		"team_numbers": team_numbers,
	}


func validate_match_alliance() -> bool:
	teams = teams.filter(func(team_number: int) -> bool:
		return (
			team_number > 0
			and StarlingSessionStorage.teams.has(team_number)
		)
	)

	return true if teams.size() > 0 else false
