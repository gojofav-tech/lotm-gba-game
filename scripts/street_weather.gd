extends Node2D
## Ground effects use world coordinates. Foliage masks use the source artwork's pixels.

const REFLECTION := preload("res://assets/maps/wet_reflection.gdshader")
const MAX_CANOPIES := 8
const DUST_TINT := Color(0.78, 0.76, 0.69)
const GUST_ATTEMPTS := 18
const LITTER_TINTS := {
	"paper": Color("7e7260"),
	"coal": Color("403833"),
	"leaves": Color("686043"),
}

class DustMote:
	var position: Vector2
	var velocity: Vector2
	var age := 0.0
	var lifetime: float
	var phase: float
	var size: float
	var opacity: float

var _dust: Array[DustMote] = []
var _litter: Array = []
var _bounds := Rect2()
var _random := RandomNumberGenerator.new()
var _ground_query := PhysicsPointQueryParameters2D.new()
var _gust_delay := 0.0
var _vertical_drift := false

func configure(art: Sprite2D, layout: Dictionary) -> void:
	_litter = layout.get("litter", [])
	var bounds: Array = layout.bounds
	_bounds = Rect2(bounds[0], bounds[1], bounds[2], bounds[3])
	_vertical_drift = layout.get("vertical_dust", false)
	_random.randomize()
	_ground_query.collision_mask = 1
	_gust_delay = _random.randf_range(0.9, 2.8)
	_configure_canopies(art, layout.get("wind_canopies", []), layout.get("foreground", []))
	for entry in layout.get("wet_reflections", []):
		_add_reflection(entry)
	queue_redraw()

func _configure_canopies(art: Sprite2D, canopies: Array, foreground: Array) -> void:
	if canopies.is_empty():
		return
	var count := mini(canopies.size(), MAX_CANOPIES)
	var masks := PackedVector4Array()
	masks.resize(MAX_CANOPIES)
	for index in count:
		var entry: Array = canopies[index]
		masks[index] = Vector4(entry[0], entry[1], 1.0 / entry[2], 1.0 / entry[3])
	var material := art.material.duplicate() as ShaderMaterial
	material.set_shader_parameter("wind_canopy_count", count)
	material.set_shader_parameter("wind_canopies", masks)
	art.material = material
	for entry in foreground:
		var cutout := art.get_parent().get_node(NodePath(entry.id)) as Polygon2D
		cutout.material = material

func _add_reflection(entry: Array) -> void:
	var patch := ColorRect.new()
	patch.name = "WetReflection"
	patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	patch.position = Vector2(entry[0], entry[1])
	patch.size = Vector2(entry[2], entry[3])
	patch.color = Color(entry[4])
	patch.z_index = 1
	patch.z_as_relative = false
	var material := ShaderMaterial.new()
	material.shader = REFLECTION
	material.set_shader_parameter("phase", float(entry[0]) * 0.073 + float(entry[1]) * 0.02)
	patch.material = material
	add_child(patch, true)

func _physics_process(delta: float) -> void:
	if _dust.is_empty():
		_gust_delay -= delta
		if _gust_delay <= 0.0:
			_start_gust()
			_gust_delay = _random.randf_range(2.0, 6.0)
		return
	for index in range(_dust.size() - 1, -1, -1):
		var mote := _dust[index]
		mote.age += delta
		if mote.age >= mote.lifetime:
			_dust.remove_at(index)
			continue
		var eddy := mote.velocity.orthogonal() * (0.25 * sin(mote.age * 5.0 + mote.phase))
		var next_point := mote.position + (mote.velocity + eddy) * delta
		if _is_open_ground(next_point):
			mote.position = next_point
		else:
			mote.velocity = Vector2.ZERO
			mote.age = maxf(mote.age, mote.lifetime - 0.15)
	queue_redraw()

func _start_gust() -> void:
	var area := _bounds
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		var half_view := Vector2(120, 80) / camera.zoom
		area = area.intersection(Rect2(to_local(camera.get_screen_center_position()) - half_view, half_view * 2.0))
	if not area.has_area():
		return
	for attempt in GUST_ATTEMPTS:
		var center := area.position + Vector2(_random.randf(), _random.randf()) * area.size
		if not _is_open_ground(center):
			continue
		var angle := _random.randf_range(-PI, PI)
		if _vertical_drift:
			angle = (PI * 0.5 if _random.randf() < 0.5 else -PI * 0.5) + _random.randf_range(-0.25, 0.25)
		for index in _random.randi_range(1, 6):
			var position_hint := center
			if index > 0:
				position_hint += Vector2(_random.randfn(0.0, 5.5), _random.randfn(0.0, 4.5))
			if not _is_open_ground(position_hint):
				continue
			var mote := DustMote.new()
			mote.position = position_hint
			mote.velocity = Vector2.from_angle(angle + _random.randf_range(-0.5, 0.5)) * _random.randf_range(7.0, 24.0)
			mote.lifetime = _random.randf_range(0.55, 1.65)
			mote.phase = _random.randf_range(0.0, TAU)
			mote.size = _random.randf_range(0.6, 1.15)
			mote.opacity = _random.randf_range(0.24, 0.46)
			_dust.append(mote)
		return

func _is_open_ground(point: Vector2) -> bool:
	if not _bounds.has_point(point):
		return false
	_ground_query.position = to_global(point)
	return get_world_2d().direct_space_state.intersect_point(_ground_query, 1).is_empty()

func _draw() -> void:
	for entry in _litter:
		var point := Vector2(entry[0], entry[1])
		var tint: Color = LITTER_TINTS[entry[2]]
		draw_rect(Rect2(point + Vector2(-0.7, 0.5), Vector2(3.2, 0.75)), Color(0.11, 0.09, 0.08, 0.56))
		draw_rect(Rect2(point, Vector2(1.65, 1.1)), tint)
		draw_rect(Rect2(point + Vector2(0.6, -0.55), Vector2(1.25, 0.55)), tint.lightened(0.10))
		draw_rect(Rect2(point + Vector2(3.15, 0.8), Vector2(0.65, 0.6)), tint.darkened(0.19))
	for mote in _dust:
		var fade := smoothstep(0.0, 0.16, mote.age)
		fade *= smoothstep(0.0, 0.22, mote.lifetime - mote.age)
		var point := mote.position.snapped(Vector2(0.5, 0.5))
		draw_rect(Rect2(point, Vector2.ONE * mote.size), Color(DUST_TINT, fade * mote.opacity))
