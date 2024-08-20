extends RigidBody2D

@export var projectile :PackedScene
@onready var fire_timer = $fire_timer
@onready var animation = $AnimatedSprite2D

func _ready() -> void:
	pass # Replace with function body.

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

func try_scale(_proj_scale):
	sleep()

func _on_body_entered(_body):
	print("win")

func _on_fire_timer_timeout() -> void:
	shoot_projectile()
