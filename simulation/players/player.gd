class_name SimPlayer
extends RefCounted

var id: String = ""
var display_name: String = ""
var team_id: String = ""
var role: String = "midfielder"
var position: Vector2 = Vector2.ZERO
var home_position: Vector2 = Vector2.ZERO
var velocity: Vector2 = Vector2.ZERO
var intent_target: Vector2 = Vector2.ZERO
var stats: PlayerStats = PlayerStats.new()
var action_cooldown: float = 0.0
var tuning = null


static func from_dictionary(data: Dictionary) -> SimPlayer:
	var player := SimPlayer.new()
	player.id = str(data.get("id", "unknown"))
	player.display_name = str(data.get("name", player.id))
	player.role = str(data.get("role", "midfielder"))
	player.stats = PlayerStats.from_dictionary(data.get("stats", {}))
	return player


func reset_to_home() -> void:
	position = home_position
	velocity = Vector2.ZERO
	intent_target = home_position
	action_cooldown = 0.0


func move_toward_point(target: Vector2, delta: float, speed_scale: float = 1.0) -> void:
	var offset := target - position
	if offset.length_squared() < 1.0:
		velocity = Vector2.ZERO
		return
	velocity = offset.normalized() * stats.movement_speed(tuning) * speed_scale
	position += velocity * delta
