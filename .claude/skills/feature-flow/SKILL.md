---
name: feature-flow
description: Run a game feature through the full approval-gated process (grill → design → PRD → tickets → implement → review), or report which stage a feature is at. Use when the user starts a new feature or asks "where are we with X?".
disable-model-invocation: true
---

# Feature flow

The process for any non-trivial change to the game. Each stage produces a file under `docs/features/<feature-slug>/` and ends at an **approval gate**: stop, summarise what changed, and ask the user to approve. Never start the next stage until the user has said so in this conversation.

| # | Stage | Skill | Output | Gate |
|---|---|---|---|---|
| 1 | Discuss | `/grill-with-docs` (grilling + domain-modeling) | `GLOSSARY.md` terms, ADRs | User confirms shared understanding |
| 2 | Design | `/game-design` | `design.md` | `Status: approved` |
| 3 | Requirements | `/to-prd` | `prd.md` | `Status: approved` |
| 4 | Tasks | `/to-tickets` | `tickets/NN-slug.md` | User approves the breakdown |
| 5 | Build | `/implement-ticket <NN>` (one at a time) | code + commit | User playtests and approves |
| 6 | Review | `/review-changes` | review report | User decides what to fix |

`/prototype` can be used at stage 1 or 2 when a question is better answered by playing something than by talking.

## When invoked

1. If the user named a feature, look in `docs/features/<slug>/`. Report the current stage: which files exist, each file's `Status:` line, and which tickets are `done`.
2. If it's a new feature, choose a short kebab-case slug with the user, then start stage 1.
3. Run the stage's skill. At its end, stop at the gate.

## Skipping stages

Small changes (a bug fix, a tweak to a number, a one-scene change) don't need the whole flow. Say which stages you propose to skip and why, and let the user decide. Never skip a gate silently.

## Status lines

Every design, PRD and ticket file has a `Status:` line near the top:

- design / PRD: `draft` → `approved` (only the user approves; set it when they say so)
- ticket: `ready` → `in-progress` → `done`

If an approved document has to change, set it back to `draft`, explain why, and get it re-approved.
