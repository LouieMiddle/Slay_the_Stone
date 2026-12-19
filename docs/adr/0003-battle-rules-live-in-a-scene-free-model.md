# Battle rules live in a scene-free model

All **Battle** state and rules (Energy, drawing, Damage, Block, Attacks, win/loss, Enemy decisions) live in plain `RefCounted` classes (`Battle`, `BattleSide`, `MinionState`, `EnemyBrain`) that know nothing about nodes. Scenes are views: they call the model's commands, ask it what is legal, and redraw when it emits signals. We chose this so every rule can be unit tested headlessly with GdUnit4 (ADR 0002) and so the Enemy plays by exactly the same rules as the player.

## Considered options

- **State in the nodes** (e.g. `CardSlot.card_in_slot`, health stored on the Card scene), as the prototype did. Rejected: rules end up spread across `CardManager`, `InputManager` and slot scripts, can only be checked by clicking through scenes, and the Enemy would need a separate code path.

## Consequences

- Scene scripts must not decide legality or change Battle state themselves; they ask `Battle`.
- `.tres` Cards are never mutated; runtime values (a Minion's current Health) live in the model.
