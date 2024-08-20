extends Node

@export var level1 :PackedScene
@export var level2 :PackedScene
@export var level3 :PackedScene
@export var level4 :PackedScene
@export var current_level = 0
@onready var titlescreen = $Sprite2D
@onready var buttons = [$easy_button, $hard_button, $debug_button]

func load_level(level):
	if(typeof(current_level) == TYPE_OBJECT): current_level.queue_free()
	var curr_level = level.instantiate()
	add_child(curr_level)
	current_level = curr_level
	

func _on_easy_button_pressed() -> void:
	load_level(level1)
	current_level.game_config.easy_mode = true
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()

func _on_hard_button_pressed() -> void:
	load_level(level1)
	current_level.game_config.easy_mode = false
	current_level.set_configs()
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()


func _on_debug_button_pressed() -> void:
	load_level(level1)
	current_level.game_config.easy_mode = true
	current_level.game_config.debug_mode = true
	current_level.set_configs()
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()
