class_name BattleTarget
extends RefCounted
## What a Card or Attack is aimed at: a side's Hero, or one of that side's Card Slots.

const HERO: int = -1

var side: Battle.SideId
## A Card Slot index (0-4), or HERO.
var slot: int = HERO


static func hero(target_side: Battle.SideId) -> BattleTarget:
	var target := BattleTarget.new()
	target.side = target_side
	return target


func is_hero() -> bool:
	return slot == HERO


func equals(other: BattleTarget) -> bool:
	return other != null and other.side == side and other.slot == slot
