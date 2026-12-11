extends Node2D

var ball = preload("res://prefabs/ball.tscn") # Preload the ball.

var ball_instance
var score1
var score2
var screen_size

func initialize_scores():
	score1 = 0
	score2 = 0

func reset_ball():
	# Set the ball at the center.
	ball_instance.global_position = $StartPosition.global_position 	

	# Calculate the start direction.
	ball_instance.calculate_start_direction()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	initialize_scores()
	screen_size = get_viewport_rect().size # Vector2.

	ball_instance = ball.instantiate()            # Instantiate the ball.
	ball_instance.scored.connect(_on_ball_scored) # Observe the signal scored of the ball and act accordingly.
	add_child(ball_instance)                      # Add it as a child of this node.

	reset_ball()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_ball_scored(player_id):
	# Assign a score to the player according to which side the ball exits (left or right).
	if player_id == 1: score1 += 1
	if player_id == 2: score2 += 1

	$HUD.update_score(score1, score2) # REMINDER: parent can access children's members.

	reset_ball()
