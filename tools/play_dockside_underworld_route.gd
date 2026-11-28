extends "res://tools/play_municipal_square_route.gd"

func _play() -> void:
	_changer = root.get_node("SceneChanger")
	change_scene_to_file("res://scenes/maps/tussock_docks.tscn")
	await scene_changed
	await physics_frame
	await _walk(&"move_right", 471)
	_check_arrival(&"DocksideUnderworld", Vector2(30, 181))
	var player: CharacterBody2D = current_scene.get_node("Player")

	await _walk(&"move_right", 86)
	await _walk(&"move_up", 171)
	await _landmark("evil_dragon_bar")
	var atmosphere := current_scene.get_node("StreetAtmosphere")
	var red: PointLight2D = atmosphere._flickering_lamp
	var intensity := red.energy
	await create_timer(0.25).timeout
	assert(red.color.r > red.color.g * 3.0 and red.energy != intensity, "Evil Dragon's lantern flickers red")
	await _capture("dockside_evil_dragon")

	await _walk(&"move_down", 181)
	await _walk(&"move_right", 163)
	await _walk(&"move_up", 111)
	await _landmark("back_lane_gate")
	assert(player.test_move(player.global_transform, Vector2(0, -16)), "The gate closes the back lane")
	await _walk(&"move_down", 181)
	await _walk(&"move_right", 220)
	await _walk(&"move_up", 170)
	await _landmark("dockside_notice_board")
	await _press_interact()
	var dialogue := root.get_node("Dialogue")
	assert(dialogue.active and dialogue._lines.size() == 2, "Both notices can be read")
	assert("boxing" in dialogue._lines[0].text and "bounty" in dialogue._lines[1].text)
	await _tap(&"city_map")
	assert(not root.get_node("TingenMap").visible, "The map waits until the notice is closed")
	dialogue._ignore_until = 0
	for _press in range(4):
		await _press_interact()
	assert(not dialogue.active)

	await _walk(&"move_down", 181)
	await _walk(&"move_right", 285)
	await _walk(&"move_up", 170)
	await _landmark("bravehearts_bar")
	await _capture("dockside_bravehearts")
	await _walk(&"move_down", 181)
	await _walk(&"move_right", 449)
	await _walk(&"move_up", 170)
	await _landmark("kaspars_range_door")
	assert(player.test_move(player.global_transform, Vector2(0, -22)), "Kaspars' service door is closed")

	await _check_map(player)
	await _walk(&"move_down", 181)
	await _walk(&"move_left", 10)
	_check_arrival(&"TussockDocks", Vector2(447, 125))
	print("DOCKSIDE AND TINGEN MAP PASSED: routes, alley gate, red light, notices, five boroughs and input")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()

func _check_map(player: CharacterBody2D) -> void:
	var atlas := root.get_node("TingenMap")
	var before := player.position
	await _tap(&"city_map")
	assert(atlas.visible and paused and not root.get_node("TouchControls").visible, "M opens a modal city map")
	assert(atlas._district_title.text == "South Borough", "The map selects the current borough")
	assert(atlas._location.text == "Near Kaspars Kalinin’s side door", "The map identifies the nearby landmark")
	assert(atlas._districts.size() == 5)
	for index in atlas._districts.size():
		atlas._district_buttons[index].pressed.emit()
		assert(atlas._selected == index and atlas._ledger.get_child_count() == atlas._districts[index].landmarks.size())

	await _capture("tingen_city_map")
	await process_frame
	Input.action_press("move_right")
	for _step in 5:
		await physics_frame
	Input.action_release("move_right")
	assert(player.position == before and atlas._district_title.text == "West Borough", "Movement browses the map while Klein stays put")
	await _tap(&"ui_cancel")
	assert(not atlas.visible and not paused and root.get_node("TouchControls").visible)
	await _tap(&"btn_l1")
	assert(atlas.visible and paused, "Touch L1 opens the same map")
	atlas._close.pressed.emit()
	assert(not atlas.visible and not paused, "The Close button returns to the game")
	await _tap(&"btn_y")
	assert(atlas.visible and paused, "Y also opens the city map")
	var marker: TextureButton = atlas._pins[4][0]
	assert(marker.texture_normal is AtlasTexture, "The dock landmark uses an illustrated icon")
	marker.pressed.emit()
	assert(atlas._pin_label.text == "Tussock River Docks", "Selecting its icon names the landmark")
	await _tap(&"btn_y")
	assert(not atlas.visible and not paused, "Y dismisses the map and resumes the game")

func _tap(action: StringName) -> void:
	await process_frame
	Input.action_press(action)
	await process_frame
	await process_frame
	Input.action_release(action)
	await process_frame
