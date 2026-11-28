extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var room: Node = load("res://scenes/maps/klein_home.tscn").instantiate()
	var art: Sprite2D = room.get_node("RoomArt")
	root.add_child(room)
	current_scene = room
	await process_frame
	await physics_frame
	assert(art.texture.resource_path == "res://assets/maps/klein_room_v4.png" and art.material != null,
		"Room opens with the original artwork and lighting")
	# Disable transitions during point-by-point inspection; round trips have a separate check.
	for exit_data in room.layout.exits:
		room.get_node(str(exit_data.id)).monitoring = false
	assert(room.player.position == Vector2(room.layout.spawn[0], room.layout.spawn[1]), "Room spawn")
	assert(room.get_node("RoomCamera").is_current(), "Fixed camera")
	assert(not room.player.get_node("Camera2D").enabled, "Player camera disabled")
	assert(room.player._rest_scale == Vector2(0.54, 0.54), "Room-only visual enlargement")
	assert(room.player.scale == Vector2.ONE, "Collision body is not scaled")
	var default_player: Node = load("res://scenes/player/player.tscn").instantiate()
	assert(default_player.get_node("Sprite2D").scale == Vector2.ONE, "Other maps retain default player size")
	default_player.free()
	# Sweep the player across the floor between the chair and mirror.
	room.player.position = Vector2(91, 104)
	await physics_frame
	assert(not room.player.test_move(room.player.global_transform, Vector2(70, 0)), "Chair-to-mirror passage is walkable")
	# Check clearance at each target; this is not a full navigation test.
	var targets: Array = room.layout.objects.duplicate()
	targets.append_array(room.layout.exits)
	for object in targets:
		room.player.position = Vector2(object.point[0], object.point[1])
		await physics_frame
		await process_frame
		room._process(0.0)
		assert(room.nearest.id == object.id, "Examine target: " + str(object.id))
		assert(not room.player.test_move(room.player.global_transform, Vector2(0.1, 0)), "Point overlaps collision: " + str(object.id))
		assert(room.get_node("ExitArrow").visible == object.has("exit_direction"), "Arrow only at doors")
		if object.has("exit_direction"):
			assert(room.get_node("ExitArrow").scale.x == float(object.exit_direction), "Arrow points outward")
			if not object.enabled:
				Input.action_press("move_right")
				await physics_frame
				Input.action_release("move_right")
				assert(current_scene == room, "Inactive mat does not change scene")
	# Ordinary furniture offers no dialogue or prompt.
	for point in [Vector2(80, 130), Vector2(119, 104), Vector2(118.1, 103.75)]:
		room.player.position = point
		room._process(0.0)
		assert(room.nearest.is_empty(), "No ordinary furniture interaction")
		assert(not room.get_node("ExitArrow").visible, "Arrow hides away from doors")
	room.player.position = Vector2(room.layout.objects[2].point[0], room.layout.objects[2].point[1])
	await process_frame
	room._process(0.0)
	Input.action_press("btn_a")
	await process_frame
	Input.action_release("btn_a")
	await process_frame
	assert(root.get_node("Dialogue").active, "Examine opens dialogue")
	var dialogue: Node = root.get_node("Dialogue")
	assert(not dialogue._tab.visible, "Object names hidden")
	assert(dialogue._panel_style.bg_color.r > 0.9 and dialogue._panel_style.bg_color.a < 0.9, "Objects use translucent pale panel")
	for object in room.layout.objects:
		for line in object.lines:
			dialogue._text.text = line
			await process_frame
			assert(dialogue._text.get_content_height() <= dialogue._text.size.y, "Description fits: " + line)
	dialogue._text.text = room.layout.objects[0].lines[0]
	dialogue._type_tween.kill()
	dialogue._text.visible_ratio = 1.0
	dialogue._on_typing_done()
	print("ROOM CHECK PASSED: spawn, camera, ", room.layout.objects.size(), " examine points, dialogue")
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/klein_room_dialogue_preview.png")
		root.get_node("Dialogue").active = false
		root.get_node("Dialogue")._root.visible = false
		room.player.position = Vector2(room.layout.spawn[0], room.layout.spawn[1])
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/klein_room_preview.png")
		room.player.position = Vector2(room.layout.exits[0].point[0], room.layout.exits[0].point[1])
		room._process(0.0)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/klein_room_door_preview.png")
	dialogue.active = false
	dialogue.say([{"name": "Passerby", "text": "The streets are quiet tonight."}], &"tingen")
	assert(dialogue._tab.visible and dialogue._panel_style.bg_color.a > 0.9, "Character name and dark opacity retained")
	assert(dialogue._panel_style.bg_color.r < 0.1, "Character panel remains dark")
	print("DIALOGUE CHECK PASSED: object descriptions fit; object and character styles distinct")
	root.get_node("Music").stop()
	await create_timer(0.1).timeout
	quit()
