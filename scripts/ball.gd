extends RigidBody2D

@export var speed = 400 # How fast the ball will move (pixels/sec).

var direction = Vector2.ZERO

var screen_size # Size of the game window.

# According to SRP, every game object is responsible of its internal logic and its movement.
func calculate_start_direction():
	var direction_x = [-1, 1].pick_random()
	var direction_y = randf_range(-0.5, 0.5)
	return Vector2(direction_x, direction_y).normalized()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size # Vector2.
	
	direction = calculate_start_direction()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += direction * speed * delta

# What happens everytime the ball exits the screen.
func _on_visible_on_screen_notifier_2d_screen_exited():
	# Delete the ball.
	queue_free()
	
	# Assign a score to the player according to which side the ball exits (left or right).
