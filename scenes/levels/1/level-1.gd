extends Node

@export var enemy_scene :PackedScene
@export var orpheus_projectile :PackedScene
@export var projectile_rotation = -PI/4
@onready var enemy_timer = $enemy_timer
@onready var player = $Player
@onready var enemy_walker_spawn = $enemy_walker_spawn
@onready var player_spawn = $player_spawn
@onready var aim_line = $aim_line
@onready var aim_raycast = $aim_raycast
@onready var screen_size = get_viewport().get_visible_rect().end
var player_speed = 200

func game_start():
	player.start(player_spawn.position)
	player.start_moving()
	enemy_timer.start()
	
func game_over():
	enemy_timer.stop()

func _ready():
	aim_raycast.position = player.position
	aim_line.set_default_color(Color(255.0,255.0,0.0, 0.5))
	aim_line.width = 5.0
	aim_line.add_point(aim_raycast.position)
	game_start()

func get_screen_edge(target, origin):
	var direction = (target - origin).normalized()
	var multiplier = abs(max(screen_size.x, screen_size.y))
	var new_target = (direction*multiplier) + origin
	return new_target

func update_raycast():
	aim_raycast.position = player.position
	aim_line.remove_point(0)
	aim_line.remove_point(1)
	aim_line.add_point(aim_raycast.position)
	var mouse_target = get_viewport().get_mouse_position() + (aim_raycast.position - player_spawn.position)
	aim_raycast.target_position = get_screen_edge(mouse_target, aim_raycast.position) - aim_raycast.position
	aim_line.add_point(aim_raycast.get_collision_point())

func shoot_projectile():
	if player.shot_ready and Input.is_action_just_pressed("fire"):
		player.shot_ready = false
		player.current_scale = ""
		var proj = orpheus_projectile.instantiate()
		proj.destination = get_screen_edge(get_viewport().get_mouse_position(), player.position)
		add_child(proj)
		proj.rotation = projectile_rotation
		proj.position = player_spawn.position

func player_move(delta):
	player.position.x += player_speed * delta

func _physics_process(delta):
	player_move(delta)

func _process(_delta):
	update_raycast()
	shoot_projectile()

func _on_enemy_timer_timeout():
	var enemy = enemy_scene.instantiate()
	enemy.position = enemy_walker_spawn.position
	var velocity = Vector2(-150.0, 0.0)
	enemy.linear_velocity = velocity
	#add_child(enemy)
