extends SceneTree

var _changer: Node

func _initialize() -> void:
	call_deferred("_play")

func _play() -> void:
	_changer = root.get_node("SceneChanger")
	change_scene_to_file("res://scenes/maps/iron_cross_street.tscn")
	await scene_changed
	await physics_frame
	await _walk(&"move_down", 116)
	await _walk(&"move_right", 428)
	await _use("carriage_stop", &"RedMoonlightStreet")
	assert(current_scene.player.position == Vector2(45,191), "Carriage arrival clears sign and walls")

	await _walk(&"move_right", 183)
	assert(root.get_node("PlayerState").cameos.get("plaza_mime") == "seen", "Can encounter the mime in the plaza")
	await _walk(&"move_right", 274)
	assert(current_scene.has_node("SilentMime"), "Mime stays while visible even after Klein moves away")
	await _walk(&"move_left", 254)
	await _walk(&"move_up", 124)
	await _walk(&"move_left", 241)
	await _landmark("saint_selena")
	await _capture("red_moonlight_street")
	await _walk(&"move_right", 254)
	await _walk(&"move_down", 174)
	await _walk(&"move_right", 400)
	assert(not current_scene.has_node("SilentMime"), "Mime leaves once entirely off-camera")
	await _walk(&"move_right", 474)
	assert(current_scene.name == &"ZoutelandStreet", "Public plaza route reaches Zouteland")

	await _walk(&"move_right", 244)
	await _walk(&"move_up", 125)
	await _landmark("blackthorn")
	await _capture("zouteland_street")
	await _walk(&"move_down", 157)
	await _walk(&"move_right", 474)
	assert(current_scene.name == &"HowesStreet", "East route reaches Howes")

	await _walk(&"move_right", 167)
	await _walk(&"move_up", 125)
	await _landmark("divination_club")
	await _capture("howes_street")
	await _walk(&"move_down", 155)
	await _walk(&"move_right", 310)
	await _walk(&"move_up", 141)
	await _landmark("welch_residence")
	await _capture("howes_cordon")
	await _walk(&"move_down", 155)
	await _walk(&"move_left", 5)
	assert(current_scene.name == &"ZoutelandStreet", "West route returns to Zouteland")

	await _walk(&"move_left", 333)
	await _walk(&"move_up", 117)
	assert(current_scene.name == &"ZoutelandStreet", "Walking to the mouth stays on Zouteland")
	await _capture("zouteland_alley_entry")
	await _walk(&"move_up", 87)
	assert(current_scene.name == &"CathedralBackPassage", "Walking into the gap reaches the passage")
	await _walk(&"move_up", 146)
	await _landmark("evernight_carving")
	await _capture("cathedral_back_passage")
	await _walk(&"move_up", 21)
	assert(current_scene.name == &"RedMoonlightStreet", "The north arch opens into the cathedral courtyard")
	assert(not current_scene.has_node("SilentMime"), "The mime stays gone after returning")
	await _capture("red_moonlight_arch")
	await _walk(&"move_up", 94)
	assert(current_scene.name == &"CathedralBackPassage", "The courtyard arch works in reverse")
	await _walk(&"move_down", 249)
	assert(current_scene.name == &"ZoutelandStreet", "The passage returns to the Blackthorn-Wilkell gap")
	await _walk(&"move_up", 87)
	await _walk(&"move_up", 21)
	await _walk(&"move_down", 191)
	await _walk(&"move_left", 42)
	await _use("carriage_return", &"IronCrossStreet")
	assert(current_scene.player.position == Vector2(444,116), "Return carriage clears the Iron Cross stop")
	print("NORTH BOROUGH PASSED: carriage, three streets, two-way cathedral passage, off-camera mime")
	root.get_node("Music").stop()
	await create_timer(0.2).timeout
	quit()

func _landmark(id: String) -> void:
	await process_frame
	assert(current_scene.nearest.get("id") == id, "Can approach " + id)
	assert(not current_scene.nearest.get("lines", []).is_empty(), "Landmark has inspectable text")

func _capture(id: String) -> void:
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/" + id + "_preview.png")

func _use(id: String, destination: StringName) -> void:
	await process_frame
	assert(current_scene.nearest.get("id") == id, "Can reach interaction " + id)
	Input.action_press("btn_a")
	await process_frame
	await process_frame
	Input.action_release("btn_a")
	while _changer.transitioning:
		await process_frame
	assert(current_scene.name == destination, "A travels from " + id)

func _walk(action: StringName, goal: float) -> void:
	var scene := current_scene
	var player: CharacterBody2D = scene.get_node("Player")
	var horizontal := action == &"move_left" or action == &"move_right"
	var sign_of_motion := -1.0 if action == &"move_left" or action == &"move_up" else 1.0
	Input.action_press(action)
	for tick in range(570):
		await physics_frame
		if _changer.transitioning:
			break
		var coordinate := player.position.x if horizontal else player.position.y
		if (coordinate - goal) * sign_of_motion >= -0.05:
			break
	Input.action_release(action)
	if _changer.transitioning:
		while _changer.transitioning:
			await process_frame
	else:
		var coordinate := player.position.x if horizontal else player.position.y
		assert(absf(coordinate - goal) < 1.1, "Blocked on %s at %s toward %s" % [scene.name, player.position, goal])
	await physics_frame
