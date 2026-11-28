extends SceneTree

const MAPS := ["iron_cross_street", "red_moonlight_street", "zouteland_street",
	"howes_street", "east_riverfront", "khoy_university", "vlad_street", "cathedral_back_passage",
	"circus_square", "daffodil_street", "lower_street", "west_district_poorhouse", "municipal_square",
	"golden_indus_commercial_street", "tussock_docks", "dockside_underworld"]
const ORIGINAL_ART := {
	"iron_cross_street": "res://assets/maps/iron_cross_street_v3.png",
	"red_moonlight_street": "res://assets/maps/red_moonlight_street_arch.png",
}
const RENDER_SAMPLES := {
	"east_riverfront": {
		"focus": Vector2(240, 140),
		"regions": {"willow": Rect2i(228, 39, 100, 68), "river": Rect2i(528, 398, 188, 108)},
	},
	"cathedral_back_passage": {
		"focus": Vector2(120, 146),
		"regions": {"puddle": Rect2i(650, 151, 42, 51)},
	},
	"municipal_square": {
		"focus": Vector2(232, 222),
		"regions": {"fountain ripples": Rect2i(704, 395, 42, 26)},
	},
	"tussock_docks": {
		"focus": Vector2(239, 149),
		"regions": {"dock water": Rect2i(600, 421, 86, 28)},
		"hide_overlay": "RiverFog",
	},
}

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	root.get_node("Music").stop()
	var render_check := DisplayServer.get_name() != "headless"
	if render_check:
		root.size = Vector2i(1280, 576)
	for map in MAPS:
		change_scene_to_file("res://scenes/maps/" + map + ".tscn")
		await scene_changed
		await process_frame
		var street := current_scene
		var weather := street.get_node("StreetAtmosphere/StreetWeather")
		assert(weather._dust.is_empty(), "The scene starts with clear air")
		if ORIGINAL_ART.has(map):
			var art := street.get_node("RoomArt") as Sprite2D
			assert(art.texture.resource_path == ORIGINAL_ART[map] and art.material != null,
				"The original street artwork and finish are active")
		assert(weather._litter == street.layout.get("litter", []), "Litter is placed from " + map)
		assert(weather.get_child_count() == street.layout.get("wet_reflections", []).size(), "Each wet patch has a shader")
		var canopy_count: int = street.layout.get("wind_canopies", []).size()
		if canopy_count > 0:
			var material: ShaderMaterial = street.get_node("RoomArt").material
			assert(material.get_shader_parameter("wind_canopy_count") == canopy_count, "Wind masks loaded")
			for entry in street.layout.get("foreground", []):
				assert(street.get_node(entry.id).material == material, "Foreground stays aligned with the moving artwork")
		if render_check and RENDER_SAMPLES.has(map):
			await _check_motion(street, map, RENDER_SAMPLES[map])
		if render_check and map == "iron_cross_street":
			await _check_dust(street, weather)
	print("STREET WEATHER PASSED: original street artwork, independent gusts, reflections and litter")
	quit()

func _check_motion(street: Node2D, map: String, sample: Dictionary) -> void:
	street.player.position = sample.focus
	await process_frame
	await process_frame
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/" + map + "_weather_preview.png")
	# Hide edge fog and ground particles so they cannot pass the shader checks on their own.
	street.get_node("StreetAtmosphere").set_process(false)
	street.get_node("StreetAtmosphere/EdgeMist").hide()
	street.get_node("StreetAtmosphere/StreetWeather").set_physics_process(false)
	if sample.has("hide_overlay"):
		street.get_node(sample.hide_overlay).hide()
	await RenderingServer.frame_post_draw
	var before := root.get_texture().get_image()
	await create_timer(0.65).timeout
	await RenderingServer.frame_post_draw
	var after := root.get_texture().get_image()
	for label in sample.regions:
		var region: Rect2i = sample.regions[label]
		assert(before.get_region(region).get_data() != after.get_region(region).get_data(), label + " moves in the rendered scene")

func _check_dust(street: Node2D, weather: Node2D) -> void:
	street.player.position = Vector2(220, 132)
	var atmosphere := weather.get_parent() as Node2D
	for child in street.get_children():
		if child is CanvasItem and child != atmosphere:
			child.hide()
	for child in atmosphere.get_children():
		if child is CanvasItem and child != weather:
			child.hide()
	for reflection in weather.get_children():
		reflection.hide()
	await process_frame
	weather._random.seed = 675
	var origins: Array[Vector2] = []
	for _index in range(6):
		weather._start_gust()
		assert(not weather._dust.is_empty(), "Gust can start on open street ground")
		origins.append(weather._dust[0].position)
		weather._dust.clear()
	assert(absf(origins[0].x - origins[1].x) > 1.0 and absf(origins[0].y - origins[1].y) > 1.0,
		"Gust positions vary across both axes")
	weather._gust_delay = 0.0
	await create_timer(0.22).timeout
	await RenderingServer.frame_post_draw
	var area := Rect2i(230, 85, 820, 405)
	var before := root.get_texture().get_image().get_region(area)
	await create_timer(0.30).timeout
	await RenderingServer.frame_post_draw
	var after := root.get_texture().get_image().get_region(area)
	assert(before.get_data() != after.get_data(), "Dust motes visibly move in the rendered scene")
	await create_timer(1.25).timeout
	assert(weather._dust.is_empty() and weather._gust_delay > 0.1, "The gust expires before a quiet interval")
