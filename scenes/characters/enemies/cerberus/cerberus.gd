extends RigidBody2D

@onready var bite_timer = $bite_timer
@onready var bite_sprite = $bite_sprite

func _ready() -> void:
	pass # Replace with function body.

func start_biting():
	if bite_timer.is_stopped(): bite_timer.start()

func _process(_delta: float) -> void:
	pass

func sleep():
	bite_timer.stop()
	get_parent().win()

func try_scale(_proj_scale):
	sleep()

func _on_body_entered(_body):
	print("win")

func bite():
	bite_sprite.visible = true
	get_parent().player.get_hit()
	await get_tree().create_timer(0.5).timeout
	bite_sprite.visible = false

func _on_bite_timer_timeout() -> void:
	bite()
