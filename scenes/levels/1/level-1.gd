extends Node

@export var enemy_scene :PackedScene
@onready var enemy_timer = $enemy_timer
@onready var player = $Player
@onready var enemy_walker_spawn = $enemy_walker_spawn
@onready var player_spawn = $player_spawn
@onready var aim_line = $aim_line
@onready var aim_raycast = $aim_raycast
@onready var debug_line = $debug_line

func game_start():
	player.start(player_spawn.position)
	player.start_moving()
	enemy_timer.start()
	
func game_over():
	enemy_timer.stop()

func _ready():
	aim_raycast.position = player_spawn.position
	aim_line.set_default_color(Color(100,20,20, 0.5))
	aim_line.width = 1.0
	aim_line.add_point(aim_raycast.position)
	game_start()

func _process(delta):
	aim_line.remove_point(1)
	debug_line.remove_point(1)
	var mouse_target = get_viewport().get_mouse_position() - aim_raycast.position
	var screen_size = get_viewport().get_visible_rect().end
	var scale = screen_size/mouse_target
	var multiplier = abs(max(scale.x, scale.y))
	var screen_target = mouse_target * multiplier
	aim_raycast.target_position = screen_target
	aim_line.add_point(aim_raycast.get_collision_point())


func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	enemy.position = enemy_walker_spawn.position
	var velocity = Vector2(-150.0, 0.0)
	enemy.linear_velocity = velocity
	add_child(enemy)
