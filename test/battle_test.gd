extends GdUnitTestSuite
## Battle turn flow, drawing, playing Cards, Attacks and winning (design rules 2-13).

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


func test_playing_a_card_spends_its_cost() -> void:
	var battle := _battle_of(_cards(10, _slash), _cards(10, _slash))
	battle.start()

	assert_bool(battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))).is_true()

	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(2)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(4)


func test_unaffordable_card_is_rejected_without_changing_state() -> void:
	var expensive := _slash()
	expensive.cost = 4
	var battle := _battle_of(_cards(10, func() -> SpellData: return expensive), _cards(10, _slash))
	battle.start()

	assert_bool(battle.can_play(0)).is_false()
	assert_bool(battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))).is_false()

	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(3)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(5)
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(0)
	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(30)


func test_damage_spell_reduces_block_before_health() -> void:
	var battle := _battle_of(_cards(10, _slash), _cards(10, _guard))
	battle.start()
	battle.end_turn()
	battle.play_card(0)
	battle.end_turn()
	var damage: Array = []
	battle.damage_taken.connect(
		func(target: BattleTarget, amount: int, blocked: int) -> void: damage.append([target.side, amount, blocked])
	)

	assert_bool(battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))).is_true()

	# 6 Damage into 5 Block: Block goes to 0 and Health drops by 1.
	assert_int(battle.hero_block(Battle.SideId.ENEMY)).is_equal(0)
	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(29)
	assert_array(damage).is_equal([[Battle.SideId.ENEMY, 6, 5]])


func test_block_spells_stack() -> void:
	var battle := _battle_of(_cards(10, _guard), _cards(10, _slash))
	battle.start()

	assert_bool(battle.play_card(0)).is_true()
	assert_bool(battle.play_card(0)).is_true()

	assert_int(battle.hero_block(Battle.SideId.PLAYER)).is_equal(10)


func test_block_resets_at_start_of_owners_turn() -> void:
	var battle := _battle_of(_cards(10, _guard), _cards(10, _slash))
	battle.start()
	battle.play_card(0)

	battle.end_turn()

	# Block lasts through the Enemy's Turn...
	assert_int(battle.hero_block(Battle.SideId.PLAYER)).is_equal(5)

	battle.end_turn()

	# ...and is gone when the player's next Turn starts.
	assert_int(battle.hero_block(Battle.SideId.PLAYER)).is_equal(0)


func test_played_spell_goes_to_discard_pile() -> void:
	var battle := _battle_of(_cards(10, _slash), _cards(10, _slash))
	battle.start()
	var played: Array = []
	battle.card_played.connect(
		func(side: Battle.SideId, hand_index: int, _card: CardData, _target: BattleTarget) -> void: played.append([side, hand_index])
	)

	battle.play_card(2, BattleTarget.hero(Battle.SideId.ENEMY))

	assert_array(played).is_equal([[Battle.SideId.PLAYER, 2]])
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(1)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(4)


func test_damage_spell_at_own_hero_is_rejected() -> void:
	var battle := _battle_of(_cards(10, _slash), _cards(10, _slash))
	battle.start()

	assert_bool(battle.play_card(0, BattleTarget.hero(Battle.SideId.PLAYER))).is_false()

	assert_int(battle.hero_health(Battle.SideId.PLAYER)).is_equal(30)
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(3)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(5)
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(0)


func test_damage_spell_without_target_is_rejected() -> void:
	var battle := _battle_of(_cards(10, _slash), _cards(10, _slash))
	battle.start()

	assert_bool(battle.play_card(0)).is_false()

	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(3)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(5)


func test_valid_targets_of_damage_spell_is_enemy_hero() -> void:
	var battle := _battle_of(_cards(5, _slash) + _cards(5, _guard), _cards(10, _slash))
	battle.start()

	for i in battle.hand(Battle.SideId.PLAYER).size():
		var targets: Array[BattleTarget] = battle.valid_targets(i)
		if battle.hand(Battle.SideId.PLAYER)[i].card_name == "Slash":
			assert_int(targets.size()).is_equal(1)
			assert_bool(targets[0].equals(BattleTarget.hero(Battle.SideId.ENEMY))).is_true()
		else:
			assert_array(targets).is_empty()


