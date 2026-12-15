class_name Paddle

extends CharacterBody2D # Our paddle is a Node2D, specifically a CharacterBody2D.

# The @export annotation makes the variable editable in the Inspector.
@export var player_id := Player.Id.PLAYER_1
@export var speed     := 400 # How fast the player will move (pixels/sec).

var collision_shape: CollisionShape2D
var half_height:     float
var down_action:     StringName
var up_action:       StringName

func setup() -> void:
	collision_shape = $CollisionShape2D
	half_height     = collision_shape.shape.size.y / 2.0
	down_action     = &"move_down_p1" if player_id == Player.Id.PLAYER_1 else &"move_down_p2"
	up_action       = &"move_up_p1"   if player_id == Player.Id.PLAYER_1 else &"move_up_p2"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group(Consts.GROUP_PADDLES)
	setup()

func move(direction_y: float) -> void:
	velocity = Vector2.ZERO # Reset: velocity persists between frames.
	velocity.y = direction_y * speed

	# Constrain position on the Y-axis within top and bottom walls.
	move_and_slide()

# Called 60 times per second. delta is preceded by _ because we don't need to use it this time.
func _physics_process(_delta: float) -> void:
	var direction_y := Input.get_axis(up_action, down_action)
	move(direction_y)
