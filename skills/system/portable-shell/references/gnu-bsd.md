# Utility differences worth probing

The examples assume a regular file in `$file` with an absolute or `./` path.
Use the column matching the installed tool. A machine can have both variants.

| Operation | GNU | macOS system utility |
| --- | --- | --- |
| Replace without a backup | `sed -i 's/a/b/' "$file"` | `sed -i '' 's/a/b/' "$file"` |
| File size in bytes | `stat -c %s "$file"` | `stat -f %z "$file"` |
| Modification time in seconds | `stat -c %Y "$file"` | `stat -f %m "$file"` |
| UTC date at epoch zero | `date -u -d @0 +%F` | `date -u -r 0 +%F` |
| Previous calendar day | `date -d yesterday +%F` | `date -v-1d +%F` |
| SHA-256 | `sha256sum "$file"` | `shasum -a 256 "$file"` |

## Avoid the variant when practical

- For a filter, use `sed -E 's/a/b/' < "$file"`. Redirecting back to the
  same file truncates it before sed runs. For replacement, check backup,
  permissions, symlink and hard-link requirements before choosing a method.
- `wc -c < "$file"` works for readable regular files when reading the whole
  file is acceptable. Leading padding can vary.
- `find ./tree -type f -exec cmd {} +` skips an empty set and preserves
  newlines. It needs neither `xargs -r` nor a delimiter convention.
- For one unwrapped line of Base64, encode via stdin and remove line breaks
  with `tr -d '\n'`. Preserve encoder errors before consuming the result.

## Keep expected misses distinct from failures

A pipeline normally returns the last command's status. With `pipefail`,
early reader exit can instead surface a producer's SIGPIPE. Check whether
the reader is supposed to consume the whole stream before changing options.

For a literal search in a script, handle grep directly. Avoid `grep -q`
when a match must still allow later read errors to surface.

```sh
if grep -F -e "$needle" "$file" >/dev/null; then
    printf '%s\n' found
else
    grep_rc=$?
    [ "$grep_rc" -eq 1 ] || exit "$grep_rc"
    printf '%s\n' absent
fi
```

Capture the exit code before logging. `if ! grep ...` inverts it, and
`|| true` discards both a normal miss and a failed search. Native zsh
reserves `status` as read-only.
