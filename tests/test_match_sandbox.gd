extends SceneTree

var event_counts: Dictionary = {}


func _initialize() -> void:
	var tuning := MatchTuning.new()
	var field := tuning.create_field()
	var teams := LineupFactory.build_teams(
		_load_json("res://game/data/starting_players.json"),
		_load_json("res://game/data/starting_teams.json"),
		field
	)
	if teams.size() != 2:
		_fail("Expected exactly two teams.")
		return

	for team in teams:
		_apply_stat_multipliers(team.players, tuning)

	var engine := SoccerMatchEngine.new()
	engine.configure(tuning)
	engine.event_emitted.connect(_on_event)
	var state := engine.start_match(
		teams[0],
		teams[1],
		field,
		tuning.match_duration_seconds,
		tuning.random_seed
	)
	while not state.finished:
		engine.step(tuning.fixed_step)

	for required_kind in ["kickoff", "pass", "dribble", "shot", "full_time"]:
		if int(event_counts.get(required_kind, 0)) <= 0:
			_fail("Expected at least one '%s' event." % required_kind)
			return
	if state.possession.home_seconds + state.possession.away_seconds <= 0.0:
		_fail("Possession time was not tracked.")
		return
	if state.elapsed_seconds != state.duration_seconds:
		_fail("Match timer did not reach full time.")
		return

	print("MATCH_SANDBOX_OK score=%s possession=%d%% events=%s" % [
		state.score_text(),
		state.possession.home_percent(),
		str(event_counts),
	])
	quit(0)


func _on_event(event: MatchEvent) -> void:
	event_counts[event.kind] = int(event_counts.get(event.kind, 0)) + 1


func _load_json(path: String) -> Array:
	var file := FileAccess.open(path, FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Array else []


func _fail(message: String) -> void:
	push_error(message)
	quit(1)


func _apply_stat_multipliers(players: Array, tuning: MatchTuning) -> void:
	for player in players:
		player.stats.passing *= tuning.stat_passing_multiplier
		player.stats.dribbling *= tuning.stat_dribbling_multiplier
		player.stats.shooting *= tuning.stat_shooting_multiplier
		player.stats.speed *= tuning.stat_speed_multiplier
		player.stats.defending *= tuning.stat_defending_multiplier
