extends GdUnitTestSuite
## Card data for the MVP Battle (design rule 15).


func test_card_values_match_design() -> void:
	var slash: SpellData = load("res://Cards/slash_attack.tres")
	assert_str(slash.card_name).is_equal("Slash")
	assert_int(slash.cost).is_equal(1)
	assert_int(slash.damage).is_equal(6)
	assert_int(slash.block).is_equal(0)

	var guard: SpellData = load("res://Cards/guard.tres")
	assert_str(guard.card_name).is_equal("Guard")
	assert_int(guard.cost).is_equal(1)
	assert_int(guard.damage).is_equal(0)
	assert_int(guard.block).is_equal(5)

	var knight: MinionData = load("res://Cards/knight.tres")
	assert_str(knight.card_name).is_equal("Knight")
	assert_int(knight.cost).is_equal(2)
	assert_int(knight.attack).is_equal(3)
	assert_int(knight.health).is_equal(3)


func test_spell_needs_target_only_with_damage() -> void:
	var damage_spell := SpellData.new()
	damage_spell.damage = 6
	var block_spell := SpellData.new()
	block_spell.block = 5

	assert_bool(damage_spell.needs_target()).is_true()
	assert_bool(block_spell.needs_target()).is_false()
