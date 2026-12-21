# 06: Minion Attacks and targeting Minions

Status: done
Blocked by: 05

**What to build:** **Minions** fight.
- A **Minion** placed this **Turn** is dimmed and can't attack. From the next **Turn** it's highlighted as ready.
- Dragging from a ready **Minion** to an enemy **Minion** or the enemy **Hero** attacks, once per **Turn**, with an arrow from attacker to cursor. Only the attacker deals damage.
- Slash can now also target enemy **Minions**.
- Damage numbers pop off whatever is hit.
- A **Minion** at 0 **Health** fades out and its **Card** goes to its owner's **Discard Pile**. Excess damage is lost.

While the **Enemy** is still passive, a debug option on the controller (off by default; removed in 07) puts **Enemy** **Minions** on its row for playtesting.

## Acceptance criteria
- [x] `Battle` has an attack command, with a **Minion**'s slot and a target, that respects readiness: not on the **Turn** placed, and at most once per **Turn**.
- [x] Attacks deal the attacker's **Attack** to the target (**Hero** **Block** first). The target deals nothing back.
- [x] Defeated **Minions** leave the **Board** and go to their owner's **Discard Pile**; excess damage is lost.
- [x] Damage **Spells** can target enemy **Minions**.
- [x] Ready **Minions** are highlighted and unready ones dimmed, the attack arrow follows the cursor, valid targets highlight, damage numbers show, and defeated **Minions** fade out.
- [x] A debug option seeds **Enemy** **Minions**. It's off by default.

## Tests
- `test_minion_cannot_attack_on_turn_placed`
- `test_minion_can_attack_on_owners_next_turn`
- `test_minion_attacks_at_most_once_per_turn`
- `test_attack_damages_only_the_target`
- `test_attack_on_hero_hits_block_first`
- `test_minion_at_zero_health_goes_to_discard_pile`
- `test_excess_damage_on_minion_is_lost`
- `test_attacking_with_opponents_minion_or_empty_slot_is_rejected`
- `test_damage_spell_can_defeat_enemy_minion`
- Scene test `test_minion_body_shows_health_after_damage`

## Playtest
With the debug option on, giving the **Enemy** two Knights:
1. Place a Knight; it's dimmed. Dragging from it does nothing.
2. Next **Turn** it's highlighted. Drag it to an **Enemy** Knight: an arrow shows, the **Enemy** Knight takes 3, fades and goes to the **Discard Pile**. Your Knight is undamaged.
3. Try attacking again with the same Knight. Nothing happens.
4. Slash the other **Enemy** Knight. It's defeated, and the **Enemy** **Hero** is not damaged.
5. Next **Turn**, attack the **Enemy** **Hero** with your Knight: 3 damage, taken from **Block** first if it has any.

## Notes
- **`attack(side, slot, target)` takes a side**, unlike the design's `attack(slot, target)`, so attacking with the opponent's Minion can be expressed and rejected.
- **Readiness is drawn deferred:** `turn_started` fires before Minions become ready (design rule 3 puts that last), so the controller redraws the Board after the whole start of Turn.
- **`Minion.track()` uses a method connection, not a lambda**, so a freed Board view (after a defeat) disconnects itself from `Battle`.
- **Board Cards keep their collision** (for pressing to attack) but ignore hover, so they don't blow up to Hand size.
- **The debug option is `BattleController.debug_enemy_minions` + `Battle.debug_place_minion`**; both go in ticket 07. After changing scripts outside the editor, use Project → Reload Current Project or new exports don't appear in the Inspector.
- **Watch for the editor saving playtest values:** it saved `debug_enemy_minions = 2` into `main.tscn`, which was removed before committing.
