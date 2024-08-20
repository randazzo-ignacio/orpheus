extends RigidBody2D

@export var easy_mode = true
@export var debug_mode = false
@onready var debug = $DEBUG
@onready var easy_scale = $Scales.easy_scales[1]
@onready var hard_scale = $Scales.hard_scales[1]
@onready var collision = $CollisionShape2D
@onready var easy_notes = $easy_notes
@onready var hard_notes = $hard_notes

func update_configs():
	easy_notes.visible = easy_mode
	hard_notes.visible = !easy_mode
	debug.visible = debug_mode

func _ready():
	update_configs()
	walk()

func _process(_delta):
	debug.text = str(self.linear_velocity)

func walk():
	$AnimatedSprite2D.play("walk")

func die():
	collision.set_deferred("disabled", true)
	easy_notes.visible = false
	hard_notes.visible = false
	queue_free()

func sleep():
	collision.set_deferred("disabled", true)
	easy_notes.visible = false
	hard_notes.visible = false
	$AnimatedSprite2D.play("sleep")
	await get_tree().create_timer(1.0).timeout
	queue_free()

func try_scale(text):
	if easy_mode:
		if (text == easy_scale): sleep()
	else: # Hard mode
		if (text == hard_scale): sleep()

func _on_body_entered(_body):
	sleep()
