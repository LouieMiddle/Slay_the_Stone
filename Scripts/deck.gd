class_name Deck
extends Node2D

const card_scene: PackedScene = preload("res://Scenes/Card.tscn")

## The Cards this Deck starts with, drawn top (first) to bottom.
@export var deck_list: DeckList = preload("res://Cards/player_starting_deck.tres")

var player_deck: Array[CardData] = []

var card_manager: CardManager
var player_hand: PlayerHand


func _ready() -> void:
	card_manager = $"../CardManager"
	player_hand = $"../PlayerHand"

	# Copy, so drawing never changes the shared DeckList resource
	player_deck = deck_list.cards.duplicate()

	# So cards appear to come from the top of the deck
	$Sprite2D.z_index = -2

	$RichTextLabel.z_index = -1
	$RichTextLabel.text = str(player_deck.size())


func draw_card() -> void:
	var card_drawn: CardData = player_deck.pop_front()

	if player_deck.size() == 0:
		$Area2D/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
		$RichTextLabel.visible = false

	$RichTextLabel.text = str(player_deck.size())

	var new_card: Card = card_scene.instantiate()
	new_card.card_data = card_drawn
	card_manager.add_child(new_card)
	player_hand.add_card_to_hand(new_card)

	new_card.card_flip()
