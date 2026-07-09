class_name PlayerStats
extends RefCounted

var passing: float = 3.0
var dribbling: float = 3.0
var shooting: float = 3.0
var speed: float = 3.0
var defending: float = 3.0


static func from_dictionary(data: Dictionary) -> PlayerStats:
	var stats := PlayerStats.new()
	stats.passing = float(data.get("passing", 3.0))
	stats.dribbling = float(data.get("dribbling", 3.0))
	stats.shooting = float(data.get("shooting", 3.0))
	stats.speed = float(data.get("speed", 3.0))
	stats.defending = float(data.get("defending", 3.0))
	return stats


func movement_speed(tuning = null) -> float:
	var base := 44.0
	var per_stat := 7.0
	if tuning != null:
		base = tuning.movement_speed_base
		per_stat = tuning.movement_speed_per_stat
	return base + speed * per_stat
