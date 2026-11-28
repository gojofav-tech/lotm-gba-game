extends CharacterBody2D
## Solid ambient residents and traffic; routes and art belong to map data.
const IDLE_BREATH := preload("res://scripts/idle_breath.gd")
const CALL_INTERVAL := 7.0
const CALL_DURATION := 2.4
const CALL_RANGE := 50.0
var settings: Dictionary
var sprite: Sprite2D
var elapsed := 0.0
var direction := 1.0
var frames: Array
var detour := PackedVector2Array()
var retry_delay := 0.0
var _displayed_frame := -1
var _stop_remaining := 0.0
var _side_texture: Texture2D
var _side_frames: Array
var _side_scale: Vector2
var _vertical_texture: Texture2D
var _vertical_axis := 0
var _frame_scale: Vector2
var _frame_rest: Vector2
var _idle_time := 0.0
var _blocked_time := 0.0
var _call_label: Label
var _call_time := 0.0
var _calls: Array
var _call_listener: Node2D

func configure(entry: Dictionary) -> void:
	settings = entry

func patrol_state() -> Dictionary:
	return {"position": position, "direction": direction, "elapsed": elapsed,
		"detour": detour.duplicate(), "stop_remaining": _stop_remaining,
		"vertical_axis": _vertical_axis, "frame": _displayed_frame}

func resume_patrol(state: Dictionary) -> void:
	position = state.position
	direction = state.direction
	elapsed = state.elapsed
	detour = state.detour.duplicate()
	_stop_remaining = state.stop_remaining
	var facing := Vector2(direction, 0) if state.vertical_axis == 0 else Vector2(0, state.vertical_axis)
	_face_travel(facing)
	_set_frame(state.frame)
	sprite.scale = _frame_scale
	z_index = int(position.y)

func _ready() -> void:
	name = settings.id
	position = Vector2(settings.point[0], settings.point[1])
	direction = float(settings.get("direction", 1))
	frames = settings.frames
	collision_layer = 2
	# Traffic ignores scenery boundaries to leave/re-enter offscreen, but sees
	# residents (layer 2) and the street player's extra layer (4).
	collision_mask = 6 if bool(settings.get("wrap", false)) else 7
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collision := CollisionShape2D.new()
	var footprint: Array = settings.get("footprint", [10, 8])
	var shape := RectangleShape2D.new()
	shape.size = Vector2(footprint[0], footprint[1])
	collision.shape = shape
	collision.position.y = -shape.size.y / 2.0
	add_child(collision)
	sprite = Sprite2D.new()
	sprite.texture = load(settings.texture)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.region_enabled = true
	sprite.centered = false
	sprite.scale = Vector2.ONE * float(settings.scale)
	sprite.scale.y *= float(settings.get("height_factor", 1.0))
	_side_texture = sprite.texture
	_side_frames = frames
	_side_scale = sprite.scale
	_frame_scale = _side_scale
	if settings.has("vertical"):
		_vertical_texture = load(settings.vertical.texture)
	var finish := ShaderMaterial.new()
	finish.shader = load("res://assets/sprites/overworld_pixel_finish.gdshader")
	sprite.material = finish
	add_child(sprite)
	sprite.flip_h = direction != float(settings.get("art_direction", 1))
	_set_frame(int(settings.get("idle_frame", 0)))
	_calls = settings.get("calls", [])
	set_process(not _calls.is_empty())
	if not _calls.is_empty():
		_call_listener = get_parent().player
		_call_label = Label.new()
		_call_label.name = "StreetCall"
		_call_label.position = Vector2(-57, _frame_rest.y - 15)
		_call_label.size = Vector2(114, 13)
		_call_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_call_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_call_label.add_theme_font_size_override("font_size", 8)
		_call_label.add_theme_color_override("font_color", Color("fff0cc"))
		_call_label.add_theme_color_override("font_outline_color", Color("35281e"))
		_call_label.add_theme_constant_override("outline_size", 1)
		_call_label.z_index = 900
		_call_label.hide()
		add_child(_call_label)

func _process(delta: float) -> void:
	if Dialogue.active or SceneChanger.transitioning or global_position.distance_to(_call_listener.global_position) > CALL_RANGE:
		_call_label.hide()
		return
	var call_index := int(_call_time / CALL_INTERVAL) % _calls.size()
	_call_label.text = str(_calls[call_index])
	_call_label.visible = fposmod(_call_time, CALL_INTERVAL) < CALL_DURATION
	_call_time += delta

func _set_frame(index: int) -> void:
	if index == _displayed_frame:
		return
	_displayed_frame = index
	var rect: Array = frames[index]
	sprite.region_rect = Rect2(rect[0], rect[1], rect[2], rect[3])
	_frame_rest = Vector2(-float(rect[2]) * _frame_scale.x / 2.0, -float(rect[3]) * _frame_scale.y)
	sprite.position = _frame_rest
	sprite.material.set_shader_parameter("frame_pixels", Vector4(rect[0], rect[1], rect[2], rect[3]))
	sprite.material.set_shader_parameter("pixel_grid", (Vector2(rect[2], rect[3]) * _frame_scale * 2.0).ceil())

