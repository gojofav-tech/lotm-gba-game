extends "res://tools/play_north_borough_route.gd"

func _play() -> void:
	_changer = root.get_node("SceneChanger")
	change_scene_to_file("res://scenes/maps/iron_cross_street.tscn")
	await scene_changed
	await physics_frame
	await _walk(&"move_down", 116)
	await _walk(&"move_left", 10)
	assert(current_scene.name == &"CircusSquare", "Iron Cross west exit reaches Circus Square")
	await _walk(&"move_left", 398)
	await _walk(&"move_up", 10)
	assert(current_scene.name == &"DaffodilStreet", "The paved branch reaches Daffodil Street")
	await _walk(&"move_up", 173)
	await _walk(&"move_right", 268)
	await _walk(&"move_up", 150)
	await _landmark("daffodil_unit_2")
	assert(current_scene.player.test_move(current_scene.player.global_transform, Vector2(0, -24)),
		"No. 2 is a solid house frontage")
	await _capture("daffodil_street")
	await _walk(&"move_down", 231)
	assert(current_scene.name == &"CircusSquare", "Daffodil returns to the crossroad")

	var carriage := current_scene.get_node("CircusOmnibus") as CharacterBody2D
	carriage.position.x = 404.0
	await create_timer(0.45).timeout
	assert(absf(carriage.position.x - 402.0) < 0.5, "The omnibus pauses at its named stop")
	await _walk(&"move_down", 172)
	await _walk(&"move_left", 257)
	await _walk(&"move_up", 151)
	await _landmark("circus_clown")
	await _capture("circus_square")
	await _walk(&"move_down", 172)
	await _walk(&"move_left", 119)
	await _walk(&"move_up", 151)
	await _landmark("fortune_teller")
	await _capture("circus_fortune_teller")
	await _walk(&"move_down", 172)
	await _walk(&"move_left", 10)
	assert(current_scene.name == &"LowerStreet", "The west road reaches Lower Street")

	await _walk(&"move_left", 411)
	await _walk(&"move_up", 108)
	await _landmark("blocked_alley")
	assert(current_scene.player.test_move(current_scene.player.global_transform, Vector2(0, -22)),
		"The boarded alley ends at its pile of planks")
	await _walk(&"move_down", 164)
	await _walk(&"move_left", 174)
	await _walk(&"move_up", 148)
	await _landmark("pawnshop")
	await _capture("lower_street")
	await _walk(&"move_down", 164)
	await _walk(&"move_left", 70)
	await _walk(&"move_up", 103)
	await _landmark("back_alley")
	await _walk(&"move_down", 164)
	await _walk(&"move_left", 10)
	assert(current_scene.name == &"WestDistrictPoorhouse", "Lower Street reaches the poorhouse forecourt")
	await _walk(&"move_left", 241)
	await _walk(&"move_up", 176)
	await _landmark("poorhouse_gate")
	assert(current_scene.player.test_move(current_scene.player.global_transform, Vector2(0, -24)),
		"The chained gate blocks entry")
	await _capture("west_district_poorhouse")

	await _walk(&"move_down", 188)
	await _walk(&"move_right", 471)
	assert(current_scene.name == &"LowerStreet", "The forecourt returns to Lower Street")
	await _walk(&"move_right", 471)
	assert(current_scene.name == &"CircusSquare", "Lower Street returns to the square")
	await _walk(&"move_right", 471)
	assert(current_scene.name == &"IronCrossStreet", "The west route returns to Iron Cross")
	assert(current_scene.player.position == Vector2(34, 116), "Return spawn sits clear of the west exit")
	print("WEST BOROUGH PASSED: all four maps, branch and return routes, landmarks, alleys, carriage stop and gate")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()
