extends Node

@export var enemy_scene :PackedScene
@onready var enemy_timer = $enemy_timer
@onready var player = $Player
@onready var enemy_walker_spawn = $enemy_walker_spawn
@onready var player_spawn = $player_spawn

func game_start():
	player.start(player_spawn.position)
	player.start_moving()
	enemy_timer.start()
	
func game_over():
	enemy_timer.stop()

func _ready():
	game_start()

func _process(delta):
	pass

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	enemy.position = enemy_walker_spawn.position
	var velocity = Vector2(-150.0, 0.0)
	enemy.linear_velocity = velocity
	add_child(enemy)
