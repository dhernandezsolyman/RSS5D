class_name SimulationRunner
extends RefCounted

var engine: SoccerMatchEngine
var tuning: MatchTuning = MatchTuning.new()
var _accumulator: float = 0.0


func configure(match_engine: SoccerMatchEngine, tuning_params: MatchTuning) -> void:
	engine = match_engine
	tuning = tuning_params


func reset_accumulator() -> void:
	_accumulator = 0.0


func advance(real_delta: float) -> void:
	if engine == null:
		return
	_accumulator += real_delta * tuning.simulation_speed
	while _accumulator >= tuning.fixed_step:
		engine.step(tuning.fixed_step)
		_accumulator -= tuning.fixed_step
