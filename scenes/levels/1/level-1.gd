extends Node

@export var enemy_scene :PackedScene
@export var orpheus_projectile :PackedScene
@onready var enemy_timer = $enemy_timer
@onready var player = $Player
@onready var enemy_walker_spawn = $enemy_walker_spawn
@onready var player_spawn = $player_spawn
@onready var aim_line = $aim_line
@onready var aim_raycast = $aim_raycast
@onready var screen_size = get_viewport().get_visible_rect().end

func game_start():
	player.start(player_spawn.position)
	player.start_moving()
	enemy_timer.start()
	$a1.play()
	$a2.play()
	$a3.play()
	
func game_over():
	enemy_timer.stop()

func _ready():
	aim_raycast.position = player_spawn.position
	aim_line.set_default_color(Color(0.0,220.0,20.0, 1.0))
	aim_line.width = 5.0
	aim_line.add_point(aim_raycast.position)
	game_start()

func get_screen_edge(target, origin):
	var direction = (target - origin).normalized()
	var multiplier = abs(max(screen_size.x, screen_size.y))
	var new_target = (direction*multiplier) + origin
	return new_target

func update_raycast():
	aim_line.remove_point(1)
	var mouse_target = get_viewport().get_mouse_position()
	aim_raycast.target_position = get_screen_edge(mouse_target, aim_raycast.position) - aim_raycast.position
	aim_line.add_point(aim_raycast.get_collision_point())

func shoot_projectile():
	if player.shot_ready and Input.is_action_just_pressed("fire"):
		player.shot_ready = false
		player.current_scale = ""
		var proj = orpheus_projectile.instantiate()
		proj.destination = get_screen_edge(get_viewport().get_mouse_position(), player_spawn.position)
		add_child(proj)
		proj.position = player_spawn.position

func _process(delta):
	update_raycast()
	shoot_projectile()

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	enemy.position = enemy_walker_spawn.position
	var velocity = Vector2(-150.0, 0.0)
	enemy.linear_velocity = velocity
	add_child(enemy)
