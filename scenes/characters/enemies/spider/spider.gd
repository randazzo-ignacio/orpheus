extends RigidBody2D

@onready var debug = $DEBUG
@onready var easy_scale = $Scales.easy_scales[1]
@onready var hard_scale = $Scales.hard_scales[1]
@onready var collision = $CollisionShape2D

func _ready():
	walk()

func _process(_delta):
	debug.text = str(self.linear_velocity)

func walk():
	$AnimatedSprite2D.play("walk")

func die():
	collision.set_deferred("disabled", true)
	$AnimatedSprite2D.play("sleep")
	await get_tree().create_timer(1.0).timeout
	queue_free()

func try_scale(text):
	if (text == easy_scale):
		print("spider print test: " + text)
		die()

func _on_body_entered(_gbody):
	die()
