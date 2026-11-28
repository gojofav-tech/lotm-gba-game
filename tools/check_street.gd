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
	var street: Node = load("res://scenes/maps/iron_cross_street.tscn").instantiate()
	root.add_child(street)
	current_scene = street
	await settle()
	assert(current_scene == street, "Safe street arrival")
	await _check_alleys(street)
	var actor_mask: int = street.player.collision_mask
	street.player.collision_mask = 1
	await _check_movement(street)
	assert(not street.player.test_move(street.player.global_transform, Vector2(0.1,0)), "Spawn clear")
	street.player.position = Vector2(14,116)
	assert(not street.player.test_move(street.player.global_transform, Vector2(450,0)), "Road traversable end to end")
	street.player.collision_mask = actor_mask
	street.player.position = Vector2(232,150)
	street._process(0)
	assert(street.nearest.id == "tea_cart", "Tea inspection reachable")
	assert(street.player.test_move(street.player.global_transform, Vector2(0,30)), "Cart solid")
	street.player.position = Vector2(322,150)
	street._process(0)
	assert(street.nearest.id == "bread_cart", "Bread inspection reachable")
	for x in [12.0, 240.0, 468.0]:
		street.player.position = Vector2(x,130)
		street._process(0)
		assert(is_equal_approx(street.get_node("RoomCamera").position.x, clampf(x,120,360)), "Horizontal camera bounded")
	var carriage: Node2D = street.get_node("PublicCarriage")
	var before := carriage.position.x
	await create_timer(0.3).timeout
	assert(carriage.position.x < before, "Carriage passes along road")
	var carriage_origin := carriage.position
	carriage.position.x = 430.0
	await create_timer(0.4).timeout
	var stopped_x := carriage.position.x
	assert(absf(stopped_x - 426.0) < 0.5, "Carriage reaches marked stop")
	await create_timer(0.3).timeout
	assert(is_equal_approx(carriage.position.x, stopped_x), "Carriage waits at marked stop")
	await create_timer(1.5).timeout
	assert(carriage.position.x < stopped_x - 1, "Carriage continues after its stop")
	carriage.position = carriage_origin
	var worker_frames: Array = street.get_node("WorkerOne")._side_frames
	assert(worker_frames.size() >= 4 and worker_frames[1] != worker_frames[3],
		"Distinct worker walk poses loaded")
	# Test each actor in a clear area so scenery cannot create a false positive.
	var original_positions: Dictionary = {}
	for entry in street.layout.ambient_actors:
		var actor: CharacterBody2D = street.get_node(entry.id)
		original_positions[actor.name] = actor.position
		actor.set_physics_process(false)
	for entry in street.layout.ambient_actors:
		var actor: CharacterBody2D = street.get_node(entry.id)
		actor.position = Vector2(240,130)
		street.player.position = Vector2(285,126)
		await settle()
		var contact := KinematicCollision2D.new()
		assert(street.player.test_move(street.player.global_transform, Vector2(-70,0), contact), "Actor blocks player: " + str(actor.name))
		assert(contact.get_collider() == actor, "Collision is with intended resident or traffic")
		assert(actor.sprite.material != null, "Pixel finish applied")
		actor.position = original_positions[actor.name]
	await settle()
	var worker: CharacterBody2D = street.get_node("WorkerOne")
	var original_route: Array = worker.settings.route
	var original_point: Array = worker.settings.point
	worker.settings.point = [240,130]
	worker.settings.route = [200,300]
	worker.position = Vector2(240,130)
	worker.direction = 1
	worker.detour.clear()
	worker.retry_delay = 0.0
	street.player.position = Vector2(260,126)
	await settle()
	worker.set_physics_process(true)
	var went_around := false
	for frame in range(600):
		await physics_frame
		await process_frame
		var separation: Vector2 = worker.position - street.player.position
		assert(absf(separation.x) >= 10.9 or absf(separation.y - 4) >= 9.9, "Detour never phases through Klein")
		if absf(worker.position.y - 130) > 8:
			went_around = true
		if worker.position.x > 280:
			break
	assert(went_around and worker.position.x > 280, "Pedestrian walks around stationary Klein and continues from " + str(worker.position))
	# Repeat on the actual narrow pavement beside the buildings.
	worker.set_physics_process(false)
	worker.detour.clear()
	worker.settings.route = [115,185]
	worker.settings.point = original_point
	worker.position = Vector2(130,99)
	worker.direction = 1
	street.player.position = Vector2(150,99)
	await settle()
	worker.set_physics_process(true)
	for frame in range(600):
		await physics_frame
		await process_frame
		var separation: Vector2 = worker.position - street.player.position
		assert(absf(separation.x) >= 10.9 or absf(separation.y - 4) >= 9.9, "Pavement detour stays solid")
		if worker.position.x > 170:
			break
	assert(worker.position.x > 170, "Pedestrian passes Klein beside the houses")
	worker.settings.point = original_point
	worker.detour.clear()
	worker.settings.route = original_route
	for entry in street.layout.ambient_actors:
		var actor: CharacterBody2D = street.get_node(entry.id)
		actor.position = original_positions[actor.name]
		actor.set_physics_process(true)
	# Test the scenery layer separately from moving pedestrians.
	var street_mask: int = street.player.collision_mask
	street.player.collision_mask = 1
	for lamp in street.layout.lamps:
		street.player.position = Vector2(lamp[0]+14,lamp[1])
		var contact := KinematicCollision2D.new()
		assert(street.player.test_move(street.player.global_transform, Vector2(-20,0),contact), "Street lamp blocks Klein")
		assert(contact.get_collider() is StaticBody2D, "Lamp has static collision")
		assert(contact.get_collider().position.is_equal_approx(Vector2(lamp[0], lamp[1]-1)), "Contact is the lamp base")
	street.player.collision_mask = street_mask
	assert(street.player._rest_scale.is_equal_approx(Vector2(0.49,0.47775)), "Street Klein reduced another two percent")
	if "--capture" in OS.get_cmdline_user_args():
		for shot in [{"point":Vector2(104,110),"name":"entry"},{"point":Vector2(264,137),"name":"vendors"},{"point":Vector2(397,110),"name":"alley"},{"point":Vector2(306,94),"name":"behind_lamp"},{"point":Vector2(306,112),"name":"in_front_of_lamp"},{"point":Vector2(230,152),"name":"behind_cart"}]:
			street.player.position = shot.point
			street._process(0)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://docs/street_" + shot.name + "_preview.png")
		street.player.position = Vector2(240,120)
		street._process(0)
		street.get_node("RoomCamera").zoom = Vector2(0.5,0.5)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/street_overview_preview.png")
		street.get_node("RoomCamera").zoom = Vector2.ONE
	street.player.position = Vector2(96,98)
	Input.action_press("move_right")
	for tick in range(15):
		await physics_frame
	Input.action_release("move_right")
	assert(current_scene == street, "Walking across the mat does not trigger entry")
	street.player.position = Vector2(104,99)
	# Let a resident clear the approach if they are crossing the doorstep.
	Input.action_press("move_up")
	for tick in range(240):
		await physics_frame
		if root.get_node("SceneChanger").transitioning:
			break
	Input.action_release("move_up")
	await settle()
	assert(current_scene.scene_file_path.ends_with("moretti_ground_floor.tscn"), "Enter apartment from " + str(current_scene.player.position))
	assert(current_scene.player.position == Vector2(207,113), "Safe indoor arrival")
	Input.action_press("move_up")
	await create_timer(0.57).timeout
	await settle()
	assert(current_scene.scene_file_path.ends_with("iron_cross_street.tscn"), "Exit onto street")
	await create_timer(1.2).timeout
	assert(current_scene.scene_file_path.ends_with("iron_cross_street.tscn"), "Held input cannot send Klein back inside")
	assert(current_scene.player.position == Vector2(104,99), "Safe outside arrival")
	Input.action_release("move_up")
	await settle()
	Input.action_press("move_up")
	await create_timer(0.57).timeout
	await settle()
	Input.action_release("move_up")
	assert(current_scene.scene_file_path.ends_with("moretti_ground_floor.tscn"), "New movement can re-enter after release")
	print("STREET PASSED: both alleys, clear road, cart and lamp depth, traffic and apartment round trip")
	root.get_node("Music").stop()
	await create_timer(0.1).timeout
	quit()

