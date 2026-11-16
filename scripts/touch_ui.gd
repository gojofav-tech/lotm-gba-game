extends CanvasLayer

const GAME_WIDTH := 240.0
const FACE_WIDTH := 17.0
const SHOULDER_WIDTH := 30.0

var _left_bar: ColorRect
var _right_bar: ColorRect
var _buttons := {}
var _sizes := {}

@onready var _joystick: Control = $Joystick

func _ready() -> void:
	_left_bar = _make_bar()
	_right_bar = _make_bar()
	for action in ["btn_a", "btn_b", "btn_x", "btn_y"]:
		_make_button(action, FACE_WIDTH)
	for action in ["btn_l1", "btn_l2", "btn_r1", "btn_r2"]:
		_make_button(action, SHOULDER_WIDTH)
	get_viewport().size_changed.connect(_layout)
	_layout()

func _make_bar() -> ColorRect:
	var bar := ColorRect.new()
	bar.color = Color.BLACK
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	move_child(bar, 0)
	return bar

func _make_button(action: String, width: float) -> void:
	var tex: Texture2D = load("res://assets/sprites/ui/%s.png" % action)
	var button := TouchScreenButton.new()
	button.texture_normal = tex
	button.texture_pressed = load("res://assets/sprites/ui/%s_p.png" % action)
	button.action = action
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var s := width / tex.get_size().x
	button.scale = Vector2(s, s)
	add_child(button)
	_buttons[action] = button
	_sizes[action] = tex.get_size() * s

func _place(action: String, centre: Vector2) -> void:
	_buttons[action].position = centre - _sizes[action] / 2.0

func _layout() -> void:
	var screen := get_viewport().get_visible_rect().size
	var bar_w := maxf((screen.x - GAME_WIDTH) / 2.0, 0.0)
	_left_bar.position = Vector2.ZERO
	_left_bar.size = Vector2(bar_w, screen.y)
	_right_bar.position = Vector2(screen.x - bar_w, 0.0)
	_right_bar.size = Vector2(bar_w, screen.y)
	var lx := bar_w / 2.0
	var rx := screen.x - bar_w / 2.0
	var d := FACE_WIDTH + 1.0
	var cy := screen.y - 40.0
	_place("btn_a", Vector2(rx, cy + d))
	_place("btn_b", Vector2(rx + d, cy))
	_place("btn_x", Vector2(rx - d, cy))
	_place("btn_y", Vector2(rx, cy - d))
	_place("btn_r2", Vector2(rx, 16.0))
	_place("btn_r1", Vector2(rx, 36.0))
	_place("btn_l2", Vector2(lx, 16.0))
	_place("btn_l1", Vector2(lx, 36.0))
	_joystick.size = Vector2(52.0, 52.0)
	_joystick.position = Vector2(lx, screen.y - 40.0) - _joystick.size / 2.0
