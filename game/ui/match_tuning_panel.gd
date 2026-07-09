class_name MatchTuningPanel
extends Control

signal restart_requested

var tuning: MatchTuning
var _rows_container: VBoxContainer
var _value_labels: Dictionary = {}
var _restart_hint: Label


func bind_tuning(tuning_params: MatchTuning) -> void:
	tuning = tuning_params
	if is_node_ready():
		_rebuild_rows()


func _ready() -> void:
	if tuning == null:
		tuning = MatchTuning.new()
	if _rows_container == null:
		_build_shell()
	_rebuild_rows()


func _build_shell() -> void:
	var panel_bg := ColorRect.new()
	panel_bg.color = Color(0.065, 0.075, 0.067, 1)
	panel_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel_bg)

	var border := ReferenceRect.new()
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	border.border_color = Color(0.28, 0.34, 0.29, 1)
	border.border_width = 2.0
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(border)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 10.0
	root.offset_top = 8.0
	root.offset_right = -10.0
	root.offset_bottom = -8.0
	root.add_theme_constant_override("separation", 6)
	add_child(root)

	var title := Label.new()
	title.text = "TUNING"
	title.add_theme_color_override("font_color", Color(0.94, 0.86, 0.29, 1))
	title.add_theme_font_size_override("font_size", 17)
	root.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_rows_container = VBoxContainer.new()
	_rows_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_container.add_theme_constant_override("separation", 4)
	scroll.add_child(_rows_container)

	_restart_hint = Label.new()
	_restart_hint.text = "Field, seed, and stat multipliers need Restart (R)."
	_restart_hint.autowrap_mode = TextServer.AUTOWRAP_WORD
	_restart_hint.add_theme_color_override("font_color", Color(0.52, 0.58, 0.53, 1))
	_restart_hint.add_theme_font_size_override("font_size", 11)
	root.add_child(_restart_hint)

	var restart_button := Button.new()
	restart_button.text = "Restart Match (R)"
	restart_button.pressed.connect(_on_restart_pressed)
	root.add_child(restart_button)


func _rebuild_rows() -> void:
	if _rows_container == null:
		return
	for child in _rows_container.get_children():
		child.queue_free()
	_value_labels.clear()

	for spec in MatchTuning.parameter_specs():
		if spec.has("group"):
			var group_label := Label.new()
			group_label.text = str(spec["group"]).to_upper()
			group_label.add_theme_color_override("font_color", Color(0.75, 0.78, 0.75, 1))
			group_label.add_theme_font_size_override("font_size", 12)
			_rows_container.add_child(group_label)
			continue
		_rows_container.add_child(_make_row(spec))


func _make_row(spec: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)

	var label := Label.new()
	label.text = str(spec["label"])
	label.custom_minimum_size = Vector2(118.0, 0.0)
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color(0.78, 0.8, 0.78, 1))
	row.add_child(label)

	var key := str(spec["key"])
	var current_value: float = float(tuning.get(key))
	var min_value: float = float(spec["min"])
	var max_value: float = float(spec["max"])
	var step: float = float(spec["step"])
	var is_integer := bool(spec.get("integer", false))

	var slider := HSlider.new()
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.value = current_value
	slider.custom_minimum_size = Vector2(90.0, 0.0)
	slider.value_changed.connect(func(value: float) -> void:
		if is_integer:
			tuning.set(key, int(round(value)))
		else:
			tuning.set(key, value)
		_update_value_label(key, is_integer)
	)
	row.add_child(slider)

	var value_label := Label.new()
	value_label.custom_minimum_size = Vector2(52.0, 0.0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_font_size_override("font_size", 11)
	value_label.add_theme_color_override("font_color", Color(0.94, 0.86, 0.29, 1))
	_value_labels[key] = {"label": value_label, "integer": is_integer}
	_update_value_label(key, is_integer)
	row.add_child(value_label)

	return row


func _update_value_label(key: String, is_integer: bool) -> void:
	var entry: Dictionary = _value_labels.get(key, {})
	var value_label: Label = entry.get("label")
	if value_label == null:
		return
	var value = tuning.get(key)
	if is_integer:
		value_label.text = str(int(value))
	elif value is float and absf(value) >= 10.0:
		value_label.text = "%.1f" % value
	else:
		value_label.text = "%.2f" % value


func _on_restart_pressed() -> void:
	restart_requested.emit()
