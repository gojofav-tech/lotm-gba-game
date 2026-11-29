extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _press(action: StringName) -> void:
	Input.action_press(action)
	await process_frame
	await process_frame
	Input.action_release(action)
	await process_frame

func _check() -> void:
	change_scene_to_file("res://scenes/maps/daffodil_street.tscn")
	await scene_changed
	var preview := root.get_node("PixelReview")
	var art: Texture2D = current_scene.get_node("RoomArt").texture
	var person: Texture2D = current_scene.get_node("DaffodilResident").sprite.texture
	var clean_map := art.get_image().get_data()
	var clean_person := person.get_image().get_data()
	await _press(&"compare_art")
	var backup := load("res://assets/art_originals/sprites/daffodil_resident.png") as Texture2D
	if not preview.originals or person.get_image().get_data() != backup.get_image().get_data() or art.get_image().get_data() == clean_map:
		printerr("Original comparison: mode=",preview.originals," map_changed=",art.get_image().get_data()!=clean_map," npc_matches=",person.get_image().get_data()==backup.get_image().get_data()," paths=",preview.swapped.keys()," source=",person.resource_path," load=",person.load_path)
		quit(1)
		return
	await _press(&"btn_r2")
	if preview.originals or art.get_image().get_data() != clean_map or person.get_image().get_data() != clean_person:
		printerr("Cleaned texture restoration failed")
		quit(1)
		return
	print("PIXEL REVIEW PASSED: map and resident bytes switch and restore via V and R2")
	quit()
