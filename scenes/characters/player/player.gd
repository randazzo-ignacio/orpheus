extends Area2D

@export var easy_mode = true
@export var spawn_location = Vector2.ZERO
@export var orpheus_projectile :PackedScene
@onready var debug = $DEBUG
@onready var animation = $AnimatedSprite2D
@onready var collision = $CollisionShape2D
@onready var scales_container = $Scales

signal hit

@onready var screen_size = get_viewport_rect().size
var current_scale = String("")
var shot_ready = false

func start(pos):
	position = pos
	show()
	collision.disabled = false

func start_moving():
	animation.play("walk")

func _ready():
	pass

func check_scale(note):
	for scales in scales_container.easy_scales:
		if (scales.left(current_scale.length()+1) == (current_scale+note)):
			current_scale += note
			if(current_scale.length() == scales.length()):
				shot_ready = true
			return true
	return false

func add_to_scale(note):
	if (!shot_ready) and (!check_scale(note)):
		wrong_note()

func wrong_note():
	current_scale = ""

func _process(_delta):
	debug.text = current_scale
	if easy_mode:
		if   Input.is_action_just_pressed("easy_note1"): add_to_scale("A")
		elif Input.is_action_just_pressed("easy_note2"): add_to_scale("D")
		elif Input.is_action_just_pressed("easy_note3"): add_to_scale("F")
		elif Input.is_action_just_pressed("easy_note4"): add_to_scale("G")
	else: # Hard mode
		if   Input.is_action_just_pressed("hard_note1"): add_to_scale("A")
		elif Input.is_action_just_pressed("hard_note2"): add_to_scale("B")
		elif Input.is_action_just_pressed("hard_note3"): add_to_scale("C")
		elif Input.is_action_just_pressed("hard_note4"): add_to_scale("D")
		elif Input.is_action_just_pressed("hard_note5"): add_to_scale("E")
		elif Input.is_action_just_pressed("hard_note6"): add_to_scale("F")
		elif Input.is_action_just_pressed("hard_note7"): add_to_scale("G")

func _on_body_entered(_body):
	hide()
	hit.emit()
	#collision.set_deferred("disabled", true)