func _check_alleys(street: Node) -> void:
	await _walk_to(street, &"move_down", 116)
	await _walk_to(street, &"move_left", 78)
	await _walk_to(street, &"move_down", 214)
	assert(street.player.test_move(street.player.global_transform, Vector2(0, 15)), "South passage stops at the crate")
	await _capture_alley("iron_cross_south_alley")
	await _walk_to(street, &"move_up", 116)
	await _walk_to(street, &"move_right", 393)
	await _walk_to(street, &"move_up", 76)
	assert(street.player.test_move(street.player.global_transform, Vector2(12, 0)), "North alley crates are solid")
	await _walk_to(street, &"move_up", 61)
	assert(street.player.test_move(street.player.global_transform, Vector2(0, -12)), "North passage ends at the stacked crates and sack")
	await _capture_alley("iron_cross_north_alley")
	await _walk_to(street, &"move_down", 116)

func _capture_alley(id: String) -> void:
	if "--capture-alleys" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/" + id + "_preview.png")

func _walk_to(street: Node, action: StringName, goal: float) -> void:
	var horizontal := action == &"move_left" or action == &"move_right"
	var sign_of_motion := -1.0 if action == &"move_left" or action == &"move_up" else 1.0
	Input.action_press(action)
	var coordinate := 0.0
	for frame in range(540):
		await physics_frame
		assert(current_scene == street, "Dead-end alley and west edge stay on Iron Cross")
		coordinate = street.player.position.x if horizontal else street.player.position.y
		if (coordinate - goal) * sign_of_motion >= -0.05:
			break
	Input.action_release(action)
	assert(absf(coordinate - goal) < 1.1, "Street route blocked at %s toward %s" % [street.player.position, goal])

func _check_movement(street: Node) -> void:
	var directions := [
		["move_up"], ["move_down"], ["move_left"], ["move_right"],
		["move_up","move_left"], ["move_up","move_right"],
		["move_down","move_left"], ["move_down","move_right"]
	]
	var vectors := [
		Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT,
		Vector2(-1,-1), Vector2(1,-1), Vector2(-1,1), Vector2(1,1)
	]
	var sprite: Sprite2D = street.player.get_node("Sprite2D")
	for index in directions.size():
		street.player.position = Vector2(172,123)
		await physics_frame
		for action in directions[index]:
			Input.action_press(action)
		for tick in range(6):
			await physics_frame
		var traveled: Vector2 = street.player.position - Vector2(172,123)
		assert(traveled.normalized().dot(vectors[index].normalized()) > 0.99, "Movement follows requested direction")
		assert(absf(traveled.length() - 6.0) < 0.5, "Cardinal and diagonal speed match")
		assert(sprite.vframes == (2 if index >= 4 else 3), "Movement selects correct pose sheet")
		if index >= 4:
			assert(sprite.flip_h == (vectors[index].x < 0), "Diagonal faces left or right")
			assert(sprite.frame / 3 == (1 if vectors[index].y < 0 else 0), "Diagonal faces up or down")
		for action in directions[index]:
			Input.action_release(action)
	street.player.position = Vector2(104,99)
	await physics_frame
