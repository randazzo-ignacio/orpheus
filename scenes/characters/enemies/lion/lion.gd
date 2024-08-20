extends RigidBody2D

@export var easy_mode = true
@export var projectile :PackedScene
@onready var fire_timer = $fire_timer
@onready var life1 = $life/life1
@onready var life2 = $life/life2
@onready var life3 = $life/life3
@onready var easy_scale = $Scales.easy_scales[3]
@onready var hard_scale = $Scales.hard_scales[3]
@onready var easy_notes = $easy_notes
@onready var hard_notes = $hard_notes
@onready var life_count = 3

func _ready() -> void:
	easy_notes.visible = easy_mode
	hard_notes.visible = !easy_mode

func start_firing():
	if fire_timer.is_stopped(): fire_timer.start()

func _process(_delta: float) -> void:
	pass

func shoot_projectile():
	print("shooting!")
	var proj = projectile.instantiate()
	proj.position = get_parent().boss.position
	proj.position.x -= 150
	proj.destination = get_parent().player.position
	get_parent().add_child(proj)

func sleep():
	fire_timer.stop()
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

func _on_body_entered(_body):
	print("win")

func _on_fire_timer_timeout() -> void:
	shoot_projectile()
