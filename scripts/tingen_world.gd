extends Node2D
## One outdoor coordinate system. Approach triggers stream streets around the shared player.
const PLAN := preload("res://data/maps/tingen_world.json")
const Survey := preload("res://scripts/tingen_survey.gd")
const REARS := preload("res://assets/maps/tingen_terrace_rears.png")
const ROAD := preload("res://assets/maps/tingen_road_setts.png")
const PAVING := preload("res://assets/maps/tingen_service_paving.png")
const HALF_LANE := 15.0
@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Player/Camera2D
var chunks := {}
var parcels := {}
var roads: Array[Rect2] = []
var active_id := ""
var nearest: Dictionary = {}
var _inside := false

var pending := {}
var barriers := {}
var actor_memory := {}
var failed_blocks := {}
var peak_resident := 0
var _trace := OS.get_cmdline_user_args().has("--trace-streets")
signal block_loaded(id: String)
signal block_unloaded(id: String)

func _catalogue() -> void:
	for id in PLAN.data.blocks:
		var spec: Dictionary = PLAN.data.blocks[id]
		var b: Array = spec.get("bounds",[0,0,480,240])
		var rect := Rect2(Vector2(spec.origin[0]+b[0],spec.origin[1]+b[1]),Vector2(b[2],b[3]))
		parcels[id] = rect
		# Prevent entering bare ground on a cold disk while a requested block is pending.
		var barrier := StaticBody2D.new()
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		collision.shape = shape
		barrier.position = rect.get_center()
		barrier.add_child(collision)
		add_child(barrier)
		barriers[id] = collision

func _stream() -> void:
	var point := player.global_position
	var distances: Dictionary = PLAN.data.streaming
	for id in parcels:
		var rect: Rect2 = parcels[id]
		if chunks.has(id):
			if not rect.grow(distances.release).has_point(point):
				_retire(id)
		elif not pending.has(id) and not failed_blocks.has(id) and rect.grow(distances.approach).has_point(point):
			_request_block(id)
	var mounted_this_frame := false
	for id in pending.keys():
		var wanted: bool = parcels[id].grow(distances.release).has_point(point)
		if wanted and mounted_this_frame:
			continue
		_finish_request(id,wanted)
		mounted_this_frame = mounted_this_frame or chunks.has(id)

func _request_block(id: String) -> void:
	var room := load("res://data/maps/"+id+".json") as JSON
	var paths := PackedStringArray(["res://scenes/maps/"+id+".tscn"])
	# Actor sheets are selected by layout data, outside the scene dependency list.
	for actor in room.data.get("ambient_actors", []):
		for path in [actor.texture, actor.get("vertical",{}).get("texture","")]:
			if not str(path).is_empty() and not paths.has(path):
				paths.append(path)
	var accepted := PackedStringArray()
	for path in paths:
		if ResourceLoader.load_threaded_request(path) == OK:
			accepted.append(path)
		else:
			failed_blocks[id] = true
			push_error("Cannot request street resource: "+path)
	pending[id] = accepted

func _finish_request(id: String, wanted: bool) -> void:
	var paths: PackedStringArray = pending[id]
	for path in paths:
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
	# Collect all completed requests, even when the player turned back.
	var resources: Array[Resource] = []
	for path in paths:
		var resource := ResourceLoader.load_threaded_get(path)
		if resource == null:
			failed_blocks[id] = true
			push_error("Cannot load street resource: "+path)
		resources.append(resource)
	pending.erase(id)
	if wanted and not failed_blocks.has(id):
		_mount_block(id,PLAN.data.blocks[id],resources[0] as PackedScene)

func _exit_tree() -> void:
	if is_instance_valid(SceneChanger) and not pending.is_empty():
		SceneChanger.release_street_requests(pending.values())

