extends CharacterBody2D

@export var speed = 40 # How fast the ball will move (pixels/sec).

var direction = Vector2.ZERO

var screen_size # Size of the game window.

# According to SRP, every game object is responsible of its internal logic and its movement.
func calculate_start_direction():
	var direction_x = [-1, 1].pick_random()  # Either -1 (left) or 1 (right).
	var direction_y = randf_range(-0.5, 0.5) # A random number between -0.5 and 0.5, to avoid that the angle becomes too steep.
	
	return Vector2(direction_x, direction_y).normalized() # normalized() makes the Vector2 of length 1, to keep the direction constant.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	direction   = calculate_start_direction()
	screen_size = get_viewport_rect().size # Vector2.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var velocity = direction * speed * delta 
	position += velocity
	
	var collision = move_and_collide(velocity)

# What happens everytime the ball exits the screen.
func _on_visible_on_screen_notifier_2d_screen_exited():
	# Destroy the ball.
	queue_free()
	
	# Assign a score to the player according to which side the ball exits (left or right).
