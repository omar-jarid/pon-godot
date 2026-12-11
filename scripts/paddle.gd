extends CharacterBody2D # Our paddle is a Node2D, specifically a CharacterBody2D.

# The @export annotation makes the variable editable in the Inspector.
@export var player_id = 1   # Whether it's player 1 or 2.
@export var speed     = 400 # How fast the player will move (pixels/sec).

var locked_x    # Lock the position on the X-axis when the ball bounces.
var paddle_size
var screen_size # Size of the game window.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	paddle_size = $ColorRect.size
	screen_size = get_viewport_rect().size # Vector2.
	
	add_to_group("paddles")
	locked_x = position.x

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# TODO: SEPARATE DIRECTION AND VELOCITY, AS IN THE BALL.
	var velocity = Vector2.ZERO # The player's movement vector.

	# Vary the y component of velocity according to player.
	if player_id == 1:
		if Input.is_action_pressed("move_up_p1"):   velocity.y -= 1
		if Input.is_action_pressed("move_down_p1"): velocity.y += 1
	elif player_id == 2:
		if Input.is_action_pressed("move_up_p2"):   velocity.y -= 1
		if Input.is_action_pressed("move_down_p2"): velocity.y += 1
	
	# Normalize velocity and multiply it by speed.
	if velocity.length() > 0: velocity = velocity.normalized() * speed

	position += velocity * delta # Update position accordingly.
	move_and_slide()             # Constrain position on the Y-axis within top and bottom walls.
	position.x = locked_x
