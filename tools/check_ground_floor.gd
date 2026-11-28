extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var room: Node = load("res://scenes/maps/moretti_ground_floor.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	await physics_frame
	await process_frame
	assert(not room.player.test_move(room.player.global_transform, Vector2(130, 0)), "Ground floor passage clear")
	room.player.position = Vector2(206, 108)
	assert(room.player.test_move(room.player.global_transform, Vector2(0,-40)), "Front wall remains solid past the threshold")
	room.player.position = Vector2(109,108)
	assert(room.player.test_move(room.player.global_transform, Vector2(0,-40)), "Landlord door closed")
	room.player.position = Vector2(52,122)
	room._process(0.0)
	assert(room.get_node("ExitArrow").visible and room.get_node("ExitArrow").rotation_degrees == -90.0, "Stair arrow points up")
	if "--capture" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/ground_floor_preview.png")
	room.player.position = Vector2(52,121)
	Input.action_press("move_up")
	for tick in range(24):
		await physics_frame
	Input.action_release("move_up")
	await _settle()
	assert(current_scene.scene_file_path.ends_with("moretti_corridor.tscn"), "Stairs lead upstairs")
	assert(current_scene.player.position == Vector2(301,100), "Safe upstairs arrival")
	Input.action_press("move_down")
	for tick in range(32):
		await physics_frame
	Input.action_release("move_down")
	await _settle()
	assert(current_scene.scene_file_path.ends_with("moretti_ground_floor.tscn"), "Stairs lead downstairs")
	assert(current_scene.player.position == Vector2(80,116), "Safe downstairs arrival")
	print("GROUND FLOOR PASSED: passage, closed doors, stair round trip and safe arrivals")
	root.get_node("Music").stop()
	await create_timer(0.1).timeout
	quit()

func _settle() -> void:
	for i in range(12):
		await physics_frame
		await process_frame
	while root.get_node("SceneChanger").transitioning:
		await process_frame
