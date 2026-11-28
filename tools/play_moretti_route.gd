extends SceneTree
## Input-driven walk through the five connected scenes from the normal bedroom spawn.

func _initialize() -> void:
	call_deferred("_play")

func _play() -> void:
	change_scene_to_file("res://scenes/maps/klein_home.tscn")
	await scene_changed
	await physics_frame
	await _walk("move_left", 78)
	await _walk("move_up", 98)
	await _walk("move_left", 17)
	assert(current_scene.name == &"MorettiCorridor", "Bedroom opens onto corridor")
	await _walk("move_up", 100)
	await _walk("move_left", 110)
	await _walk("move_up", 93)
	assert(current_scene.name == &"MorettiWashroom", "Corridor opens onto washroom")
	await _walk("move_down", 153)
	assert(current_scene.name == &"MorettiCorridor", "Washroom exit returns to corridor")
	await _walk("move_up", 100)
	await _walk("move_right", 301)
	await _walk("move_down", 125)
	assert(current_scene.name == &"MorettiGroundFloor", "Corridor stairs lead downstairs")
	await _walk("move_right", 207)
	await _walk("move_up", 83)
	assert(current_scene.name == &"IronCrossStreet", "Front door opens onto the street")
	await _walk("move_down", 116)
	await _walk("move_right", 263)
	await _walk("move_left", 104)
	await _walk("move_up", 77)
	assert(current_scene.name == &"MorettiGroundFloor", "Street leads back into the apartment")
	print("PLAYTHROUGH PASSED: bedroom, corridor, washroom, stairs, vendors and return")
	root.get_node("Music").stop()
	await create_timer(0.1).timeout
	quit()

func _walk(action: StringName, goal: float) -> void:
	var scene := current_scene
	var player: CharacterBody2D = scene.get_node("Player")
	var transitions := root.get_node("SceneChanger")
	var horizontal := action == &"move_left" or action == &"move_right"
	var sign_of_motion := -1.0 if action == &"move_left" or action == &"move_up" else 1.0
	Input.action_press(action)
	for tick in range(540):
		await physics_frame
		if transitions.transitioning:
			break
		var coordinate := player.position.x if horizontal else player.position.y
		if (coordinate - goal) * sign_of_motion >= -0.05:
			break
	Input.action_release(action)
	if transitions.transitioning:
		while transitions.transitioning:
			await process_frame
	else:
		var coordinate := player.position.x if horizontal else player.position.y
		assert(absf(coordinate - goal) < 1.1, "Blocked on %s at %s toward %s" % [scene.name, player.position, goal])
	await physics_frame
