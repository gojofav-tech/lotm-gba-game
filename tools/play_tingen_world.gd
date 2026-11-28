extends SceneTree
## Uses the real player for boundary walks. The full-city flood uses its static-world footprint.
var failures := 0
var crossed := 0
var city
var changer
var player: CharacterBody2D
var _player_id: int
var stream_peak: int

func _initialize() -> void:
	call_deferred("_play")

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("CHECK FAILED: ",message)

func _play() -> void:
	changer = root.get_node("SceneChanger")
	if not changer.continuous_city:
		await _check_single_street_mode()
		return
	change_scene_to_file("res://scenes/maps/moretti_ground_floor.tscn")
	await scene_changed
	await physics_frame
	var front: Dictionary = current_scene.layout.exits.filter(func(e): return changer.is_city_street(e.get("target_scene","")))[0]
	var threshold: Array = front.rect
	current_scene.player.position = Vector2(threshold[0]+threshold[2]*0.5,threshold[1]+threshold[3]*0.5)
	Input.action_press("move_up")
	for i in 150:
		await physics_frame
		if current_scene != null and current_scene.has_method("survey_position"):
			break
	Input.action_release("move_up")
	while changer.transitioning:
		await process_frame
	city = current_scene
	if not city.has_method("survey_position"):
		_check(false,"Ground-floor front door enters city")
		quit(1)
		return
	await physics_frame
	player = city.player
	_player_id = player.get_instance_id()
	_check(city.active_id=="iron_cross_street","Apartment opens onto Iron Cross")
	_check(city.parcels.size()==16,"Sixteen story locations catalogued")
	if OS.get_cmdline_user_args().has("--capture"):
		await _check_survey()
		root.get_node("Music").stop()
		await create_timer(0.1).timeout
		quit(1 if failures else 0)
		return
	await _check_streaming()
	var plan: Dictionary = city.PLAN.data
	for id in plan.blocks:
		var spec: Dictionary = plan.blocks[id]
		if not spec.has("road"):
			continue
		var base := _origin(id)
		for edge in [0,480]:
			var sign_x := 1 if edge == 480 else -1
			var seam := base+Vector2(edge,spec.road)
			var start := seam-Vector2(sign_x*12,0)
			var finish := seam+Vector2(sign_x*12,0)
			await _place(start)
			await _walk(finish,id+" outer edge "+str(edge))
			await _walk(start,id+" return "+str(edge))
	for row in 3:
		var x := float(plan.pitch[0])*3-18
		var a := Vector2(x,plan.row_line+row*plan.pitch[1])
		await _place(a)
		await _walk(a+Vector2(0,plan.pitch[1]),"north/south avenue "+str(row))
	var passage := _origin(plan.passage.block)
	for link in plan.passage.links:
		var street := _origin(link.street)
		var start: Vector2 = street+Vector2(link.x,link.y+7)
		var goal: Vector2 = passage+Vector2(120,link.end_y)
		var bend_y := goal.y+float(link.bend)
		await _place(start)
		await _walk(Vector2(start.x,bend_y),link.street+" uphill")
		await _walk(Vector2(goal.x,bend_y),link.street+" passage turn")
		await _walk(goal+Vector2(0,9 if link.end_y==0 else -9),link.street+" passage entry")
	await _check_survey()
	stream_peak = city.peak_resident
	_check(stream_peak < city.parcels.size()/2,"Bounded resident streets across all routes")
	print("STREAMING: ",city.parcels.size()," story streets; peak ",stream_peak," mounted during walks and atlas checks")
	# Diagnostic only: sample static collision for every plot together to prove network reachability.
	city.set_physics_process(false)
	for block in plan.blocks:
		if not city.chunks.has(block):
			city._mount_block(block,plan.blocks[block],load("res://scenes/maps/"+block+".tscn"))
	await physics_frame
	await physics_frame
	_check_reachability()
	city.set_physics_process(true)
	await _check_indoor_return()
	await _settle_return()
	print("CITY REVIEW: ",crossed," walking legs; ",failures," failed checks")
	root.get_node("Music").stop()
	await create_timer(0.1).timeout
	quit(1 if failures else 0)

func _check_single_street_mode() -> void:
	var iron := "res://scenes/maps/iron_cross_street.tscn"
	var circus := "res://scenes/maps/circus_square.tscn"
	change_scene_to_file(changer.CITY_SCENE)
	for tick in 60:
		await physics_frame
		if current_scene != null and current_scene.scene_file_path == iron:
			break
	if current_scene == null or current_scene.scene_file_path != iron:
		_check(false, "Opening the former world scene lands on Iron Cross")
		quit(1)
		return
	var old_street: WeakRef = weakref(current_scene)
	var old_art: WeakRef = weakref(current_scene.get_node("RoomArt").texture)
	current_scene.player.position = Vector2(26, 125)
	for tick in 20:
		await physics_frame
	_check(not ResourceLoader.has_cached(circus), "Approaching the boundary leaves Circus Square unloaded")
	Input.action_press("move_left")
	for tick in 140:
		await physics_frame
	Input.action_release("move_left")
	await physics_frame
	await physics_frame
	_check(current_scene.scene_file_path == circus, "Holding through the fade triggers a single crossing")
	_check(old_street.get_ref() == null and old_art.get_ref() == null, "Previous street and its background released")
	_check(not ResourceLoader.has_cached(iron), "Return destination waits for its trigger")
	Input.action_press("move_right")
	for tick in 100:
		await physics_frame
	Input.action_release("move_right")
	_check(current_scene.scene_file_path == iron, "Reverse trigger returns to Iron Cross")
	print("SINGLE-STREET REVIEW: ", failures, " failed checks")
	root.get_node("Music").stop()
	await create_timer(0.1).timeout
	quit(1 if failures else 0)

