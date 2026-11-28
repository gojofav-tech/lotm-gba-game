extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _check() -> void:
	change_scene_to_file("res://scenes/maps/iron_cross_street.tscn")
	await scene_changed
	await _frames(3)
	var player: CharacterBody2D = current_scene.get_node("Player")
	var sprite: Sprite2D = player.get_node("Sprite2D")
	var player_pose := sprite.scale.y
	var player_feet := sprite.position.y + sprite.get_rect().end.y * player_pose
	var vendor := current_scene.get_node("TeaVendor")
	var vendor_pose: float = vendor.sprite.scale.y
	var cat: CharacterBody2D = current_scene.get_node("AlleyCat")
	var dog: CharacterBody2D = current_scene.get_node("AlleyDog")
	var cat_start := cat.position
	var dog_start := dog.position
	var cat_frames := {}
	var dog_frames := {}
	for tick in range(60):
		await physics_frame
		cat_frames[cat.sprite.region_rect] = true
		dog_frames[dog.sprite.region_rect] = true
	assert(sprite.scale.y > player_pose, "Idle player breathes")
	assert(is_equal_approx(player_feet, sprite.position.y + sprite.get_rect().end.y * sprite.scale.y), "Breathing keeps feet planted")
	assert(not is_equal_approx(vendor_pose, vendor.sprite.scale.y), "Idle vendor breathes")
	assert(cat.position.distance_to(cat_start) > 5 and cat_frames.size() >= 3, "Cat walks at the alley mouth with a gait")
	assert(dog.position.distance_to(dog_start) > 8 and dog_frames.size() >= 3, "Dog walks along the pavement with a gait")
	if "--capture" in OS.get_cmdline_user_args():
		player.position = Vector2(454,121)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/street_animals_preview.png")

	var carriage: CharacterBody2D = current_scene.get_node("PublicCarriage")
	player.position = Vector2(232,133)
	carriage.position = Vector2(282,135)
	await _frames(70)
	var carriage_stop := carriage.position
	var blocking_point := player.position
	await _frames(115)
	assert(player.position == blocking_point and carriage.position == carriage_stop, "Carriage waits before Klein gives way")
	await _frames(110)
	assert(player.position.y > 140, "Klein walks off the carriage lane")
	assert(carriage.position.x < carriage_stop.x - 5, "Carriage resumes after Klein moves")
	assert(player.position.x == blocking_point.x, "Klein steps to the curb without teleporting along the road")
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/street_carriage_yield_preview.png")
	print("STREET LIFE PASSED: grounded breathing, cat and dog gait, waiting carriage and automatic step aside")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()

func _frames(count: int) -> void:
	for tick in range(count):
		await physics_frame
