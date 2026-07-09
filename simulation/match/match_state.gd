class_name MatchState
extends RefCounted

var field: MatchFieldData
var home_team: SimTeam
var away_team: SimTeam
var ball: SimBall = SimBall.new()
var possession: PossessionState = PossessionState.new()
var elapsed_seconds: float = 0.0
var duration_seconds: float = 180.0
var home_score: int = 0
var away_score: int = 0
var finished: bool = false


func all_players() -> Array[SimPlayer]:
	var result: Array[SimPlayer] = []
	result.append_array(home_team.players)
	result.append_array(away_team.players)
	return result


func find_player(player_id: String) -> SimPlayer:
	var player := home_team.get_player(player_id)
	if player != null:
		return player
	return away_team.get_player(player_id)


func team_for_player(player: SimPlayer) -> SimTeam:
	return home_team if player.team_id == home_team.id else away_team


func opponent_of(team: SimTeam) -> SimTeam:
	return away_team if team.id == home_team.id else home_team


func soccer_minute() -> int:
	if duration_seconds <= 0.0:
		return 0
	return clampi(floori(elapsed_seconds / duration_seconds * 90.0), 0, 90)


func score_text() -> String:
	return "%d - %d" % [home_score, away_score]
