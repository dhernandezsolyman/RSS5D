class_name PrototypeConfig
extends RefCounted

# Backward-compatible defaults; prefer MatchTuning for live controls.
static func default_tuning() -> MatchTuning:
	return MatchTuning.new()
