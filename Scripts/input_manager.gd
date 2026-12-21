class_name InputManager
extends Node2D

# TODO: CardManager and InputManager are highly coupled

const COLLISION_MASK_CARD: int = 0b1
const COLLISION_MASK_CARD_SLOT: int = 0b10
const COLLISION_MASK_HERO: int = 0b1000

var card_manager: CardManager


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	card_manager = $"../CardManager"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _input(event) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return

	if not (event.is_pressed()):
		if card_manager.card_being_dragged:
			card_manager.finish_drag()
		elif card_manager.attacker:
			card_manager.finish_attack()
		return

	var card: Card = raycast_check_for_node(COLLISION_MASK_CARD)
	if card and card.on_board:
		card_manager.start_attack(card)
	elif card:
		card_manager.start_drag(card)


# TODO: get_global_mouse_position() replace with some kind of click position
func raycast_check_for_node(collision_mask: int) -> Node2D:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var parameters: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = collision_mask
	var result: Array[Dictionary] = space_state.intersect_point(parameters)
	if result.size() > 0:
		var nodes: Array[Node2D] = []
		nodes.assign(
			result.map(
				func(node):
					return node.collider.get_parent(),
			)
		)
		return get_node_with_highest_z_index(nodes)
	return null


func get_node_with_highest_z_index(nodes: Array[Node2D]) -> Node2D:
	return nodes.reduce(
		func(accum: Node2D, node: Node2D):
			return node if (accum == null or node.z_index > accum.z_index) else accum,
	)
