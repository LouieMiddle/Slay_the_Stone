# 07: The Enemy takes its Turn

Status: ready
Blocked by: 04, 06

**What to build:** The **Enemy** plays. `EnemyBrain` decides each action from the `Battle` state without changing it, and the controller applies one action about every 0.6 s until the brain says to end the **Turn**.

The brain's rules:
- Play the leftmost affordable, legal **Card**.
- Put **Minions** in the leftmost empty slot.
- **Targeting** for Damage **Spells** and **Attacks**:
  1. the leftmost player **Minion** it would defeat;
  2. otherwise the player **Minion** with the highest **Attack** (leftmost if tied);
  3. otherwise the player's **Hero**, only when the player has no **Minions**.
- Attack with ready **Minions** left to right.

During the **Enemy**'s **Turn**:
- Each **Card** it plays is shown briefly.
- Its **Hand**, **Deck** and **Discard Pile** counts are visible.
- The player can't drag anything, and **End Turn** is disabled.

The **Enemy** can win the **Battle**. Remove the debug **Enemy**-**Minion** option from 06.

## Acceptance criteria
- [ ] `EnemyBrain` returns one action (play, attack, or end **Turn**) and never changes state.
- [ ] It applies every rule above.
- [ ] The controller runs the **Enemy** **Turn** through `Battle` commands, about 0.6 s apart, and stops as soon as the **Battle** ends.
- [ ] The **Enemy** **Card**-played preview and the **Enemy** zone counts are shown.
- [ ] Player input and **End Turn** are disabled during the **Enemy** **Turn**.
- [ ] The debug option from 06 is gone.

## Tests
- `test_brain_plays_leftmost_affordable_card`
- `test_brain_skips_cards_with_no_legal_play`: for example, a **Minion** with a full row.
- `test_brain_places_minion_in_leftmost_empty_slot`
- `test_brain_targets_leftmost_minion_it_would_defeat`
- `test_brain_targets_highest_attack_minion_when_none_defeatable`
- `test_brain_targets_hero_only_when_player_has_no_minions`
- `test_brain_attacks_with_ready_minions_left_to_right`
- `test_brain_ends_turn_when_nothing_left`
- `test_full_enemy_turn_through_battle_ends_in_expected_state`: seeded, with a known **Hand** and **Board**.

## Playtest
1. End your first **Turn**. The **Enemy** plays **Cards** one at a time at a readable pace, and you see each one. Its counts update, and you can't drag anything meanwhile.
2. With a Knight of yours on the **Board**, end the **Turn**. The **Enemy**'s Slash or Knights go for your Knight, not your **Hero**.
3. With no **Minions** of yours out, the **Enemy** goes for your **Hero**, through **Block** first.
4. Let the **Enemy** win. The loss screen appears mid-**Enemy** **Turn**, and the **Enemy** stops acting.

## Notes
