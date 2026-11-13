extends Area2D

@export_file("*.tscn") var target_scene: String
@export var target_spawn: StringName = &"SpawnPoint"

var _armed := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(0.4).timeout
	_armed = true

func _on_body_entered(body: Node2D) -> void:
	if not _armed:
		return
	if target_scene.is_empty():
		push_warning("Door has no target_scene set")
		return
	if body is CharacterBody2D:
		SceneChanger.go_to(target_scene, target_spawn)
