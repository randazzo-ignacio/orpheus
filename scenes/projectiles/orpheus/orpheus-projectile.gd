extends Area2D

var speed = 600
var player_speed = 400
var destination = Vector2(0,0)

func _physics_process(delta):
	position += (destination - position).normalized() * speed * delta
	position.x += player_speed * delta

func _ready():
	pass

func _process(delta):
	pass

func _on_body_entered(body):
	queue_free()
