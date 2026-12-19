# 01: Card data and starting Decks

Status: ready
Blocked by: None

**What to build:** Prefactor the **Card** data so the **Battle** can use it.
- Every **Card** has a **Cost** shown on it.
- **Spells** have **Damage** and **Block** values. Rename the Spell field `attack` to `damage`.
- Guard exists.
- The player's and **Enemy**'s starting **Decks** are `DeckList` resources: 4× Slash, 3× Guard, 3× Knight. They replace the hard-coded card enum and lookup tables in the **Deck** script.

Click-to-draw still works, now drawing from the player's starting **Deck** list.

## Acceptance criteria
- [ ] **Card** data has a **Cost**, editable in the Inspector.
- [ ] Slash: Spell, Cost 1, 6 Damage. Guard: Spell, Cost 1, 5 Block. Knight: Minion, Cost 2, 3 Attack / 3 Health.
- [ ] The player and **Enemy** starting **Deck** lists each hold 4 Slash, 3 Guard and 3 Knight.
- [ ] The **Deck** draws from the player's starting **Deck** list; the enum and lookup tables are gone.
- [ ] **Cards** show their **Cost**, and Spell text reflects **Damage** and **Block**. For example, Guard shows only its **Block**, not "Deal 0 damage".

## Tests
- `test_starting_decks_have_agreed_counts`: both **Deck** lists hold 4/3/3 of the right **Cards**.
- `test_card_values_match_design`: Slash, Guard and Knight load with the agreed **Cost**, **Damage**, **Block**, **Attack** and **Health**.
- `test_spell_needs_target_only_with_damage`: Slash needs a target; Guard doesn't.

## Playtest
1. Run the game and click the **Deck** repeatedly. Ten **Cards** come out (4 Slash, 3 Guard, 3 Knight), each showing its **Cost**.
2. Guard's text mentions only **Block**, and Slash's mentions only **Damage**.

## Notes
