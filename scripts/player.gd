extends CharacterBody2D

const SPEED := 60.0
const FRAME_TIME := 0.15

@onready var _sprite: Sprite2D = $Sprite2D

var _facing_row := 0
var _walk_clock := 0.0

func _physics_process(delta: float) -> void:
	if Dialogue.active:
		velocity = Vector2.ZERO
		_show_idle()
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction == Vector2.ZERO:
		_show_idle()
		return
	if absf(direction.x) > absf(direction.y):
		_facing_row = 2 if direction.x > 0.0 else 1
	else:
		_facing_row = 0 if direction.y > 0.0 else 3
	_walk_clock += delta
	var step := int(_walk_clock / FRAME_TIME) % 4
	var column: int = [0, 1, 0, 2][step]
	_sprite.frame = _facing_row * 3 + column

func _show_idle() -> void:
	_walk_clock = 0.0
	_sprite.frame = _facing_row * 3
