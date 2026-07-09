class_name MatchDecisionEngine
extends RefCounted


func choose_action(
	player: SimPlayer,
	team: SimTeam,
	opponents: SimTeam,
	field: MatchFieldData,
	rng: RandomNumberGenerator
) -> Dictionary:
	var goal := field.attacking_goal(team.attacks_right)
	var goal_distance := player.position.distance_to(goal)
	var pressure := _nearest_distance(player.position, opponents.players)
	var shoot_range := 120.0 + player.stats.shooting * 13.0

	if goal_distance <= shoot_range:
		return {"type": "shoot", "target": goal}

	var receiver := _best_receiver(player, team)
	var pass_bias := 0.22 + player.stats.passing * 0.035
	if receiver != null and (pressure < 70.0 or rng.randf() < pass_bias):
		return {"type": "pass", "receiver": receiver}

	var direction := 1.0 if team.attacks_right else -1.0
	var lane_shift := rng.randf_range(-70.0, 70.0)
	return {
		"type": "dribble",
		"target": field.clamp_position(
			player.position + Vector2(direction * 95.0, lane_shift)
		),
	}


func _best_receiver(carrier: SimPlayer, team: SimTeam) -> SimPlayer:
	var candidates: Array[SimPlayer] = []
	for player in team.players:
		if player.id != carrier.id:
			candidates.append(player)
	if candidates.is_empty():
		return null
	candidates.sort_custom(func(a: SimPlayer, b: SimPlayer) -> bool:
		if team.attacks_right:
			return a.position.x > b.position.x
		return a.position.x < b.position.x
	)
	return candidates[0]


func _nearest_distance(point: Vector2, players: Array[SimPlayer]) -> float:
	var result := INF
	for player in players:
		result = minf(result, point.distance_to(player.position))
	return result
