extends CanvasLayer

signal game_restarted
signal game_won

@export_file("*.tscn") var main_menu_scene: String

@onready var score_label_1 := $Score1
@onready var score_label_2 := $Score2

@onready var game_end_layer           := $GameEndLayer
@onready var message_label            := $GameEndLayer/CenterContainer/MarginContainer/Message
@onready var restart_game_button      := $GameEndLayer/RestartGame
@onready var back_to_main_menu_button := $GameEndLayer/BackToMainMenu

func _on_restart_game_button_pressed() -> void: game_restarted.emit()

func _on_back_to_main_menu_button_pressed() -> void: 
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)

func _ready() -> void:
	restart_game_button.grab_focus()
	restart_game_button.pressed.connect(_on_restart_game_button_pressed)
	back_to_main_menu_button.pressed.connect(_on_back_to_main_menu_button_pressed)

func declare_winner(message: String) -> void: 
	game_end_layer.show() # The children buttons are clickable only when this parent isn't hidden.
	message_label.text = message
	game_won.emit()

func check_winner(score1: int, score2: int) -> void:
	var max_score := 11

	if score1 == max_score:
		declare_winner(tr("PLAYER_1_WINS"))
	elif score2 == max_score:
		declare_winner(tr("PLAYER_2_WINS"))

func update_score(score1: int, score2: int) -> void:
	score_label_1.text = str(score1)
	score_label_2.text = str(score2)
	check_winner(score1, score2)

func handle_pc_input() -> void:
	if restart_game_button.has_focus(): 
		_on_restart_game_button_pressed()
	elif back_to_main_menu_button.has_focus(): 
		_on_back_to_main_menu_button_pressed()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"): handle_pc_input()
