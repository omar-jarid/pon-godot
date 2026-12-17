class_name Ball

extends CharacterBody2D

signal bounce_paddle
signal bounce_wall
signal scored(player_id) # REMINDER: child emits signal to parent, parent listens to signal.

const MAX_BOUNCE_ANGLE := deg_to_rad(60) # 60° is the classic Pong bounce angle.

const BOTTOM_EDGE := 1
const TOP_EDGE    := -1

@export var speed := 200 # How fast the ball will move (pixels/sec).

var direction: Vector2

# According to SRP, every game object is responsible of its internal logic and its movement.
func calculate_start_direction() -> void:
	var direction_x: int = [-1, 1].pick_random()  # Either -1 (left) or 1 (right).
	
	# A random number between -0.5 and 0.5, to avoid that the angle becomes too steep.
	var direction_y := randf_range(-0.5, 0.5) 
	
	# normalized() makes direction a unit vector, to keep the direction constant.
	direction = Vector2(direction_x, direction_y).normalized()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group(Consts.GROUP_BALL)
	calculate_start_direction()

# Push the ball so that at the following frame it doesn't touch the same collider again.
func push_ball(dir: Vector2, separation_px: float = 2.0) -> void: 
	global_position += dir * separation_px

# Called 60 times per second. delta is about 0.0167 seconds.
func _physics_process(delta: float) -> void:
	var collision := move_and_collide(direction * speed * delta)
	if not collision: return
	
	# collider is the Node hit by the collision (the paddle in our case).
	var collider := collision.get_collider() 
	
	# normal is the unit vector perpendicular to the hit surface pointing OUT of collider.
	var normal := collision.get_normal()   
	
	if collider.is_in_group(Consts.GROUP_PADDLES) and abs(normal.x) > abs(normal.y):
		# HITTING THE PADDLE
		bounce_paddle.emit()
		
		# Which side is the paddle on? normal.x points away from the paddle surface.
		var side := 1 if normal.x >= 0 else -1
		
		# Where on the paddle did we hit?
		var offset: float = global_position.y - collider.collision_shape.global_position.y
		offset = clamp(offset / collider.half_height, TOP_EDGE, BOTTOM_EDGE)
		
		# Bounce angle: center hit -> shallow, edge hit -> steep.
		direction = Vector2(side, tan(offset * MAX_BOUNCE_ANGLE)).normalized()
	elif normal == Vector2.ZERO:		
		# Invert direction on the Y-axis.
		direction.y = -direction.y 
	else:
		# HITTING A WALL
		bounce_wall.emit()
		
		# Mirror bounce and avoids round-errors on direction's length.
		direction = direction.bounce(normal).normalized()
		
	push_ball(direction)

# What happens everytime the ball exits the screen.
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if global_position.x > get_viewport_rect().size.x: scored.emit(Player.Id.PLAYER_1)
	if global_position.x < 0:                          scored.emit(Player.Id.PLAYER_2)
