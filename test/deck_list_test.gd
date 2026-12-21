extends GdUnitTestSuite
## Starting Decks for the MVP Battle (design rule 15).


func test_starting_decks_have_agreed_counts() -> void:
	for path in ["res://Cards/player_starting_deck.tres", "res://Cards/enemy_starting_deck.tres"]:
		var deck_list: DeckList = load(path)
		assert_int(deck_list.cards.size()).override_failure_message(path).is_equal(10)
		assert_dict(_count_by_name(deck_list)) \
			.override_failure_message(path) \
			.is_equal({"Slash": 4, "Guard": 3, "Knight": 3})


func _count_by_name(deck_list: DeckList) -> Dictionary:
	var counts := {}
	for card: CardData in deck_list.cards:
		counts[card.card_name] = counts.get(card.card_name, 0) + 1
	return counts
