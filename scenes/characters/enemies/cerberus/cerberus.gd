extends RigidBody2D

@export var easy_mode = true
@onready var bite_timer = $bite_timer
@onready var bite_sprite = $bite_sprite
@onready var life1 = $life/life1
@onready var life2 = $life/life2
@onready var life3 = $life/life3
@onready var easy_scale = $Scales.easy_scales[4]
@onready var hard_scale = $Scales.hard_scales[4]
@onready var easy_notes = $easy_notes
@onready var hard_notes = $hard_notes
@onready var life_count = 3

func _ready() -> void:
	easy_notes.visible = easy_mode
	hard_notes.visible = !easy_mode

func start_biting():
	if bite_timer.is_stopped(): bite_timer.start()

func _process(_delta: float) -> void:
	pass

func sleep():
	bite_timer.stop()
	get_parent().win()

func update_hearts():
	life3.visible = (life_count >=3)
	life2.visible = (life_count >=2)
	life1.visible = (life_count >=1)

func get_hit():
	if(life_count <= 1): sleep()
	else: life_count -= 1
	update_hearts()

func try_scale(proj_scale):
	if easy_mode:
		if (proj_scale == easy_scale): get_hit()
	else: # Hard mode
		if (proj_scale == hard_scale): get_hit()

func bite():
	bite_sprite.visible = true
	get_parent().player.get_hit()
	await get_tree().create_timer(0.5).timeout
	bite_sprite.visible = false

func _on_bite_timer_timeout() -> void:
	bite()
