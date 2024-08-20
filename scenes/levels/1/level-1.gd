extends Node

@export var game_config_scene :PackedScene
@onready var game_config = game_config_scene.instantiate()
@export var spider_scene :PackedScene
@export var bat_scene :PackedScene
@export var spawn_bats = false
@export var projectile_rotation = -PI/4
@onready var boss = $Charon
@onready var enemy_timer = $enemy_timer
@onready var bat_timer = $bat_timer
@onready var player = $Player
@onready var enemy_walker_spawn = $enemy_walker_spawn
@onready var enemy_flying_spawn = $enemy_flying_spawn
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
	player.start_moving()
	enemy_timer.start()
	bat_timer.start()
	
func game_over():
	enemy_timer.stop()
	get_parent().load_level(get_parent().level1, false)

func win():
	queue_free()
	get_parent().load_level_cinematic(get_parent().menu, get_parent().ending)
	#get_parent().load_level(get_parent().level2, false)

func set_configs():
	set_config_body(player)
	player_speed = 2400 if game_config.debug_mode else 400

func set_config_body(body):
	body.easy_mode = game_config.easy_mode
	body.debug_mode = game_config.debug_mode
	body.update_configs()

func check_boss_location():
	if (player.position.x >= player_end.position.x):
		boss.start_firing()
		if (player.moving): player.stop_moving()
		return true
	else: 
		return false

func _ready():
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
		enemy_flying_spawn.position.x += enemy_distance
		enemy_walker_spawn.position.x += enemy_distance
		if spawn_bats:
			var bat = bat_scene.instantiate()
			bat.position = enemy_flying_spawn.position
			var player_velocity = Vector2(player_speed, 0.0)
			var bat_velocity = (player.position - bat.position).normalized() * player_speed
			bat.linear_velocity = bat_velocity + player_velocity
			add_child(bat)
			set_config_body(bat)
		else:
			var spider = spider_scene.instantiate()
			spider.position = enemy_walker_spawn.position
			add_child(spider)
			set_config_body(spider)


func _on_bat_timer_timeout():
	print("spawn_bats")
	spawn_bats = true