func test_battle_ends_when_enemy_hero_reaches_zero() -> void:
	var battle := _battle_of(_cards(10, _finisher.bind(30)), _cards(10, _slash))
	battle.start()
	var winners: Array = []
	battle.battle_ended.connect(func(winner: Battle.SideId) -> void: winners.append(winner))

	assert_bool(battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))).is_true()

	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(0)
	assert_bool(battle.is_over()).is_true()
	assert_int(battle.winner()).is_equal(Battle.SideId.PLAYER)
	assert_array(winners).is_equal([Battle.SideId.PLAYER])


func test_battle_ends_when_player_hero_reaches_zero() -> void:
	var battle := _battle_of(_cards(10, _guard), _cards(10, _finisher.bind(30)))
	battle.start()
	battle.end_turn()

	assert_bool(battle.play_card(0, BattleTarget.hero(Battle.SideId.PLAYER))).is_true()

	assert_bool(battle.is_over()).is_true()
	assert_int(battle.winner()).is_equal(Battle.SideId.ENEMY)


func test_overkill_still_ends_battle() -> void:
	var battle := _battle_of(_cards(10, _finisher.bind(31)), _cards(10, _slash))
	battle.start()

	battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))

	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(-1)
	assert_bool(battle.is_over()).is_true()
	assert_int(battle.winner()).is_equal(Battle.SideId.PLAYER)


func test_commands_after_end_are_rejected() -> void:
	var battle := _battle_of(_cards(10, _finisher.bind(30)), _cards(10, _slash))
	battle.start()
	battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))
	var turns_started: Array = []
	battle.turn_started.connect(func(side: Battle.SideId) -> void: turns_started.append(side))

	assert_bool(battle.can_play(0)).is_false()
	assert_bool(battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))).is_false()
	assert_bool(battle.end_turn()).is_false()
	assert_bool(battle.start()).is_false()

	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(4)
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(2)
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(1)
	assert_int(battle.active_side()).is_equal(Battle.SideId.PLAYER)
	assert_array(turns_started).is_empty()


func test_minion_is_placed_into_chosen_empty_slot() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _slash))
	battle.start()
	var placed: Array = []
	battle.minion_placed.connect(
		func(side: Battle.SideId, slot: int, _minion: MinionState) -> void: placed.append([side, slot])
	)

	assert_bool(battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 2))).is_true()

	assert_object(battle.minion(Battle.SideId.PLAYER, 2)).is_not_null()
	for empty_slot: int in [0, 1, 3, 4]:
		assert_object(battle.minion(Battle.SideId.PLAYER, empty_slot)).is_null()
	assert_array(placed).is_equal([[Battle.SideId.PLAYER, 2]])
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(1)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(4)
	# A Minion stays on the Board: it doesn't go to the Discard Pile.
	assert_int(battle.discard_count(Battle.SideId.PLAYER)).is_equal(0)


func test_placed_minion_has_printed_attack_and_health() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _slash))
	battle.start()

	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 0))

	var minion: MinionState = battle.minion(Battle.SideId.PLAYER, 0)
	assert_int(minion.attack).is_equal(3)
	assert_int(minion.health).is_equal(3)
	assert_str(minion.card.card_name).is_equal("Knight")


func test_minion_into_occupied_slot_is_rejected() -> void:
	var cheap_knight := _knight()
	cheap_knight.cost = 1
	var battle := _battle_of(_cards(10, func() -> MinionData: return cheap_knight), _cards(10, _slash))
	battle.start()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 1))
	var first: MinionState = battle.minion(Battle.SideId.PLAYER, 1)

	assert_bool(battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 1))).is_false()

	assert_object(battle.minion(Battle.SideId.PLAYER, 1)).is_same(first)
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(2)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(4)


func test_minion_with_full_row_is_rejected() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _slash))
	battle.start()
	for slot in 5:
		battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, slot))
		battle.end_turn()
		battle.end_turn()

	assert_bool(battle.can_play(0)).is_false()
	assert_array(battle.valid_targets(0)).is_empty()
	for slot in 5:
		assert_bool(battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, slot))).is_false()
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(3)


