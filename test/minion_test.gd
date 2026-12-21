extends GdUnitTestSuite
## The Minion body shows a Board Minion's live Attack and Health from Battle.


func test_minion_body_shows_health_after_damage() -> void:
	var knight := MinionData.new()
	knight.cost = 1
	knight.attack = 3
	knight.health = 3
	var zap := SpellData.new()
	zap.cost = 1
	zap.damage = 2
	var battle := Battle.new(_deck_list(zap), _deck_list(knight), _seeded_rng())
	battle.start()
	battle.end_turn()
	battle.play_card(0, BattleTarget.slot(Battle.SideId.ENEMY, 0))
	battle.end_turn()
	var runner := scene_runner("res://Scenes/Minion.tscn")
	var body: Minion = runner.scene()
	body.setup(knight)
	body.track(battle, Battle.SideId.ENEMY, 0)

	battle.play_card(0, BattleTarget.slot(Battle.SideId.ENEMY, 0))

	assert_str(body.health_label.text).is_equal("1")
	assert_str(body.attack_label.text).is_equal("3")


func _deck_list(card: CardData) -> DeckList:
	var deck_list := DeckList.new()
	for i in 10:
		deck_list.cards.append(card)
	return deck_list


func _seeded_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	return rng
