class_name BattleTarget
extends RefCounted
## What a Card or Attack is aimed at: a side's Hero, or one of that side's Card Slots.

const HERO: int = -1

var side: Battle.SideId
## A Card Slot index (0-4), or HERO.
var slot_index: int = HERO


static func hero(target_side: Battle.SideId) -> BattleTarget:
	var target := BattleTarget.new()
	target.side = target_side
	return target


static func slot(target_side: Battle.SideId, index: int) -> BattleTarget:
	var target := BattleTarget.new()
	target.side = target_side
	target.slot_index = index
	return target


func is_hero() -> bool:
	return slot_index == HERO


func equals(other: BattleTarget) -> bool:
	return other != null and other.side == side and other.slot_index == slot_index
