class_name CardManager
extends Node2D
## Drags Hand Cards with the mouse, draws the Attack arrow from Board Minions, and highlights the hovered
## Hand Card. It doesn't decide what a drop or an Attack does.

signal drag_started(card: Card)
## hero_view and card_slot are what's under the mouse, or null.
signal card_dropped(card: Card, hero_view: HeroView, card_slot: CardSlot)
## Pressed on a Board Minion. A listener calls cancel_attack() if it can't attack.
signal attack_started(attacker: Card)
## hero_view and card_slot are what's under the mouse on release, or null.
signal attack_dropped(attacker: Card, hero_view: HeroView, card_slot: CardSlot)

const ARROW_COLOR: Color = Color(0.9, 0.2, 0.15)

var screen_size: Vector2
var card_being_dragged: Card
## The Board Minion an Attack is being aimed from, if any.
var attacker: Card
var is_hovering_on_card: bool = false

var player_hand: PlayerHand
var input_manager: InputManager
var arrow: Line2D
var arrow_head: Polygon2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	player_hand = $"../PlayerHand"
	input_manager = $"../InputManager"
	arrow = Line2D.new()
	arrow.width = 8.0
	arrow.default_color = ARROW_COLOR
	arrow.z_index = 100
	arrow.visible = false
	add_child(arrow)
	arrow_head = Polygon2D.new()
	arrow_head.polygon = PackedVector2Array([Vector2(12, 0), Vector2(-12, -14), Vector2(-12, 14)])
	arrow_head.color = ARROW_COLOR
	arrow.add_child(arrow_head)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if attacker:
		var from: Vector2 = attacker.position
		var to: Vector2 = get_global_mouse_position()
		arrow.points = PackedVector2Array([from, to])
		arrow_head.position = to
		arrow_head.rotation = (to - from).angle()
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


func start_attack(card: Card) -> void:
	attacker = card
	attack_started.emit(card)
	if attacker:
		arrow.visible = true


func cancel_attack() -> void:
	attacker = null
	arrow.visible = false


## Lets go of the Attack arrow. Whoever handles attack_dropped decides whether the Attack happens.
func finish_attack() -> void:
	var card: Card = attacker
	cancel_attack()
	var hero_view: HeroView = input_manager.raycast_check_for_node(input_manager.COLLISION_MASK_HERO)
	var card_slot: CardSlot = input_manager.raycast_check_for_node(input_manager.COLLISION_MASK_CARD_SLOT)
	attack_dropped.emit(card, hero_view, card_slot)


func on_hovered_over_card(card: Card) -> void:
	if is_hovering_on_card or card.on_board:
		return

	is_hovering_on_card = true
	highlight_card(card, true)


func on_hovered_off_card(card: Card) -> void:
	if card_being_dragged or card.on_board:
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
	if card.on_board:
		return
	if not hovered:
		card.scale = Vector2(1.0, 1.0)
		card.z_index = 1
		return

	card.scale = Vector2(1.05, 1.05)
	card.z_index = 2
