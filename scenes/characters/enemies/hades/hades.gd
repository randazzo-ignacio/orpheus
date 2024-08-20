extends RigidBody2D

@export var easy_mode = true
@export var projectile :PackedScene
@onready var fire_timer = $fire_timer
@onready var animation = $AnimatedSprite2D
var current_combo = ""
@onready var easy_notes = [$easy_notes1, $easy_notes2, $easy_notes4, $easy_notes4]
@onready var hard_notes = [$hard_notes1, $hard_notes2, $hard_notes3, $hard_notes4]
@onready var life1 = $life/life1
@onready var life2 = $life/life2
@onready var life3 = $life/life3
@onready var life_count = 3

func _ready() -> void:
	get_new_combo()
	start_firing()

func walk():
	animation.play("walk")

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

func clear_combos():
	for combo in easy_notes:
		combo.visible = false
	for combo in hard_notes:
		combo.visible = false
	
func get_new_combo():
	var index = (randi()%4)+1
	clear_combos()
	if easy_mode:
		current_combo = $Scales.easy_scales[index]
		easy_notes[index-1].visible = true
	else:
		current_combo = $Scales.hard_scales[index]
		hard_notes[index-1].visible = true

func update_hearts():
	life3.visible = (life_count >=3)
	life2.visible = (life_count >=2)
	life1.visible = (life_count >=1)

func get_hit():
	get_new_combo()
	if(life_count <= 1): sleep()
	else: life_count -= 1
	update_hearts()

func try_scale(proj_scale):
	if(proj_scale == current_combo):
		get_hit()

func _on_fire_timer_timeout() -> void:
	shoot_projectile()
