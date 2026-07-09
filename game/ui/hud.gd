class_name MatchHud
extends Control

@onready var home_name_label: Label = %HomeName
@onready var away_name_label: Label = %AwayName
@onready var score_label: Label = %Score
@onready var timer_label: Label = %Timer
@onready var possession_label: Label = %Possession


func set_match_state(state: MatchState) -> void:
	home_name_label.text = state.home_team.display_name
	away_name_label.text = state.away_team.display_name
	score_label.text = state.score_text()
	timer_label.text = "%02d'" % state.soccer_minute()
	possession_label.text = "POSSESSION  %d%% / %d%%" % [
		state.possession.home_percent(),
		100 - state.possession.home_percent(),
	]
