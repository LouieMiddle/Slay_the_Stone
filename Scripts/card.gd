class_name Card
extends Node2D

signal hovered
signal hovered_off

@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D
@onready var name_label: RichTextLabel = $NameLabel
@onready var cost_label: RichTextLabel = $CostLabel
@onready var card_container: MarginContainer = $CardContainer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var card_data: CardData:
	set(value):
		card_data = value
		if is_node_ready():
			update_ui()

var position_in_hand: Vector2
## A Minion's Card on the Board: pressing it starts an Attack instead of a drag, and it ignores hover.
var on_board: bool = false
var body: CardBody


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_parent().connect_card_signals(self)
	update_ui()


func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)


func update_ui() -> void:
	if card_data == null:
		return

	name_label.text = card_data.card_name
	cost_label.text = str(card_data.cost)

	# Swap in the body scene for this card's type (Spell, Minion, ...)
	if body != null:
		body.queue_free()
	body = card_data.get_body_scene().instantiate()
	card_container.add_child(body)
	body.setup(card_data)


func card_flip() -> void:
	animation_player.play("card_flip")
	if body != null:
		body.card_flip()