func _physics_process(delta: float) -> void:
	z_index = int(position.y)
	if Dialogue.active or SceneChanger.transitioning:
		_blocked_time = 0.0
		_breathe(delta)
		return
	if _stop_remaining > 0.0:
		_stop_remaining -= delta
		_breathe(delta)
		return
	var speed := float(settings.get("speed", 0))
	if speed <= 0.0:
		_breathe(delta)
		return
	retry_delay = maxf(0.0, retry_delay - delta)
	while not detour.is_empty() and position.distance_to(detour[0]) < 0.02:
		detour.remove_at(0)
	var motion := Vector2(direction * speed * delta, 0)
	if not detour.is_empty():
		var segment := detour[0] - position
		if absf(segment.x) < 0.02:
			segment.x = 0.0
		elif absf(segment.y) < 0.02 or absf(segment.x) < absf(segment.y):
			segment.y = 0.0
		else:
			segment.x = 0.0
		motion = segment.limit_length(speed * delta)
	var before := position
	var hit := move_and_collide(motion)
	if hit != null:
		_set_frame(0 if _vertical_axis != 0 else int(settings.get("idle_frame",0)))
		_breathe(delta)
		_handle_obstacle(hit.get_collider(), delta)
		return
	_blocked_time = 0.0
	_idle_time = 0.0
	elapsed += before.distance_to(position) / speed
	_face_travel(motion)
	if settings.has("stop"):
		var stop_x := float(settings.stop.x)
		if before.x > stop_x and position.x <= stop_x:
			_stop_remaining = float(settings.stop.seconds)
			_set_frame(int(settings.get("idle_frame", 0)))
			return
	var route: Array = settings.route
	if position.x > float(route[1]) or position.x < float(route[0]):
		if bool(settings.get("wrap", false)):
			position.x = float(route[1]) if direction < 0 else float(route[0])
		else:
			position.x = clampf(position.x, float(route[0]), float(route[1]))
			direction *= -1
			detour.clear()
			_stop_remaining = float(settings.get("turn_pause", 0.0))
			if _stop_remaining > 0.0:
				sprite.flip_h = direction != float(settings.get("art_direction", 1))
				_set_frame(int(settings.get("idle_frame", 0)))
				return
	var period := 0.23 if _vertical_axis != 0 else float(settings.get("frame_time", 0.23))
	var first := int(settings.get("walk_first_frame", 0))
	_set_frame(first + int(elapsed / period) % (frames.size() - first))
	sprite.scale = _frame_scale
	sprite.position = _frame_rest

func _breathe(delta: float) -> void:
	if bool(settings.get("wrap", false)):
		return
	_idle_time += delta
	IDLE_BREATH.apply(sprite, _frame_rest, _frame_scale, _idle_time + fposmod(float(settings.point[0]), 2.5))

func _handle_obstacle(obstacle: Object, delta: float) -> void:
	if settings.has("yield_lanes"):
		if obstacle == get_parent().player:
			_blocked_time += delta
			if _blocked_time >= float(settings.yield_after):
				var lanes := []
				for lane in settings.yield_lanes:
					lanes.append(float(lane) + get_parent().global_position.y - obstacle.get_parent().global_position.y)
				obstacle.request_lane_clear(lanes)
		else:
			_blocked_time = 0.0
		return
	if not bool(settings.get("bypass", false)):
		return
	_blocked_time += delta
	if retry_delay > 0.0:
		return
	detour = _find_detour(obstacle)
	retry_delay = 0.5
	# Give way and reverse if the lane is completely blocked.
	if detour.is_empty() and _blocked_time > 1.0:
		direction *= -1
		_stop_remaining = 0.45
		_blocked_time = 0.0

func _face_travel(motion: Vector2) -> void:
	var axis := 0
	if _vertical_texture != null and absf(motion.y) > absf(motion.x):
		axis = -1 if motion.y < 0 else 1
	if axis != _vertical_axis:
		_vertical_axis = axis
		_displayed_frame = -1
		if axis == 0:
			sprite.texture = _side_texture
			_frame_scale = _side_scale
			frames = _side_frames
		else:
			sprite.texture = _vertical_texture
			_frame_scale = _side_scale * float(settings.vertical.get("scale", 0.82))
			frames = settings.vertical.north if axis < 0 else settings.vertical.south
	if axis == 0:
		var horizontal_facing := signf(motion.x) if not is_zero_approx(motion.x) else direction
		sprite.flip_h = horizontal_facing != float(settings.get("art_direction", 1))
	else:
		sprite.flip_h = false

func _find_detour(obstacle: Object) -> PackedVector2Array:
	# A small local grid tests the actual footprint against scenery and bodies.
	# Every resulting movement is still swept by move_and_collide.
	var half_width := 6.0
	for child in obstacle.get_children():
		if child is CollisionShape2D and child.shape is RectangleShape2D:
			half_width = child.shape.size.x / 2.0
			break
	var goal := Vector2(get_parent().to_local(obstacle.global_position).x + direction * (half_width + 14.0), float(settings.point[1]))
	goal.x = clampf(goal.x, float(settings.route[0]), float(settings.route[1]))
	var start_cell := Vector2i((position / 4.0).round())
	var end_cell := Vector2i((goal / 4.0).round())
	var low := Vector2i(mini(start_cell.x,end_cell.x)-7, mini(start_cell.y,end_cell.y)-7)
	var high := Vector2i(maxi(start_cell.x,end_cell.x)+7, maxi(start_cell.y,end_cell.y)+7)
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(low, high-low+Vector2i.ONE)
	grid.cell_size = Vector2(4,4)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = get_child(0).shape
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	query.margin = 0.4
	var space := get_world_2d().direct_space_state
	for x in range(low.x,high.x+1):
		for y in range(low.y,high.y+1):
			query.transform = Transform2D(0, get_parent().to_global(Vector2(x*4,y*4) + get_child(0).position))
			grid.set_point_solid(Vector2i(x,y), not space.intersect_shape(query,1).is_empty())
	grid.set_point_solid(start_cell,false)
	if grid.is_point_solid(end_cell):
		return PackedVector2Array()
	var result := grid.get_point_path(start_cell,end_cell)
	if not result.is_empty():
		result.remove_at(0)
		result.append(Vector2(end_cell.x * 4.0, goal.y))
	return result
