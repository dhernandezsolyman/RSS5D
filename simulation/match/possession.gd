class_name PossessionState
extends RefCounted

var player_id: String = ""
var team_id: String = ""
var home_seconds: float = 0.0
var away_seconds: float = 0.0


func set_holder(player: SimPlayer) -> void:
	player_id = player.id
	team_id = player.team_id


func clear() -> void:
	player_id = ""
	team_id = ""


func update_time(delta: float, home_team_id: String) -> void:
	if team_id == "":
		return
	if team_id == home_team_id:
		home_seconds += delta
	else:
		away_seconds += delta


func home_percent() -> int:
	var total := home_seconds + away_seconds
	if total <= 0.0:
		return 50
	return roundi(home_seconds / total * 100.0)
