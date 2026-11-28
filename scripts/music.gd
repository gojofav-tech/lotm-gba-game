extends AudioStreamPlayer
## Persistent playback across map changes. Assign content in music.tscn.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if stream is AudioStreamMP3:
		stream.loop = true
	play()

func _exit_tree() -> void:
	stop()
