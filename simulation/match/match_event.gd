class_name MatchEvent
extends RefCounted

var time_seconds: float = 0.0
var kind: String = "info"
var text: String = ""
var team_id: String = ""
var player_id: String = ""


static func create(
	event_time: float,
	event_kind: String,
	event_text: String,
	event_team_id: String = "",
	event_player_id: String = ""
) -> MatchEvent:
	var event := MatchEvent.new()
	event.time_seconds = event_time
	event.kind = event_kind
	event.text = event_text
	event.team_id = event_team_id
	event.player_id = event_player_id
	return event


func minute_label(match_duration: float) -> String:
	if match_duration <= 0.0:
		return "0'"
	var soccer_minute := floori(time_seconds / match_duration * 90.0)
	return "%d'" % clampi(soccer_minute, 0, 90)
