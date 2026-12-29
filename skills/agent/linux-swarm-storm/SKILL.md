---
name: linux-swarm-storm
description: Use when multiple subagents or agent sessions share one Linux host and run builds, tests or Git writes at the same time, to prevent out-of-memory kills, CPU overload and conflicting changes. Excludes a few read-only agents and single heavy commands.
compatibility: Linux with cgroup v2 and a systemd 258+ user manager. Git 2.38+ for merge-tree.
---

# Run many agents on one host

Many agents may think at once, but few may run heavy commands. Host rules for
limits and delegation take precedence.

## Coordinator: create one queue

Choose `slots` × `cap` below 60% of available memory and `slots` × threads
near `nproc`. If `swarm.slice` already exists, share it unchanged.

```sh
slots=4 cap=4
dir="$XDG_RUNTIME_DIR/systemd/user"
mkdir -p "$dir"
printf '[Slice]\nConcurrencySoftMax=%s\nMemoryMax=%sG\nMemorySwapMax=0\n' \
    "$slots" "$((slots * cap + 1))" >"$dir/swarm.slice"
systemctl --user daemon-reload
```

`systemctl set-property` rejects the concurrency limit. Remove the file and
reload when the swarm ends.

## Worker: queue every build, test and evaluation

Put this in each brief with your cap and threads:

```sh
unit="swarm-$$"
systemd-run --user --scope --quiet --slice=swarm.slice --unit="$unit" \
    --description="$unit" --expand-environment=no -p MemoryMax=4G \
    -p MemorySwapMax=0 -p RuntimeMaxSec=10min -- COMMAND
rc=$?
systemctl --user show "$unit.scope" -P Result
systemctl --user stop "$unit.scope" 2>/dev/null
```

- Keep the cap per job. A shared cap alone can kill an innocent neighbor.
- On `oom-kill`, lower threads before retrying.
- Always stop the scope. A leftover child blocks its slot.
- Never queue from inside a queued job. Full slots deadlock.
- Run it in the background. Waiting counts against tool timeouts.
- Nix builds run in the daemon, outside these caps. Add `--max-jobs 1 --cores N`.

## Prevent conflicts

| Shared                 | Rule                                                                                                |
| ---------------------- | --------------------------------------------------------------------------------------------------- |
| Checkout and index     | One worktree and branch per writer. Parallel commits fail or include foreign files.                 |
| Stash                  | Shared by all worktrees. Commit to the branch instead.                                              |
| Files                  | Give each path and lockfile one owner.                                                              |
| Ports, databases, temp | Unique per agent. Use port 0 and `mktemp -d`.                                                       |
| Integration            | The coordinator merges one branch at a time. `git merge-tree --write-tree A B` exits 1 on conflict. |

## Spend fewer tokens

Every agent pays its startup context, so batch small tasks. Send paths, not
file contents. Request short results with exit codes. Run the full test suite
once, after integration.
