extends "res://tools/play_north_borough_route.gd"

func _play() -> void:
	_changer = root.get_node("SceneChanger")
	var dialogue := root.get_node("Dialogue")
	change_scene_to_file("res://scenes/maps/daffodil_street.tscn")
	await scene_changed
	await physics_frame
	await _walk(&"move_up", 169)
	await _walk(&"move_right", 471)
	_check_arrival(&"MunicipalSquare", Vector2(32, 222))

	await _walk(&"move_right", 56)
	await _walk(&"move_up", 206)
	await _walk(&"move_right", 103)
	await _walk(&"move_down", 224)
	await _walk(&"move_right", 116)
	await _landmark("newspaper_boy")
	var boy := current_scene.get_node("MunicipalNewspaperBoy")
	boy._call_time = 0.0
	await process_frame
	await process_frame
	assert(boy.get_node("StreetCall").visible, "The newspaper seller calls out nearby")
	await _capture("municipal_square_newsboy")
	await _press_interact()
	assert(dialogue.active and dialogue._lines.size() == 3, "Reading the paper opens three headlines")
	assert("Backlund" in dialogue._lines[0].text and "East Balam" in dialogue._lines[1].text
		and "Tingen" in dialogue._lines[2].text, "The edition includes all three places")
	assert(not boy.get_node("StreetCall").visible, "The callout clears while reading")
	dialogue._ignore_until = 0
	for _press in range(6):
		await _press_interact()
	assert(not dialogue.active, "The last headline returns control to Klein")

	await _walk(&"move_right", 232)
	await _landmark("sir_deweyville")
	var player: CharacterBody2D = current_scene.get_node("Player")
	assert(player.test_move(player.global_transform, Vector2(0, -24)), "The fountain is solid")
	await _capture("municipal_square")
	await _walk(&"move_left", 142)
	await _walk(&"move_up", 145)
	await _walk(&"move_right", 232)
	await _landmark("civic_clocktower")
	await _walk(&"move_right", 257)
	await _capture("municipal_square_clocktower")
	await _walk(&"move_right", 370)
	await _walk(&"move_down", 163)
	await _walk(&"move_right", 423)
	await _walk(&"move_up", 91)
	_check_arrival(&"RedMoonlightStreet", Vector2(258, 207))
	await _walk(&"move_down", 226)
	_check_arrival(&"MunicipalSquare", Vector2(423, 116))

	await _walk(&"move_down", 222)
	await _walk(&"move_right", 470)
	_check_arrival(&"EastRiverfront", Vector2(124, 204))
	await _walk(&"move_up", 176)
	await _walk(&"move_down", 225)
	_check_arrival(&"MunicipalSquare", Vector2(448, 222))
	await _walk(&"move_left", 423)
	await _walk(&"move_up", 205)
	await _walk(&"move_left", 330)
	await _walk(&"move_down", 222)
	await _walk(&"move_left", 135)
	await _walk(&"move_up", 197)
	await _walk(&"move_left", 56)
	await _walk(&"move_down", 222)
	await _walk(&"move_left", 10)
	_check_arrival(&"DaffodilStreet", Vector2(445, 169))

	print("MUNICIPAL SQUARE PASSED: three two-way links, fountain collision, landmarks and newspaper")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()

func _check_arrival(map_name: StringName, arrival: Vector2) -> void:
	assert(current_scene.name == map_name, "Reached " + map_name)
	assert(current_scene.player.position.is_equal_approx(arrival), "Entered clear of the return threshold")

func _press_interact() -> void:
	await process_frame
	Input.action_press("btn_a")
	await process_frame
	await process_frame
	Input.action_release("btn_a")
	await process_frame
