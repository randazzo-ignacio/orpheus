extends RigidBody2D

@onready var debug = $DEBUG

func _ready():
	pass

func _process(_delta):
	debug.text = str(self.linear_velocity)


#func _on_body_entered(body):
#	queue_free()
