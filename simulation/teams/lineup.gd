class_name LineupFactory
extends RefCounted


static func build_teams(
	player_catalog: Array,
	team_catalog: Array,
	field: MatchFieldData
) -> Array[SimTeam]:
	var players_by_id: Dictionary = {}
	for player_data in player_catalog:
		var player := SimPlayer.from_dictionary(player_data)
		players_by_id[player.id] = player

	var teams: Array[SimTeam] = []
	for team_index in range(team_catalog.size()):
		var data: Dictionary = team_catalog[team_index]
		var team := SimTeam.new()
		team.id = str(data.get("id", "team_%d" % team_index))
		team.display_name = str(data.get("name", team.id))
		team.color = Color.from_string(
			str(data.get("color", "#ffffff")),
			Color.WHITE
		)
		team.attacks_right = bool(data.get("attacks_right", team_index == 0))
		for player_id in data.get("player_ids", []):
			var player: SimPlayer = players_by_id.get(str(player_id))
			if player == null:
				continue
			player.team_id = team.id
			player.home_position = _home_position(player.role, team.attacks_right, field)
			player.position = player.home_position
			team.players.append(player)
		teams.append(team)
	return teams


static func _home_position(
	role: String,
	attacks_right: bool,
	field: MatchFieldData
) -> Vector2:
	var normalized := {
		"defender": Vector2(0.20, 0.50),
		"midfielder": Vector2(0.42, 0.30),
		"forward": Vector2(0.62, 0.65),
	}.get(role, Vector2(0.42, 0.50)) as Vector2
	if not attacks_right:
		normalized.x = 1.0 - normalized.x
		normalized.y = 1.0 - normalized.y
	return Vector2(
		normalized.x * field.width,
		normalized.y * field.height
	)
