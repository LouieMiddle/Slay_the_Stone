# Card data chooses its body scene

A **Card** is one shared scene (frame, name, hover, drag, flip) with an empty body slot. Each card type is a `CardData` Resource subclass (`SpellData`, `MinionData`) that returns the scene for its body via `get_body_scene()`; that scene's script extends the abstract `CardBody` and fills itself from the data in `setup()`. Adding a card type means adding one data class and one body scene, with no changes to `Card` or `Deck`.

## Considered options

- **An enum of card types with a lookup table in `Deck`** mapping each type to a scene. Rejected: every new type means editing a central switch, and the type could disagree with the resource's class.
- **One scene per card type, each duplicating the frame, hover and flip logic.** Rejected: shared behaviour would drift apart between types.
