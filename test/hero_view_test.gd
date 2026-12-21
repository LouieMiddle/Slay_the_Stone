extends GdUnitTestSuite
## The Hero view shows its side's Health and Block from Battle.


func test_hero_view_shows_health_and_block_after_battle_signals() -> void:
	var battle := _battle(_spell(6, 0), _spell(0, 5))
	var runner := scene_runner("res://Scenes/HeroView.tscn")
	var view: HeroView = runner.scene()
	view.side = Battle.SideId.ENEMY
	view.bind(battle)
	battle.start()

	assert_str(view.health_label.text).is_equal("Health: 30")
	assert_str(view.block_label.text).is_equal("Block: 0")

	battle.end_turn()
	battle.play_card(0)

	assert_str(view.block_label.text).is_equal("Block: 5")

	battle.end_turn()
	battle.play_card(0, BattleTarget.hero(Battle.SideId.ENEMY))

	assert_str(view.health_label.text).is_equal("Health: 29")
	assert_str(view.block_label.text).is_equal("Block: 0")


## A Battle where each side's Deck is 10 copies of one Spell.
func _battle(player_spell: SpellData, enemy_spell: SpellData) -> Battle:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	return Battle.new(_deck_list(player_spell), _deck_list(enemy_spell), rng)


func _deck_list(spell: SpellData) -> DeckList:
	var deck_list := DeckList.new()
	for i in 10:
		deck_list.cards.append(spell)
	return deck_list


func _spell(damage: int, block: int) -> SpellData:
	var spell := SpellData.new()
	spell.cost = 1
	spell.damage = damage
	spell.block = block
	return spell
