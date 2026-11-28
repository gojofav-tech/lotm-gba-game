extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	var state := root.get_node("PlayerState")
	var fade := root.get_node("SceneChanger")
	var room: Node = load("res://scenes/maps/klein_home.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	await _frames(3)
	var player: CharacterBody2D = room.get_node("Player")
	var sprite: Sprite2D = player.get_node("Sprite2D")
	var original_scale: Vector2 = player._rest_scale

	# Send physical keys as well as the same Input action the touch X button emits.
	var walk := await _distance(player, &"", false)
	var shift_sprint := await _distance(player, &"", true)
	var touch_sprint := await _distance(player, &"btn_x", false)
	assert(absf(shift_sprint / walk - 1.5) < 0.02, "Physical Shift multiplies speed by 1.5. Walk: %s, Shift: %s, X: %s, key: %s" % [walk, shift_sprint, touch_sprint, KEY_SHIFT])
	assert(is_equal_approx(shift_sprint, touch_sprint), "Touch X and Shift sprint equally fast")
	assert(sprite.texture.resource_path.ends_with("klein_sleep_run.png"), "Sleepwear uses running poses")
	await _frames(2)
	assert(sprite.texture.resource_path.ends_with("klein_sleep_walk_v2.png"), "Releasing sprint returns to idle")

	player.position = Vector2(48.75, 86.65)
	_key(KEY_Y, true)
	await create_timer(1.4).timeout
	assert(state.outfit == &"sleepwear" and not fade.transitioning, "Short hold does not change clothes")
	assert(not root.get_node("TingenMap").visible, "Y is reserved for the wardrobe within reach")
	_key(KEY_Y, false)
	await _frames(3)
	_key(KEY_Y, true)
	await create_timer(1.0).timeout
	Input.action_press("move_right")
	await _frames(18)
	Input.action_release("move_right")
	await create_timer(2.2).timeout
	assert(state.outfit == &"sleepwear" and not fade.transitioning, "Walking away resets the hold")
	_key(KEY_Y, false)
	await _frames(3)

	player.position = Vector2(48.75, 86.65)
	await _frames(3)
	_key(KEY_Y, true)
	await create_timer(2.8).timeout
	assert(state.outfit == &"sleepwear" and not fade.transitioning, "Wardrobe requires full three seconds")
	await create_timer(0.55).timeout
	assert(state.outfit == &"formal" and fade.transitioning, "Wardrobe equips while faded")
	assert(is_equal_approx(fade._fade.color.a, 1.0), "Wardrobe screen is fully dark")
	var changed_at := player.position
	Input.action_press("move_right")
	await create_timer(2.7).timeout
	assert(player.position == changed_at and fade.transitioning, "Three-second blackout blocks movement")
	Input.action_release("move_right")
	await create_timer(0.7).timeout
	assert(not fade.transitioning and is_zero_approx(fade._fade.color.a), "Wardrobe fades back in")
	await _frames(3)
	assert(not fade.transitioning, "Holding Y after dressing does not replay the fade")
	_key(KEY_Y, false)
	assert(player._rest_scale == original_scale and player.scale == Vector2.ONE, "Outfit keeps local sprite scale and collision")
	assert(sprite.texture.resource_path.ends_with("klein_formal_walk_v3.png"), "Revised formal design is shown")
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/klein_formal_wardrobe_preview.png")

	var formal_sprint := await _distance(player, &"btn_x", false)
	assert(is_equal_approx(formal_sprint, touch_sprint), "Formal outfit has the same sprint speed")
	assert(sprite.texture.resource_path.ends_with("klein_formal_run_v2.png"), "Formal sprint uses its own frames")

	player.position = Vector2(72, 104)
	Input.action_press("move_up")
	Input.action_press("move_right")
	await _frames(4)
	assert(sprite.texture.resource_path.ends_with("klein_formal_diagonals_v2.png"), "Formal diagonals use their own frames")
	Input.action_release("move_up")
	Input.action_release("move_right")

	player.position = Vector2(28,98)
	Input.action_press("move_left")
	await _frames(28)
	Input.action_release("move_left")
	while fade.transitioning:
		await process_frame
	assert(current_scene.name == &"MorettiCorridor", "Bedroom doorway still works after wardrobe fade")
	assert(current_scene.get_node("Player/Sprite2D").texture.resource_path.ends_with("klein_formal_walk_v3.png"), "Formal outfit persists through the actual door")
	print("WARDROBE AND SPRINT PASSED: keyboard Y and Shift, touch X, hold cancellation, fade, both sprint cycles and map persistence")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()

func _distance(player: CharacterBody2D, sprint_action: StringName, use_shift: bool) -> float:
	player.position = Vector2(72, 104)
	await _frames(2)
	if use_shift:
		_key(KEY_SHIFT, true)
	if sprint_action != &"":
		Input.action_press(sprint_action)
	_key(KEY_D, true)
	await _frames(4)
	var from := player.position.x
	await _frames(12)
	var distance := player.position.x - from
	_key(KEY_D, false)
	if use_shift:
		_key(KEY_SHIFT, false)
	if sprint_action != &"":
		Input.action_release(sprint_action)
	return distance

func _frames(count: int) -> void:
	for tick in range(count):
		await physics_frame

func _key(physical: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = physical
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
