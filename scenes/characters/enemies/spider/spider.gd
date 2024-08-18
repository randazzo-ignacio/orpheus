extends RigidBody2D

@onready var debug = $DEBUG

func _ready():
	pass

func _process(_delta):
	debug.text = str(self.linear_velocity)
