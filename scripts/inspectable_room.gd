extends Node2D
## Generic room collision and nearest-object inspection; content lives in JSON.
@export_file("*.json") var layout_file: String

const OUTFIT_HOLD_SECONDS := 3.0
const OUTFIT_REACH := 12.0

var layout: Dictionary
var nearest: Dictionary = {}
var _exit_arrow: Polygon2D
var _outfit_hold := 0.0
var _outfit_progress: ProgressBar
var _cameo_actors: Dictionary = {}
var shared_player: CharacterBody2D
var street_openings: Array[Rect2] = []
@onready var player: CharacterBody2D = shared_player if shared_player != null else $Player
@onready var _camera_zoom: Vector2 = $RoomCamera.zoom

func _ready() -> void:
	var resource := load(layout_file) as JSON
	if resource == null or not resource.data is Dictionary:
		push_error("Invalid room layout: " + layout_file)
		return
	layout = resource.data
	if shared_player == null:
		var spawn: Array = layout.get("spawns", {}).get(String(SceneChanger.next_spawn), layout.spawn)
		player.position = Vector2(spawn[0], spawn[1])
		SceneChanger.next_spawn = &""
	else:
		layout = layout.duplicate(true)
		layout.exits = layout.get("exits", []).filter(func(e): return not SceneChanger.is_city_street(e.get("target_scene", "")))
		for object in layout.get("objects", []):
			if object.has("travel") and SceneChanger.is_city_street(object.travel.scene):
				object.erase("travel")
	if layout.has("foreground"):
		_add_foreground($RoomArt)
	for point in layout.get("smoke_emitters", []):
		var smoke := ColorRect.new()
		smoke.name = "BrazierSmoke"
		smoke.mouse_filter = Control.MOUSE_FILTER_IGNORE
		smoke.position = Vector2(point[0]-7,point[1]-32)
		smoke.size = Vector2(14,32)
		smoke.z_index = int(point[1])+1
		var smoke_material := ShaderMaterial.new()
		smoke_material.shader = load("res://assets/maps/brazier_smoke.gdshader")
		smoke_material.set_shader_parameter("phase", float(point[0])*0.013)
		smoke.material = smoke_material
		add_child(smoke)
	for entry in layout.get("ambient_actors", []):
		var cameo := str(entry.get("cameo", ""))
		if not cameo.is_empty() and PlayerState.cameos.get(cameo) == "gone":
			continue
		var actor := CharacterBody2D.new()
		actor.set_script(load("res://scripts/ambient_actor.gd"))
		actor.configure(entry)
		add_child(actor)
		if not cameo.is_empty():
			_cameo_actors[cameo] = actor
	for entry in layout.solids:
		var rect := Rect2(entry[0], entry[1], entry[2], entry[3])
		if street_openings.any(func(opening): return opening.intersects(rect)):
			_add_carved_shape(_corners(rect))
			continue
		var body := StaticBody2D.new()
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(entry[2], entry[3])
		collision.shape = shape
		body.position = Vector2(entry[0], entry[1]) + shape.size / 2.0
		body.add_child(collision)
		add_child(body)
	for entry in layout.get("solid_polygons", []):
		var bank := StaticBody2D.new()
		var collision := CollisionPolygon2D.new()
		var points := PackedVector2Array()
		for point in entry:
			points.append(Vector2(point[0], point[1]))
		if not street_openings.is_empty():
			bank.free()
			collision.free()
			_add_carved_shape(points)
			continue
		collision.polygon = points
		bank.add_child(collision)
		add_child(bank)
	for entry in layout.get("exits", []):
		var area := Area2D.new()
		area.name = str(entry.id)
		var rect: Array = entry.rect
		area.position = Vector2(rect[0], rect[1]) + Vector2(rect[2], rect[3]) / 2.0
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(rect[2], rect[3])
		collision.shape = shape
		area.add_child(collision)
		area.collision_layer = 0
		area.monitoring = bool(entry.get("enabled", false)) and not str(entry.get("target_scene", "")).is_empty()
		add_child(area)
	_exit_arrow = Polygon2D.new()
	_exit_arrow.name = "ExitArrow"
	_exit_arrow.polygon = PackedVector2Array([
		Vector2(-5, -1), Vector2(0, -1), Vector2(0, -4),
		Vector2(5, 0), Vector2(0, 4), Vector2(0, 1), Vector2(-5, 1)])
	_exit_arrow.color = Color("f4dba2")
	_exit_arrow.z_index = 10
	_exit_arrow.visible = false
	add_child(_exit_arrow)
	_update_camera()
	if shared_player == null and SceneChanger.continuous_city and SceneChanger.is_city_street(scene_file_path):
		_open_street_preview.call_deferred()

func _open_street_preview() -> void:
	# Running a street directly in the editor uses the same world as the front door.
	if get_tree().current_scene == self and get_tree().get_script() == null:
		SceneChanger.next_street = scene_file_path.get_file().get_basename()
		get_tree().change_scene_to_file(SceneChanger.CITY_SCENE)

