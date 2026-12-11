extends CharacterBody2D

signal scored(player_id) # REMINDER: child emits signal to parent, parent listens to signal.

const BOUNCE_SEPARATION_PX = 2.0

@export var speed = 100 # How fast the ball will move (pixels/sec).

var direction = Vector2.ZERO # TODO: Initialization is redundant. Leave only declaration.

var screen_size # Size of the game window.

# According to SRP, every game object is responsible of its internal logic and its movement.
func calculate_start_direction():
	var direction_x = [-1, 1].pick_random()  # Either -1 (left) or 1 (right).

	# A random number between -0.5 and 0.5, to avoid that the angle becomes too steep.
	var direction_y = randf_range(-0.5, 0.5) 
	
	# normalized() makes the Vector2 of length 1, to keep the direction constant.
	direction = Vector2(direction_x, direction_y).normalized() 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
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
		# If hitting the paddle, basic bounce:
		if collider.global_position.x < screen_size.x / 2:
			# Left paddle: the ball always goes right.
			direction.x = abs(direction.x)  
		else:
			# Right paddle: the ball always goes left.
			direction.x = -abs(direction.x) 
		# If ball touches top or bottom of the paddle, push it away vertically to avoid the ball 
		# staying stuck.
		if normal.y: direction.y = sign(normal.y) * abs(direction.y)

		# Move the ball in the new direction.
		global_position += direction * BOUNCE_SEPARATION_PX
		
		direction = direction.normalized()
	elif normal == Vector2.ZERO:
		# If hitting a wall, invert direction on the Y-axis.
		direction.y = -direction.y 
	else:
		# Mirror bounce and avoids round-errors on direction's length.
		direction = direction.bounce(normal).normalized() 
		global_position += direction * BOUNCE_SEPARATION_PX
	
	var push = normal if normal != Vector2.ZERO else direction  # Calculate push from the surface.
	
	# Separate the ball with push so that at the following frame it doesn't touch the same collider 
	# again.
	global_position += push.normalized() * BOUNCE_SEPARATION_PX 

# What happens everytime the ball exits the screen.
func _on_visible_on_screen_notifier_2d_screen_exited():
	if global_position.x > screen_size.x: scored.emit(1)
	if global_position.x < 0:             scored.emit(2)
