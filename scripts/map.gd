extends Node2D

func _ready() -> void:
	if SceneChanger.next_spawn == &"":
		return
	var spawn := get_node_or_null(String(SceneChanger.next_spawn))
	var player := get_node_or_null("Player")
	if spawn and player:
		player.global_position = spawn.global_position
	SceneChanger.next_spawn = &""
