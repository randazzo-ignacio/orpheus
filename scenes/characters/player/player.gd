extends Area2D

@onready var debug = $DEBUG
@onready var animation = $AnimatedSprite2D
@onready var collision = $CollisionShape2D

signal hit

var screen_size
@export var combo_size = 3 
var combo_array = Array()

func start(pos):
	position = pos
	show()
	collision.disabled = false

func start_moving():
	animation.play()

func _ready():
	screen_size = get_viewport_rect().size

func _process(_delta):
	if Input.is_action_pressed("easy_note1"):
		debug.text = "Note 1"

func _on_body_entered(body):
	hide()
	hit.emit()
	collision.set_deferred("disabled", true)
