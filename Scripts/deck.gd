class_name Deck
extends Node2D

enum Cards {
	SLASH,
	KNIGHT,
}

enum CardType {
	SPELL,
	MINION,
}

const cards_to_card_type: Dictionary = {
	Cards.SLASH: CardType.SPELL,
	Cards.KNIGHT: CardType.MINION,
}

const cards_to_resource: Dictionary = {
	Cards.SLASH: preload("res://Cards/slash_attack.tres"),
	Cards.KNIGHT: preload("res://Cards/knight.tres"),
}

const card_scene: PackedScene = preload("res://Scenes/Card.tscn")

var player_deck: Array[Cards] = [Cards.SLASH, Cards.KNIGHT]

var card_manager: CardManager
var player_hand: PlayerHand


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	card_manager = $"../CardManager"
	player_hand = $"../PlayerHand"

	# So cards appear to come from the top of the deck
	$Sprite2D.z_index = -2

	$RichTextLabel.z_index = -1
	$RichTextLabel.text = str(player_deck.size())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func draw_card():
	var card_drawn: Cards = player_deck.pop_front()

	if player_deck.size() == 0:
		$Area2D/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
		$RichTextLabel.visible = false

	$RichTextLabel.text = str(player_deck.size())

	var new_card: Card = card_scene.instantiate()
	new_card.card_data = cards_to_resource[card_drawn]
	card_manager.add_child(new_card)
	player_hand.add_card_to_hand(new_card)

	new_card.card_flip()
