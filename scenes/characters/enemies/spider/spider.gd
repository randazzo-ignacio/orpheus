extends RigidBody2D

@onready var debug = $DEBUG

func _ready():
	pass

func _process(_delta):
	debug.text = str(self.linear_velocity)

func print_test(text):
	print("spider print test: " + text)

func _on_body_entered(body):
	print("spider print")
	body.print_test()
	queue_free()
