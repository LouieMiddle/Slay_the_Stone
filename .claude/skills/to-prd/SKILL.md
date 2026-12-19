---
name: to-prd
description: Turn an approved game design (and the conversation) into a PRD for the feature: no new interview, just synthesis. Stage 3 of feature-flow.
disable-model-invocation: true
---

Write `docs/features/<feature-slug>/prd.md` from what is already settled: the approved `design.md`, the conversation, `GLOSSARY.md` and `docs/adr/`. Do NOT re-interview the user. If `design.md` exists but isn't `Status: approved`, stop and say so.

## Process

1. **Explore** the scenes, scripts and resources the feature touches, if you haven't already. Use glossary vocabulary throughout and respect ADRs; flag any contradiction ("_Contradicts ADR-0001 because…_").
2. **Pick the verification seams**, starting from the design's Testing section. A seam is where we observe behaviour without reaching inside. In this game it is one of:
   - a **GdUnit4 unit test** against a scene-free rules class or Resource (the default for every rule: Energy, Damage, Block, Attacks, drawing, win/loss, Enemy decisions);
   - a **GdUnit4 scene test** (`scene_runner`), only where a scene's own behaviour matters;
   - a **playtest step** the user performs in the editor (drag, hover, animation, feel).
   Every rule in the design should land on a unit-test seam; anything left to playtest only must be a deliberate choice. Prefer few, high seams. Propose them to the user, one line each on what it catches and what it misses, and get agreement. See the `tdd` skill.
3. **Write the PRD** with the template below and present a short summary.
4. **Gate.** Ask the user to approve. Only then set `Status: approved`, and suggest `/to-tickets` as the next stage.

<prd-template>

# <Feature name>: PRD

Status: draft
Design: [design.md](./design.md)

## Problem statement
The problem from the player's (or developer's) perspective.

## Solution
The solution from the player's perspective.

## User stories
A long, numbered list covering every aspect of the feature:

1. As a player, I want <feature>, so that <benefit>

## Implementation decisions
Modules (scenes, classes, Resources) built or changed and their interfaces, signal contracts, data format of `.tres` files, input and collision layers. No file paths or code snippets: they go stale. (Exception: a prototype snippet that pins down a decision better than prose, trimmed and marked as from a prototype.)

## Testing
The agreed seams. For each unit-test seam: the module under test and the behaviours (rules) its tests will prove. Then the playtest steps for what tests can't reach, and what "pass" looks like.

## Out of scope

## Further notes

</prd-template>
