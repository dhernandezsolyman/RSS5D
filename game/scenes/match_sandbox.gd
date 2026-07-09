class_name MatchSandbox
extends Node2D

@onready var renderer: MatchRenderer = %MatchRenderer
@onready var match_log: MatchLogView = %MatchLog
@onready var hud: MatchHud = %Hud
@onready var status_label: Label = %Status

var match_engine := SoccerMatchEngine.new()
var runner := SimulationRunner.new()
var match_state: MatchState


func _ready() -> void:
	var field := MatchFieldData.new()
	field.width = PrototypeConfig.FIELD_WIDTH
	field.height = PrototypeConfig.FIELD_HEIGHT
	field.goal_width = PrototypeConfig.GOAL_WIDTH

	var player_catalog := _load_json_array("res://game/data/starting_players.json")
	var team_catalog := _load_json_array("res://game/data/starting_teams.json")
	var teams := LineupFactory.build_teams(player_catalog, team_catalog, field)
	if teams.size() < 2:
		push_error("Match sandbox requires two teams.")
		status_label.text = "DATA ERROR"
		return

	match_log.configure(PrototypeConfig.MATCH_DURATION_SECONDS)
	match_engine.event_emitted.connect(match_log.add_match_event)
	match_engine.match_finished.connect(_on_match_finished)
	match_state = match_engine.start_match(
		teams[0],
		teams[1],
		field,
		PrototypeConfig.MATCH_DURATION_SECONDS,
		PrototypeConfig.RANDOM_SEED
	)
	runner.configure(match_engine, PrototypeConfig.SIMULATION_SPEED)
	renderer.set_match_state(match_state)
	hud.set_match_state(match_state)
	status_label.text = "AUTOMATED 3v3  ·  %.1fx SPEED" % PrototypeConfig.SIMULATION_SPEED


func _process(delta: float) -> void:
	if match_state == null:
		return
	runner.advance(delta)
	renderer.set_match_state(match_state)
	hud.set_match_state(match_state)


func _on_match_finished(final_state: MatchState) -> void:
	status_label.text = "FULL TIME  ·  %s" % final_state.score_text()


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
