extends GdUnitTestSuite
## Battle turn flow and drawing (design rules 2-4 and 12).

const SEED: int = 1234


func test_start_gives_player_five_cards_and_three_energy() -> void:
	var battle := _battle(10, 10)

	assert_bool(battle.start()).is_true()

	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(5)
	assert_int(battle.deck_count(Battle.SideId.PLAYER)).is_equal(5)
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(3)


func test_player_takes_first_turn() -> void:
	var battle := _battle(10, 10)
	var turns_started: Array = []
	battle.turn_started.connect(func(side: Battle.SideId) -> void: turns_started.append(side))

	battle.start()

	assert_int(battle.active_side()).is_equal(Battle.SideId.PLAYER)
	assert_array(turns_started).is_equal([Battle.SideId.PLAYER])
	assert_array(battle.hand(Battle.SideId.ENEMY)).is_empty()


func test_end_turn_discards_hand_and_passes_turn() -> void:
	var battle := _battle(10, 10)
	battle.start()
	var discarded: Array = []
	battle.card_discarded.connect(
		func(side: Battle.SideId, card: CardData) -> void: discarded.append([side, card])
	)
	var turns_ended: Array = []
	battle.turn_ended.connect(func(side: Battle.SideId) -> void: turns_ended.append(side))

	assert_bool(battle.end_turn()).is_true()

	assert_array(battle.hand(Battle.SideId.PLAYER)).is_empty()
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(5)
	assert_int(discarded.size()).is_equal(5)
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(0)
	assert_array(turns_ended).is_equal([Battle.SideId.PLAYER])
	assert_int(battle.active_side()).is_equal(Battle.SideId.ENEMY)


func test_next_turn_refills_energy_and_draws_five() -> void:
	var battle := _battle(15, 10)
	battle.start()
	battle.end_turn()

	battle.end_turn()

	assert_int(battle.active_side()).is_equal(Battle.SideId.PLAYER)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(5)
	assert_int(battle.deck_count(Battle.SideId.PLAYER)).is_equal(5)
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(5)
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(3)


func test_enemy_follows_same_draw_and_energy_rules() -> void:
	var battle := _battle(10, 10)
	battle.start()

	battle.end_turn()

	assert_int(battle.hand(Battle.SideId.ENEMY).size()).is_equal(5)
	assert_int(battle.deck_count(Battle.SideId.ENEMY)).is_equal(5)
	assert_int(battle.energy(Battle.SideId.ENEMY)).is_equal(3)

	battle.end_turn()

	assert_array(battle.hand(Battle.SideId.ENEMY)).is_empty()
	assert_int(battle.discard_count(Battle.SideId.ENEMY)).is_equal(5)
	assert_int(battle.energy(Battle.SideId.ENEMY)).is_equal(0)


func test_draw_reshuffles_discard_pile_when_deck_runs_out_mid_draw() -> void:
	var battle := _battle(7, 10)
	battle.start()
	var first_hand := battle.hand(Battle.SideId.PLAYER)
	battle.end_turn()
	var reshuffles: Array = []
	battle.deck_reshuffled.connect(func(side: Battle.SideId) -> void: reshuffles.append(side))

	battle.end_turn()

	# The 2 Cards left in the Deck are drawn first, then 3 from the reshuffled Discard Pile.
	var hand := battle.hand(Battle.SideId.PLAYER)
	assert_array(reshuffles).is_equal([Battle.SideId.PLAYER])
	assert_int(hand.size()).is_equal(5)
	assert_int(hand.filter(func(card: CardData) -> bool: return card in first_hand).size()).is_equal(3)
	assert_int(battle.deck_count(Battle.SideId.PLAYER)).is_equal(2)
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(0)


func test_draw_fewer_when_deck_and_discard_pile_are_empty() -> void:
	var battle := _battle(3, 10)
	var reshuffles: Array = []
	battle.deck_reshuffled.connect(func(side: Battle.SideId) -> void: reshuffles.append(side))

	battle.start()

	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(3)
	assert_int(battle.deck_count(Battle.SideId.PLAYER)).is_equal(0)
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(0)
	assert_array(reshuffles).is_empty()


func test_same_seed_gives_same_shuffle() -> void:
	var first := _battle(10, 10)
	var second := _battle(10, 10)
	first.start()
	second.start()
	first.end_turn()
	second.end_turn()

	for side: Battle.SideId in [Battle.SideId.PLAYER, Battle.SideId.ENEMY]:
		var hand := _names(first.hand(side))
		assert_array(hand).is_equal(_names(second.hand(side)))
		# Both Decks are shuffled at the start, so the Hand isn't simply the first 5 Cards listed.
		var prefix: String = "P" if side == Battle.SideId.PLAYER else "E"
		var unshuffled: Array = range(5).map(func(i: int) -> String: return "%s%d" % [prefix, i])
		assert_array(hand).is_not_equal(unshuffled)


func test_end_turn_before_start_and_second_start_are_rejected() -> void:
	var battle := _battle(10, 10)

	assert_bool(battle.end_turn()).is_false()
	assert_array(battle.hand(Battle.SideId.PLAYER)).is_empty()
	assert_array(battle.hand(Battle.SideId.ENEMY)).is_empty()

	battle.start()

	assert_bool(battle.start()).is_false()
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(5)
	assert_int(battle.deck_count(Battle.SideId.PLAYER)).is_equal(5)


## A Battle whose Decks hold the given numbers of distinct test Cards.
func _battle(player_cards: int, enemy_cards: int, seed: int = SEED) -> Battle:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return Battle.new(_deck_list("P", player_cards), _deck_list("E", enemy_cards), rng)


func _deck_list(prefix: String, count: int) -> DeckList:
	var deck_list := DeckList.new()
	for i in count:
		var card := CardData.new()
		card.card_name = "%s%d" % [prefix, i]
		deck_list.cards.append(card)
	return deck_list


func _names(cards: Array[CardData]) -> Array:
	return cards.map(func(card: CardData) -> String: return card.card_name)
