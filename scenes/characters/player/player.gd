extends Area2D

@onready var debug = $DEBUG
@onready var animation = $AnimatedSprite2D
@onready var collision = $CollisionShape2D
@onready var scales_container = $Scales

signal hit

@onready var screen_size = get_viewport_rect().size
var current_scale = String("")
var shot_ready = false
@export var combo_size = 3 

func start(pos):
	position = pos
	show()
	collision.disabled = false

func start_moving():
	animation.play("walk")

func _ready():
	pass

func check_scale(note):
	for scales in scales_container.scales_array:
		if (scales.left(current_scale.length()+1) == (current_scale+note)):
			current_scale += note
			if(current_scale.length() == scales.length()):
				shot_ready = true
			return true

func add_to_scale(note):
	if (!shot_ready) and (!check_scale(note)):
		wrong_note()

func wrong_note():
	current_scale = ""

func _process(_delta):
	debug.text = current_scale
	if Input.is_action_just_pressed("easy_note1"):
		add_to_scale("A")
	elif Input.is_action_just_pressed("easy_note2"):
		add_to_scale("B")
	elif Input.is_action_just_pressed("easy_note3"):
		add_to_scale("C")
	elif Input.is_action_just_pressed("easy_note4"):
		add_to_scale("D")

func _on_body_entered(body):
	hide()
	hit.emit()
	collision.set_deferred("disabled", true)
