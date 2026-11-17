extends CharacterBody2D

const SPEED := 60.0

func _physics_process(_delta: float) -> void:
	if Dialogue.active:
		velocity = Vector2.ZERO
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
