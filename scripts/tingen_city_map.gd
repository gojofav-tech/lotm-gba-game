extends CanvasLayer

const Survey := preload("res://scripts/tingen_survey.gd")
const CITY := preload("res://data/maps/tingen_city_map.json")
const ART := preload("res://assets/maps/tingen_city_map_survey.png")
const NIGHT_ATLAS := preload("res://assets/maps/tingen_night_atlas.png")
const TITLE_FONT := preload("res://assets/fonts/dialogue_serif.tres")
const MAP_FONT := preload("res://assets/fonts/map_condensed.tres")
const ICONS := preload("res://assets/maps/tingen_landmark_icons.png")
const ICON_NAMES := ["house", "bakery", "cathedral", "library", "circus", "bridge",
	"steamer", "lantern", "fountain", "university", "civic", "warehouse"]
const PAPER := Color("e7e8e0")
const GOLD := Color("dbc498")
const INK := Color("1a2228")
const OUTLINE := Color("1a1918")

var _districts: Array
var _player_mark: Polygon2D
var _player_point := Vector2.ZERO
var _survey_points := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
var _engraving_points := _survey_points.duplicate()
var _triangles: PackedInt32Array
var _panel: Panel
var _art: TextureRect
var _district_title: Label
var _location: Label
var _scroll: ScrollContainer
var _ledger: VBoxContainer
var _close: Button
var _edition: Button
var _original := false
var _key: Label
var _pin_label: Label
var _heading_font: FontVariation
var _district_buttons: Array[Button] = []
var _river_labels: Array[Label] = []
var _pins: Array = []
var _selected := 0
var _here_district := -1
var _here_pin := -1
var _focused_pin := -1
var _touch_was_visible := true

func _ready() -> void:
	_districts = CITY.data.districts.duplicate(true)
	for district in _districts:
		for landmark in district.landmarks:
			var at := Survey.landmark_point(landmark)
			landmark.point = [at.x,at.y]
			if landmark.has("engraving_point"):
				var point: Array = landmark.engraving_point
				_survey_points.append(at)
				_engraving_points.append(Vector2(point[0], point[1]))
	_triangles = Geometry2D.triangulate_delaunay(_survey_points)
	_heading_font = MAP_FONT.duplicate()
	_heading_font.variation_embolden = 0.25
	var backdrop := ColorRect.new()
	backdrop.color = Color("101616ee")
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = Panel.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = INK
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	var title := _label("Tingen", 12, PAPER)
	title.position = Vector2(6, 3)
	title.add_theme_font_override("font", TITLE_FONT)
	_panel.add_child(title)

	_close = Button.new()
	_close.text = "Close ×"
	_close.custom_minimum_size = Vector2(29, 15)
	_style_text_button(_close, 8)
	_close.pressed.connect(_hide_map)
	_panel.add_child(_close)
	_edition = Button.new()
	_edition.custom_minimum_size.y = 15
	_style_text_button(_edition, 8)
	_edition.pressed.connect(_switch_edition)
	_panel.add_child(_edition)

	_art = TextureRect.new()
	_art.texture = NIGHT_ATLAS
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_art)
	_make_markers()
	_player_mark = Polygon2D.new()
	_player_mark.polygon = PackedVector2Array([Vector2(0,0),Vector2(-3,-6),Vector2(0,-8),Vector2(3,-6)])
	_player_mark.color = Color("182029")
	_player_mark.z_index = 7
	_art.add_child(_player_mark)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([Vector2(0,-1),Vector2(-2,-6),Vector2(0,-7),Vector2(2,-6)])
	core.color = Color("80eee7")
	_player_mark.add_child(core)
	_pin_label = _outlined_label("", 7, GOLD)
	_pin_label.z_index = 5
	_pin_label.hide()
	_art.add_child(_pin_label)

	_district_title = _label("", 10, GOLD)
	_district_title.add_theme_font_override("font", _heading_font)
	_panel.add_child(_district_title)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(_scroll)
	_ledger = VBoxContainer.new()
	_ledger.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ledger.add_theme_constant_override("separation", 1)
	_scroll.add_child(_ledger)

	_location = _label("", 6, PAPER)
	_location.position = Vector2(6, 0)
	_panel.add_child(_location)
	_key = _label("◆  Klein", 7, Color("80eee7"))
	_panel.add_child(_key)
	get_viewport().size_changed.connect(_layout)
	_select(0)
	hide()

