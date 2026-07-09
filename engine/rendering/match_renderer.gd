class_name MatchRenderer
extends Node2D

var match_state: MatchState

const PITCH_COLOR := Color("#194f2b")
const STRIPE_COLOR := Color("#1d5931")
const LINE_COLOR := Color(0.78, 0.9, 0.78, 0.75)
const BALL_COLOR := Color("#f7f7ed")


func set_match_state(value: MatchState) -> void:
	match_state = value
	queue_redraw()


func _process(_delta: float) -> void:
	if match_state != null:
		queue_redraw()


func _draw() -> void:
	if match_state == null:
		return
	var field := match_state.field
	var bounds := Rect2(Vector2.ZERO, Vector2(field.width, field.height))
	draw_rect(bounds, PITCH_COLOR)

	var stripe_width := field.width / 10.0
	for stripe_index in range(10):
		if stripe_index % 2 == 0:
			draw_rect(
				Rect2(stripe_index * stripe_width, 0.0, stripe_width, field.height),
				STRIPE_COLOR
			)

	draw_rect(bounds, LINE_COLOR, false, 3.0)
	draw_line(
		Vector2(field.width * 0.5, 0.0),
		Vector2(field.width * 0.5, field.height),
		LINE_COLOR,
		2.0
	)
	draw_circle(
		Vector2(field.width * 0.5, field.height * 0.5),
		64.0,
		LINE_COLOR,
		false,
		2.0
	)
	draw_circle(Vector2(field.width * 0.5, field.height * 0.5), 4.0, LINE_COLOR)
	_draw_penalty_area(false)
	_draw_penalty_area(true)
	_draw_goals()

	for player in match_state.home_team.players:
		_draw_player(player, match_state.home_team.color)
	for player in match_state.away_team.players:
		_draw_player(player, match_state.away_team.color)

	draw_circle(match_state.ball.position, 7.0, Color(0.0, 0.0, 0.0, 0.45))
	draw_circle(match_state.ball.position - Vector2(1.5, 1.5), 5.5, BALL_COLOR)


func _draw_penalty_area(right_side: bool) -> void:
	var field := match_state.field
	var box_width := 105.0
	var box_height := 260.0
	var x := field.width - box_width if right_side else 0.0
	draw_rect(
		Rect2(x, (field.height - box_height) * 0.5, box_width, box_height),
		LINE_COLOR,
		false,
		2.0
	)


func _draw_goals() -> void:
	var field := match_state.field
	var top := field.goal_top()
	draw_rect(Rect2(-14.0, top, 14.0, field.goal_width), LINE_COLOR, false, 2.0)
	draw_rect(
		Rect2(field.width, top, 14.0, field.goal_width),
		LINE_COLOR,
		false,
		2.0
	)


func _draw_player(player: SimPlayer, color: Color) -> void:
	var owns_ball := match_state.ball.owner_id == player.id
	if owns_ball:
		draw_circle(player.position, 17.0, Color(1.0, 0.9, 0.2, 0.85), false, 3.0)
	draw_circle(player.position + Vector2(2.0, 2.0), 13.0, Color(0.0, 0.0, 0.0, 0.35))
	draw_circle(player.position, 12.0, color)
	draw_circle(player.position, 12.0, Color(0.95, 0.95, 0.95, 0.7), false, 1.5)

	var role_letter := player.role.left(1).to_upper()
	draw_string(
		ThemeDB.fallback_font,
		player.position + Vector2(-5.0, 5.0),
		role_letter,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1.0,
		13,
		Color.WHITE
	)
	draw_string(
		ThemeDB.fallback_font,
		player.position + Vector2(-40.0, 31.0),
		player.display_name,
		HORIZONTAL_ALIGNMENT_CENTER,
		80.0,
		12,
		Color(0.95, 0.95, 0.95, 0.9)
	)
