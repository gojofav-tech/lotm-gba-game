extends StaticBody2D

const IDLE_BREATH := preload("res://scripts/idle_breath.gd")
@export var display_name := "Stranger"
@export_file("*.json") var dialogue_file: String
@export var tint := Color(0.85, 0.55, 0.55)

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _body_shape: CollisionShape2D = $CollisionShape2D
@onready var _zone: Area2D = $TalkZone
@onready var _zone_shape: CollisionShape2D = $TalkZone/CollisionShape2D

var _player_near := false
var _prompt: Label
var _idle_time := 0.0
var _rest_position: Vector2
var _rest_scale: Vector2

func _ready() -> void:
	if _sprite.texture == null:
		_sprite.texture = load("res://icon.svg")
		_sprite.scale = Vector2(0.125, 0.125)
	_sprite.modulate = tint
	_rest_position = _sprite.position
	_rest_scale = _sprite.scale
	if _body_shape.shape == null:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(12, 12)
		_body_shape.shape = rect
	if _zone_shape.shape == null:
		var circle := CircleShape2D.new()
		circle.radius = 22.0
		_zone_shape.shape = circle
	_prompt = Label.new()
	_prompt.text = "A"
	_prompt.add_theme_font_size_override("font_size", 8)
	_prompt.add_theme_color_override("font_color", Color(0.95, 0.82, 0.52))
	_prompt.add_theme_color_override("font_outline_color", Color.BLACK)
	_prompt.add_theme_constant_override("outline_size", 3)
	_prompt.position = Vector2(-3.0, -24.0)
	_prompt.visible = false
	add_child(_prompt)
	_zone.body_entered.connect(_on_body_entered)
	_zone.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		_player_near = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		_player_near = false

func _process(delta: float) -> void:
	_idle_time += delta
	IDLE_BREATH.apply(_sprite, _rest_position, _rest_scale, _idle_time)
	_prompt.visible = _player_near and not Dialogue.active
	if not _player_near or Dialogue.active:
		return
	if Time.get_ticks_msec() - Dialogue.last_closed_msec < 300:
		return
	if Input.is_action_just_pressed("btn_a"):
		_talk()

func _talk() -> void:
	if dialogue_file.is_empty():
		await Dialogue.say([{"name": display_name, "text": "..."}])
	else:
		await Dialogue.say_file(dialogue_file, display_name)
