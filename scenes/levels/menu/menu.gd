extends Node

@export var level1 :PackedScene
@export var level2 :PackedScene
@export var level3 :PackedScene
@export var level4 :PackedScene
@export var current_level = 0
@onready var titlescreen = $Sprite2D
@onready var buttons = [$easy_button, $hard_button, $debug_button]
var debug_mode = false
var easy_mode = false

func load_level(level):
	if(typeof(current_level) == TYPE_OBJECT): current_level.queue_free()
	var curr_level = level.instantiate()
	add_child(curr_level)
	curr_level.game_config.easy_mode = easy_mode
	curr_level.game_config.debug_mode = debug_mode
	curr_level.set_configs()
	current_level = curr_level
	

func _on_easy_button_pressed() -> void:
	easy_mode = true
	debug_mode = false
	load_level(level1)
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()

func _on_hard_button_pressed() -> void:
	easy_mode = false
	debug_mode = false
	load_level(level1)
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()


func _on_debug_button_pressed() -> void:
	easy_mode = true
	debug_mode = true
	load_level(level1)
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()
