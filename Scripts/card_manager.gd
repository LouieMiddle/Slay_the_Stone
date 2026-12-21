class_name CardManager
extends Node2D

var screen_size: Vector2
var card_being_dragged: Card
var is_hovering_on_card: bool = false

var player_hand: PlayerHand
var input_manager: InputManager


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	player_hand = $"../PlayerHand"
	input_manager = $"../InputManager"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not card_being_dragged:
		return

	var mouse_pos: Vector2 = get_global_mouse_position()
	card_being_dragged.position = Vector2(
		clamp(mouse_pos.x, 0, screen_size.x),
		clamp(mouse_pos.y, 0, screen_size.y),
	)


func connect_card_signals(card: Card) -> void:
	card.connect("hovered", on_hovered_over_card)
	card.connect("hovered_off", on_hovered_off_card)


func start_drag(card: Card):
	card_being_dragged = card
	card_being_dragged.scale = Vector2(1.0, 1.0)


func finish_drag():
	card_being_dragged.scale = Vector2(1.05, 1.05)
	var card_slot_found: CardSlot = input_manager.raycast_check_for_node(
		input_manager.COLLISION_MASK_CARD_SLOT
	)
	if card_slot_found and not card_slot_found.card_in_slot:
		card_being_dragged.position = card_slot_found.position
		card_being_dragged.collision_shape.disabled = true
		card_slot_found.card_in_slot = true
		card_being_dragged.card_slot = card_slot_found

		player_hand.remove_card_from_hand(card_being_dragged)
		player_hand.update_hand_positions()
	else:
		player_hand.animate_card_to_position(
			card_being_dragged,
			card_being_dragged.position_in_hand,
		)
	card_being_dragged = null


func on_hovered_over_card(card: Card) -> void:
	if is_hovering_on_card:
		return

	is_hovering_on_card = true
	highlight_card(card, true)


func on_hovered_off_card(card: Card) -> void:
	if card_being_dragged:
		return

	highlight_card(card, false)
	var new_card_hovered: Card = input_manager.raycast_check_for_node(
		input_manager.COLLISION_MASK_CARD
	)
	if new_card_hovered:
		highlight_card(new_card_hovered, true)
	else:
		is_hovering_on_card = false


func highlight_card(card: Card, hovered: bool) -> void:
	if not hovered:
		card.scale = Vector2(1.0, 1.0)
		card.z_index = 1
		return

	card.scale = Vector2(1.05, 1.05)
	card.z_index = 2
