class_name MatchTuning
extends RefCounted

# Match
var match_duration_seconds: float = 180.0
var simulation_speed: float = 5.0
var random_seed: int = 505
var fixed_step: float = 1.0 / 30.0
var max_step_seconds: float = 0.1

# Field
var field_width: float = 900.0
var field_height: float = 520.0
var goal_width: float = 150.0
var field_margin: float = 10.0

# Movement
var movement_speed_base: float = 44.0
var movement_speed_per_stat: float = 7.0
var carrier_speed_scale: float = 0.72
var off_ball_speed_scale: float = 0.82
var off_ball_ball_shift: float = 0.20
var off_ball_attack_push: float = 55.0

# Decision AI
var shoot_range_base: float = 120.0
var shoot_range_per_shooting: float = 13.0
var pass_bias_base: float = 0.22
var pass_bias_per_passing: float = 0.035
var pressure_threshold: float = 70.0
var dribble_forward_distance: float = 95.0
var dribble_lane_spread: float = 70.0

# Pass
var pass_lead_factor: float = 0.25
var pass_speed_base: float = 235.0
var pass_speed_per_passing: float = 13.0
var pass_catch_distance: float = 22.0
var pass_cooldown: float = 1.4

# Dribble
var dribble_cooldown: float = 1.8
var dribble_log_chance: float = 0.45

# Shot
var shot_accuracy_min: float = 0.15
var shot_accuracy_max: float = 0.95
var shot_spread_multiplier: float = 1.8
var shot_speed_base: float = 390.0
var shot_speed_per_shooting: float = 18.0
var shot_cooldown: float = 2.2

# Ball / loose
var side_bounce_factor: float = -0.45
var loose_ball_pickup_distance: float = 15.0

# Tackle
var tackle_range: float = 20.0
var tackle_chance_base: float = 0.05
var tackle_chance_per_defending: float = 0.018
var tackle_winner_cooldown: float = 0.5

# Possession
var possession_cooldown: float = 0.45

# Global player-stat multipliers (applied when teams are built)
var stat_passing_multiplier: float = 1.0
var stat_dribbling_multiplier: float = 1.0
var stat_shooting_multiplier: float = 1.0
var stat_speed_multiplier: float = 1.0
var stat_defending_multiplier: float = 1.0


func create_field() -> MatchFieldData:
	var field := MatchFieldData.new()
	field.width = field_width
	field.height = field_height
	field.goal_width = goal_width
	field.margin = field_margin
	return field


