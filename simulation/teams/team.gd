class_name SimTeam
extends RefCounted

var id: String = ""
var display_name: String = ""
var color: Color = Color.WHITE
var attacks_right: bool = true
var players: Array[SimPlayer] = []


func get_player(player_id: String) -> SimPlayer:
	for player in players:
		if player.id == player_id:
			return player
	return null


func forward() -> SimPlayer:
	return player_in_role("forward")


func midfielder() -> SimPlayer:
	return player_in_role("midfielder")


func defender() -> SimPlayer:
	return player_in_role("defender")


func player_in_role(role_name: String) -> SimPlayer:
	for player in players:
		if player.role == role_name:
			return player
	return players[0] if not players.is_empty() else null
