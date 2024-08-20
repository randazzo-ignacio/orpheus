extends Area2D

@export var easy_mode = true
@export var debug_mode = false
@export var level_three_music = false
@export var life_count = 3
@export var spawn_location = Vector2.ZERO
@export var orpheus_projectile :PackedScene
@export var max_combo = 1
@export var moving = false
@onready var debug = $DEBUG
@onready var animation = $AnimatedSprite2D
@onready var collision = $CollisionShape2D
@onready var scales_container = $Scales
@onready var life1 = $life/life1
@onready var life2 = $life/life2
@onready var life3 = $life/life3
@onready var shield = $shield
@onready var easy_shield = $shield_combos/easy_notes
@onready var hard_shield = $shield_combos/hard_notes
@onready var lyre = $current_combo/Lyre
@onready var music_notes = $music_notes
@onready var miss_sound = $miss_sound
@onready var music_scales = $music_scales
@onready var music_loops = [get_parent().get_node("music/one"),
							get_parent().get_node("music/two"),
							get_parent().get_node("music/three"),
							get_parent().get_node("music/four"),
							get_parent().get_node("music/five"),
							get_parent().get_node("music/six"),
							get_parent().get_node("music/seven")]
@onready var current_combo_lyre = 	[$current_combo/Lyre/A,
									 $current_combo/Lyre/B,
									 $current_combo/Lyre/C,
									 $current_combo/Lyre/D,
									 $current_combo/Lyre/E,
									 $current_combo/Lyre/F,
									 $current_combo/Lyre/G]
@onready var current_combo_notes = 	[$current_combo/notes/one,
									 $current_combo/notes/two,
									 $current_combo/notes/three,
									 $current_combo/notes/four,
									 $current_combo/notes/five,
									 $current_combo/notes/six,
									 $current_combo/notes/seven]

signal hit

@onready var screen_size = get_viewport_rect().size
var current_scale = String("")
var shot_ready = false
var shield_ready = false

func update_music():
	for index in music_loops.size():
		if level_three_music:
			music_loops[index].volume_db = (0) if (max_combo>=index) else (-100)
		else:
			music_loops[index].volume_db = (8) if (max_combo>=index) else (-100)

func start(pos):
	position = pos
	show()
	collision.disabled = false

func stop_moving():
	moving = false
	animation.play("idle")

func false_moving():
	moving = true
	animation.play("idle")

func start_moving():
	moving = true
	animation.play("walk")

func update_configs():
	easy_shield.visible = easy_mode
	hard_shield.visible = !easy_mode
	debug.visible = debug_mode

func _ready():
	update_configs()
	update_current_combo()
	update_music()

func play_scale(my_scale, delay):
	await get_tree().create_timer(delay).timeout
	music_scales.get_node(my_scale).play()

func check_scale(note):
	var mode_scales = scales_container.easy_scales if (easy_mode) else scales_container.hard_scales
	for scales in mode_scales:
		if (scales.left(current_scale.length()+1) == (current_scale+note)):
			current_scale += note
			if(current_scale.length() == scales.length()):
				if(max_combo <= 7): max_combo += 1
				if(mode_scales.find(scales)==0):
					play_scale(current_scale, 0.1)
					shield_ready = true
					current_scale = ""
				else:
					shot_ready = true
			return true
	return false

func update_combo_notes(index, combo):
	(current_combo_notes[index].get_node('A')).visible = (current_scale.length() > index) and (combo.split()[index] == 'A')
	(current_combo_notes[index].get_node('B')).visible = (current_scale.length() > index) and (combo.split()[index] == 'B')
	(current_combo_notes[index].get_node('C')).visible = (current_scale.length() > index) and (combo.split()[index] == 'C')
	(current_combo_notes[index].get_node('D')).visible = (current_scale.length() > index) and (combo.split()[index] == 'D')
	(current_combo_notes[index].get_node('E')).visible = (current_scale.length() > index) and (combo.split()[index] == 'E')
	(current_combo_notes[index].get_node('F')).visible = (current_scale.length() > index) and (combo.split()[index] == 'F')
	(current_combo_notes[index].get_node('G')).visible = (current_scale.length() > index) and (combo.split()[index] == 'G')

func update_current_combo():
	current_combo_lyre[0].visible = (!shot_ready) and (current_scale.split()[current_scale.length()-1] == 'A')
	current_combo_lyre[1].visible = (!shot_ready) and (current_scale.split()[current_scale.length()-1] == 'B')
	current_combo_lyre[2].visible = (!shot_ready) and (current_scale.split()[current_scale.length()-1] == 'C')
	current_combo_lyre[3].visible = (!shot_ready) and (current_scale.split()[current_scale.length()-1] == 'D')
	current_combo_lyre[4].visible = (!shot_ready) and (current_scale.split()[current_scale.length()-1] == 'E')
	current_combo_lyre[5].visible = (!shot_ready) and (current_scale.split()[current_scale.length()-1] == 'F')
	current_combo_lyre[6].visible = (!shot_ready) and (current_scale.split()[current_scale.length()-1] == 'G')
	for index in 7: update_combo_notes(index, current_scale)

func shot_fired():
	shot_ready = false
	lyre.play("idle")
	current_scale = ""
	update_current_combo()
	var curr_animation = animation.animation
	animation.play("shoot")
	await get_tree().create_timer(0.2).timeout
	animation.play(curr_animation)

func add_to_scale(note):
	var correct_note = check_scale(note)
	if correct_note:
		good_note(note)
	elif (!shot_ready):
		wrong_note()

func good_note(note):
	music_notes.get_node(note).play()
	if shot_ready: lyre.play("charged")
	else: lyre.play("idle")
	update_current_combo()

func wrong_note():
	miss_sound.play()
	if (max_combo > 1): max_combo -= 1
	current_scale = ""
	update_current_combo()
	lyre.play("miss")

func update_hearts():
	life3.visible = (life_count >=3)
	life2.visible = (life_count >=2)
	life1.visible = (life_count >=1)

func update_shield():
	shield.visible = shield_ready

func _process(_delta):
	update_hearts()
	update_shield()
	update_music()
	debug.text = "max_combo: "+str(max_combo)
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

func die():
	if (!debug_mode): 
		hide()
		get_parent().game_over()

func get_hit():
	if(shield_ready):
		shield_ready = false
	else:
		if(max_combo > 1): max_combo -= 1
		if(life_count <= 1):
			die()
		else:
			life_count -= 1

func _on_body_entered(body):
	get_hit()
	if(body.has_method("die")): body.die()
	hit.emit()
	#collision.set_deferred("disabled", true)

func _on_area_entered(area):
	area.queue_free()
	get_hit()
