class_name SoccerMatchEngine
extends RefCounted

signal event_emitted(event: MatchEvent)
signal state_changed(state: MatchState)
signal match_finished(state: MatchState)

var state: MatchState
var rng := RandomNumberGenerator.new()
var decision_engine := MatchDecisionEngine.new()
var tuning: MatchTuning = MatchTuning.new()


func configure(tuning_params: MatchTuning) -> void:
	tuning = tuning_params
	decision_engine.tuning = tuning_params


func start_match(
	home_team: SimTeam,
	away_team: SimTeam,
	field: MatchFieldData,
	duration_seconds: float = 180.0,
	random_seed: int = 5
) -> MatchState:
	rng.seed = random_seed
	state = MatchState.new()
	state.home_team = home_team
	state.away_team = away_team
	state.field = field
	state.duration_seconds = duration_seconds
	for player in state.all_players():
		player.tuning = tuning
		player.reset_to_home()
		player.intent_target = player.home_position
	_kickoff(state.home_team)
	_emit_event("kickoff", "Kickoff. %s vs. %s." % [
		state.home_team.display_name,
		state.away_team.display_name,
	])
	return state


func step(delta: float) -> void:
	if state == null or state.finished:
		return

	var simulation_delta := minf(delta, tuning.max_step_seconds)
	state.elapsed_seconds += simulation_delta
	state.possession.update_time(simulation_delta, state.home_team.id)

	for player in state.all_players():
		player.action_cooldown = maxf(0.0, player.action_cooldown - simulation_delta)

	_update_off_ball_players(simulation_delta)

	if state.ball.owner_id != "":
		_update_carrier(simulation_delta)
		_attempt_tackle(simulation_delta)
	else:
		_update_free_ball(simulation_delta)

	if state.elapsed_seconds >= state.duration_seconds:
		_finish_match()
	else:
		state_changed.emit(state)


func _update_carrier(delta: float) -> void:
	var carrier := state.find_player(state.ball.owner_id)
	if carrier == null:
		state.ball.owner_id = ""
		state.possession.clear()
		return

	var team := state.team_for_player(carrier)
	if carrier.intent_target == Vector2.ZERO:
		carrier.intent_target = state.field.attacking_goal(team.attacks_right)
	carrier.move_toward_point(carrier.intent_target, delta, tuning.carrier_speed_scale)
	carrier.position = state.field.clamp_position(carrier.position)
	state.ball.position = carrier.position

	if carrier.action_cooldown > 0.0:
		return

	var action := decision_engine.choose_action(
		carrier,
		team,
		state.opponent_of(team),
		state.field,
		rng
	)
	match str(action.get("type", "dribble")):
		"pass":
			_execute_pass(carrier, action.get("receiver"))
		"shoot":
			_execute_shot(carrier, action.get("target", Vector2.ZERO))
		_:
			_execute_dribble(carrier, action.get("target", carrier.position))


func _execute_pass(carrier: SimPlayer, receiver: SimPlayer) -> void:
	if receiver == null:
		return
	var target := receiver.position + receiver.velocity * tuning.pass_lead_factor
	state.ball.position = carrier.position
	state.ball.release(
		target - carrier.position,
		tuning.pass_speed_base + carrier.stats.passing * tuning.pass_speed_per_passing,
		receiver.id
	)
	state.possession.clear()
	carrier.action_cooldown = tuning.pass_cooldown
	_emit_event(
		"pass",
		"%s passes toward %s." % [carrier.display_name, receiver.display_name],
		carrier.team_id,
		carrier.id
	)


func _execute_dribble(carrier: SimPlayer, target: Vector2) -> void:
	carrier.intent_target = state.field.clamp_position(target)
	carrier.action_cooldown = tuning.dribble_cooldown
	if rng.randf() < tuning.dribble_log_chance:
		_emit_event(
			"dribble",
			"%s carries the ball forward." % carrier.display_name,
			carrier.team_id,
			carrier.id
		)


func _execute_shot(carrier: SimPlayer, target: Vector2) -> void:
	var team := state.team_for_player(carrier)
	var accuracy := clampf(
		carrier.stats.shooting / 10.0,
		tuning.shot_accuracy_min,
		tuning.shot_accuracy_max
	)
	var spread := (1.0 - accuracy) * state.field.goal_width * tuning.shot_spread_multiplier
	target.y += rng.randf_range(-spread, spread)
	state.ball.position = carrier.position
	state.ball.release(
		target - carrier.position,
		tuning.shot_speed_base + carrier.stats.shooting * tuning.shot_speed_per_shooting
	)
	state.ball.is_shot = true
	state.ball.last_touch_team_id = team.id
	state.possession.clear()
	carrier.action_cooldown = tuning.shot_cooldown
	_emit_event(
		"shot",
		"%s shoots." % carrier.display_name,
		carrier.team_id,
		carrier.id
	)


