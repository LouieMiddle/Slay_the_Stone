# 03: Heroes and Spells

Status: ready
Blocked by: 02

**What to build:** Both **Heroes** appear, with 30 **Health** and 0 **Block**, and **Spells** become playable.

**Damage Spells:** dragging Slash onto the **Enemy**'s **Hero** spends 1 **Energy** and deals 6 **Damage**, **Block** first. The Slash then goes to the **Discard Pile**.

**Block Spells:** dropping Guard anywhere on the **Board** gives the player's **Hero** 5 **Block**. **Block** stacks and resets at the start of its owner's next **Turn**.

**Playability:**
- Unaffordable **Cards** are greyed out.
- Illegal drops spring back to the **Hand**, with no **Energy** spent.
- Whether a play is legal comes from `Battle` queries. The drag and raycast code stops deciding legality itself (prefactor of the current card-drag code).

## Acceptance criteria
- [ ] `Battle` has a play-**Card** command with a target. It rejects unaffordable or illegal plays with no state change.
- [ ] Damage **Spells** hit the target's **Block** before **Health**. Block **Spells** add stacking **Block** to their owner's **Hero**. Both go to the **Discard Pile** after resolving.
- [ ] **Block** resets to 0 at the start of its owner's **Turn**.
- [ ] A **Hero** view for each side shows **Health** and **Block**, updated from `Battle` signals.
- [ ] Dragging a Damage **Spell** highlights valid targets. Dropping on the enemy **Hero** plays it, and dropping anywhere else springs back.
- [ ] Dropping a Block **Spell** on the **Board** plays it.
- [ ] **Cards** the player can't afford are greyed out, and update as **Energy** is spent.
- [ ] The card-drag and raycast code asks `Battle` whether a drop is legal.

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
