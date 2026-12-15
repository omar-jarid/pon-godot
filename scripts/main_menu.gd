extends Control

@onready var one_player_button  := $Buttons/OnePlayer
@onready var two_players_button := $Buttons/TwoPlayers
@onready var quit_button        := $Buttons/Quit

func go_to_game(): get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_one_player_pressed() -> void:
	go_to_game()
	# TODO: Load CPU Script.

func _on_two_players_pressed() -> void:
	go_to_game()
	# TODO: Load Paddle Script.

func _on_quit_pressed() -> void: get_tree().quit()    

func _ready() -> void: 
	$Buttons.show()
	one_player_button.grab_focus()
	one_player_button.pressed.connect(_on_one_player_pressed)
	two_players_button.pressed.connect(_on_two_players_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func handle_pc_input() -> void:
	if one_player_button.has_focus(): 
		_on_one_player_pressed()
	elif two_players_button.has_focus(): 
		_on_two_players_pressed()
	elif quit_button.has_focus(): 
		_on_quit_pressed()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"): handle_pc_input()
