class_name BattleEndScreen
extends Control
## Covers the Battle once it's over, shows who won, and offers Play Again.

signal play_again_pressed

@onready var result_label: Label = $ResultLabel
@onready var play_again_button: Button = $PlayAgainButton


func _ready() -> void:
	play_again_button.pressed.connect(play_again_pressed.emit)


func show_result(player_won: bool) -> void:
	result_label.text = "You Win!" if player_won else "You Lose"
	show()