func _switch_edition() -> void:
	_original = not _original
	_art.texture = ART if _original else NIGHT_ATLAS
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if _original else CanvasItem.TEXTURE_FILTER_LINEAR
	_select(_selected)

func _process(_delta: float) -> void:
	var toggle := Input.is_action_just_pressed("city_map") or Input.is_action_just_pressed("btn_l1")
	if Input.is_action_just_pressed("btn_y"):
		var scene := get_tree().current_scene
		var wardrobe_uses_y: bool = scene != null and scene.has_method("wardrobe_uses_y") and scene.wardrobe_uses_y()
		toggle = toggle or visible or not wardrobe_uses_y
	if toggle:
		if visible:
			_hide_map()
		elif not get_tree().paused and not Dialogue.active and not SceneChanger.movement_locked():
			_open_map()
	elif visible:
		if Input.is_action_just_pressed("ui_cancel"):
			_hide_map()
		elif Input.is_action_just_pressed("move_left"):
			_select(_selected - 1)
		elif Input.is_action_just_pressed("move_right"):
			_select(_selected + 1)

func _open_map() -> void:
	_find_location()
	_select(_here_district if _here_district >= 0 else 2)
	_touch_was_visible = TouchControls.visible
	TouchControls.hide()
	get_tree().paused = true
	show()
	_layout()

func _hide_map() -> void:
	if not visible:
		return
	hide()
	TouchControls.visible = _touch_was_visible
	for action in [&"move_left", &"move_right", &"move_up", &"move_down",
			&"btn_a", &"btn_b", &"btn_x", &"btn_y", &"btn_l1", &"btn_r1", &"btn_l2", &"btn_r2"]:
		Input.action_release(action)
	get_tree().paused = false

func _find_location() -> void:
	_here_district = -1
	_here_pin = -1
	_player_mark.hide()
	_location.text = "Select a borough  •  ← →"
	var scene := get_tree().current_scene
	if scene == null:
		return
	var scene_name := scene.scene_file_path.get_file().get_basename()
	if scene.has_method("survey_position"):
		scene_name = scene.active_id
		_player_point = scene.survey_position()
		_player_mark.show()
	var nearby: Dictionary = scene.nearest if "nearest" in scene else {}
	var nearby_id := str(nearby.get("id", ""))
	for district in _districts.size():
		var landmarks: Array = _districts[district].landmarks
		for index in landmarks.size():
			var landmark: Dictionary = landmarks[index]
			if scene_name not in landmark.scenes:
				continue
			if not nearby_id.is_empty() and landmark.get("examine_id", "") == nearby_id:
				_set_location(district, index)
				return
			if _here_district == -1 and not landmark.has("examine_id"):
				_set_location(district, index)

func _set_location(district: int, index: int) -> void:
	_here_district = district
	_here_pin = index
	var landmark: Dictionary = _districts[district].landmarks[index]
	var scene := get_tree().current_scene
	if not scene.has_method("survey_position"):
		var block: String = scene.scene_file_path.get_file().get_basename()
		if Survey.PLAN.data.blocks.has(block) and "player" in scene:
			var origin: Array = Survey.PLAN.data.blocks[block].origin
			_player_point = Survey.position_on_map(Vector2(origin[0],origin[1])+scene.player.position)
		else:
			_player_point = Survey.landmark_point(landmark)
		_player_mark.show()
	_location.text = "Near " + landmark.name

