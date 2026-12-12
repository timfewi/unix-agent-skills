---
name: capability-incident-diagnoser
description: Use when a tool or MCP operation is missing, denied, rejects its input schema, fails to connect, or times out with uncertain effects. Excludes ordinary errors from the invoked program.
---

# Locate the failed boundary

Find the last confirmed step for this request. If the target program ran,
distinguish its own error from a failure to deliver the call. Prefer a
read-only observation that separates the remaining explanations.

| Symptom | Discriminating evidence |
| --- | --- |
| Missing operation | Compare the current session's tool list with server discovery or startup status. A configured server may be offline or filtered. |
| Invalid parameters | Compare the rejected field, type and nesting with the live operation schema. A CLI flag can have a different name. |
| Access refused | Look for an explicit policy decision, authentication challenge or scope error. `EACCES` and `EPERM` alone cannot identify the enforcing layer. |
| Connection lost | Match request ID and time against dispatch, acknowledgement and completion records. An acknowledgement can mean only queued. |

A missing tool may have an authorized fallback. Never bypass an explicit
denial through another route. Keep credentials and raw payloads out of
diagnostics.

## A write timed out

Check operation status or read back the specific target using the original
request ID, revision or other unique evidence. If applied, reuse the result.
If pending, observe that operation. A stale list or an empty search can miss
a completed write.

Retry only when non-execution is established or the service guarantees safe
replay for this request. Preserve the same idempotency key and payload within
its validity window. A `retryable` flag alone cannot rule out duplicates.

If uncertain, leave the write unresolved and identify the missing evidence.