static func _corners(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])

func _add_carved_shape(points: PackedVector2Array) -> void:
	var pieces := [points]
	for opening in street_openings:
		var remaining := []
		for piece in pieces:
			remaining.append_array(Geometry2D.clip_polygons(piece, _corners(opening)))
		pieces = remaining
	for piece in pieces:
		var body := StaticBody2D.new()
		var collision := CollisionPolygon2D.new()
		collision.polygon = piece
		body.add_child(collision)
		add_child(body)

func _player_point() -> Vector2:
	return to_local(player.global_position)

func _add_foreground(art: Sprite2D) -> void:
	# Reuse the original surface pixels and sort the silhouette by its base.
	var reference_size := art.texture.get_size()
	var can_compare := art.has_signal("art_changed")
	var cutouts: Array[Polygon2D] = []
	if can_compare:
		reference_size = art.reference_texture_size()
	for entry in layout.foreground:
		var cutout := Polygon2D.new()
		var points := PackedVector2Array()
		for point in entry.pixels:
			points.append(Vector2(point[0], point[1]))
		cutout.name = entry.id
		cutout.polygon = points
		cutout.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sync_foreground(cutout, art, reference_size)
		cutout.z_index = roundi(art.position.y + float(entry.base_y) * cutout.scale.y)
		add_child(cutout)
		cutouts.append(cutout)
	if can_compare:
		art.art_changed.connect(func() -> void:
			for cutout in cutouts:
				_sync_foreground(cutout, art, reference_size))

func _sync_foreground(cutout: Polygon2D, art: Sprite2D, reference_size: Vector2) -> void:
	var ratio := art.texture.get_size() / reference_size
	var coordinates := PackedVector2Array()
	for point in cutout.polygon:
		coordinates.append(point * ratio)
	cutout.uv = coordinates
	cutout.texture = art.texture
	cutout.material = art.material
	cutout.transform = art.transform.scaled_local(ratio)

func _update_camera() -> void:
	if shared_player != null or not bool(layout.get("follow_camera", false)):
		return
	var bounds: Array = layout.bounds
	var camera := get_node("RoomCamera") as Camera2D
	var offset: Array = layout.get("camera_offset", [0, 0])
	var focus := player.position + Vector2(offset[0], offset[1])
	if layout.has("camera_approaches"):
		var framing := 0.0
		for center in layout.camera_approaches:
			var beside_path := 1.0 - smoothstep(8.0, 28.0, absf(player.position.x - float(center)))
			var above_road := 1.0 - smoothstep(144.0, 174.0, player.position.y)
			var weight := beside_path * above_road
			focus.x = lerpf(focus.x, float(center), weight)
			framing = maxf(framing, weight)
		camera.zoom = _camera_zoom.lerp(Vector2(1.14, 1.14), framing)
	# Clamp the camera to the visible play area between the touch controls.
	var half_view := Vector2(120.0, 80.0) / camera.zoom
	camera.position = Vector2(
		_camera_axis(focus.x, float(bounds[0]), float(bounds[2]), half_view.x),
		_camera_axis(focus.y, float(bounds[1]), float(bounds[3]), half_view.y))

func _camera_axis(value: float, origin: float, length: float, half_view: float) -> float:
	var inset := minf(length * 0.5, half_view)
	return clampf(value, origin + inset, origin + length - inset)

func _update_cameos() -> void:
	if _cameo_actors.is_empty():
		return
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var half_view := Vector2(minf(get_viewport_rect().size.x, 240.0), get_viewport_rect().size.y) * 0.5 / camera.zoom
	var on_camera := Rect2(camera.get_screen_center_position() - half_view, half_view * 2.0).grow(0.5)
	for id in _cameo_actors.keys():
		var actor: Node2D = _cameo_actors[id]
		var sprite: Sprite2D = actor.sprite
		var sprite_bounds := sprite.global_transform * sprite.get_rect()
		var distance := player.global_position.distance_to(actor.global_position)
		if on_camera.intersects(sprite_bounds):
			if distance <= 72.0:
				PlayerState.cameos[id] = "seen"
		elif distance > 72.0 and PlayerState.cameos.get(id) == "seen":
			PlayerState.cameos[id] = "gone"
			_cameo_actors.erase(id)
			actor.queue_free()

func _exit_tree() -> void:
	# Leaving during a scene fade gives the cameo cover to leave too.
	if not is_instance_valid(PlayerState):
		return
	for id in _cameo_actors:
		if PlayerState.cameos.get(id) == "seen":
			PlayerState.cameos[id] = "gone"

