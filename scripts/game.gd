extends Node2D

const CPU_SCRIPT    := preload("res://scripts/cpu.gd")
const PADDLE_SCRIPT := preload("res://scripts/paddle.gd")

# REMINDER: parent can access children's members.
# @onready marks the property as assigned when the node is ready. Useful to avoid magic paths.
@onready var bounce_paddle_audio := $BouncePaddle
@onready var bounce_wall_audio   := $BounceWall
@onready var game_end_audio      := $GameEnd
@onready var hud                 := $HUD
@onready var paddle1             := $Paddle1
@onready var paddle2             := $Paddle2
@onready var score_audio         := $Score
@onready var start_position      := $StartPosition

var ball   := preload("res://prefabs/ball.tscn")

var ball_instance: Ball
var score1:        int
var score2:        int

func initialize_scores() -> void:
	score1 = 0
	score2 = 0
	hud.update_score(score1, score2)

func reset_ball() -> void:
	# Set the ball at the center.
	ball_instance.global_position = start_position.global_position
	ball_instance.calculate_start_direction()

func apply_mode() -> void:
	var vs_cpu: bool = get_tree().get_meta(Consts.META_VS_CPU, false) # false is a fallback value.
	if get_tree().has_meta(Consts.META_VS_CPU): get_tree().remove_meta(Consts.META_VS_CPU)
	
	paddle2.set_script(CPU_SCRIPT if vs_cpu else PADDLE_SCRIPT)
	paddle2.setup()

func reset_game() -> void:
	initialize_scores()
	get_tree().paused = false
	ball_instance = ball.instantiate()
	
	# Observe the signal scored of the ball and act accordingly.
	ball_instance.scored.connect(_on_ball_scored) 
	ball_instance.bounce_paddle.connect(_on_bounce_paddle)
	ball_instance.bounce_wall.connect(_on_bounce_wall)
	
	add_child(ball_instance)
	reset_ball()
	
	hud.game_end_layer.hide()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	apply_mode()
	reset_game()
	
	hud.game_restarted.connect(_on_game_restarted)
	hud.game_won.connect(_on_game_won)

func _on_bounce_paddle() -> void: bounce_paddle_audio.play()

func _on_bounce_wall() -> void: bounce_wall_audio.play()

func _on_ball_scored(player_id: Player.Id) -> void:
	score_audio.play()
	
	match player_id:
		Player.Id.PLAYER_1: score1 += 1
		Player.Id.PLAYER_2: score2 += 1
	
	hud.update_score(score1, score2) 
	reset_ball()

func _on_game_restarted() -> void: reset_game()

func _on_game_won() -> void: 
	game_end_audio.play()
	
	get_tree().paused = true
	remove_child(ball_instance)

# Draws the net.
func _draw() -> void:
	var net_width := 8.0
	var net_dash  := 12.0
	var screen_size := get_viewport_rect().size
	var line_start := Vector2(screen_size.x / 2.0, 0)
	var line_end   := Vector2(screen_size.x / 2.0, screen_size.y)
	draw_dashed_line(line_start, line_end, Color.WHITE, net_width, net_dash)
