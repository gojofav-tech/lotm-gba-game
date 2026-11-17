extends Node2D

const GAME_WIDTH := 240.0

func _ready() -> void:
	_build_boundary()
	var player := get_node_or_null("Player")
	if player == null:
		return
	_place_player(player)
	_apply_camera_limits(player)

func _place_player(player: Node2D) -> void:
	if SceneChanger.next_spawn == &"":
		return
	var spawn := get_node_or_null(String(SceneChanger.next_spawn))
	if spawn:
		player.global_position = spawn.global_position
	SceneChanger.next_spawn = &""

func _apply_camera_limits(player: Node) -> void:
	var ground := get_node_or_null("Ground") as TileMapLayer
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if ground == null or camera == null or ground.tile_set == null:
		return
	var side := maxf((get_viewport().get_visible_rect().size.x - GAME_WIDTH) / 2.0, 0.0)
	var tile := ground.tile_set.tile_size
	var rect := ground.get_used_rect()
	camera.limit_left = int(rect.position.x * tile.x - side)
	camera.limit_right = int(rect.end.x * tile.x + side)
	camera.limit_top = rect.position.y * tile.y
	camera.limit_bottom = rect.end.y * tile.y

func _build_boundary() -> void:
	var ground := get_node_or_null("Ground") as TileMapLayer
	if ground == null or ground.tile_set == null:
		return
	var used := ground.get_used_rect()
	var tile := ground.tile_set.tile_size
	var origin := Vector2(used.position * tile)
	var size := Vector2(used.size * tile)
	var t := 16.0
	var walls := [
		Rect2(origin.x - t, origin.y - t, size.x + 2.0 * t, t),
		Rect2(origin.x - t, origin.y + size.y, size.x + 2.0 * t, t),
		Rect2(origin.x - t, origin.y, t, size.y),
		Rect2(origin.x + size.x, origin.y, t, size.y),
	]
	var body := StaticBody2D.new()
	body.name = "MapBoundary"
	add_child(body)
	for wall in walls:
		var shape := CollisionShape2D.new()
		var rect_shape := RectangleShape2D.new()
		rect_shape.size = wall.size
		shape.shape = rect_shape
		shape.position = wall.position + wall.size / 2.0
		body.add_child(shape)