func _retire(id: String) -> void:
	var street = chunks[id]
	var remembered := {}
	for entry in street.layout.get("ambient_actors", []):
		var actor = street.get_node_or_null(NodePath(entry.id))
		if actor != null:
			remembered[entry.id] = actor.patrol_state()
	actor_memory[id] = remembered
	barriers[id].disabled = false
	chunks.erase(id)
	remove_child(street)
	street.queue_free()
	block_unloaded.emit(id)
	if _trace:
		print("Street unloaded ",id," | resident ",chunks.keys())

func _restore_actors(street: Node2D,id: String) -> void:
	for actor_id in actor_memory.get(id,{}):
		var actor = street.get_node_or_null(NodePath(actor_id))
		if actor != null:
			actor.resume_patrol(actor_memory[id][actor_id])

func survey_position() -> Vector2:
	return Survey.position_on_map(player.global_position)

func _ready() -> void:
	var plan: Dictionary = PLAN.data
	var entry := SceneChanger.next_street
	if not SceneChanger.continuous_city:
		# F6 on the old world scene follows the same single-street setting as F5.
		set_physics_process(false)
		if not plan.blocks.has(entry):
			entry = plan.default_street
		SceneChanger.next_street = ""
		get_tree().change_scene_to_file.call_deferred("res://scenes/maps/" + entry + ".tscn")
		return
	var spawn := String(SceneChanger.next_spawn)
	SceneChanger.next_street = ""
	SceneChanger.next_spawn = &""
	_catalogue()
	_build_courtyards(plan)
	_build_road_network(plan)
	_enclose_city()
	if not parcels.has(entry):
		entry = plan.default_street
	_mount_block(entry,plan.blocks[entry],load("res://scenes/maps/"+entry+".tscn"))
	var first = chunks[entry]
	var point: Array = first.layout.get("spawns", {}).get(spawn, first.layout.spawn)
	player.global_position = first.to_global(Vector2(point[0], point[1]))
	camera.make_current()
	camera.reset_smoothing()
	_stream()
	_track_player()

func _build_courtyards(plan: Dictionary) -> void:
	var limits: Rect2 = parcels.values()[0]
	for rect in parcels.values():
		limits = limits.merge(rect)
	_surface(limits.grow(180),PAVING,-6,Color(0.53,0.56,0.60))
	for id in plan.blocks:
		var block: Dictionary = plan.blocks[id]
		if not block.has("cell"):
			continue
		var rect: Rect2 = parcels[id]
		var roof := Rect2(rect.position-Vector2(0,64),Vector2(rect.size.x,52))
		_surface(roof,REARS,-4,Color(0.80,0.82,0.86))

func _mount_block(id: String, spec: Dictionary, packed: PackedScene) -> void:
	var chunk = packed.instantiate()
	chunk.get_node("Player").free()
	chunk.get_node("RoomCamera").enabled = false
	chunk.name = id
	chunk.shared_player = player
	chunk.position = Vector2(spec.origin[0], spec.origin[1])
	var b: Array = spec.get("bounds", [0, 0, 480, 240])
	var local_rect := Rect2(b[0], b[1], b[2], b[3])
	if spec.has("road"):
		for x in [-3, 462]:
			chunk.street_openings.append(Rect2(x, spec.road - HALF_LANE, 21, HALF_LANE * 2))
	for branch in spec.get("branches", []):
		var side_y := local_rect.position.y if branch[2] == "north" else local_rect.end.y
		var start_y := minf(side_y, branch[1]) - 2
		chunk.street_openings.append(Rect2(branch[0]-9, start_y, 18, absf(side_y-branch[1])+4))
	if not spec.has("road"):
		chunk.street_openings.append(Rect2(111,-2,18,14))
		chunk.street_openings.append(Rect2(108,244,24,15))
	add_child(chunk)
	chunk.set_process(false)
	chunk.set_physics_process(false)
	chunks[id] = chunk
	_restore_actors(chunk,id)
	barriers[id].disabled = true
	peak_resident = maxi(peak_resident,chunks.size())
	block_loaded.emit(id)
	if _trace:
		print("Street loaded ",id," | resident ",chunks.keys())
	_fence_rect(chunk, local_rect, chunk.street_openings)

