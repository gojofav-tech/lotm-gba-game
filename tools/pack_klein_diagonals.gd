extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Pass the generated reference atlas as a user argument.")
		quit(1)
		return
	var source := Image.load_from_file(args[0])
	var sheet := Image.create_empty(96, 96, false, Image.FORMAT_RGBA8)
	for row in range(2):
		for column in range(3):
			var region := Rect2i(206 + 448 * column, 87 + 512 * row, 228, 330)
			var frame := source.get_region(region)
			frame.resize(28, 43, Image.INTERPOLATE_NEAREST)
			sheet.blit_rect(frame, Rect2i(0, 0, 28, 43), Vector2i(32 * column + 2, 48 * row + 2))
	quit(sheet.save_png("res://assets/sprites/klein_sleep_diagonals.png"))