func _make_markers() -> void:
	for river in CITY.data.rivers:
		var label := _outlined_label(river.name, 7, Color("d8ebe0"))
		_art.add_child(label)
		_river_labels.append(label)
	for district in _districts.size():
		var markers: Array[TextureButton] = []
		var landmarks: Array = _districts[district].landmarks
		for index in landmarks.size():
			var mark := TextureButton.new()
			mark.texture_normal = _icon(landmarks[index])
			mark.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			mark.ignore_texture_size = true
			mark.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			mark.focus_mode = Control.FOCUS_NONE
			mark.pressed.connect(_choose_pin.bind(district, index))
			_art.add_child(mark)
			markers.append(mark)
		_pins.append(markers)
	for index in _districts.size():
		var district: Dictionary = _districts[index]
		var tag := Button.new()
		tag.text = district.name.to_upper()
		tag.custom_minimum_size.y = 11
		_style_text_button(tag, 7)
		tag.add_theme_font_override("font", _heading_font)
		tag.z_index = 3
		tag.pressed.connect(_select.bind(index))
		_art.add_child(tag)
		_district_buttons.append(tag)

func _select(index: int) -> void:
	_selected = posmod(index, _districts.size())
	_focused_pin = _here_pin if _selected == _here_district else -1
	var active: Dictionary = _districts[_selected]
	_district_title.text = active.name
	for row in _ledger.get_children():
		_ledger.remove_child(row)
		row.queue_free()
	for district in _districts.size():
		var chosen := district == _selected
		_district_buttons[district].self_modulate = Color("ffe6ad") if chosen else Color.WHITE
		_district_buttons[district].add_theme_constant_override("outline_size", 1 if _original else 2)
		for pin in _pins[district].size():
			var here: bool = district == _here_district and pin == _here_pin
			var marker: TextureButton = _pins[district][pin]
			marker.visible = _original or here or bool(_districts[district].landmarks[pin].get("atlas_icon", false))
			marker.custom_minimum_size = Vector2.ONE * (10.0 if chosen or here else 6.0)
			if not _original:
				marker.custom_minimum_size = Vector2.ONE * (11.0 if chosen or here else 9.0)
			marker.self_modulate = Color.WHITE if chosen or here else Color(0.90, 0.91, 0.89, 0.82)
			marker.z_index = 2 if chosen or here else 0

	for pin in active.landmarks.size():
		var here: bool = _selected == _here_district and pin == _here_pin
		var entry := HBoxContainer.new()
		entry.add_theme_constant_override("separation", 3)
		var symbol := TextureRect.new()
		symbol.texture = _pins[_selected][pin].texture_normal
		symbol.custom_minimum_size = Vector2(9, 9)
		symbol.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		symbol.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		symbol.mouse_filter = Control.MOUSE_FILTER_IGNORE
		entry.add_child(symbol)
		var row := _label(active.landmarks[pin].name, 7, GOLD if here else PAPER)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_theme_constant_override("line_spacing", 0)
		entry.add_child(row)
		_ledger.add_child(entry)
	_scroll.scroll_vertical = 0
	_layout()

func _layout() -> void:
	var screen := get_viewport().get_visible_rect().size
	var panel_height := minf(152, screen.y - 8)
	var ledger_width := minf(112, screen.x * 0.37) if _original else 0.0
	var picture_space := Vector2(screen.x - ledger_width - 14, panel_height - 30)
	var art_size := _art.texture.get_size()
	var fit := minf(picture_space.x / art_size.x, picture_space.y / art_size.y)
	var picture := (art_size * fit).floor()
	_panel.size = Vector2(picture.x + ledger_width + (15 if _original else 8), panel_height)
	_panel.position = ((screen - _panel.size) * 0.5).floor()
	_art.position = Vector2(4, 18 + floorf((picture_space.y - picture.y) * 0.5))
	_art.size = picture
	_player_mark.position = _edition_point(_player_point) * picture
	_close.position = Vector2(_panel.size.x - 34, 3)
	_close.size = _close.custom_minimum_size
	_edition.text = "City atlas" if _original else "Original"
	_edition.reset_size()
	_edition.position = Vector2(_close.position.x - _edition.size.x - 8, 3)
	_district_title.visible = _original
	_scroll.visible = _original
	_district_title.position = Vector2(picture.x + 12, 21)
	_scroll.position = Vector2(picture.x + 12, 37)
	_scroll.size = Vector2(ledger_width - 3, panel_height - 43)
	_location.position.y = panel_height - 11
	_key.visible = not _original and _player_mark.visible
	_key.position = Vector2(_panel.size.x - _key.size.x - 7, panel_height - 12)

	for river in _river_labels.size():
		var item: Dictionary = CITY.data.rivers[river]
		_at_point(_river_labels[river], item.point if _original else item.atlas_label, picture)
	for district in _districts.size():
		var borough: Dictionary = _districts[district]
		_at_point(_district_buttons[district], borough.point if _original else borough.atlas_label, picture)
		for pin in _pins[district].size():
			var coordinates: Array = _districts[district].landmarks[pin].point
			var mapped := _edition_point(Vector2(coordinates[0], coordinates[1]))
			_at_point(_pins[district][pin], [mapped.x, mapped.y], picture)
	_layout_pin_label()

