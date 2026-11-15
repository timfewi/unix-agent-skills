---
name: multi-agent-coordination
description: Use when coordinating several coding agents, dividing a large implementation into independent work packages, or reconciling their results; not for routine edits or merely explaining multi-agent systems.
---

# Coordinate work toward one accepted result

Keep one coordinator accountable for scope, acceptance, dependencies and
integration. Reuse existing authority and harness task tracking; this skill
adds no approval gate or parallel state store.

## Delegate only useful work

- Inspect current source, shared working state and available agent controls.
  A long request alone does not justify more workers. Resolve a shared
  prerequisite before dispatching dependent changes.
- Give each worker a coherent outcome, including diagnosis and relevant
  tests. Delegate independent research or review where useful; avoid
  compulsory planner/coder/tester handoffs.
- Send only needed context: goal, base revision, owned paths, dependencies,
  acceptance, constraints and expected evidence. Keep roles independent of
  provider or model. Use [handoff cues](references/handoffs.md) when needed.
- Assign one writer per shared working tree or file area, including lockfiles.
  Give parallel writers distinct branches; coordinate shared ref changes centrally.
  Isolated working copies help integration but do not prove security
  isolation. In shared workspaces, preserve others' changes.
- Start with the smallest useful team. Bound concurrency and repair attempts
  using task and harness limits; include nested workers and retries. Keep
  spawning with the coordinator unless bounded delegation is supported.
  Prompts cannot enforce hard budgets or access controls. Resolve any
  required unavailable control before dependent execution.

## Supervise and integrate

- Continue useful coordinator work while workers run. Relay changed user
  requirements to affected workers; stop obsolete work and preserve partial
  results before cleanup. Do not duplicate a live assignment on resume:
  inspect handles, ownership, revisions and saved evidence first.
- Treat worker completion as a claim. Inspect the patch or commit, check
  results, assumptions and remaining gaps. Keep blocked, failed, canceled
  and partial outcomes distinct from accepted work.
- Give independent reviewers a fixed revision, requirements and evidence
  in fresh context; they must not edit the reviewed tree.
- Integrate centrally. Run applicable acceptance checks on the combined
  result, renewing reviews or checks whose inputs changed. Retain valid
  evidence for unchanged inputs. Never reset unrelated work to resolve
  conflicts.

Finish with integrated changes, evidence and remaining limitations. A worker's
exit code or approval is insufficient. Remove roles and repeated handoffs
that add no observed value; measure improvement before claiming it.
