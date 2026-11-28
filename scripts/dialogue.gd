extends CanvasLayer

signal finished

const PANEL_W := 204.0
const PANEL_H := 44.0
const DIALOGUE_FONT = preload("res://assets/fonts/dialogue_serif.tres")
const CHARS_PER_SECOND := 45.0

const THEMES := {
	&"object": {
		"bg": Color(0.96, 0.94, 0.88, 0.70),
		"edge": Color(0.70, 0.62, 0.44),
		"inner": Color(0.82, 0.77, 0.65, 0.65),
		"text": Color(0.14, 0.11, 0.13),
		"tab": Color(0.96, 0.94, 0.88, 0.70),
		"tab_text": Color(0.14, 0.11, 0.13),
	},
	&"tingen": {
		"bg": Color(0.043, 0.047, 0.078, 0.94),
		"edge": Color(0.78, 0.62, 0.30),
		"inner": Color(0.42, 0.33, 0.17),
		"text": Color(0.93, 0.90, 0.82),
		"tab": Color(0.32, 0.04, 0.07),
		"tab_text": Color(0.95, 0.82, 0.52),
	},
	&"fog": {
		"bg": Color(0.20, 0.21, 0.23, 0.92),
		"edge": Color(0.78, 0.80, 0.84),
		"inner": Color(0.45, 0.47, 0.52),
		"text": Color(0.92, 0.93, 0.95),
		"tab": Color(0.30, 0.31, 0.34),
		"tab_text": Color(0.90, 0.92, 0.96),
	},
}

var active := false
var last_closed_msec := 0
var _lines: Array = []
var _index := 0
var _typing := false
var _ignore_until := 0
var _type_tween: Tween

var _root: Control
var _panel: Panel
var _inner: Panel
var _tab: Panel
var _name_label: Label
var _text: RichTextLabel
var _marker: ColorRect
var _corners: Array[ColorRect] = []
var _panel_style := StyleBoxFlat.new()
var _inner_style := StyleBoxFlat.new()
var _tab_style := StyleBoxFlat.new()

func _ready() -> void:
	layer = 90
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.visible = false
	add_child(_root)

	_panel = _make_panel(_panel_style)
	_panel.size = Vector2(PANEL_W, PANEL_H)
	_root.add_child(_panel)

	_inner = _make_panel(_inner_style)
	_inner.position = Vector2(2.0, 2.0)
	_inner.size = Vector2(PANEL_W - 4.0, PANEL_H - 4.0)
	_panel.add_child(_inner)

	for corner in [Vector2(0, 0), Vector2(PANEL_W, 0), Vector2(0, PANEL_H), Vector2(PANEL_W, PANEL_H)]:
		var diamond := ColorRect.new()
		diamond.size = Vector2(4.0, 4.0)
		diamond.pivot_offset = Vector2(2.0, 2.0)
		diamond.rotation = PI / 4.0
		diamond.position = corner - Vector2(2.0, 2.0)
		diamond.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panel.add_child(diamond)
		_corners.append(diamond)

	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.scroll_active = false
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.position = Vector2(8.0, 4.0)
	_text.size = Vector2(PANEL_W - 16.0, PANEL_H - 8.0)
	_text.add_theme_font_override("normal_font", DIALOGUE_FONT)
	_text.add_theme_font_size_override("normal_font_size", 9)
	_panel.add_child(_text)

	_marker = ColorRect.new()
	_marker.size = Vector2(3.0, 3.0)
	_marker.pivot_offset = Vector2(1.5, 1.5)
	_marker.rotation = PI / 4.0
	_marker.position = Vector2(PANEL_W - 12.0, PANEL_H - 11.0)
	_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_marker)
	var blink := create_tween().set_loops()
	blink.tween_property(_marker, "modulate:a", 0.2, 0.5)
	blink.tween_property(_marker, "modulate:a", 1.0, 0.5)

	_tab = _make_panel(_tab_style)
	_root.add_child(_tab)
	_name_label = Label.new()
	_name_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_label.add_theme_font_override("font", DIALOGUE_FONT)
	_name_label.add_theme_font_size_override("font_size", 9)
	_tab.add_child(_name_label)

	_apply_theme(&"tingen")
	get_viewport().size_changed.connect(_layout)
	_layout()

func _make_panel(style: StyleBoxFlat) -> Panel:
	style.set_border_width_all(1)
	style.anti_aliasing = false
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel

func _apply_theme(theme_name: StringName) -> void:
	var t: Dictionary = THEMES.get(theme_name, THEMES[&"tingen"])
	_panel_style.bg_color = t["bg"]
	_panel_style.border_color = t["edge"]
	_inner_style.bg_color = Color(0, 0, 0, 0)
	_inner_style.border_color = t["inner"]
	_tab_style.bg_color = t["tab"]
	_tab_style.border_color = t["edge"]
	_text.add_theme_color_override("default_color", t["text"])
	_name_label.add_theme_color_override("font_color", t["tab_text"])
	_marker.color = t["edge"]
	for corner in _corners:
		corner.color = t["edge"]

func _layout() -> void:
	var screen := get_viewport().get_visible_rect().size
	_panel.position = Vector2((screen.x - PANEL_W) / 2.0, screen.y - PANEL_H - 6.0)
	_tab.position = _panel.position + Vector2(8.0, -10.0)

func say(lines: Array, theme_name: StringName = &"tingen") -> void:
	if active or lines.is_empty():
		return
	_lines = lines
	_index = 0
	active = true
	_apply_theme(theme_name)
	_root.visible = true
	_ignore_until = Time.get_ticks_msec() + 250
	_show_line()
	await finished
func say_file(path: String, default_name: String = "") -> void:
	var resource := load(path) as JSON
	if resource == null or typeof(resource.data) != TYPE_DICTIONARY:
		push_warning("Dialogue file could not be read: " + path)
		return
	var data: Dictionary = resource.data
	var lines: Array = []
	for entry in data.get("lines", []):
		if entry is Dictionary:
			var line: Dictionary = entry.duplicate()
			if not line.has("name"):
				line["name"] = default_name
			lines.append(line)
		else:
			lines.append({"name": default_name, "text": str(entry)})
	await say(lines, StringName(data.get("theme", "tingen")))
func _show_line() -> void:
	var line: Variant = _lines[_index]
	var speaker := ""
	var body := ""
	if line is Dictionary:
		speaker = str(line.get("name", ""))
		body = str(line.get("text", ""))
	else:
		body = str(line)
	_tab.visible = speaker != ""
	_name_label.text = speaker
	_tab.size = Vector2(maxf(36.0, speaker.length() * 5.0 + 14.0), 12.0)
	_text.text = body
	_text.visible_ratio = 0.0
	_typing = true
	_marker.visible = false
	if _type_tween:
		_type_tween.kill()
	_type_tween = create_tween()
	_type_tween.tween_property(_text, "visible_ratio", 1.0, maxf(0.15, body.length() / CHARS_PER_SECOND))
	_type_tween.finished.connect(_on_typing_done)

func _on_typing_done() -> void:
	_typing = false
	_marker.visible = true

func _process(_delta: float) -> void:
	if not active or Time.get_ticks_msec() < _ignore_until:
		return
	if Input.is_action_just_pressed("btn_a") or Input.is_action_just_pressed("ui_accept"):
		if _typing:
			_type_tween.kill()
			_text.visible_ratio = 1.0
			_on_typing_done()
		else:
			_index += 1
			if _index >= _lines.size():
				active = false
				last_closed_msec = Time.get_ticks_msec()
				_root.visible = false
				_root.visible = false
				finished.emit()
			else:
				_show_line()