func test_minion_onto_enemy_row_is_rejected() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _slash))
	battle.start()

	assert_bool(battle.play_card(0, BattleTarget.slot(Battle.SideId.ENEMY, 0))).is_false()
	assert_bool(battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))).is_false()
	assert_bool(battle.play_card(0)).is_false()

	assert_object(battle.minion(Battle.SideId.ENEMY, 0)).is_null()
	assert_int(battle.energy(Battle.SideId.PLAYER)).is_equal(3)
	assert_int(battle.hand(Battle.SideId.PLAYER).size()).is_equal(5)


func test_placing_minion_does_not_change_card_resource() -> void:
	var knight := _knight()
	var battle := _battle_of(_cards(10, func() -> MinionData: return knight), _cards(10, _slash))
	battle.start()
	battle.end_turn()
	battle.end_turn()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 0))
	battle.end_turn()
	battle.end_turn()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 1))

	# Damage to one Minion (applied directly, as Attacks don't exist yet) touches only its own state.
	battle.minion(Battle.SideId.PLAYER, 0).health -= 2

	assert_int(knight.health).is_equal(3)
	assert_int(knight.attack).is_equal(3)
	assert_int(battle.minion(Battle.SideId.PLAYER, 1).health).is_equal(3)


func test_minion_cannot_attack_on_turn_placed() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _guard))
	battle.start()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 0))

	assert_bool(battle.can_attack(Battle.SideId.PLAYER, 0)).is_false()
	assert_bool(battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.hero(Battle.SideId.ENEMY))).is_false()

	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(30)


func test_minion_can_attack_on_owners_next_turn() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _guard))
	battle.start()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 0))
	battle.end_turn()
	battle.end_turn()

	assert_bool(battle.can_attack(Battle.SideId.PLAYER, 0)).is_true()
	assert_bool(battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.hero(Battle.SideId.ENEMY))).is_true()

	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(27)


func test_minion_attacks_at_most_once_per_turn() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _guard))
	battle.start()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 0))
	battle.end_turn()
	battle.end_turn()
	battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.hero(Battle.SideId.ENEMY))

	assert_bool(battle.can_attack(Battle.SideId.PLAYER, 0)).is_false()
	assert_bool(battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.hero(Battle.SideId.ENEMY))).is_false()

	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(27)


func test_attack_damages_only_the_target() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _minion.bind(2, 5)))
	_place_ready_player_knight_facing_enemy_minion(battle)

	assert_bool(battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.slot(Battle.SideId.ENEMY, 0))).is_true()

	assert_int(battle.minion(Battle.SideId.ENEMY, 0).health).is_equal(2)
	assert_int(battle.minion(Battle.SideId.PLAYER, 0).health).is_equal(3)
	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(30)


func test_attack_on_hero_hits_block_first() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _guard))
	battle.start()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 0))
	battle.end_turn()
	battle.play_card(0)
	battle.end_turn()

	battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.hero(Battle.SideId.ENEMY))

	assert_int(battle.hero_block(Battle.SideId.ENEMY)).is_equal(2)
	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(30)


func test_minion_at_zero_health_goes_to_discard_pile() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _minion.bind(1, 3)))
	_place_ready_player_knight_facing_enemy_minion(battle)
	var discards_before: int = battle.discard_count(Battle.SideId.ENEMY)
	var defeated: Array = []
	battle.minion_defeated.connect(
		func(side: Battle.SideId, slot: int, card: MinionData) -> void: defeated.append([side, slot, card.card_name])
	)

	battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.slot(Battle.SideId.ENEMY, 0))

	assert_object(battle.minion(Battle.SideId.ENEMY, 0)).is_null()
	assert_int(battle.discard_count(Battle.SideId.ENEMY)).is_equal(discards_before + 1)
	assert_array(defeated).is_equal([[Battle.SideId.ENEMY, 0, "Minion 1/3"]])


