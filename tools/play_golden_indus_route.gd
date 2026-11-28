extends "res://tools/play_municipal_square_route.gd"

func _play() -> void:
	_changer = root.get_node("SceneChanger")
	change_scene_to_file("res://scenes/maps/municipal_square.tscn")
	await scene_changed
	await physics_frame
	await _walk(&"move_right", 56)
	await _walk(&"move_up", 205)
	await _walk(&"move_right", 101)
	await _walk(&"move_down", 220)
	await _walk(&"move_right", 117)
	await _landmark("newspaper_boy")
	assert(current_scene.get_node("MunicipalNewspaperBoy").sprite.texture.resource_path.ends_with("golden_indus_residents.png"))
	await _capture("municipal_square_residents")
	await _walk(&"move_right", 232)
	await _walk(&"move_down", 229)
	_check_arrival(&"GoldenIndusCommercialStreet", Vector2(256, 174))

	await _walk(&"move_left", 166)
	await _walk(&"move_up", 166)
	await _landmark("deweyville_library")
	var player: CharacterBody2D = current_scene.get_node("Player")
	assert(player.test_move(player.global_transform, Vector2(0, -20)), "The library facade blocks movement")
	await _capture("golden_indus_library")
	await _press_interact()
	var dialogue := root.get_node("Dialogue")
	assert(dialogue.active and "Tingen Collection" in dialogue._lines[1].text, "The library has a readable research notice")
	dialogue._ignore_until = 0
	for _press in range(4):
		await _press_interact()
	assert(not dialogue.active, "The notice returns control to Klein")

	await _walk(&"move_down", 181)
	await _walk(&"move_left", 48)
	await _walk(&"move_up", 172)
	await _landmark("backlund_bank")
	await _walk(&"move_down", 181)
	await _walk(&"move_right", 341)
	await _walk(&"move_up", 170)
	await _landmark("harrods")
	await _capture("golden_indus_harrods")
	await _walk(&"move_down", 181)
	await _walk(&"move_right", 444)
	await _walk(&"move_up", 170)
	await _landmark("tingen_police_hq")
	assert(player.test_move(player.global_transform, Vector2(-24, -3)), "Constables are solid")
	await _capture("golden_indus_police_hq")
	await _walk(&"move_down", 181)
	await _walk(&"move_left", 256)
	await _walk(&"move_up", 107)
	_check_arrival(&"MunicipalSquare", Vector2(232, 219))

	print("GOLDEN INDUS PASSED: square and commercial link, landmark inspections, library notice and guard collision")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()
