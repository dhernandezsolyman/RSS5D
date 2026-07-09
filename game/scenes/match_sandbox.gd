class_name MatchSandbox
extends Node2D

@onready var renderer: MatchRenderer = %MatchRenderer
@onready var match_log: MatchLogView = %MatchLog
@onready var hud: MatchHud = %Hud
@onready var status_label: Label = %Status
@onready var tuning_panel: MatchTuningPanel = %TuningPanel

var match_engine := SoccerMatchEngine.new()
var runner := SimulationRunner.new()
var match_state: MatchState
var tuning := MatchTuning.new()


func _ready() -> void:
	tuning_panel.bind_tuning(tuning)
	tuning_panel.restart_requested.connect(restart_match)
	_start_match()


func _process(delta: float) -> void:
	if match_state == null or match_state.finished:
		return
	runner.advance(delta)
	renderer.set_match_state(match_state)
	hud.set_match_state(match_state)
	status_label.text = "AUTOMATED 3v3  ·  %.1fx SPEED" % tuning.simulation_speed


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		restart_match()
		get_viewport().set_input_as_handled()


func restart_match() -> void:
	_start_match()


func _start_match() -> void:
	if match_engine.event_emitted.is_connected(match_log.add_match_event):
		match_engine.event_emitted.disconnect(match_log.add_match_event)
	if match_engine.match_finished.is_connected(_on_match_finished):
		match_engine.match_finished.disconnect(_on_match_finished)

	match_engine = SoccerMatchEngine.new()
	match_engine.configure(tuning)
	match_engine.event_emitted.connect(match_log.add_match_event)
	match_engine.match_finished.connect(_on_match_finished)

	var field := tuning.create_field()
	var player_catalog := _load_json_array("res://game/data/starting_players.json")
	var team_catalog := _load_json_array("res://game/data/starting_teams.json")
	var teams := LineupFactory.build_teams(player_catalog, team_catalog, field)
	if teams.size() < 2:
		push_error("Match sandbox requires two teams.")
		status_label.text = "DATA ERROR"
		return

	for team in teams:
		_apply_stat_multipliers(team.players)

	match_log.configure(tuning.match_duration_seconds)
	match_state = match_engine.start_match(
		teams[0],
		teams[1],
		field,
		tuning.match_duration_seconds,
		tuning.random_seed
	)
	runner.configure(match_engine, tuning)
	runner.reset_accumulator()
	renderer.set_match_state(match_state)
	hud.set_match_state(match_state)
	status_label.text = "AUTOMATED 3v3  ·  %.1fx SPEED" % tuning.simulation_speed


func _on_match_finished(final_state: MatchState) -> void:
	status_label.text = "FULL TIME  ·  %s  ·  PRESS R TO RESTART" % final_state.score_text()


func _apply_stat_multipliers(players: Array) -> void:
	for player in players:
		player.stats.passing *= tuning.stat_passing_multiplier
		player.stats.dribbling *= tuning.stat_dribbling_multiplier
		player.stats.shooting *= tuning.stat_shooting_multiplier
		player.stats.speed *= tuning.stat_speed_multiplier
		player.stats.defending *= tuning.stat_defending_multiplier


func _load_json_array(path: String) -> Array:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Unable to open data file: %s" % path)
		return []
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Array:
		return parsed
	push_error("Expected an array in data file: %s" % path)
	return []
