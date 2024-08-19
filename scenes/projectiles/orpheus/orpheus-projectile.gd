extends Area2D

var speed = 600
var player_speed = 400
var destination = Vector2(0,0)
var proj_scale = ""

func _physics_process(delta):
	position += (destination - position).normalized() * speed * delta
	position.x += player_speed * delta

func _ready():
	pass
	
func print_test():
	print("projectile print test")

func _process(_delta):
	pass

func _on_body_entered(body):
	print("projectile body enteder")
	body.print_test(proj_scale)
	queue_free()
