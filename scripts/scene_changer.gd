extends Node

var next_spawn: StringName = &""

func go_to(scene_path: String, spawn_name: StringName) -> void:
	next_spawn = spawn_name
	get_tree().change_scene_to_file.call_deferred(scene_path)
