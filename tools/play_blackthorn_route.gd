extends "res://tools/play_municipal_square_route.gd"

func _play() -> void:
	_changer = root.get_node("SceneChanger")
	var state := root.get_node("PlayerState")
	var dialogue := root.get_node("Dialogue")
	change_scene_to_file("res://scenes/maps/zouteland_street.tscn")
	await scene_changed
	await physics_frame
	await _walk(&"move_right", 244)
	await _walk(&"move_up", 125)
	await _use("blackthorn", &"BlackthornOffice")
	_check_arrival(&"BlackthornOffice", Vector2(118.035, 185.745))
	assert(is_equal_approx(current_scene.get_node("Player")._rest_scale.y, 0.525))
	assert(is_equal_approx(float(current_scene.get_node("Rozanne").settings.height_factor), 1.05))

	await _walk(&"move_up", 111.63)
	await _landmark("rozanne_reception")
	assert(current_scene.has_node("Rozanne"), "Rozanne is stationed behind reception")
	await _capture("blackthorn_reception")
	await _walk(&"move_down", 183)
	await _walk(&"move_right", 230.58)
	await _walk(&"move_up", 84.18)
	await _walk(&"move_right", 406.26)
	await _landmark("to_lower_stair")
	await _press_interact()
	assert(dialogue.active and not _changer.transitioning, "The iron door initially requires the key")
	assert(not state.access_keys.has("blackthorn_lower_stair"))
	await _dismiss_dialogue(dialogue)

	await _walk(&"move_left", 265.35)
	await _use("to_dunn_office", &"BlackthornDunn")
	_check_arrival(&"BlackthornDunn", Vector2(80.52, 134.505))
	await _walk(&"move_left", 60.39)
	await _walk(&"move_up", 94.245)
	await _landmark("lower_stair_key")
	await _press_interact()
	assert(dialogue.active and state.access_keys.has("blackthorn_lower_stair"), "The ledger grants the lower-stair key")
	await _dismiss_dialogue(dialogue)
	await _capture("blackthorn_dunn")
	await _walk(&"move_down", 132.675)
	await _walk(&"move_right", 80.52)
	await _walk(&"move_down", 152.805)
	_check_arrival(&"BlackthornOffice", Vector2(265.35, 86.01))

	await _walk(&"move_right", 333.06)
	await _use("to_alchemy", &"BlackthornAlchemy")
	_check_arrival(&"BlackthornAlchemy", Vector2(80.52, 134.505))
	await _walk(&"move_left", 47.58)
	await _walk(&"move_up", 91.5)
	await _landmark("alchemy_workbench")
	await _walk(&"move_down", 123.525)
	await _walk(&"move_right", 134.505)
	await _walk(&"move_up", 86.925)
	await _landmark("locked_armory")
	var player: CharacterBody2D = current_scene.get_node("Player")
	assert(player.test_move(player.global_transform, Vector2(0, -20)), "The gun cabinets are solid")
	await _capture("blackthorn_alchemy")
	await _walk(&"move_down", 136.335)
	await _walk(&"move_left", 80.52)
	await _walk(&"move_down", 152.805)
	_check_arrival(&"BlackthornOffice", Vector2(333.975, 87.84))
	assert(current_scene.has_node("LeonardMitchell") and current_scene.has_node("Frye") and current_scene.has_node("Royale"))
	await _capture("blackthorn_staff")

	await _walk(&"move_right", 406.26)
	await _use("to_lower_stair", &"BlackthornChanis")
	_check_arrival(&"BlackthornChanis", Vector2(87.84, 159.21))
	await _walk(&"move_up", 79.605)
	await _landmark("chanis_gate")
	player = current_scene.get_node("Player")
	assert(player.test_move(player.global_transform, Vector2(0, -24)), "Chanis Gate remains sealed")
	assert(current_scene.has_node("WestNighthawk") and current_scene.has_node("EastNighthawk"))
	await _capture("blackthorn_chanis_gate")

	await _check_survey()
	await _walk(&"move_down", 167.445)
	_check_arrival(&"BlackthornOffice", Vector2(406.26, 86.01))
	await _walk(&"move_left", 230.58)
	await _walk(&"move_down", 183)
	await _walk(&"move_left", 118.035)
	await _walk(&"move_down", 209.535)
	_check_arrival(&"ZoutelandStreet", Vector2(244, 135))

	print("BLACKTHORN PASSED: public and staff routes, key lock, two workrooms, sealed gate, and linked overhead survey")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()

func _dismiss_dialogue(dialogue: Node) -> void:
	dialogue._ignore_until = 0
	for _press in 2:
		await _press_interact()
	assert(not dialogue.active)
	dialogue.last_closed_msec = 0

func _check_survey() -> void:
	var atlas := root.get_node("TingenMap")
	await process_frame
	Input.action_press("city_map")
	await process_frame
	await process_frame
	Input.action_release("city_map")
	assert(atlas.visible and paused, "The city survey opens underground")
	assert(atlas._art.texture == atlas.NIGHT_ATLAS and not atlas._scroll.visible)
	atlas._edition.pressed.emit()
	assert(atlas._art.texture == atlas.ART and atlas._scroll.visible)
	atlas._edition.pressed.emit()
	assert(atlas._district_title.text == "North Borough" and atlas._location.text == "Near Blackthorn Security Company")
	await _capture("tingen_city_map")
	atlas._close.pressed.emit()
	assert(not paused)