func _build_road_network(plan: Dictionary) -> void:
	var rows := {}
	for id in plan.blocks:
		var spec: Dictionary = plan.blocks[id]
		if not spec.has("cell"):
			continue
		var row := int(spec.cell[1])
		if not rows.has(row):
			rows[row] = []
		rows[row].append(int(spec.cell[0]))
	var pitch := Vector2(plan.pitch[0], plan.pitch[1])
	var line := float(plan.row_line)
	var gap := (pitch.x - 480.0) * 0.5
	for row in rows:
		var low := int(rows[row].min())
		var high := int(rows[row].max())
		var road_y := line + int(row)*pitch.y
		for junction in range(low, high+2):
			var center := Vector2(junction*pitch.x-gap,road_y)
			_road(center-Vector2(gap+2,0), center+Vector2(gap+2,0), HALF_LANE)
			if rows.has(row+1) and junction >= rows[row+1].min() and junction <= rows[row+1].max()+1:
				_road(center,center+Vector2(0,pitch.y),gap-2)
	for id in plan.blocks:
		var spec: Dictionary = plan.blocks[id]
		for branch in spec.get("branches", []):
			if branch.size() > 3:
				continue
			var origin := Vector2(spec.origin[0],spec.origin[1])
			var north: bool = branch[2] == "north"
			var entrance := origin + Vector2(branch[0],branch[1])
			var edge := origin + Vector2(branch[0], 0 if north else 240)
			var turn := edge + Vector2(0, -15 if north else 15)
			var aisle_x := origin.x - gap if branch[0] < 240 else origin.x+480+gap
			_road(edge,turn,9)
			_road(turn, Vector2(aisle_x,turn.y),9)
			_road(Vector2(aisle_x,turn.y),Vector2(aisle_x,origin.y+spec.road),gap-2)
			_passage_surface(entrance,edge)
	var alley: Dictionary = plan.passage
	var back: Array = plan.blocks[alley.block].origin
	# Opposite ends of the old cathedral passage meet the two public streets.
	for link in alley.links:
		var street: Array = plan.blocks[link.street].origin
		var start := Vector2(street[0]+link.x,street[1]+link.y)
		var edge := Vector2(street[0]+link.x,street[1])
		var goal := Vector2(back[0]+120,back[1]+link.end_y)
		var turn_y := goal.y + float(link.bend)
		_passage_surface(start,edge)
		_road(edge,Vector2(edge.x,turn_y),9)
		_road(Vector2(edge.x,turn_y),Vector2(goal.x,turn_y),9)
		_road(Vector2(goal.x,turn_y),goal,9)

func _road(a: Vector2,b: Vector2,half_width: float) -> void:
	roads.append(Rect2(a.min(b)-Vector2.ONE*half_width, (a-b).abs()+Vector2.ONE*half_width*2))

