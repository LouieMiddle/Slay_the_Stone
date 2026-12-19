---
name: game-design
description: Turn an agreed idea into a game design note for one feature (rules, player experience, edge cases, and the Godot scene/resource shape). Stage 2 of feature-flow.
disable-model-invocation: true
---

# Game design

Write `docs/features/<feature-slug>/design.md`: the bridge between "what should it feel like" and "what do we build". Work from the conversation (normally a finished grilling session). Read `GLOSSARY.md` and `docs/adr/` first and use their vocabulary.

## Process

1. **Explore.** Read the scenes, scripts and `.tres` resources the feature touches. Know how the game does this today.
2. **Draft the design** with the template below. Shape it so the rules can be unit tested without a scene (see `AGENTS.md` → Testing); if the existing code makes that hard, say so and propose the prefactor. Where something is undecided, don't invent it: put it under **Open questions**.
3. **Discuss.** Present the draft briefly (headline rules, the scene/resource shape, open questions) and work through the open questions one round at a time, grilling-style: number each question and give your recommended answer.
4. **Record decisions.** Update the file as answers land. Offer an ADR (via `domain-modeling`) when a decision is hard to reverse, surprising and a real trade-off.
5. **Gate.** When no open questions remain, ask the user to approve. Only then set `Status: approved`.

## Template

```md
# <Feature name>: design

Status: draft

## Player experience
What the player sees, does and feels, in a few sentences. The fantasy or goal.

## Rules
Numbered, precise rules of the mechanic, in glossary terms. Include numbers (costs, damage, limits) where known.

## Edge cases
Concrete scenarios and what happens in each (empty deck, full board, simultaneous effects, ...).

## Feedback & feel
Animations, sounds, highlights, timing. What tells the player something happened.

## Godot shape
- Scenes: new or changed scenes, and how they compose (instanced / inherited).
- Scripts & classes: new `class_name`s and what each owns.
- Resources: new or changed Resource types and the `.tres` data they hold.
- Signals & ownership: who emits, who listens, who owns the state.
- Input / collision layers / autoloads touched.

## Testing
- Rules model: which rules live in scene-free classes or Resources, and their public interface.
- Test seams: where the unit tests go, and the key rules each will prove (one line each).
- Playtest-only: what can only be checked by playing (input, animation, feel).

## Open questions
Numbered; each with the recommended answer.

## Out of scope
```

Keep it short: a page or two. Rules and edge cases matter more than prose.
