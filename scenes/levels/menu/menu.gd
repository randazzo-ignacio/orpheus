extends Node

@export var level1 :PackedScene
@onready var titlescreen = $Sprite2D
@onready var buttons = [$easy_button, $hard_button, $debug_button]

func _on_easy_button_pressed() -> void:
	var level1 = level1.instantiate()
	add_child(level1)
	level1.game_config.easy_mode = true
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()

func _on_hard_button_pressed() -> void:
	var level1 = level1.instantiate()
	add_child(level1)
	level1.game_config.easy_mode = false
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()


func _on_debug_button_pressed() -> void:
	var level1 = level1.instantiate()
	add_child(level1)
	level1.game_config.easy_mode = true
	level1.game_config.debug_mode = true
	level1.set_configs()
	titlescreen.queue_free()
	for i in buttons.size(): buttons[i].queue_free()
