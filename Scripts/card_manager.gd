class_name CardManager
extends Node2D
## Drags Hand Cards with the mouse and highlights the hovered one. It doesn't decide what a drop does.

signal drag_started(card: Card)
## hero_view and card_slot are what's under the mouse, or null.
signal card_dropped(card: Card, hero_view: HeroView, card_slot: CardSlot)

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


func start_drag(card: Card) -> void:
	card_being_dragged = card
	card_being_dragged.scale = Vector2(1.0, 1.0)
	drag_started.emit(card)


## Lets go of the dragged Card. Whoever handles card_dropped decides whether it is played or springs back.
func finish_drag() -> void:
	var card: Card = card_being_dragged
	card.scale = Vector2(1.05, 1.05)
	card_being_dragged = null
	var hero_view: HeroView = input_manager.raycast_check_for_node(input_manager.COLLISION_MASK_HERO)
	var card_slot: CardSlot = input_manager.raycast_check_for_node(input_manager.COLLISION_MASK_CARD_SLOT)
	card_dropped.emit(card, hero_view, card_slot)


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
