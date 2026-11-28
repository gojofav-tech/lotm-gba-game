extends CharacterBody2D

const SPEED := 60.0
const SPRINT_MULTIPLIER := 1.5
const WALK_STEP_DISTANCE := 9.0
const RUN_STEP_DISTANCE := 7.5
const IDLE_BREATH := preload("res://scripts/idle_breath.gd")

@onready var _sprite: Sprite2D = $Sprite2D
@export var diagonal_sheet: Texture2D
@export var run_sheet: Texture2D
@export var formal_walk_sheet: Texture2D
@export var formal_diagonal_sheet: Texture2D
@export var formal_run_sheet: Texture2D
@export var mirrored_cardinal_walk := false
@onready var _rest_scale := _sprite.scale
@onready var _rest_sprite_position := _sprite.position

var _facing_row := 0
var _stride_distance := 0.0
var _diagonal := false
var _face_left := false
var _running := false
var _cardinal: Texture2D
var _diagonals: Texture2D
var _run: Texture2D
var _idle_time := 0.0
var _lane_target := INF
var _waiting_after_yield := false

func request_lane_clear(lanes: Array) -> void:
	if Dialogue.active or SceneChanger.movement_locked() or is_finite(_lane_target):
		return
	var closest := INF
	for lane in lanes:
		var offset := float(lane) - position.y
		if absf(offset) < closest and not test_move(global_transform, Vector2(0.0, offset)):
			_lane_target = float(lane)
			closest = absf(offset)

func _ready() -> void:
	_cardinal = _sprite.texture
	_diagonals = diagonal_sheet
	_run = run_sheet
	if formal_walk_sheet != null and PlayerState.outfit == &"formal":
		_apply_formal()

func can_equip_outfit(outfit: StringName) -> bool:
	return outfit == &"formal" and formal_walk_sheet != null and PlayerState.outfit != outfit

func equip_outfit(outfit: StringName) -> void:
	if can_equip_outfit(outfit):
		PlayerState.outfit = outfit
		_apply_formal()

func _apply_formal() -> void:
	_cardinal = formal_walk_sheet
	_diagonals = formal_diagonal_sheet
	_run = formal_run_sheet
	_show_idle()

func _physics_process(delta: float) -> void:
	if Dialogue.active or SceneChanger.movement_locked():
		velocity = Vector2.ZERO
		_show_idle(delta)
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _waiting_after_yield:
		_waiting_after_yield = not direction.is_zero_approx()
		direction = Vector2.ZERO
	var sprinting := Input.is_action_pressed("sprint") or Input.is_action_pressed("btn_x")
	var yielding := is_finite(_lane_target)
	if yielding:
		direction = Vector2(0.0, clampf((_lane_target - position.y) / (SPEED * delta), -1.0, 1.0))
		sprinting = false
	var speed := SPEED * SPRINT_MULTIPLIER if sprinting else SPEED
	velocity = direction * speed
	var before := position
	move_and_slide()
	var travel := position - before
	var distance := travel.length()
	if yielding and (absf(position.y - _lane_target) < 0.05 or distance < 0.01):
		_lane_target = INF
		_waiting_after_yield = true
	if distance < 0.01:
		_show_idle(delta)
		return
	_idle_time = 0.0
	_sprite.scale = _rest_scale
	_sprite.position = _rest_sprite_position
	# Use the actual direction after sliding along a wall.
	_diagonal = _diagonals != null and minf(absf(travel.x), absf(travel.y)) >= distance * 0.38
	_face_left = travel.x < 0.0
	if _diagonal:
		_facing_row = 1 if travel.y < 0.0 else 0
	elif absf(travel.x) > absf(travel.y):
		_facing_row = 2 if travel.x > 0.0 else 1
	else:
		_facing_row = 0 if travel.y > 0.0 else 3
	var play_run := sprinting and _run != null
	if play_run != _running:
		_stride_distance = 0.0
		_running = play_run
	_stride_distance += distance
	var step := int(_stride_distance / (RUN_STEP_DISTANCE if _running else WALK_STEP_DISTANCE)) % 4
	var column: int = [0, 1, 0, 2][step]
	if _running or (mirrored_cardinal_walk and not _diagonal):
		column = step
	_show_frame(column)

func _show_idle(delta: float = 0.0) -> void:
	_stride_distance = 0.0
	_running = false
	_show_frame(0)
	_idle_time += delta
	IDLE_BREATH.apply(_sprite, _rest_sprite_position, _rest_scale, _idle_time)

func _show_frame(column: int) -> void:
	var sheet := _diagonals if _diagonal else _cardinal
	var columns := 3
	var rows := 2 if _diagonal else 4
	var row := _facing_row
	var flipped := _diagonal and _face_left
	if mirrored_cardinal_walk and not _diagonal:
		columns = 4
		rows = 3
		row = 0 if _facing_row == 0 else (2 if _facing_row == 3 else 1)
		flipped = _facing_row == 1
	if _running:
		sheet = _run
		columns = 4
		rows = 5
		if _diagonal:
			row = 3 + _facing_row
		else:
			row = 0 if _facing_row == 0 else (2 if _facing_row == 3 else 1)
			flipped = _facing_row == 1
	if _sprite.texture != sheet:
		_sprite.frame = 0
		_sprite.hframes = columns
		_sprite.vframes = rows
		_sprite.texture = sheet
	_sprite.flip_h = flipped
	_sprite.frame = row * columns + column