func _physics_process(_delta: float) -> void:
	if layout.is_empty() or Dialogue.active or SceneChanger.movement_locked():
		return
	var movement := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if movement.is_zero_approx():
		return
	for exit_data in layout.get("exits", []):
		if not bool(exit_data.get("enabled", false)):
			continue
		var rect: Array = exit_data.rect
		var threshold := Rect2(rect[0], rect[1], rect[2], rect[3])
		var angle := deg_to_rad(float(exit_data.get("arrow_rotation", 0)))
		var outward := Vector2(float(exit_data.exit_direction), 0).rotated(angle)
		if threshold.has_point(_player_point()) and movement.dot(outward) > 0.25:
			var target := str(exit_data.get("target_scene", ""))
			if not target.is_empty():
				SceneChanger.go_to(target, StringName(exit_data.get("target_spawn", "SpawnPoint")))
				return

func _process(delta: float) -> void:
	_update_camera()
	_update_cameos()
	if layout.has("ambient_actors") or layout.has("foreground"):
		player.z_index = int(_player_point().y)
		if _exit_arrow != null:
			_exit_arrow.z_index = 1000
	if _exit_arrow == null:
		return
	nearest = _find_nearest()
	_exit_arrow.visible = not Dialogue.active and not SceneChanger.transitioning and nearest.has("exit_direction")
	if _exit_arrow.visible:
		_exit_arrow.scale.x = float(nearest.exit_direction)
		_exit_arrow.rotation_degrees = float(nearest.get("arrow_rotation", 0))
		_exit_arrow.position = Vector2(nearest.point[0], nearest.point[1])
	_update_outfit_hold(delta)
	if Dialogue.active or SceneChanger.movement_locked() or nearest.is_empty():
		return
	if Time.get_ticks_msec() - Dialogue.last_closed_msec < 300:
		return
	if Input.is_action_just_pressed("btn_a"):
		if nearest.has("travel"):
			var route: Dictionary = nearest.travel
			var key := str(route.get("requires_key", ""))
			if key.is_empty() or PlayerState.access_keys.has(key):
				SceneChanger.go_to(str(route.scene), StringName(route.spawn))
				return
		if not nearest.has("lines"):
			return
		var description: Array = nearest.lines
		if nearest.has("grants_key"):
			var key := str(nearest.grants_key)
			if PlayerState.access_keys.has(key):
				description = nearest.get("collected_lines", description)
			else:
				PlayerState.access_keys[key] = true
		var lines: Array = []
		for line in description:
			lines.append({"text": line})
		Dialogue.say(lines, &"object")

func _find_nearest() -> Dictionary:
	var result: Dictionary = {}
	var best := float(layout.get("examine_radius", 19))
	var candidates: Array = layout.get("objects", []).duplicate()
	candidates.append_array(layout.get("exits", []))
	for object in candidates:
		if object.has("cameo") and PlayerState.cameos.get(object.cameo) == "gone":
			continue
		var point := Vector2(object.point[0], object.point[1])
		var distance := _player_point().distance_to(point)
		if distance < best:
			best = distance
			result = object
	return result

func wardrobe_uses_y() -> bool:
	return _can_use_wardrobe(_find_nearest())

func _can_use_wardrobe(wardrobe: Dictionary) -> bool:
	var outfit := StringName(wardrobe.get("outfit", ""))
	if outfit == &"" or Dialogue.active or SceneChanger.movement_locked():
		return false
	var point := Vector2(wardrobe.point[0], wardrobe.point[1])
	var movement := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return movement.is_zero_approx() and player.position.distance_to(point) <= OUTFIT_REACH and player.can_equip_outfit(outfit)

func _update_outfit_hold(delta: float) -> void:
	if not Input.is_action_pressed("btn_y") or not _can_use_wardrobe(nearest):
		_reset_outfit_hold()
		return
	if _outfit_progress == null:
		_outfit_progress = ProgressBar.new()
		_outfit_progress.show_percentage = false
		_outfit_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_outfit_progress.max_value = OUTFIT_HOLD_SECONDS
		_outfit_progress.z_index = 1000
		var background := StyleBoxFlat.new()
		background.bg_color = Color(0.10, 0.08, 0.10, 0.92)
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("dec097")
		_outfit_progress.add_theme_stylebox_override("background", background)
		_outfit_progress.add_theme_stylebox_override("fill", fill)
		_outfit_progress.size = Vector2(19, 2)
		add_child(_outfit_progress)
	_outfit_hold += delta
	_outfit_progress.position = player.position - Vector2(9.5, 24.0)
	_outfit_progress.value = _outfit_hold
	_outfit_progress.show()
	if _outfit_hold >= OUTFIT_HOLD_SECONDS:
		_reset_outfit_hold()
		SceneChanger.fade_action(Callable(player, "equip_outfit").bind(StringName(nearest.outfit)), OUTFIT_HOLD_SECONDS)

func _reset_outfit_hold() -> void:
	_outfit_hold = 0.0
	if _outfit_progress != null:
		_outfit_progress.hide()

