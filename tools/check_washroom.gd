extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func settle() -> void:
	for i in range(12):
		await physics_frame
		await process_frame
	while root.get_node("SceneChanger").transitioning:
		await process_frame

func _check() -> void:
	var room: Node = load("res://scenes/maps/moretti_washroom.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	await settle()
	assert(current_scene == room, "Spawn does not bounce out")
	assert(room.player._rest_scale.is_equal_approx(Vector2(0.55,0.594)), "Washroom sprite height is another eight percent taller")
	assert(room.player.scale == Vector2.ONE, "Collision body is not scaled")
	assert(not room.player.test_move(room.player.global_transform, Vector2(0.1, 0)), "Spawn clear")
	room.player.position = Vector2(57, 127)
	assert(not room.player.test_move(room.player.global_transform, Vector2(130, 0)), "Passage below partition clear")
	room.player.position = Vector2(166, 111)
	assert(room.player.test_move(room.player.global_transform, Vector2(0, -30)), "Basin solid")
	room._process(0)
	assert(room.nearest.get("id") == "basin_mirror", "Basin description reachable")
	room.player.position = Vector2(65, 120)
	room._process(0)
	assert(room.nearest.get("id") == "toilet", "Toilet description reachable")
	room.player.position = Vector2(120, 132)
	if "--capture" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/washroom_preview.png")
	room.player.position = Vector2(119, 139)
	Input.action_press("move_down")
	for tick in range(24):
		await physics_frame
	Input.action_release("move_down")
	await settle()
	assert(current_scene.scene_file_path.ends_with("moretti_corridor.tscn"), "Return to corridor")
	assert(current_scene.player.position == Vector2(110, 116), "Safe corridor arrival")
	assert(current_scene.player._rest_scale == Vector2(0.5,0.5), "Normal size restored outside washroom")
	Input.action_press("move_up")
	for tick in range(34):
		await physics_frame
	Input.action_release("move_up")
	await settle()
	assert(current_scene.scene_file_path.ends_with("moretti_washroom.tscn"), "Corridor door enters washroom")
	assert(current_scene.player.position == Vector2(120, 132), "Safe washroom arrival")
	print("WASHROOM PASSED: passage, basin collision, inspections and door round trip")
	root.get_node("Music").stop()
	await create_timer(0.1).timeout
	quit()
