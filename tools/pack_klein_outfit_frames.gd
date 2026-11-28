extends SceneTree
## Pack generated atlases into the same 32×48 cells as Klein's original art.

const FRAME_SIZE := Vector2i(32, 48)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3:
		push_error("Pass the sleep sprint, formal sprint, and formal diagonal source atlases.")
		quit(1)
		return
	if OS.get_environment("LOTM_ATLAS_SET") == "walk":
		for job in [[args[0], "klein_sleep_walk_v2", 4, 3], [args[1], "klein_formal_walk_v2", 4, 3], [args[2], "street_animals_v2", 4, 2]]:
			var source := Image.load_from_file(job[0])
			if source == null or not _pack(source, job[1], job[2], job[3]):
				quit(1)
				return
		quit()
		return
	for job in [[args[0], "klein_sleep_run", 4, 5], [args[1], "klein_formal_run", 4, 5], [args[2], "klein_formal_diagonals", 3, 2]]:
		var source := Image.load_from_file(job[0])
		if source == null or not _pack(source, job[1], job[2], job[3]):
			quit(1)
			return
	var formal := (load("res://assets/sprites/klein_formal_sheet.png") as Texture2D).get_image()
	formal.resize(formal.get_width() * 2, formal.get_height() * 2, Image.INTERPOLATE_NEAREST)
	quit(formal.save_png("res://assets/sprites/klein_formal_detail_sheet.png"))

func _pack(source: Image, title: String, columns: int, rows: int) -> bool:
	source.convert(Image.FORMAT_RGBA8)
	# Faint matte pixels can make atlas cells appear larger than the sprite.
	for y in range(source.get_height()):
		for x in range(source.get_width()):
			var color := source.get_pixel(x, y)
			color.a = 1.0 if color.a >= 0.5 else 0.0
			source.set_pixel(x, y, color)
	var output := Image.create_empty(columns * FRAME_SIZE.x, rows * FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	for row in range(rows):
		var crops: Array[Image] = []
		var largest := Vector2i.ZERO
		for column in range(columns):
			var start := Vector2i(source.get_size()) * Vector2i(column,row) / Vector2i(columns,rows)
			var end := Vector2i(source.get_size()) * Vector2i(column+1,row+1) / Vector2i(columns,rows)
			var cell := source.get_region(Rect2i(start, end-start))
			var bounds := cell.get_used_rect()
			if bounds.size.x < 8 or bounds.size.y < 8:
				push_error("Missing frame in %s at row %s, column %s" % [title, row, column])
				return false
			largest = largest.max(bounds.size)
			crops.append(cell.get_region(bounds))
		var ratio := minf(30.0 / largest.x, 44.0 / largest.y)
		for column in range(columns):
			var frame := crops[column]
			var size := Vector2i((Vector2(frame.get_size()) * ratio).round())
			frame.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
			var offset := FRAME_SIZE * Vector2i(column,row) + Vector2i((FRAME_SIZE.x-size.x) >> 1, 45-size.y)
			output.blit_rect(frame, Rect2i(Vector2i.ZERO, size), offset)
	return output.save_png("res://assets/sprites/%s.png" % title) == OK
