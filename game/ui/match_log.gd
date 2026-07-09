class_name MatchLogView
extends RichTextLabel

var match_duration: float = 180.0
var max_entries: int = 80
var _entries: Array[String] = []


func _ready() -> void:
	bbcode_enabled = true
	scroll_active = true
	fit_content = false


func configure(duration_seconds: float) -> void:
	match_duration = duration_seconds
	clear_log()


func add_match_event(event: MatchEvent) -> void:
	var color := _color_for_kind(event.kind)
	var line := "[color=#777f78]%s[/color] [color=%s]%s[/color]" % [
		event.minute_label(match_duration),
		color,
		event.text,
	]
	_entries.append(line)
	if _entries.size() > max_entries:
		_entries.pop_front()
	text = "\n".join(_entries)
	await get_tree().process_frame
	scroll_to_line(maxi(0, get_line_count() - 1))


func clear_log() -> void:
	_entries.clear()
	text = ""


func _color_for_kind(kind: String) -> String:
	match kind:
		"goal":
			return "#f2df4b"
		"shot":
			return "#ffffff"
		"pass":
			return "#b9d7ff"
		"full_time", "kickoff":
			return "#8de29a"
		"miss":
			return "#c5a1a1"
		_:
			return "#c7cbc7"
