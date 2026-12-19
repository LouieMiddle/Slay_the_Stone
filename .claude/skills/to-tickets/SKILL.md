---
name: to-tickets
description: Break an approved PRD into tracer-bullet tickets with blocking edges, written as files under docs/features/<slug>/tickets/. Stage 4 of feature-flow.
disable-model-invocation: true
---

# To tickets

Break the work into **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it.

## Process

1. **Gather context.** Read `docs/features/<slug>/prd.md` (it must be `Status: approved`; if not, stop and say so), its `design.md`, `GLOSSARY.md` and relevant ADRs.
2. **Explore the code** if you haven't. Look for prefactoring that makes the feature easy: "make the change easy, then make the easy change". Prefactors become the first tickets.
3. **Draft vertical slices:**
   - each slice cuts a narrow but COMPLETE path through every layer it needs (rules + their tests → Resource data → scene/UI → feedback) so it can be tested and playtested on its own;
   - each is sized to fit one fresh context window;
   - prefactoring comes first.
   Give each ticket its **blocking edges**. A ticket with no blockers can start immediately.
4. **Quiz the user.** Show a numbered list: title, blocked by, what it delivers (what the player can now see or do). Ask whether the granularity is right, whether the edges are right, and what to merge or split. Iterate until the user approves.
5. **Write the tickets** to `docs/features/<slug>/tickets/<NN>-<slug>.md`, numbered from `01` in dependency order, one file per ticket. Then suggest `/implement-ticket 01`.

<ticket-template>

# <NN>: <Ticket title>

Status: ready
Blocked by: <NN, NN> or None

**What to build:** the end-to-end behaviour this ticket makes work, from the player's perspective.

## Acceptance criteria
- [ ] Criterion (each one checkable)

## Tests
- `test_<behaviour>` at <agreed seam>: the rule it proves (one per line; written first)

## Playtest
1. Step the user performs in the editor, and what they should see.

## Notes
(Appended during implementation.)

</ticket-template>

Avoid file paths and code snippets in tickets; they go stale.
