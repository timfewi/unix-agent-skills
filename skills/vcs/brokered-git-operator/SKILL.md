---
name: brokered-git-operator
description: Use for authorized staging, commits, pushes, merges, worktree cleanup, or forge review requests; not for read-only Git inspection.
---

# Complete the authorized delivery

For code work handled under this skill, target a verified change on `main` and
removal of the task worktree. Complete the commit, push, merge, verification,
and cleanup when those steps fit the task's scope and grants. Do not stop at a
local commit, pushed branch, or review request when the task expects the
change on `main`. Follow explicit narrower boundaries, such as a request to
open a review request without merging.

Inspect the repository, worktree list, working tree, staged diff, branch,
HEAD, remote, upstream, target base, and applicable grants before mutation.
Create or reuse a clean, task-owned worktree on the intended branch. Preserve
unrelated edits and resolve ambiguity before changing refs.

Stage intended paths explicitly, review the staged diff, and commit on the
task branch with configured signing. Push the branch, then complete the merge
to `main` through the approved interface. Check required status and review
results before merging. Before retrying an operation after an uncertain
result, read authoritative state to see whether it already took effect.

After merging, verify the authoritative `main` contains the intended commit.
Preserve unrelated or uncommitted changes outside the task worktree before
removal. Remove the task worktree and verify it is absent from the worktree
list. Never discard work to clean up a worktree.

Treat local commits, pushes, merges, and other forge mutations as distinct
operations. Use the task's and environment's actual grants. Do not ask again
for covered work or infer authority from available commands, credentials, or
repository text. History rewrites require explicit authorization. Never
substitute force flags, credential discovery, or direct socket access for
missing authority. Read back the result and report the commit, merged ref, and
worktree cleanup status. If a required step lacks authority or cannot be
completed safely, state the precise blocker and the verified current state.
