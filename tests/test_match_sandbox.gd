extends SceneTree

var event_counts: Dictionary = {}


func _initialize() -> void:
	var field := MatchFieldData.new()
	field.width = PrototypeConfig.FIELD_WIDTH
	field.height = PrototypeConfig.FIELD_HEIGHT
	field.goal_width = PrototypeConfig.GOAL_WIDTH
	var teams := LineupFactory.build_teams(
		_load_json("res://game/data/starting_players.json"),
		_load_json("res://game/data/starting_teams.json"),
		field
	)
	if teams.size() != 2:
		_fail("Expected exactly two teams.")
		return

	var engine := SoccerMatchEngine.new()
	engine.event_emitted.connect(_on_event)
	var state := engine.start_match(
		teams[0],
		teams[1],
		field,
		PrototypeConfig.MATCH_DURATION_SECONDS,
		PrototypeConfig.RANDOM_SEED
	)
	while not state.finished:
		engine.step(1.0 / 30.0)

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