func test_excess_damage_on_minion_is_lost() -> void:
	var battle := _battle_of(_cards(10, _minion.bind(5, 5)), _cards(10, _minion.bind(1, 3)))
	_place_ready_player_knight_facing_enemy_minion(battle)

	battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.slot(Battle.SideId.ENEMY, 0))

	# 5 Attack into a 3-Health Minion: the extra 2 doesn't reach the Hero.
	assert_object(battle.minion(Battle.SideId.ENEMY, 0)).is_null()
	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(30)
	assert_int(battle.hero_block(Battle.SideId.ENEMY)).is_equal(0)


func test_attacking_with_opponents_minion_or_empty_slot_is_rejected() -> void:
	var battle := _battle_of(_cards(10, _knight), _cards(10, _minion.bind(1, 3)))
	_place_ready_player_knight_facing_enemy_minion(battle)
	battle.end_turn()
	battle.end_turn()  # Both Minions have now been through their owner's start of Turn

	assert_bool(battle.attack(Battle.SideId.ENEMY, 0, BattleTarget.hero(Battle.SideId.PLAYER))).is_false()
	assert_bool(battle.attack(Battle.SideId.PLAYER, 1, BattleTarget.hero(Battle.SideId.ENEMY))).is_false()
	assert_bool(battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.hero(Battle.SideId.PLAYER))).is_false()
	assert_bool(battle.attack(Battle.SideId.PLAYER, 0, BattleTarget.slot(Battle.SideId.ENEMY, 3))).is_false()

	assert_int(battle.hero_health(Battle.SideId.PLAYER)).is_equal(30)
	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(30)
	assert_bool(battle.can_attack(Battle.SideId.PLAYER, 0)).is_true()


func test_damage_spell_can_defeat_enemy_minion() -> void:
	var battle := _battle_of(_cards(10, _slash), _cards(10, _knight))
	battle.start()
	battle.end_turn()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.ENEMY, 2))
	battle.end_turn()

	assert_bool(battle.play_card(0, BattleTarget.slot(Battle.SideId.ENEMY, 2))).is_true()

	assert_object(battle.minion(Battle.SideId.ENEMY, 2)).is_null()
	assert_int(battle.hero_health(Battle.SideId.ENEMY)).is_equal(30)
	# An empty enemy Card Slot is not a target.
	assert_bool(battle.play_card(0, BattleTarget.slot(Battle.SideId.ENEMY, 2))).is_false()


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


## A Battle with exactly these Decks (shuffled by the seed).
func _battle_of(player_cards: Array[CardData], enemy_cards: Array[CardData]) -> Battle:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var player_list := DeckList.new()
	player_list.cards = player_cards
	var enemy_list := DeckList.new()
	enemy_list.cards = enemy_cards
	return Battle.new(player_list, enemy_list, rng)


func _cards(count: int, make: Callable) -> Array[CardData]:
	var cards: Array[CardData] = []
	for i in count:
		cards.append(make.call())
	return cards


## Like Slash: Cost 1, 6 Damage.
func _slash() -> SpellData:
	var spell := SpellData.new()
	spell.card_name = "Slash"
	spell.cost = 1
	spell.damage = 6
	return spell


## Like Guard: Cost 1, 5 Block.
func _guard() -> SpellData:
	var spell := SpellData.new()
	spell.card_name = "Guard"
	spell.cost = 1
	spell.block = 5
	return spell


## A Damage Spell costing 1 that deals the given Damage.
func _finisher(damage: int) -> SpellData:
	var spell := _slash()
	spell.card_name = "Finisher"
	spell.damage = damage
	return spell


## Like Knight: Cost 2, 3 Attack / 3 Health.
func _knight() -> MinionData:
	var minion := MinionData.new()
	minion.card_name = "Knight"
	minion.cost = 2
	minion.attack = 3
	minion.health = 3
	return minion


## A Minion costing 1 with the given Attack and Health.
func _minion(attack: int, health: int) -> MinionData:
	var minion := _knight()
	minion.card_name = "Minion %d/%d" % [attack, health]
	minion.cost = 1
	minion.attack = attack
	minion.health = health
	return minion


## Player places a Minion in slot 0, the Enemy places one in its slot 0, and it's the player's Turn again
## with their Minion ready.
func _place_ready_player_knight_facing_enemy_minion(battle: Battle) -> void:
	battle.start()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.PLAYER, 0))
	battle.end_turn()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.ENEMY, 0))
	battle.end_turn()
