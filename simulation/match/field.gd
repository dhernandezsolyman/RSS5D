class_name MatchFieldData
extends RefCounted

var width: float = 900.0
var height: float = 520.0
var goal_width: float = 150.0
var margin: float = 10.0


func clamp_position(value: Vector2, edge_margin: float = -1.0) -> Vector2:
	var use_margin := margin if edge_margin < 0.0 else edge_margin
	return Vector2(
		clampf(value.x, use_margin, width - use_margin),
		clampf(value.y, use_margin, height - use_margin)
	)


func goal_top() -> float:
	return (height - goal_width) * 0.5


func goal_bottom() -> float:
	return goal_top() + goal_width


func is_inside_goal_mouth(y: float) -> bool:
	return y >= goal_top() and y <= goal_bottom()


func attacking_goal(attacks_right: bool) -> Vector2:
	return Vector2(width if attacks_right else 0.0, height * 0.5)
