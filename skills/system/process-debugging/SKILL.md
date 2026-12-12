---
name: process-debugging
description: Use for live Linux or macOS process hangs, resource spikes, occupied ports, zombies or service restart loops. Excludes ordinary application exceptions.
compatibility: scripts/proc-snapshot.sh uses POSIX sh, ps, pgrep and standard Unix utilities. Optional lsof reports local TCP and UDP ports.
---

# Diagnose a live process

For a known PID run `sh scripts/proc-snapshot.sh PID` from this skill
directory. The [snapshot](scripts/proc-snapshot.sh) omits command lines,
working directories and peer addresses. It shows up to 20 children and
20 local ports. A listed port can belong to an outgoing connection.

For a listener, query the specific port, for example
`ss -ltnp 'sport = :3000'` or `lsof -nP -iTCP:3000 -sTCP:LISTEN`.
Check which network namespace you observed. Permissions can hide ownership.

| Observation | What would distinguish the cause? |
| --- | --- |
| R or high %CPU | Compare accumulated CPU time over a known interval. Inspect hot threads if CPU time advances while work stalls. |
| Growing RSS | Compare samples under similar load and check memory limits or OOM events before inferring a leak. |
| S or D | Correlate a repeated wait channel with child activity or I/O. A zero channel can mean hidden data. |
| Z | Inspect the parent’s wait logic. The child has already exited. |
| T | Check for job control or a debugger before resuming. |
| PID changes | Follow the supervisor's exit status, restart count and recent logs for that unit. |

Confirm PID, owner and start time before comparing samples or signaling.
Snapshots race with exits and PID reuse. Distinguish missing visibility from
absence. Trace attachment can pause the target. Keep intrusive probes and
restarts within authorization, and never signal an unrelated process.
