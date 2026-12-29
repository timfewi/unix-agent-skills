---
name: linux-workloads
description: Use when running, capping, timing out, locking or tuning builds, test suites and other heavy commands on Linux with systemd, cgroup v2 or Nix. Excludes diagnosing an already misbehaving process and routine short commands.
compatibility: Linux with cgroup v2 and a systemd 254+ user manager. Nix advice assumes a multi-user daemon.
---

# Run heavy work inside limits that apply

Host rules for sandboxes and time limits take precedence. A scope limits
resources, not file or network access.

## Bounded run

```sh
unit="work-$$"
systemd-run --user --scope --quiet --unit="$unit" --description="$unit" \
    --expand-environment=no -p MemoryMax=4G -p MemorySwapMax=0 \
    -p RuntimeMaxSec=10min -p TimeoutStopSec=5s -- COMMAND
rc=$?
systemctl --user show "$unit.scope" -p Result,MemoryPeak,TasksCurrent
systemctl --user stop "$unit.scope" 2>/dev/null
systemctl --user reset-failed "$unit.scope" 2>/dev/null
```

- `Result` shows `oom-kill` or `timeout` even when `rc` is 0.
- Background children outlive a successful COMMAND until the scope stops.
- `--expand-environment=no` keeps `${name}` in quoted scripts intact.
  `--description` keeps arguments, including secrets, out of the journal.
- Without `--scope`, COMMAND starts in the home directory without your
  environment. Add `--same-dir` and `-E NAME`.

## Pick the control that works

| Goal | Use | Trap |
| --- | --- | --- |
| Limit a Nix build | `--max-jobs N --cores M` | The daemon builds outside your scope. Limits apply per client and add up. |
| Pin CPUs | `taskset -c 0-3` | `AllowedCPUs=` is ignored without cpuset delegation. |
| Size a pool | explicit `-j` | Some runtimes ignore `CPUQuota=` and count every CPU. |
| Protect foreground I/O | the tool's bandwidth limit | `ionice` does nothing when `/sys/block/*/queue/scheduler` selects `none`. |
| Cap memory | `MemoryMax=` with `MemorySwapMax=0` | `MemoryHigh=` alone can stall a job. Files on tmpfs count as memory. |
| Serialize across Git worktrees | `flock -n -E 75` on a file in `git rev-parse --git-common-dir` | Children inherit the lock. Run `flock` inside the scope and stop the scope afterwards. |
| Clone a large tree | `cp -a --reflink=always` | `auto` silently copies in full. |

## Tune from pressure

Load average includes tasks waiting for I/O. Read `/proc/pressure/*` while
the job runs. CPU `some` alone can mean full use. Reduce jobs when memory
`full` or swap-in keeps rising.

Before claiming a speedup, change one setting and repeat the command with the
same cache state. Report limits you could not enforce.
