# Handoff cues

Use only fields needed for this assignment, in the harness's existing task
or message mechanism. These are cues, not a mandatory file format.

## Assignment

- Outcome and observable acceptance criteria.
- Repository and base commit or exact snapshot; include relevant uncommitted
  work explicitly rather than assuming a committed snapshot contains it.
- Owned paths and shared areas reserved for the coordinator.
- Dependencies, interface decisions and tasks that must finish first.
- Relevant instructions, authority and configured resource or spending limits.
- Expected result: patch or commit, checks with results, artifact locations,
  assumptions and unresolved issues.

State whether the worker may edit or only inspect. Use the orchestration
capabilities actually available; native subagents do not imply support for
launching another provider's CLI. Do not widen authority to obtain that support.

## Return and acceptance

Identify the examined base and resulting revision, changed paths, exact checks
and outcomes, plus what could not be verified. Preserve useful partial results
on failure or interruption. A successful process exit and completed assignment
are distinct from passing acceptance.

For bug fixes, prefer the same independent regression check before and after.
Inspect whether the intended behavior was restored, not merely whether a check
was bypassed. Resolve integration conflicts with the relevant owner and recheck
affected behavior on the combined result. Reviewer findings refer to a revision;
repairing it can invalidate the previous verdict.

## Resume or redirect

Recover existing worker handles, ownership, accepted artifacts, pending
dependencies and the next action. Check whether jobs are still running before
retrying. On a changed requirement, update affected assignments and acceptance
criteria; preserve unaffected results.

## Common scheduling decisions

- Independent modules: separate writers; coordinator owns shared configuration.
- Shared API still unsettled: settle it before parallel dependent edits.
- Tiny or tightly coupled change: keep one implementer; add review if useful.
- Missing optional worker capability: continue serially within existing
  authority. If a mandatory control is missing, complete independent work
  and report the specific blocker.
