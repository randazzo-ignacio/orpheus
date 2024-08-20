extends RigidBody2D

@export var easy_mode = true
@export var debug_mode = false
@export var player_speed = 0
@export var player_position = Vector2.ZERO
@onready var easy_scale = $Scales.easy_scales[3]
@onready var hard_scale = $Scales.hard_scales[3]
@onready var collision = $CollisionShape2D
@onready var easy_notes = $easy_notes
@onready var hard_notes = $hard_notes
@onready var jump_timer = $jump_timer
@onready var land_timer = $land_timer

func update_configs():
	easy_notes.visible = easy_mode
	hard_notes.visible = !easy_mode

func _ready():
	update_configs()
	jump_timer.start()
	land_timer.start()
	idle()

func _process(delta):
	player_position += Vector2(player_speed * delta, 0)

func idle():
	$AnimatedSprite2D.play("idle")

func jump():
	$AnimatedSprite2D.play("jump")

func land():
	$AnimatedSprite2D.play("jump")
	$AnimatedSprite2D.rotation = -0.85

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

func _on_jump_timer_timeout() -> void:
	jump()
	jump_timer.stop()
	linear_velocity = Vector2(-player_speed/2.0, -player_speed)

func _on_land_timer_timeout() -> void:
	land()
	land_timer.stop()
	linear_velocity = Vector2((player_position-position).normalized()) * player_speed
	linear_velocity += Vector2(player_speed, 0)
