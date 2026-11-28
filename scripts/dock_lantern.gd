extends Node2D

@export var phase := 0.0

@onready var _pendant: Sprite2D = $Pendant
@onready var _pool: PointLight2D = $Pool

var _time := 0.0

func _process(delta: float) -> void:
	_time += delta
	var swing := sin(_time * 1.65 + phase) * 0.13 + sin(_time * 2.7 + phase * 2.0) * 0.025
	_pendant.rotation = swing
	_pool.position.x = -sin(swing) * 24.0
	_pool.energy = 0.49 + 0.034 * sin(_time * 6.0 + phase) + 0.018 * sin(_time * 10.7)