func _update_free_ball(delta: float) -> void:
	state.ball.position += state.ball.velocity * delta

	if state.ball.position.x < 0.0 or state.ball.position.x > state.field.width:
		_resolve_end_line()
		return

	if state.ball.position.y < 0.0 or state.ball.position.y > state.field.height:
		state.ball.position.y = clampf(state.ball.position.y, 0.0, state.field.height)
		state.ball.velocity.y *= tuning.side_bounce_factor

	var receiver := state.find_player(state.ball.intended_receiver_id)
	if receiver != null and receiver.position.distance_to(state.ball.position) < tuning.pass_catch_distance:
		_give_possession(receiver, "receives the pass")
		return

	var closest: SimPlayer = null
	var closest_distance := INF
	for player in state.all_players():
		var distance := player.position.distance_to(state.ball.position)
		if distance < closest_distance:
			closest = player
			closest_distance = distance
	if closest != null and closest_distance < tuning.loose_ball_pickup_distance:
		var description := "collects the loose ball"
		if state.ball.intended_receiver_id != "" and closest.id != state.ball.intended_receiver_id:
			description = "intercepts the pass"
		_give_possession(closest, description)


func _attempt_tackle(delta: float) -> void:
	var carrier := state.find_player(state.ball.owner_id)
	if carrier == null:
		return
	var carrier_team := state.team_for_player(carrier)
	var opponents := state.opponent_of(carrier_team)
	for opponent in opponents.players:
		if opponent.position.distance_to(carrier.position) > tuning.tackle_range:
			continue
		var chance_per_second := (
			tuning.tackle_chance_base
			+ opponent.stats.defending * tuning.tackle_chance_per_defending
		)
		if rng.randf() < chance_per_second * delta:
			_give_possession(opponent, "wins the ball from %s" % carrier.display_name)
			opponent.action_cooldown = tuning.tackle_winner_cooldown
			return


func _update_off_ball_players(delta: float) -> void:
	var owner: SimPlayer = state.find_player(state.ball.owner_id)
	for team: SimTeam in [state.home_team, state.away_team]:
		var opponents: SimTeam = state.opponent_of(team)
		for player: SimPlayer in team.players:
			if owner != null and player.id == owner.id:
				continue
			var target: Vector2 = player.home_position
			var ball_shift := (
				(state.ball.position.x - state.field.width * 0.5) * tuning.off_ball_ball_shift
			)
			target.x += ball_shift
			if owner != null and owner.team_id == team.id:
				var direction := 1.0 if team.attacks_right else -1.0
				target.x += direction * tuning.off_ball_attack_push
			elif owner != null and owner.team_id == opponents.id:
				if player == _nearest_player(state.ball.position, team.players):
					target = owner.position
			player.move_toward_point(
				state.field.clamp_position(target),
				delta,
				tuning.off_ball_speed_scale
			)
			player.position = state.field.clamp_position(player.position)


func _resolve_end_line() -> void:
	var scored := (
		state.ball.is_shot
		and state.field.is_inside_goal_mouth(state.ball.position.y)
	)
	var scoring_team: SimTeam = null
	if scored:
		scoring_team = (
			state.home_team
			if state.ball.last_touch_team_id == state.home_team.id
			else state.away_team
		)
		if scoring_team.id == state.home_team.id:
			state.home_score += 1
		else:
			state.away_score += 1
		_emit_event(
			"goal",
			"GOAL for %s. Score: %s." % [
				scoring_team.display_name,
				state.score_text(),
			],
			scoring_team.id
		)
		_kickoff(state.opponent_of(scoring_team))
	else:
		var attacking_team := (
			state.home_team
			if state.ball.last_touch_team_id == state.home_team.id
			else state.away_team
		)
		_emit_event("miss", "The shot goes wide.", attacking_team.id)
		_give_possession(state.opponent_of(attacking_team).defender(), "restarts play")


func _kickoff(team: SimTeam) -> void:
	for player in state.all_players():
		player.reset_to_home()
	var starter := team.midfielder()
	starter.position = Vector2(state.field.width * 0.5, state.field.height * 0.5)
	_give_possession(starter, "takes the kickoff", false)


func _give_possession(
	player: SimPlayer,
	description: String,
	log_event: bool = true
) -> void:
	state.ball.attach_to(player)
	state.possession.set_holder(player)
	var team := state.team_for_player(player)
	player.intent_target = state.field.attacking_goal(team.attacks_right)
	player.action_cooldown = maxf(player.action_cooldown, tuning.possession_cooldown)
	if log_event:
		_emit_event(
			"possession",
			"%s %s." % [player.display_name, description],
			player.team_id,
			player.id
		)


func _nearest_player(point: Vector2, players: Array[SimPlayer]) -> SimPlayer:
	var result: SimPlayer = null
	var best_distance := INF
	for player in players:
		var distance := player.position.distance_to(point)
		if distance < best_distance:
			best_distance = distance
			result = player
	return result


func _finish_match() -> void:
	state.elapsed_seconds = state.duration_seconds
	state.finished = true
	state.ball.stop()
	_emit_event(
		"full_time",
		"Full time. %s %s %s." % [
			state.home_team.display_name,
			state.score_text(),
			state.away_team.display_name,
		]
	)
	state_changed.emit(state)
	match_finished.emit(state)


func _emit_event(
	kind: String,
	text: String,
	team_id: String = "",
	player_id: String = ""
) -> void:
	event_emitted.emit(
		MatchEvent.create(
			state.elapsed_seconds,
			kind,
			text,
			team_id,
			player_id
		)
	)
