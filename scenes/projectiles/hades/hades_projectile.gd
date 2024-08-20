extends Area2D

var speed = 600
var destination = Vector2(0,0)

func _physics_process(delta):
	position += (destination - position).normalized() * speed * delta

func _ready():
	pass

func _process(_delta):
	pass

func _on_body_entered(_body):
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	queue_free()
