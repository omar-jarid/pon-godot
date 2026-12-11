extends CharacterBody2D

const BOUNCE_SEPARATION_PX = 2.0

@export var speed = 100 # How fast the ball will move (pixels/sec).

var direction = Vector2.ZERO

var screen_size # Size of the game window.

# According to SRP, every game object is responsible of its internal logic and its movement.
func calculate_start_direction():
	var direction_x = [-1, 1].pick_random()  # Either -1 (left) or 1 (right).
	# A random number between -0.5 and 0.5, to avoid that the angle becomes too steep.
	var direction_y = randf_range(-0.5, 0.5) 
	
	# normalized() makes the Vector2 of length 1, to keep the direction constant.
	return Vector2(direction_x, direction_y).normalized() 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	direction   = calculate_start_direction()
	screen_size = get_viewport_rect().size # Vector2.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var collision = move_and_collide(direction * speed * delta)
	if not collision: return
	
	# collider is the Node hit by the collision (the paddle in our case).
	var collider = collision.get_collider() 
	
	# normal is the unit vector perpendicular to the hit surface pointing OUT of collider.
	var normal = collision.get_normal()   
	
	if collider.is_in_group("paddles"):
		# If hitting the paddle, basic bounce: invert direction on the X-axis.
		direction.x = -direction.x 
	elif normal == Vector2.ZERO:
		# If hitting a wall, invert direction on the Y-axis.
		direction.y = -direction.y 
	else:
		# Mirror bounce and avoids round-errors on direction's length.
		direction = direction.bounce(normal).normalized() 
	
	var push = normal if normal != Vector2.ZERO else direction  # Calculate push from the surface.
	
	# Separate the ball with push so that at the following frame it doesn't touch the same collider 
	# again.
	global_position += push.normalized() * BOUNCE_SEPARATION_PX 

# What happens everytime the ball exits the screen.
func _on_visible_on_screen_notifier_2d_screen_exited():
	# Destroy the ball.
	queue_free()
	
	# Assign a score to the player according to which side the ball exits (left or right).