func _settle_return() -> void:
	for frame in 1200:
		await physics_frame
		if current_scene.has_method("survey_position") and current_scene.pending.is_empty() and changer._abandoned_requests.is_empty():
			return

func _origin(id: String) -> Vector2:
	var at: Array = city.PLAN.data.blocks[id].origin
	return Vector2(at[0],at[1])

func _settle() -> void:
	for tick in 1800:
		if not city.pending.is_empty():
			OS.delay_msec(2) # Allow background disk reads real time during accelerated tests.
		await physics_frame
		if city.pending.is_empty() and not city.active_id.is_empty():
			return
	_check(false,"Unfinished requests "+str(city.pending.keys())+" at "+str(player.global_position))

func _check_streaming() -> void:
	await _settle()
	_check(city.chunks.size()<city.parcels.size(),"Spawn leaves distant boroughs unloaded")
	_check(not city.chunks.has("tussock_docks"),"South docks absent outside the apartment")
	var street_ref: WeakRef = weakref(city.chunks.iron_cross_street)
	var worker = city.chunks.iron_cross_street.get_node("TeaVendor")
	var old_vendor_point: Vector2 = worker.position
	# Unload during a pedestrian's pause with an unfinished sidestep.
	var pedestrian = city.chunks.iron_cross_street.get_node("WorkerOne")
	var remaining_path := PackedVector2Array([pedestrian.position + Vector2(0, 4), pedestrian.position + Vector2(8, 4)])
	pedestrian.detour = remaining_path.duplicate()
	pedestrian._stop_remaining = 45.0
	var art_ref: WeakRef = weakref(city.chunks.iron_cross_street.get_node("RoomArt").texture)
	Input.action_press("btn_x")
	var left := _origin("iron_cross_street")
	var right := _origin("municipal_square")
	await _place(left+Vector2(440,125))
	_check(city.chunks.has("municipal_square"),"Civic street ready ahead of the crossing")
	await _walk(right+Vector2(40,220),"Iron Cross to Municipal Square")
	await _walk(right+Vector2(40,231),"pass below the plaza lamp")
	await _walk(right+Vector2(250,231),"cross the southern plaza pavement")
	await _settle()
	_check(not city.chunks.has("iron_cross_street") and street_ref.get_ref()==null,"Left-behind street nodes freed")
	_check(art_ref.get_ref()==null,"Left-behind Iron Cross artwork released")
	await _walk(right+Vector2(40,231),"return along the plaza pavement")
	await _walk(right+Vector2(40,220),"turn back towards the street")
	await _walk(left+Vector2(452,125),"reverse direction into Iron Cross")
	Input.action_release("btn_x")
	await _settle()
	_check(city.chunks.has("iron_cross_street"),"Return reloads Iron Cross")
	_check(city.chunks.iron_cross_street.get_node("TeaVendor").position.is_equal_approx(old_vendor_point),"Resident returns to the saved position")
	var returning = city.chunks.iron_cross_street.get_node("WorkerOne")
	_check(returning.detour == remaining_path and returning._stop_remaining > 0.0,
		"Returning pedestrian retains the pause and remaining sidestep")

func _place(at: Vector2) -> void:
	player.set_physics_process(false)
	player.global_position = at
	city._stream()
	await _settle()
	await physics_frame
	player.global_position = at
	player.set_physics_process(true)

func _walk(goal: Vector2, context: String) -> void:
	var offset := goal-player.global_position
	var axis := Vector2.RIGHT if absf(offset.x)>absf(offset.y) else Vector2.DOWN
	var direction := signf(offset.dot(axis))
	var action := ("move_right" if direction>0 else "move_left") if axis==Vector2.RIGHT else ("move_down" if direction>0 else "move_up")
	Input.action_press(action)
	var previous := player.global_position
	for i in ceili(offset.length())+60:
		if not city.pending.is_empty():
			OS.delay_msec(2)
		await physics_frame
		_check(player.global_position.distance_to(previous)<1.6 and current_scene==city and player.get_instance_id()==_player_id and not changer.transitioning,context+" continuity")
		previous = player.global_position
		if (goal-previous).dot(axis)*direction<=0.4:
			break
	Input.action_release(action)
	var ok := player.global_position.distance_to(goal)<2.1
	_check(ok,context+" reached "+str(player.global_position)+" expected "+str(goal))
	if ok:
		crossed+=1

