---
name: portable-shell
description: Use for shell portability bugs involving bash, zsh, sh, shebangs or GNU/BSD utility differences across Linux and macOS. Skip routine command execution.
---

# Isolate the portability difference

Reproduce the failing invocation. Direct execution uses the shebang,
`sh file` selects sh, and sourcing uses the caller's shell and options.
`$SHELL` can describe a different interpreter. For a missing interpreter,
check the first line for CRLF and resolve the interpreter in the launcher's
actual environment. An `env` shebang depends on that environment's PATH.

## Did the arguments change?

Replace the utility with a probe in the same shell and call it with the
original expression. Inspect only synthetic inputs.

```sh
show_args() {
    printf 'argc=%s\n' "$#"
    for arg do printf '<%s>\n' "$arg"; done
}
```

- Native zsh normally keeps an unquoted scalar together, rejects unmatched
  globs and can expand leading `=`. Quote literal patterns and separators.
- Preserve argument boundaries with `"$@"` or quoted array expansion.
  Splitting a space-joined string cannot recover filenames containing spaces.
  Use `find ... -exec ... {} +` for batches of paths.
- For Bash 3.2 targets, avoid associative arrays, `mapfile` and `${var,,}`.

## Did the utility behave differently?

Resolve the executable with `command -v` in the failing environment. Probe the
required behavior on a disposable fixture. OS names and a rejected
`--version` cannot distinguish GNU, BSD, BusyBox and wrappers.

See the [utility examples](references/gnu-bsd.md) for flags and exit status
handling. Exercise the fix with empty input, an awkward filename or a real
error as relevant. Report which shell and utility combinations ran. Changing
shells on Linux still exercises Linux utilities.
