---
name: review-changes
description: Review the changes since a fixed point along two axes: Standards (AGENTS.md conventions and Godot practice) and Spec (does it do what the ticket/PRD asked?). Stage 6 of feature-flow, or whenever the user wants a review.
disable-model-invocation: true
---

Two-axis review, each axis in its own sub-agent with a fresh context so they don't bias each other.

## 1. Pin the fixed point

Use what the user gave (commit, branch, `HEAD~3`, ...); if nothing, ask. The diff is `git diff --merge-base <fixed-point>` plus untracked files (`git ls-files --others --exclude-standard`). Check the ref resolves and the diff is non-empty before going further.

## 2. Find the spec

The ticket(s) named in commit messages (`<slug> #NN`), their PRD and `design.md` under `docs/features/`. If none, ask; if there is none, skip the Spec axis and say so.

## 3. Spawn both sub-agents in parallel

**Standards** gets the diff commands and this brief: "Check the diff against the conventions in `AGENTS.md` and the ADRs in `docs/adr/`, plus these Godot-specific judgement calls: node paths that will break when the scene tree changes (prefer `@onready`/`%UniqueName`/exported references); scenes reaching up into parents or siblings instead of emitting signals; missing static types; logic in `_process` that should be event-driven; resources mutated at runtime when they're shared (`.tres` files are shared unless duplicated); hand-edited `.tscn`/`.tres` with inconsistent uids or ids; game rules living in scene scripts where they can't be unit tested; new or changed rules without GdUnit4 tests, or tests coupled to implementation details (see the `tdd` skill); duplicated logic; misleading names; speculative generality. Cite the rule for hard violations; label smells as judgement calls."

**Spec** gets the diff commands, the spec paths and this brief: "Report (a) acceptance criteria, requirements or listed tests missing or partial, (b) behaviour not asked for (scope creep), (c) requirements implemented incorrectly. Quote the spec line for each."

## 4. Report

Show both reports under `## Standards` and `## Spec`, without merging or re-ranking. End with one line: findings per axis and the worst in each. Then ask the user which findings to fix. Don't fix anything unasked.