func _check_survey() -> void:
	var atlas = root.get_node("TingenMap")
	var district_count := {}
	for district in atlas._districts:
		for pin in district.landmarks:
			var origin := _origin(pin.anchor.block)
			var at := origin+Vector2(pin.anchor.point[0],pin.anchor.point[1])
			# Pins use entrance coordinates. This check is independent of approach collision.
			await _place(at)
			var expected := Vector2(pin.point[0],pin.point[1])
			_check(city.survey_position().distance_to(expected)<0.004,"Map registration: "+pin.name)
			district_count[district.name] = true
	_check(district_count.size()==5,"Five mapped boroughs")
	var base := _origin("dockside_underworld")
	await _place(base+Vector2(240,181))
	var before: Vector2 = city.survey_position()
	await _walk(base+Vector2(261,181),"dockside marker movement")
	_check(before.distance_to(city.survey_position())>0.001,"Marker follows walking")
	Input.action_press("btn_y")
	await process_frame
	await process_frame
	Input.action_release("btn_y")
	_check(atlas.visible and paused and atlas._player_mark.visible and atlas._district_title.text=="South Borough","Y opens survey at dockside")
	if OS.get_cmdline_user_args().has("--capture"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/tingen_connected_survey.png")
	atlas._hide_map()
	if OS.get_cmdline_user_args().has("--capture"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/tingen_streamed_docks.png")

func _check_reachability() -> void:
	var area := Rect2i(-80,-240,3264,1760)
	var step := 6
	var w := ceili(float(area.size.x)/step)
	var h := ceili(float(area.size.y)/step)
	var visited := PackedByteArray()
	visited.resize(w*h)
	var pending := PackedInt32Array()
	var start: Vector2 = city.chunks["iron_cross_street"].to_global(Vector2(104,100))
	var col := floori((start.x-area.position.x)/step)
	var row := floori((start.y-area.position.y)/step)
	pending.append(row*w+col)
	visited[row*w+col]=1
	var query := PhysicsShapeQueryParameters2D.new()
	var foot := player.get_node("CollisionShape2D") as CollisionShape2D
	query.shape = foot.shape
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	var space := player.get_world_2d().direct_space_state
	var idx := 0
	while idx<pending.size():
		var index := pending[idx]
		idx+=1
		for n in [index-1,index+1,index-w,index+w]:
			if n<0 or n>=visited.size() or visited[n]!=0:
				continue
			visited[n]=2
			@warning_ignore("integer_division")
			var point := Vector2(area.position)+Vector2(int(n)%w,int(n)/w)*step
			query.transform = Transform2D(0, point+foot.position)
			if not space.intersect_shape(query,1).is_empty():
				continue
			visited[n]=1
			pending.append(n)
	var atlas = root.get_node("TingenMap")
	for district in atlas._districts:
		for pin in district.landmarks:
			var origin := _origin(pin.anchor.block)
			var target := origin+Vector2(pin.anchor.point[0],pin.anchor.point[1])
			var reached := false
			for dy in range(-3,4):
				for dx in range(-3,4):
					var cell := Vector2i(((target-Vector2(area.position))/step).round())+Vector2i(dx,dy)
					if visited[cell.y*w+cell.x]==1 and (Vector2(area.position)+Vector2(cell)*step).distance_to(target)<20:
						reached = true
			_check(reached,"Unbroken walking route to "+pin.name)
	print("Flooded ",pending.size()," street samples from the Moretti front door")

func _check_indoor_return() -> void:
	await _place(_origin("zouteland_street")+Vector2(244,130))
	var chunk = city.chunks["zouteland_street"]
	var door: Dictionary = chunk.layout.objects.filter(func(o): return o.id=="blackthorn")[0]
	await _place(chunk.to_global(Vector2(door.point[0],door.point[1]+4)))
	await process_frame
	Input.action_press("btn_a")
	await process_frame
	await process_frame
	Input.action_release("btn_a")
	for i in 100:
		await physics_frame
		if not changer.transitioning and current_scene!=city:
			break
	if current_scene==city:
		_check(false,"Enter Blackthorn from the connected street")
		return
	_check(current_scene.name==&"BlackthornOffice","Enter Blackthorn reception")
	var exit_data: Dictionary = current_scene.layout.exits.filter(func(e): return changer.is_city_street(e.get("target_scene","")))[0]
	var r: Array = exit_data.rect
	current_scene.player.position = Vector2(r[0]+r[2]*0.5,r[1]+r[3]*0.5)
	var facing := Vector2(exit_data.exit_direction,0).rotated(deg_to_rad(exit_data.get("arrow_rotation",0)))
	var key := ("move_up" if facing.y<0 else "move_down") if absf(facing.y)>0.5 else ("move_left" if facing.x<0 else "move_right")
	Input.action_press(key)
	for i in 120:
		await physics_frame
		if current_scene!=null and current_scene.has_method("survey_position"):
			break
	Input.action_release(key)
	while changer.transitioning:
		await process_frame
	_check(current_scene.has_method("survey_position") and current_scene.active_id=="zouteland_street","Indoor return to the correct world block")
