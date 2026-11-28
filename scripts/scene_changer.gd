extends Node

const CITY_LAYOUT := preload("res://data/maps/tingen_world.json")
const CITY_SCENE := "res://scenes/maps/tingen_world.tscn"
var continuous_city := bool(ProjectSettings.get_setting("tingen/continuous_outdoors", false))
var next_street := ""

func is_city_street(path: String) -> bool:
	return path.begins_with("res://scenes/maps/") and CITY_LAYOUT.data.blocks.has(path.get_file().get_basename())

var next_spawn: StringName = &""
var transitioning := false
var _awaiting_neutral := false
var _fade: ColorRect
var _abandoned_requests := PackedStringArray()

func release_street_requests(batches: Array) -> void:
	for batch in batches:
		_abandoned_requests.append_array(batch)

func _process(_delta: float) -> void:
	for i in range(_abandoned_requests.size()-1,-1,-1):
		var path := _abandoned_requests[i]
		if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			ResourceLoader.load_threaded_get(path)
			_abandoned_requests.remove_at(i)

func _exit_tree() -> void:
	# Finish outstanding disk reads before engine teardown destroys their dependencies.
	for path in _abandoned_requests:
		ResourceLoader.load_threaded_get(path)

func _ready() -> void:
	var overlay := CanvasLayer.new()
	overlay.layer = 110
	add_child(overlay)
	_fade = ColorRect.new()
	_fade.color = Color(0.025, 0.02, 0.03, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(_fade)

func movement_locked() -> bool:
	return transitioning or _awaiting_neutral

func _physics_process(_delta: float) -> void:
	if _awaiting_neutral and not _movement_held():
		_awaiting_neutral = false

func _movement_held() -> bool:
	return Input.get_vector("move_left", "move_right", "move_up", "move_down") != Vector2.ZERO

func go_to(scene_path: String, spawn_name: StringName) -> void:
	if movement_locked():
		return
	transitioning = true
	_change_scene.call_deferred(scene_path, spawn_name)

func _change_scene(scene_path: String, spawn_name: StringName) -> void:
	await _fade_to(1.0, 0.18)
	next_spawn = spawn_name
	if continuous_city and is_city_street(scene_path):
		next_street = scene_path.get_file().get_basename()
		scene_path = CITY_SCENE
	var error := get_tree().change_scene_to_file(scene_path)
	if error == OK:
		await get_tree().scene_changed
	else:
		next_spawn = &""
		push_error("Could not change scene: " + scene_path)
	await _finish_fade()

func fade_action(action: Callable, hold_seconds: float) -> void:
	if movement_locked():
		return
	transitioning = true
	await _fade_to(1.0, 0.24)
	if action.is_valid():
		action.call()
	await get_tree().create_timer(hold_seconds).timeout
	await _finish_fade()

func _finish_fade() -> void:
	await _fade_to(0.0, 0.24)
	_awaiting_neutral = _movement_held()
	transitioning = false

func _fade_to(opacity: float, duration: float) -> Signal:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_fade, "color:a", opacity, duration)
	return tween.finished
