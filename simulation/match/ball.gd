class_name SimBall
extends RefCounted

var position: Vector2 = Vector2.ZERO
var velocity: Vector2 = Vector2.ZERO
var owner_id: String = ""
var intended_receiver_id: String = ""
var last_touch_team_id: String = ""
var is_shot: bool = false


func attach_to(player: SimPlayer) -> void:
	owner_id = player.id
	intended_receiver_id = ""
	last_touch_team_id = player.team_id
	is_shot = false
	velocity = Vector2.ZERO
	position = player.position


func release(direction: Vector2, speed: float, receiver_id: String = "") -> void:
	owner_id = ""
	intended_receiver_id = receiver_id
	velocity = direction.normalized() * speed


func stop() -> void:
	velocity = Vector2.ZERO
	intended_receiver_id = ""
	is_shot = false
