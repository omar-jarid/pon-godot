extends CanvasLayer

@onready var score_label_1 = $Score1
@onready var score_label_2 = $Score2

func update_score(score1: int, score2: int) -> void:
	score_label_1.text = str(score1)
	score_label_2.text = str(score2)