func _surface(rect: Rect2, texture: Texture2D, depth: int, tint: Color) -> void:
	var ground := Polygon2D.new()
	ground.polygon = PackedVector2Array([rect.position, Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
	var uv := PackedVector2Array()
	for point in ground.polygon:
		uv.append((point-rect.position)*3.7 if texture == REARS else point*3.7)
	ground.uv = uv
	ground.texture = texture
	ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	ground.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ground.color = tint
	ground.z_index = depth
	add_child(ground)

func _passage_surface(start: Vector2,edge: Vector2) -> void:
	var rect := Rect2(start.min(edge)-Vector2(8,0),(start-edge).abs()+Vector2(16,0))
	_surface(rect,PAVING,1,Color(0.66,0.66,0.68))

func _enclose_city() -> void:
	var domain: Array[Rect2] = roads.duplicate()
	for parcel in parcels.values():
		domain.append(parcel)
	for rect in roads:
		_surface(rect.grow(2),PAVING,-2,Color(0.75,0.76,0.77))
	for rect in roads:
		_surface(rect,ROAD,-1,Color.WHITE)
	var body := StaticBody2D.new()
	body.name = "StreetBoundaries"
	add_child(body)
	var xs: Array[float] = []
	var ys: Array[float] = []
	for rect in domain:
		for x in [rect.position.x,rect.end.x]:
			if not xs.has(x):
				xs.append(x)
		for y in [rect.position.y,rect.end.y]:
			if not ys.has(y):
				ys.append(y)
	xs.sort()
	ys.sort()
	# Split at shared edges. Internal edges disappear, including T-junctions.
	var segments := PackedVector2Array()
	for i in xs.size()-1:
		for j in ys.size()-1:
			var cell := Rect2(Vector2(xs[i],ys[j]),Vector2(xs[i+1]-xs[i],ys[j+1]-ys[j]))
			if not _contains(domain,cell.get_center()):
				continue
			var corners := PackedVector2Array([cell.position,Vector2(cell.end.x,cell.position.y),cell.end,Vector2(cell.position.x,cell.end.y)])
			for k in 4:
				var a := corners[k]
				var b := corners[(k+1)%4]
				var outside := (a+b)*0.5 + (b-a).orthogonal().normalized()*0.1
				if not _contains(domain,outside):
					segments.append(a)
					segments.append(b)
	_add_segments(body,segments)

static func _contains(rectangles: Array[Rect2],point: Vector2) -> bool:
	for rect in rectangles:
		if rect.has_point(point):
			return true
	return false

func _fence_rect(chunk: Node2D, rect: Rect2, openings: Array[Rect2]) -> void:
	var corners := PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
	var segments := PackedVector2Array()
	for k in 4:
		var a := corners[k]
		var b := corners[(k+1)%4]
		var v := (b-a).normalized()
		var cuts: Array[float] = [0,a.distance_to(b)]
		for hole in openings:
			for corner in [hole.position, hole.end]:
				cuts.append(clampf((Vector2(corner)-a).dot(v),0,a.distance_to(b)))
		cuts.sort()
		for j in cuts.size()-1:
			if cuts[j+1]-cuts[j]<0.01 or _contains(openings,a+v*(cuts[j]+cuts[j+1])*0.5):
				continue
			segments.append(a+v*cuts[j])
			segments.append(a+v*cuts[j+1])
	var body := StaticBody2D.new()
	chunk.add_child(body)
	_add_segments(body,segments)

static func _add_segments(body: StaticBody2D,segments: PackedVector2Array) -> void:
	if segments.is_empty():
		return
	var shape := ConcavePolygonShape2D.new()
	shape.segments = segments
	var collider := CollisionShape2D.new()
	collider.shape = shape
	body.add_child(collider)

func _physics_process(_delta: float) -> void:
	_stream()
	_track_player()

func _track_player() -> void:
	var point := player.global_position
	var closest := ""
	var best := INF
	var inside := false
	for id in parcels:
		var rect: Rect2 = parcels[id]
		if rect.has_point(point):
			closest = id
			inside = true
			break
		var distance := point.distance_squared_to(point.clamp(rect.position,rect.end))
		if distance < best:
			best = distance
			closest = id
	if closest.is_empty():
		active_id = ""
		_inside = false
		nearest = {}
		return
	inside = inside and chunks.has(closest)
	if active_id != closest or inside != _inside:
		if chunks.has(active_id):
			var previous = chunks[active_id]
			previous.set_process(false)
			previous.set_physics_process(false)
			previous.get_node("ExitArrow").hide()
		active_id = closest
		_inside = inside
		if chunks.has(active_id):
			var active = chunks[active_id]
			active.set_process(inside)
			active.set_physics_process(inside)
	if not chunks.has(active_id):
		player.z_index = 2
		nearest = {}
		return
	var chunk = chunks[active_id]
	player.z_index = clampi(int(chunk.to_local(point).y),2,450)
	player.modulate = chunk.modulate
	nearest = chunk.nearest if inside else {}
