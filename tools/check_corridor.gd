extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var corridor: Node = load("res://scenes/maps/moretti_corridor.tscn").instantiate()
	root.add_child(corridor)
	current_scene = corridor
	await process_frame
	await physics_frame
	var sprite: Sprite2D = corridor.player.get_node("Sprite2D")
	assert(sprite.get_rect().size * corridor.player._rest_scale == Vector2(16, 24), "Detailed frames preserve character world size")
	assert(sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Sprite pixels remain sharp")
	assert(sprite.material == null and not sprite.use_parent_material, "Corridor shader never affects player")
	var music: AudioStreamPlayer = root.get_node("Music")
	assert(music.playing and music.stream.get_length() > 1.0, "Main theme loaded and playing")
	assert(music.stream.loop, "Main theme loops")
	assert(corridor.player.get_node("Sprite2D").texture.resource_path.ends_with("klein_sleep_walk_v2.png"), "Klein remains in sleepwear outside home")
	assert(corridor.player._rest_scale == Vector2(0.5, 0.5), "Corridor detail sprite retains normal world size")
	assert(not corridor.player.test_move(corridor.player.global_transform, Vector2(0.1, 0)), "Arrival is clear")
	for exit_data in corridor.layout.exits:
		assert(not corridor.get_node(str(exit_data.id)).overlaps_body(corridor.player), "Arrival outside exit trigger")
	# The walking lane must be continuous across the entire hall.
	corridor.player.position = Vector2(25, 100)
	assert(not corridor.player.test_move(corridor.player.global_transform, Vector2(430, 0)), "Continuous straight walking lane")
	# Door artwork remains solid; its approach trigger handles the transition.
	corridor.player.position = Vector2(corridor.layout.washroom_point[0], 106)
	assert(corridor.player.test_move(corridor.player.global_transform, Vector2(0, -55)), "Washroom door blocks entry")
	assert(corridor.layout.exits.size() == 3, "Home, ground floor and washroom are destinations")
	corridor.player.position = Vector2(301, 106)
	assert(corridor.player.test_move(corridor.player.global_transform, Vector2(0, 30)), "Stairs remain unavailable")
	for stair_side in [267.0, 335.0]:
		corridor.player.position = Vector2(stair_side, 106)
		assert(not corridor.player.test_move(corridor.player.global_transform, Vector2(0, 24)), "Clearance beside narrower stair opening")
	for position_x in [25.0, 240.0, 455.0]:
		corridor.player.position = Vector2(position_x, 106)
		corridor._process(0.0)
		assert(is_equal_approx(corridor.get_node("RoomCamera").position.x, clampf(position_x, 120, 360)), "Camera stays within map ends")
	if "--capture" in OS.get_cmdline_user_args():
		var art: Sprite2D = corridor.get_node("CorridorArt")
		corridor.player.position = Vector2(301, 106)
		var original_transform := art.transform
		for pixelated in [false, true]:
			art.lightly_pixelated = pixelated
			art._apply_mode()
			await process_frame
			await RenderingServer.frame_post_draw
			var suffix := "pixelated" if pixelated else "original"
			root.get_texture().get_image().save_png("res://docs/corridor_compare_" + suffix + ".png")
		Input.action_press("compare_art")
		await process_frame
		await process_frame
		Input.action_release("compare_art")
		await process_frame
		assert(art.material == null, "V restores unchanged original art")
		assert(art.transform == original_transform, "Comparison preserves proportions")
		Input.action_press("btn_r2")
		await process_frame
		await process_frame
		Input.action_release("btn_r2")
		await process_frame
		assert(art.material != null, "R2 restores mild pixelation")
		for shot in [{"x": 430, "y": 116, "name": "entry"}, {"x": 301, "y": 106, "name": "stairs"}, {"x": 110, "y": 116, "name": "washroom"}]:
			corridor.player.position = Vector2(shot.x, shot.y)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://docs/corridor_" + shot.name + "_preview.png")
	print("CORRIDOR CHECK PASSED: normal sprite, safe spawn, straight passage, door boundary, camera limits")
	if "--round-trip" in OS.get_cmdline_user_args():
		var playback_before := music.get_playback_position()
		# Enter each trigger physically; validate actual deferred scene changes and spawn handling.
		var door: Dictionary = corridor.layout.exits[0]
		corridor.player.position = Vector2(door.point[0], 115)
		Input.action_press("move_up")
		for tick in range(32):
			await physics_frame
		Input.action_release("move_up")
		await _settle_transition()
		assert(current_scene.scene_file_path == "res://scenes/maps/klein_home.tscn", "Returned home")
		assert(current_scene.player._rest_scale == Vector2(0.54, 0.54), "Home restores 8% enlargement")
		assert(current_scene.player.position == Vector2(40, 98.05), "Safe return spawn")
		assert(not current_scene.get_node("left_exit").overlaps_body(current_scene.player), "No return bounce")
		assert(not current_scene.get_node("right_exit").monitoring, "Melissa room remains inactive")
		var left: Dictionary = current_scene.layout.exits[0]
		current_scene.player.position = Vector2(30, left.point[1])
		Input.action_press("move_left")
		for tick in range(24):
			await physics_frame
		Input.action_release("move_left")
		await _settle_transition()
		assert(current_scene.scene_file_path == "res://scenes/maps/moretti_corridor.tscn", "Left mat enters corridor")
		assert(current_scene.player._rest_scale == Vector2(0.5, 0.5), "Size returns to normal outside room")
		assert(not current_scene.get_node("home_exit").overlaps_body(current_scene.player), "No arrival bounce")
		assert(music == root.get_node("Music") and music.playing, "Music persists through scene transitions")
		assert(music.get_playback_position() >= playback_before, "Music does not restart on scene changes")
		print("ROUND TRIP PASSED: home/corridor transitions, arrival clearance, room-only scale")
	music.stop()
	await create_timer(0.1).timeout
	quit()

func _settle_transition() -> void:
	for index in range(12):
		await physics_frame
		await process_frame
	while root.get_node("SceneChanger").transitioning:
		await process_frame
