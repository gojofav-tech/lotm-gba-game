extends Node2D
## The scene can select a cooler night preset without changing its street artwork.
@export_range(0.0, 1.0) var night_blend := 0.0
@export var daylight_tint := Color(0.86, 0.87, 0.90)
@export_range(0.0, 0.5) var low_haze := 0.0
@export var water_overlay: ShaderMaterial

const MIST := preload("res://assets/maps/street_mist.gdshader")
const StreetWeather := preload("res://scripts/street_weather.gd")
const PAPER_REGION := Rect2(1187, 710, 180, 120)
var _papers: Array[Sprite2D] = []
var _paper_origins: Array[Vector2] = []
var _wind_time := 0.0
var _flickering_lamp: PointLight2D

func _ready() -> void:
	_build.call_deferred()

func _build() -> void:
	var street = get_parent()
	var tint := daylight_tint.lerp(Color(0.46, 0.48, 0.68), night_blend)
	if street.shared_player != null:
		street.modulate = tint
	else:
		var ambient := CanvasModulate.new()
		ambient.color = tint
		add_child(ambient)
	var art := street.get_node("RoomArt") as Sprite2D
	_add_water(art, street.layout.get("water_surfaces", []))
	var weather := StreetWeather.new()
	weather.name = "StreetWeather"
	weather.z_index = 2
	add_child(weather)
	weather.configure(art, street.layout)

	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 0.78, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.5), Color(1,1,1,0.1), Color(1,1,1,0)])
	var halo := GradientTexture2D.new()
	halo.gradient = gradient
	halo.width = 64
	halo.height = 64
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(0.5,0.5)
	halo.fill_to = Vector2(1.0,0.5)
	for point in street.layout.get("lamps", []):
		_add_light(halo, Vector2(point[0],point[1]-5), 0.75, lerpf(0.10, 0.43, night_blend))
	for point in street.layout.get("lit_windows", []):
		_add_light(halo, Vector2(point[0],point[1]), 0.25, lerpf(0.38, 0.49, night_blend))
	if street.layout.has("flickering_lamp"):
		var point: Array = street.layout.flickering_lamp
		_flickering_lamp = _add_light(halo, Vector2(point[0], point[1]), 0.85, 0.26)
		_flickering_lamp.color = Color.from_string(
			street.layout.get("flickering_lamp_color", ""), _flickering_lamp.color)

	var fog := ColorRect.new()
	fog.name = "EdgeMist"
	fog.position = Vector2(street.layout.bounds[0], street.layout.bounds[1])
	fog.size = Vector2(street.layout.bounds[2], street.layout.bounds[3])
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog.z_index = 500
	var mist_material := ShaderMaterial.new()
	mist_material.shader = MIST
	mist_material.set_shader_parameter("low_haze", low_haze)
	fog.material = mist_material
	add_child(fog)
	if not street.player.has_node("GroundShadow"):
		_add_shadow(street.player, Vector2(15, 7))
	for entry in street.layout.get("ambient_actors", []):
		if entry.has("shadow"):
			var actor: Node2D = street.get_node_or_null(str(entry.id))
			if actor != null:
				_add_shadow(actor, Vector2(entry.shadow[0], entry.shadow[1]))
	var paper_texture: Texture2D = load("res://assets/sprites/street_traffic_clean.png")
	var paper_atlas := AtlasTexture.new()
	paper_atlas.atlas = paper_texture
	paper_atlas.region = PAPER_REGION
	for point in street.layout.get("newspapers", []):
		var paper := Sprite2D.new()
		paper.texture = paper_atlas
		paper.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		paper.scale = Vector2.ONE * 0.032
		paper.modulate = Color(0.72, 0.73, 0.78)
		paper.position = Vector2(point[0],point[1])
		paper.z_index = 2
		_papers.append(paper)
		_paper_origins.append(paper.position)
		add_child(paper)

func _add_water(art: Sprite2D, surfaces: Array) -> void:
	if surfaces.is_empty():
		return
	var ripple := water_overlay
	if ripple == null:
		ripple = ShaderMaterial.new()
		ripple.shader = preload("res://assets/maps/river_current.gdshader")
	for shape in surfaces:
		var points := PackedVector2Array()
		for point in shape:
			points.append(Vector2(point[0], point[1]))
		var patch := Polygon2D.new()
		patch.polygon = points
		patch.transform = art.transform
		patch.material = ripple
		patch.z_index = 1
		add_child(patch)

func _add_light(halo: Texture2D, point: Vector2, size: float, energy: float) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = halo
	light.texture_scale = size
	light.color = Color(1.0, 0.77, 0.53)
	light.energy = energy
	light.position = point
	add_child(light)
	return light

func _process(delta: float) -> void:
	_wind_time += delta
	if _flickering_lamp != null:
		_flickering_lamp.energy = 0.26 + 0.035 * sin(_wind_time * 7.7) + 0.02 * sin(_wind_time * 13.1)
	for index in _papers.size():
		var paper := _papers[index]
		var time := _wind_time * 0.7 + index * 1.9
		var gust := pow(0.5 + 0.5 * sin(time), 5.0)
		paper.position = _paper_origins[index] + Vector2(7 * gust, -2 * gust)
		paper.rotation = 0.18 * sin(time * 3.0) * gust + index * 0.2
		paper.scale.y = (1.0 - 0.31 * gust * absf(sin(time * 8.0))) * 0.032

static func _add_shadow(actor: Node2D, size: Vector2) -> void:
	var patch := ColorRect.new()
	patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	patch.size = size
	patch.position = Vector2(1.7, 0.8) - size / 2.0
	patch.name = "GroundShadow"
	patch.show_behind_parent = true
	patch.z_index = -1
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/maps/ground_shadow.gdshader")
	patch.material = material
	actor.add_child(patch)
