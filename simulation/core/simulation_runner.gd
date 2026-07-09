class_name SimulationRunner
extends RefCounted

var engine: SoccerMatchEngine
var simulation_speed: float = 5.0
var fixed_step: float = 1.0 / 30.0
var _accumulator: float = 0.0


func configure(match_engine: SoccerMatchEngine, speed: float = 5.0) -> void:
	engine = match_engine
	simulation_speed = speed


func advance(real_delta: float) -> void:
	if engine == null:
		return
	_accumulator += real_delta * simulation_speed
	while _accumulator >= fixed_step:
		engine.step(fixed_step)
		_accumulator -= fixed_step
