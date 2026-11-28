extends RefCounted

static func apply(sprite: Sprite2D, rest: Vector2, size: Vector2, time: float) -> void:
	# Two and a half seconds per breath, with the bottom of the frame planted.
	var breath := (1.0 - cos(time * TAU / 2.5)) * 0.5
	var rise := size.y * 0.032 * breath
	sprite.scale = Vector2(size.x, size.y + rise)
	sprite.position = rest - Vector2(0.0, sprite.get_rect().end.y * rise)
