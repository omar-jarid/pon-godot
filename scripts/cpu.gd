extends Paddle

@export var error_margin     := 20.0 # Pixels of intentional imperfection.
@export var max_speed_factor := 0.8  # Fraction of player speed.
@export var reaction_delay   := 0.15 # Seconds between "decisions".

var ball: Ball

var timer    := 0.0
var target_y := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	ball = get_tree().get_first_node_in_group(Consts.GROUP_BALL)

func _physics_process(delta: float) -> void:
	if not ball:
		ball = get_tree().get_first_node_in_group(Consts.GROUP_BALL)
		if not ball: return
	
	timer -= delta
	if timer <= 0.0:
		timer = reaction_delay
		target_y = ball.global_position.y + randf_range(-error_margin, error_margin)
		
	var direction_y = clamp((target_y - global_position.y) / 50.0, -1.0, 1.0)
	move(direction_y)
