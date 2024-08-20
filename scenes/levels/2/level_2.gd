extends Node

@export var game_config_scene :PackedScene
@onready var game_config = game_config_scene.instantiate()
@export var snake_scene :PackedScene
@export var projectile_rotation = -PI/4
@onready var enemy_timer = $enemy_timer
@onready var player = $Player
@onready var boss = $Lion
@onready var enemy_walker_spawn = $enemy_walker_spawn
@onready var player_spawn = $player_spawn
@onready var player_end = $player_end
@onready var aim_line = $aim_line
@onready var aim_raycast = $aim_raycast
@onready var screen_size = get_viewport().get_visible_rect().end
@onready var player_speed = 1200 if game_config.debug_mode else 400
@onready var enemy_distance = player_speed * (enemy_timer.wait_time)
@onready var music_loops = [$music/one, $music/two, $music/three, $music/four, $music/five, $music/six, $music/seven]

func game_start():
	enemy_walker_spawn.position.x += enemy_distance
	for index in music_loops.size(): 
		music_loops[index].volume_db = -100
		music_loops[index].play()
	music_loops[0].volume_db = 0
	player.start(player_spawn.position)
	player.false_moving()
	enemy_timer.start()

func game_over():
	enemy_timer.stop()
	get_parent().load_level(get_parent().level2, false)

func set_configs():
	set_config_body(player)
	player_speed = 2800 if game_config.debug_mode else 400

func set_config_body(body):
	body.easy_mode = game_config.easy_mode
	body.debug_mode = game_config.debug_mode
	body.update_configs()

func win():
	get_parent().load_level(get_parent().level3, false)

func check_boss_location():
	if (player.position.x >= player_end.position.x):
		boss.start_firing()
		if (player.moving): player.stop_moving()
		return true
	else: 
		return false

func _ready():
	game_config.debug_mode = false
	set_configs()
	aim_raycast.position = player.position
	aim_line.set_default_color(Color(255.0,255.0,0.0, 0.15))
	aim_line.width = 5.0
	aim_line.add_point(aim_raycast.position)
	game_start()

func get_screen_edge(target, origin, scale):
	var direction = (target - origin).normalized()
	var multiplier = abs(max(screen_size.x, screen_size.y))
	var new_target = (scale*direction*multiplier) + origin
	return new_target

func get_raycast_angle():
	return (aim_raycast.get_collision_point() - aim_raycast.position).angle()

func update_raycast():
	aim_raycast.position = player.position
	if (aim_line.points.size() == 2): aim_line.remove_point(1)
	if (aim_line.points.size() == 1): aim_line.remove_point(0)
	
	aim_line.add_point(aim_raycast.position)
	var mouse_target = get_viewport().get_mouse_position() + (aim_raycast.position - player_spawn.position)
	aim_raycast.target_position = get_screen_edge(mouse_target, aim_raycast.position, 1) - aim_raycast.position
	aim_line.add_point(aim_raycast.get_collision_point())

func player_move(delta):
	check_boss_location()
	if player.moving:
		player.position.x += player_speed * delta

func _physics_process(delta):
	player_move(delta)

func shoot_projectile(angle):
	if player.shot_ready and Input.is_action_just_pressed("fire"):
		var proj = player.orpheus_projectile.instantiate()
		proj.proj_scale = player.current_scale
		var mouse_target = get_viewport().get_mouse_position() + (player.position - player_spawn.position)
		proj.destination = get_screen_edge(mouse_target, player.position, 10)
		add_child(proj)
		proj.rotation = angle
		proj.position = player.position
		player.play_scale(player.current_scale, 0.0)
		player.shot_fired()

func _process(_delta):
	update_raycast()
	shoot_projectile(get_raycast_angle())

func _on_enemy_timer_timeout():
	if player.moving:
		enemy_walker_spawn.position.x += enemy_distance
		var snake = snake_scene.instantiate()
		snake.position = enemy_walker_spawn.position
		snake.player_position = player.position
		snake.player_speed = player_speed
		snake.linear_velocity = Vector2(player_speed, 0)
		add_child(snake)
		set_config_body(snake)