## Each landmark fixes one point on the drawing. Interpolate across the triangle
## around Klein so movement and nearby icons always use the same scale.
func _edition_point(point: Vector2) -> Vector2:
	if _original:
		return point
	for i in range(0, _triangles.size(), 3):
		var a := _triangles[i]
		var b := _triangles[i + 1]
		var c := _triangles[i + 2]
		var ab := _survey_points[b] - _survey_points[a]
		var ac := _survey_points[c] - _survey_points[a]
		var offset := point - _survey_points[a]
		var area := ab.cross(ac)
		var u := offset.cross(ac) / area
		var v := ab.cross(offset) / area
		if u >= -0.00001 and v >= -0.00001 and u + v <= 1.00001:
			return _engraving_points[a] + u * (_engraving_points[b] - _engraving_points[a]) + v * (_engraving_points[c] - _engraving_points[a])
	return point

func _choose_pin(district: int, pin: int) -> void:
	if district != _selected:
		_select(district)
	_focused_pin = pin
	_layout_pin_label()

func _layout_pin_label() -> void:
	_pin_label.visible = _focused_pin >= 0
	_location.visible = true
	if not _pin_label.visible:
		return
	var marker: TextureButton = _pins[_selected][_focused_pin]
	_pin_label.text = _districts[_selected].landmarks[_focused_pin].name
	_pin_label.size = _pin_label.get_minimum_size()
	if not _original:
		_pin_label.visible = _focused_pin != _here_pin or _selected != _here_district
		_location.visible = not _pin_label.visible
		_pin_label.position = Vector2(6, _panel.size.y - 13) - _art.position
		return
	var left := marker.position.x + (marker.size.x - _pin_label.size.x) * 0.5
	_pin_label.position = Vector2(clampf(left, 1.0, maxf(1.0, _art.size.x - _pin_label.size.x - 1.0)),
		maxf(1.0, marker.position.y - _pin_label.size.y - 1.0)).round()

func _icon(landmark: Dictionary) -> AtlasTexture:
	var cell := maxi(ICON_NAMES.find(landmark.get("icon", "house")), 0)
	@warning_ignore("integer_division")
	var row := cell / 4
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = Rect2(cell % 4 * 48, row * 48, 48, 48)
	icon.filter_clip = true
	return icon

func _at_point(control: Control, point: Array, picture: Vector2) -> void:
	control.size = control.get_combined_minimum_size()
	var anchor := Vector2(point[0], point[1]) * picture - control.size * 0.5
	control.position = anchor.clamp(Vector2.ZERO, (picture - control.size).max(Vector2.ZERO)).round()

func _style_text_button(button: Button, text_size: int) -> void:
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", MAP_FONT)
	button.add_theme_font_size_override("font_size", text_size)
	button.add_theme_color_override("font_color", PAPER)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", GOLD)
	button.add_theme_color_override("font_outline_color", OUTLINE)
	button.add_theme_constant_override("outline_size", 1)
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, empty)

func _outlined_label(value: String, text_size: int, color: Color) -> Label:
	var label := _label(value, text_size, color)
	label.add_theme_color_override("font_outline_color", OUTLINE)
	label.add_theme_constant_override("outline_size", 1)
	return label

func _label(value: String, text_size: int, color: Color) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = value
	label.add_theme_font_override("font", MAP_FONT)
	label.add_theme_font_size_override("font_size", text_size)
	label.add_theme_color_override("font_color", color)
	return label
