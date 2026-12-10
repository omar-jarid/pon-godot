extends Node2D

var ball = preload("res://prefabs/ball.tscn") # Preload the ball.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var ball_instance = ball.instantiate() # Instantiate the ball.
	add_child(ball_instance)               # Add it as a child of this node.
	
	# Set the ball at the center.
	ball_instance.global_position = $StartPosition.global_position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
