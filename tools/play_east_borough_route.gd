extends SceneTree

var _changer: Node

func _initialize() -> void:
	call_deferred("_play")

func _play() -> void:
	_changer = root.get_node("SceneChanger")
	change_scene_to_file("res://scenes/maps/howes_street.tscn")
	await scene_changed
	await physics_frame
	await _walk(&"move_right", 473)
	assert(current_scene.name == &"EastRiverfront", "Howes connects to the river")
	await _walk(&"move_right", 40)
	await _walk(&"move_up", 120)
	assert(current_scene.player.test_move(current_scene.player.global_transform, Vector2(0, -15)),
		"The blossom tree trunk is solid at the visible roots")
	await _walk(&"move_right", 52)
	await _walk(&"move_up", 82)
	await _walk(&"move_left", 40)
	await _check_canopy("WestBankBlossomTree")
	await _walk(&"move_right", 82)
	await _walk(&"move_up", 68)
	assert(current_scene.player.test_move(current_scene.player.global_transform, Vector2(0, -24)),
		"The retaining wall blocks Klein from the garden side")
	await _walk(&"move_down", 82)
	await _walk(&"move_right", 124)
	await _check_canopy("WestBankWillow")
	await _capture("riverfront_canopy_depth")
	await _walk(&"move_down", 100)
	assert(current_scene.player.test_move(current_scene.player.global_transform, Vector2(0, 20)),
		"The willow trunk is solid at the visible roots")
	await _walk(&"move_up", 82)
	await _walk(&"move_left", 52)
	await _walk(&"move_down", 126)
	await _walk(&"move_right", 83)
	await _landmark("river_letter")
	await _walk(&"move_down", 140)
	await _walk(&"move_right", 240)
	await _landmark("river_crossing")
	var player: CharacterBody2D = current_scene.get_node("Player")
	for direction in [Vector2.UP, Vector2.DOWN]:
		assert(player.test_move(player.global_transform, direction * 30), "Bridge parapets block the river on both sides")
	await _capture("east_riverfront")
	await _walk(&"move_right", 473)
	assert(current_scene.name == &"KhoyUniversity", "Bridge approach connects to Khoy")

	await _walk(&"move_right", 240)
	await _walk(&"move_up", 128)
	await _landmark("khoy_clocktower")
	var campus_camera := current_scene.get_node("RoomCamera") as Camera2D
	assert(is_equal_approx(campus_camera.position.x, 240), "Clocktower walk is centered")
	var approach_zoom := campus_camera.zoom
	var approach_y := campus_camera.position.y
	await _capture("khoy_university")
	await _walk(&"move_down", 174)
	await _walk(&"move_right", 373)
	await _walk(&"move_up", 128)
	await _landmark("history_wing")
	assert(is_equal_approx(campus_camera.position.x, 373), "History Department walk is centered")
	assert(campus_camera.zoom.is_equal_approx(approach_zoom) and is_equal_approx(campus_camera.position.y, approach_y),
		"Both campus approaches use the same perspective")
	await _capture("khoy_history_wing")
	await _walk(&"move_down", 140)
	await _walk(&"move_left", 363)
	await _landmark("azik_arch")
	await _walk(&"move_down", 174)
	await _walk(&"move_right", 473)
	assert(current_scene.name == &"VladStreet", "Campus connects to Vlad Street")

	await _walk(&"move_right", 140)
	await _walk(&"move_up", 130)
	await _landmark("tingen_university")
	await _capture("tingen_university")
	await _walk(&"move_down", 165)
	await _walk(&"move_right", 311)
	await _walk(&"move_up", 106)
	await _landmark("vlad_passage")
	player = current_scene.player
	assert(player.test_move(player.global_transform, Vector2(0, -12)), "The hedge closes the end of the passage")
	await _capture("vlad_garden_passage")
	await _walk(&"move_down", 165)
	await _walk(&"move_right", 418)
	await _walk(&"move_up", 130)
	await _landmark("lawson_herbs")
	await _capture("vlad_street")
	await _walk(&"move_down", 165)
	await _walk(&"move_left", 5)
	assert(current_scene.name == &"KhoyUniversity", "Vlad Street returns to Khoy")
	await _walk(&"move_left", 5)
	assert(current_scene.name == &"EastRiverfront", "Khoy returns to the bridge")
	await _walk(&"move_left", 5)
	assert(current_scene.name == &"HowesStreet", "Bridge returns to North Borough")
	assert(current_scene.player.position == Vector2(450,149), "Howes return clears the boundary")
	print("EAST BOROUGH PASSED: bridge barriers, Khoy, Vlad, garden passage, landmarks and return")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()

func _check_canopy(name_: String) -> void:
	await process_frame
	var canopy := current_scene.get_node(name_) as Polygon2D
	var player: Node2D = current_scene.player
	var torso := canopy.to_local(player.global_position - Vector2(0, 8))
	assert(Geometry2D.is_point_in_polygon(torso, canopy.polygon) and player.z_index < canopy.z_index,
		"The canopy covers Klein's torso when he walks behind " + name_)

func _landmark(id: String) -> void:
	await process_frame
	assert(current_scene.nearest.get("id") == id, "Can approach " + id)
	assert(not current_scene.nearest.get("lines", []).is_empty(), "Landmark is inspectable")

func _capture(id: String) -> void:
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/" + id + "_preview.png")

func _walk(action: StringName, goal: float) -> void:
	var scene := current_scene
	var player: CharacterBody2D = scene.get_node("Player")
	var horizontal := action == &"move_left" or action == &"move_right"
	var sign_of_motion := -1.0 if action == &"move_left" or action == &"move_up" else 1.0
	Input.action_press(action)
	for tick in range(560):
		await physics_frame
		if _changer.transitioning:
			break
		var coordinate := player.position.x if horizontal else player.position.y
		if (coordinate - goal) * sign_of_motion >= -0.05:
			break
	Input.action_release(action)
	if _changer.transitioning:
		while _changer.transitioning:
			await process_frame
	else:
		var coordinate := player.position.x if horizontal else player.position.y
		assert(absf(coordinate - goal) < 1.1, "Blocked on %s at %s toward %s" % [scene.name, player.position, goal])
	await physics_frame
