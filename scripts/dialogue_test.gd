extends Node

func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	await Dialogue.say([
		{"name": "Klein", "text": "My head is spinning... Where am I?"},
		{"name": "", "text": "A crimson glow seeps through the curtains."},
	])
	await Dialogue.say([
		{"name": "The Fool", "text": "Welcome. Please, take your seats."},
	], &"fog")
