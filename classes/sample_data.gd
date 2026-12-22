class_name StarlingSampleData
extends RefCounted


static func load_sample_data() -> void:
	StarlingSessionStorage.teams.clear()
	StarlingSessionStorage.matches.clear()
	StarlingSessionStorage.scouters.clear()
	
	for i: int in 6:
		var scouter: StarlingScouter = StarlingScouter.new()
		scouter.scouter_name = "Sample scouter " + str(i + 1)
		StarlingSessionStorage.scouters.set(scouter.uuid, scouter)

	var sample_team_numbers: Array[int] = []

	while sample_team_numbers.size() < 16:
		var num: int = randi_range(1, 9999)
		if not sample_team_numbers.has(num):
			sample_team_numbers.append(num)
	
	for i: int in range(sample_team_numbers.size()):
		var team: StarlingTeam = StarlingTeam.new()
		team.team_number = sample_team_numbers[i]
		team.team_name = "Sample team " + str(i)
		StarlingSessionStorage.teams.set(sample_team_numbers[i], team)
		for scouter_uuid: String in StarlingSessionStorage.scouters.keys():
			var team_note: StarlingTeamNote = StarlingTeamNote.new()
			team_note.author = scouter_uuid
			team_note.team_number = sample_team_numbers[i]
			team_note.note_content = "This is a sample note."
			team.notes.set(team_note.uuid, team_note)

	for i: int in 30:
		var match_obj: StarlingMatch = StarlingMatch.new()
		var match_identifier: StarlingMatchIdentifier = StarlingMatchIdentifier.new()
		match_identifier.comp_level = StarlingMatchIdentifier.CompLevel.QUALIFICATION
		match_identifier.match_number = i
		match_obj.match_identifier = match_identifier

		var available_teams: Array[int] = sample_team_numbers.duplicate()
		available_teams.shuffle()

		var red_alliance: StarlingMatchAlliance = StarlingMatchAlliance.new()
		while red_alliance.teams.size() < 3:
			red_alliance.teams.append(available_teams.pop_back())
		
		var blue_alliance: StarlingMatchAlliance = StarlingMatchAlliance.new()
		while blue_alliance.teams.size() < 3:
			blue_alliance.teams.append(available_teams.pop_back())
		
		match_obj.red_alliance = red_alliance
		match_obj.blue_alliance = blue_alliance
		match_obj.winning_alliance = (randi_range(0, 1) as StarlingEnums.AllianceColor)
		
		for team: int in red_alliance.teams:
			var scouting_record: StarlingScoutingRecord = StarlingScoutingRecord.new()
			scouting_record.scouter = StarlingSessionStorage.scouters.keys()[randi_range(0, StarlingSessionStorage.scouters.size() - 1)]
			scouting_record.scouted_match = match_obj.match_name
			scouting_record.scouted_team = team
			var scouting_data: StarlingScoutingDataRebuilt = StarlingScoutingDataRebuilt.new()
			scouting_data.driver_station = randi_range(1, 3)
			scouting_data.auton_data.left_starting_zone = randi() % 2 == 0
			scouting_data.auton_data.fueled_from_outpost = randi() % 2 == 0
			scouting_data.auton_data.fueled_from_depot = randi() % 2 == 0
			scouting_data.auton_data.fueled_from_center = randi() % 2 == 0
			scouting_data.auton_data.scored = randi_range(25, 350)
			scouting_data.auton_data.climb_level = randi_range(0, 3)

			var last_teleop_zone: int = 0

			for teleop_data: StarlingScoutingDataRebuilt.StarlingScoutingDataRebuiltTeleop in scouting_data.teleop_data.values():
				teleop_data.active_hub = StarlingEnums.AllianceColor.RED if last_teleop_zone == 0 else StarlingEnums.AllianceColor.BLUE

				teleop_data.entered_center_through_bump = randi() % 2 == 0
				teleop_data.exited_center_through_bump = randi() % 2 == 0
				teleop_data.entered_center_through_trench = randi() % 2 == 0
				teleop_data.exited_center_through_trench = randi() % 2 == 0

				teleop_data.got_stuck = randi() % 2 == 0
				teleop_data.got_unstuck = randi() % 2 == 0

				teleop_data.fueled_from_outpost = randi() % 2 == 0
				teleop_data.fueled_from_depot = randi() % 2 == 0
				teleop_data.fueled_from_center = randi() % 2 == 0

				teleop_data.scored = randi_range(25, 350)
				teleop_data.scored_while_still = randi() % 2 == 0
				teleop_data.scored_while_moving = randi() % 2 == 0

				teleop_data.played_defense = randi() % 2 == 0
			
			scouting_record.notes = "This is sample data."
			scouting_record.scouting_data = scouting_data
			match_obj.scouting_records.set(team, scouting_record)
	
		for team: int in blue_alliance.teams:
			var scouting_record: StarlingScoutingRecord = StarlingScoutingRecord.new()
			scouting_record.scouter = StarlingSessionStorage.scouters.keys()[randi_range(0, StarlingSessionStorage.scouters.size() - 1)]
			scouting_record.scouted_match = match_obj.match_name
			scouting_record.scouted_team = team
			var scouting_data: StarlingScoutingDataRebuilt = StarlingScoutingDataRebuilt.new()
			scouting_data.auton_data.left_starting_zone = randi() % 2 == 0
			scouting_data.auton_data.fueled_from_outpost = randi() % 2 == 0
			scouting_data.auton_data.fueled_from_depot = randi() % 2 == 0
			scouting_data.auton_data.fueled_from_center = randi() % 2 == 0
			scouting_data.auton_data.scored = randi_range(25, 350)
			scouting_data.auton_data.climb_level = randi_range(0, 3)

			var last_teleop_zone: int = 0

			for teleop_data: StarlingScoutingDataRebuilt.StarlingScoutingDataRebuiltTeleop in scouting_data.teleop_data.values():
				teleop_data.active_hub = StarlingEnums.AllianceColor.RED if last_teleop_zone == 0 else StarlingEnums.AllianceColor.BLUE

				teleop_data.entered_center_through_bump = randi() % 2 == 0
				teleop_data.exited_center_through_bump = randi() % 2 == 0
				teleop_data.entered_center_through_trench = randi() % 2 == 0
				teleop_data.exited_center_through_trench = randi() % 2 == 0

				teleop_data.got_stuck = randi() % 2 == 0
				teleop_data.got_unstuck = randi() % 2 == 0

				teleop_data.fueled_from_outpost = randi() % 2 == 0
				teleop_data.fueled_from_depot = randi() % 2 == 0
				teleop_data.fueled_from_center = randi() % 2 == 0

				teleop_data.scored = randi_range(25, 350)
				teleop_data.scored_while_still = randi() % 2 == 0
				teleop_data.scored_while_moving = randi() % 2 == 0

				teleop_data.played_defense = randi() % 2 == 0
			
			scouting_record.notes = "This is sample data."
			scouting_record.scouting_data = scouting_data
			match_obj.scouting_records.set(team, scouting_record)
		
		StarlingSessionStorage.matches.set(match_obj.match_name, match_obj)				
