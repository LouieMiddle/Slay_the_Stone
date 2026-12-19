---
name: domain-modeling
description: Build and sharpen the game's domain language and record hard-to-reverse decisions. Use when discussing game terminology (cards, minions, turns, ...), writing or editing GLOSSARY.md, or recording or editing an ADR in docs/adr/.
---

# Domain Modeling

Actively build and sharpen the game's domain model as you design: challenge terms, invent edge-case scenarios, and write the glossary and decisions down the moment they crystallise. (Merely *reading* `GLOSSARY.md` for vocabulary is not this skill; any skill does that. This skill is for when the model changes.)

## Files

This repo is a single context:

```
/
├── GLOSSARY.md          ← game vocabulary (created lazily)
└── docs/adr/            ← architecture decision records
    └── 0001-....md
```

Create files lazily: only when you have something to write.

## During the session

- **Challenge against the glossary.** When the user uses a term that conflicts with `GLOSSARY.md`, say so at once: "The glossary says a **Minion** stays on the board, but you're describing one that's discarded. Which is it?"
- **Sharpen fuzzy language.** Game design is full of overloaded words ("play", "attack", "turn", "card"). Propose one canonical term: "By 'play' do you mean dragging the **Card** onto a **Card Slot**, or resolving its effect? Those are different moments."
- **Invent concrete scenarios.** Stress-test rules with specific situations that probe boundaries: empty deck, full hand, zero health, two effects at once, a card played on its own turn.
- **Cross-reference with the scenes and scripts.** When the user says how something works, check the `.gd` / `.tscn` / `.tres` files. Surface contradictions: "`CardManager` lets any card into any empty slot, but you said spells can't occupy slots."
- **Update GLOSSARY.md inline** using [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md), as each term is resolved. Player-facing game concepts only: no node names, class names or implementation details.

## Offer ADRs sparingly

Only offer an ADR when all three are true:

1. **Hard to reverse**: changing your mind later costs real rework (scene structure, data format of `.tres` cards, save format, autoload architecture).
2. **Surprising without context**: a future reader will wonder "why this way?"
3. **A real trade-off**: there were genuine alternatives.

Use [ADR-FORMAT.md](./ADR-FORMAT.md). Typical Godot-shaped ADRs: how scenes are composed vs inherited, Resource-driven data vs code, autoloads/singletons, signal vs direct-call boundaries, how game state is owned.