static func parameter_specs() -> Array:
	return [
		{"group": "Match"},
		{
			"key": "match_duration_seconds",
			"label": "Duration (sec)",
			"min": 30.0,
			"max": 600.0,
			"step": 10.0,
			"restart": true,
		},
		{
			"key": "simulation_speed",
			"label": "Sim speed",
			"min": 0.5,
			"max": 20.0,
			"step": 0.5,
			"restart": false,
		},
		{
			"key": "random_seed",
			"label": "Random seed",
			"min": 0.0,
			"max": 9999.0,
			"step": 1.0,
			"restart": true,
			"integer": true,
		},
		{
			"key": "fixed_step",
			"label": "Tick rate (sec)",
			"min": 0.01,
			"max": 0.1,
			"step": 0.005,
			"restart": true,
		},
		{
			"key": "max_step_seconds",
			"label": "Max step (sec)",
			"min": 0.02,
			"max": 0.25,
			"step": 0.01,
			"restart": false,
		},
		{"group": "Field"},
		{
			"key": "field_width",
			"label": "Field width",
			"min": 600.0,
			"max": 1400.0,
			"step": 10.0,
			"restart": true,
		},
		{
			"key": "field_height",
			"label": "Field height",
			"min": 300.0,
			"max": 900.0,
			"step": 10.0,
			"restart": true,
		},
		{
			"key": "goal_width",
			"label": "Goal width",
			"min": 80.0,
			"max": 280.0,
			"step": 5.0,
			"restart": true,
		},
		{
			"key": "field_margin",
			"label": "Field margin",
			"min": 0.0,
			"max": 40.0,
			"step": 1.0,
			"restart": true,
		},
		{"group": "Movement"},
		{
			"key": "movement_speed_base",
			"label": "Move speed base",
			"min": 20.0,
			"max": 80.0,
			"step": 1.0,
			"restart": false,
		},
		{
			"key": "movement_speed_per_stat",
			"label": "Move speed / stat",
			"min": 1.0,
			"max": 20.0,
			"step": 0.5,
			"restart": false,
		},
		{
			"key": "carrier_speed_scale",
			"label": "Carrier speed scale",
			"min": 0.2,
			"max": 1.5,
			"step": 0.05,
			"restart": false,
		},
		{
			"key": "off_ball_speed_scale",
			"label": "Off-ball speed scale",
			"min": 0.2,
			"max": 1.5,
			"step": 0.05,
			"restart": false,
		},
		{
			"key": "off_ball_ball_shift",
			"label": "Off-ball ball shift",
			"min": 0.0,
			"max": 0.5,
			"step": 0.01,
			"restart": false,
		},
		{
			"key": "off_ball_attack_push",
			"label": "Off-ball attack push",
			"min": 0.0,
			"max": 150.0,
			"step": 5.0,
			"restart": false,
		},
		{"group": "Decision AI"},
		{
			"key": "shoot_range_base",
			"label": "Shoot range base",
			"min": 40.0,
			"max": 250.0,
			"step": 5.0,
			"restart": false,
		},
		{
			"key": "shoot_range_per_shooting",
			"label": "Shoot range / stat",
			"min": 0.0,
			"max": 30.0,
			"step": 1.0,
			"restart": false,
		},
		{
			"key": "pass_bias_base",
			"label": "Pass bias base",
			"min": 0.0,
			"max": 1.0,
			"step": 0.01,
			"restart": false,
		},
		{
			"key": "pass_bias_per_passing",
			"label": "Pass bias / stat",
			"min": 0.0,
			"max": 0.15,
			"step": 0.005,
			"restart": false,
		},
		{
			"key": "pressure_threshold",
			"label": "Pressure threshold",
			"min": 20.0,
			"max": 150.0,
			"step": 5.0,
			"restart": false,
		},
		{
			"key": "dribble_forward_distance",
			"label": "Dribble distance",
			"min": 30.0,
			"max": 200.0,
			"step": 5.0,
			"restart": false,
		},
		{
			"key": "dribble_lane_spread",
			"label": "Dribble lane spread",
			"min": 0.0,
			"max": 150.0,
			"step": 5.0,
			"restart": false,
		},
		{"group": "Pass"},
		{
			"key": "pass_lead_factor",
			"label": "Pass lead factor",
			"min": 0.0,
			"max": 1.0,
			"step": 0.05,
			"restart": false,
		},
		{
			"key": "pass_speed_base",
			"label": "Pass speed base",
			"min": 100.0,
			"max": 500.0,
			"step": 5.0,
			"restart": false,
		},
		{
			"key": "pass_speed_per_passing",
			"label": "Pass speed / stat",
			"min": 0.0,
			"max": 40.0,
			"step": 1.0,
			"restart": false,
		},
		{
			"key": "pass_catch_distance",
			"label": "Pass catch distance",
			"min": 5.0,
			"max": 50.0,
			"step": 1.0,
			"restart": false,
		},
		{
			"key": "pass_cooldown",
			"label": "Pass cooldown",
			"min": 0.2,
			"max": 4.0,
			"step": 0.1,
			"restart": false,
		},
		{"group": "Dribble"},
		{
			"key": "dribble_cooldown",
			"label": "Dribble cooldown",
			"min": 0.2,
			"max": 4.0,
			"step": 0.1,
			"restart": false,
		},
		{
			"key": "dribble_log_chance",
			"label": "Dribble log chance",
			"min": 0.0,
			"max": 1.0,
			"step": 0.05,
			"restart": false,
		},
		{"group": "Shot"},
		{
			"key": "shot_accuracy_min",
			"label": "Shot accuracy min",
			"min": 0.0,
			"max": 1.0,
			"step": 0.05,
			"restart": false,
		},
		{
			"key": "shot_accuracy_max",
			"label": "Shot accuracy max",
			"min": 0.0,
			"max": 1.0,
			"step": 0.05,
			"restart": false,
		},
		{
			"key": "shot_spread_multiplier",
			"label": "Shot spread mult",
			"min": 0.0,
			"max": 4.0,
			"step": 0.1,
			"restart": false,
		},
		{
			"key": "shot_speed_base",
			"label": "Shot speed base",
			"min": 150.0,
			"max": 700.0,
			"step": 10.0,
			"restart": false,
		},
		{
			"key": "shot_speed_per_shooting",
			"label": "Shot speed / stat",
			"min": 0.0,
			"max": 50.0,
			"step": 1.0,
			"restart": false,
		},
		{
			"key": "shot_cooldown",
			"label": "Shot cooldown",
			"min": 0.2,
			"max": 5.0,
			"step": 0.1,
			"restart": false,
		},
		{"group": "Ball / Tackle"},
		{
			"key": "side_bounce_factor",
			"label": "Side bounce",
			"min": -1.0,
			"max": 0.0,
			"step": 0.05,
			"restart": false,
		},
		{
			"key": "loose_ball_pickup_distance",
			"label": "Loose ball pickup",
			"min": 5.0,
			"max": 40.0,
			"step": 1.0,
			"restart": false,
		},
		{
			"key": "tackle_range",
			"label": "Tackle range",
			"min": 5.0,
			"max": 50.0,
			"step": 1.0,
			"restart": false,
		},
		{
			"key": "tackle_chance_base",
			"label": "Tackle chance base",
			"min": 0.0,
			"max": 0.5,
			"step": 0.01,
			"restart": false,
		},
		{
			"key": "tackle_chance_per_defending",
			"label": "Tackle chance / stat",
			"min": 0.0,
			"max": 0.1,
			"step": 0.005,
			"restart": false,
		},
		{
			"key": "tackle_winner_cooldown",
			"label": "Tackle winner cooldown",
			"min": 0.0,
			"max": 3.0,
			"step": 0.1,
			"restart": false,
		},
		{
			"key": "possession_cooldown",
			"label": "Possession cooldown",
			"min": 0.0,
			"max": 3.0,
			"step": 0.05,
			"restart": false,
		},
		{"group": "Player stat multipliers"},
		{
			"key": "stat_passing_multiplier",
			"label": "Passing x",
			"min": 0.5,
			"max": 2.0,
			"step": 0.05,
			"restart": true,
		},
		{
			"key": "stat_dribbling_multiplier",
			"label": "Dribbling x",
			"min": 0.5,
			"max": 2.0,
			"step": 0.05,
			"restart": true,
		},
		{
			"key": "stat_shooting_multiplier",
			"label": "Shooting x",
			"min": 0.5,
			"max": 2.0,
			"step": 0.05,
			"restart": true,
		},
		{
			"key": "stat_speed_multiplier",
			"label": "Speed x",
			"min": 0.5,
			"max": 2.0,
			"step": 0.05,
			"restart": true,
		},
		{
			"key": "stat_defending_multiplier",
			"label": "Defending x",
			"min": 0.5,
			"max": 2.0,
			"step": 0.05,
			"restart": true,
		},
	]
