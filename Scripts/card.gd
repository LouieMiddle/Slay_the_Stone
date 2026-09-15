class_name Card
extends Node2D

signal hovered
signal hovered_off

@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D
@onready var name_label: RichTextLabel = $NameLabel
@onready var body_container: Container = $BodyContainer

@export var card_data: CardData:
	set(value):
		card_data = value
		if is_node_ready():
			update_ui()

var position_in_hand: Vector2


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_parent().connect_card_signals(self)
	update_ui()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)


func update_ui() -> void:
	if card_data == null:
		return

	name_label.text = card_data.card_name

	card_data.setup_body(body_container)
