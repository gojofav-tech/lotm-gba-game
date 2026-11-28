extends "res://tools/play_municipal_square_route.gd"

func _play() -> void:
	_changer = root.get_node("SceneChanger")
	change_scene_to_file("res://scenes/maps/east_riverfront.tscn")
	await scene_changed
	await physics_frame
	await _walk(&"move_right", 374)
	await _walk(&"move_down", 223)
	_check_arrival(&"TussockDocks", Vector2(105, 119))

	var player: CharacterBody2D = current_scene.get_node("Player")
	assert(player.test_move(player.global_transform, Vector2(0, 34)), "The stone wharf stops Klein away from pier openings")
	await _check_lantern("CraneLantern")
	await _check_lantern("LoadingBayLantern")
	await _walk(&"move_right", 151)
	await _landmark("dock_crane")
	await _walk(&"move_right", 231)
	await _landmark("cargo_warehouse")
	assert(player.test_move(player.global_transform, Vector2(0, -25)), "The cargo warehouse facade is solid")
	await _capture("tussock_docks")

	await _walk(&"move_left", 168)
	await _walk(&"move_down", 182)
	await _landmark("steamship")
	await _check_pier(player)
	await _capture("tussock_docks_steamship")
	await _walk(&"move_up", 125)
	await _walk(&"move_right", 329)
	await _walk(&"move_down", 184)
	await _landmark("cargo_barges")
	await _check_pier(player)
	await _capture("tussock_docks_barges")

	await _walk(&"move_up", 121)
	await _walk(&"move_left", 320)
	await _walk(&"move_up", 80)
	await _landmark("river_lookout")
	assert(player.test_move(player.global_transform, Vector2(0, -17)), "The overlook stops at the water")
	await _walk(&"move_down", 119)
	await _walk(&"move_left", 105)
	await _walk(&"move_up", 67)
	_check_arrival(&"EastRiverfront", Vector2(374, 202))
	await _walk(&"move_up", 178)

	print("TUSSOCK DOCKS PASSED: two-way riverfront route, wharf, both piers, five inspections and swinging lights")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()

func _check_pier(player: CharacterBody2D) -> void:
	await process_frame
	for motion in [Vector2(-40, 0), Vector2(40, 0), Vector2(0, 42)]:
		assert(player.test_move(player.global_transform, motion), "The pier edges and tip keep Klein above the water")

func _check_lantern(node_name: String) -> void:
	var pendant := current_scene.get_node(node_name + "/Pendant") as Sprite2D
	var pool := current_scene.get_node(node_name + "/Pool") as PointLight2D
	var original := pendant.rotation
	var light_x := pool.position.x
	await create_timer(0.28).timeout
	assert(not is_equal_approx(pendant.rotation, original), "The dock lantern swings")
	assert(not is_equal_approx(pool.position.x, light_x), "The light pool follows the swinging lantern")
