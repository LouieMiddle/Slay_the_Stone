# 03: Heroes and Spells

Status: done
Blocked by: 02

**What to build:** Both **Heroes** appear, with 30 **Health** and 0 **Block**, and **Spells** become playable.

**Damage Spells:** dragging Slash onto the **Enemy**'s **Hero** spends 1 **Energy** and deals 6 **Damage**, **Block** first. The Slash then goes to the **Discard Pile**.

**Block Spells:** dropping Guard anywhere on the **Board** gives the player's **Hero** 5 **Block**. **Block** stacks and resets at the start of its owner's next **Turn**.

**Playability:**
- Unaffordable **Cards** are greyed out.
- Illegal drops spring back to the **Hand**, with no **Energy** spent.
- Whether a play is legal comes from `Battle` queries. The drag and raycast code stops deciding legality itself (prefactor of the current card-drag code).

## Acceptance criteria
- [x] `Battle` has a play-**Card** command with a target. It rejects unaffordable or illegal plays with no state change.
- [x] Damage **Spells** hit the target's **Block** before **Health**. Block **Spells** add stacking **Block** to their owner's **Hero**. Both go to the **Discard Pile** after resolving.
- [x] **Block** resets to 0 at the start of its owner's **Turn**.
- [x] A **Hero** view for each side shows **Health** and **Block**, updated from `Battle` signals.
- [x] Dragging a Damage **Spell** highlights valid targets. Dropping on the enemy **Hero** plays it, and dropping anywhere else springs back.
- [x] Dropping a Block **Spell** on the **Board** plays it.
- [x] **Cards** the player can't afford are greyed out, and update as **Energy** is spent.
- [x] The card-drag and raycast code asks `Battle` whether a drop is legal.

## Tests
- `test_playing_a_card_spends_its_cost`
- `test_unaffordable_card_is_rejected_without_changing_state`
- `test_damage_spell_reduces_block_before_health`
- `test_block_spells_stack`
- `test_block_resets_at_start_of_owners_turn`
- `test_played_spell_goes_to_discard_pile`
- `test_damage_spell_at_own_hero_is_rejected`
- Scene test `test_hero_view_shows_health_and_block_after_battle_signals`

## Playtest
1. Drag Slash onto the **Enemy** **Hero**: 30 → 24 **Health**, **Energy** 2/3, **Discard Pile** +1.
2. Drop a Slash on empty space or your own **Hero**. It springs back, and **Energy** is unchanged.
3. Play two Guards. Your **Block** shows 10.
4. Spend all **Energy**. The remaining **Cards** are greyed out and won't play.
5. End **Turn**, then come back. Your **Block** is 0 again.

## Notes
- **Added tests:** `test_damage_spell_without_target_is_rejected` (dropping a Slash on empty space) and `test_valid_targets_of_damage_spell_is_enemy_hero` (drives the drag highlight).
- **`card_played` fires after the Card resolves and is in the Discard Pile**, so views reading counts in the handler see the final state.
- **Knights are unplayable until ticket 05:** `can_play` is false for Minions, so they grey out and spring back. Dropping into Card Slots is gone; `CardSlot.card_in_slot` is now unused and goes in ticket 05.
- **"On the Board" for Block Spells** is any drop above y = 380 (`BattleController.BOARD_BOTTOM_Y`), including on your own Hero.
- **Heroes sit on the right for now** (the Deck is bottom-left); ticket 08 does layout.
