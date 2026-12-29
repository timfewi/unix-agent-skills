# unix-agent-skills

A small, curated set of [Agent Skills](https://agentskills.io/specification)
for coding agents (Claude Code, Codex, OpenCode and others) working on
Unix-like systems: Linux and macOS, bash and zsh, GNU and BSD userlands.

Each skill does one job, stands alone and is short enough to load whole.

The catalog assumes competent coding agents. Skills add narrow decision cues,
Unix-specific pitfalls and evidence requirements rather than reteaching
programming or imposing a universal sequence of steps. The harness owns
tool routing, permissions and context or memory facilities; skills do not
replace those controls or create parallel state stores.

## Domains

| Domain | Skill | Use when |
| --- | --- | --- |
| `agent/` | [`capability-incident-diagnoser`](skills/agent/capability-incident-diagnoser/SKILL.md) | a tool is missing, denied, rejects input or leaves a write unconfirmed |
| | [`linux-swarm-storm`](skills/agent/linux-swarm-storm/SKILL.md) | concurrent agents share a Linux host and need to coordinate heavy jobs and writes |
| `system/` | [`linux-workloads`](skills/system/linux-workloads/SKILL.md) | heavy Linux commands need limits, locks or tuning that take effect |
| | [`portable-shell`](skills/system/portable-shell/SKILL.md) | shell expansion, interpreters or utility flags differ across targets |
| | [`process-debugging`](skills/system/process-debugging/SKILL.md) | a process hangs, consumes resources, holds a port or repeatedly exits |

## Rules

- **Isolated.** A skill never names another skill or repository and never
  links outside its own directory. Skills may overlap a little rather than
  depend on each other. Names are unique across domains.
- **Short.** The whole `SKILL.md` stays within 400 words (target 150–300).
  Detail that is needed only sometimes goes into a linked reference.
- **Triggerable.** Front-load a concise, specific use case in `description`,
  including "Use when" or "Use for". Avoid triggers that capture routine work
  without adding useful guidance.
- **Resources.** `references/*.md`, `scripts/*.{py,sh}` and
  `assets/*.{md,txt,json}`, each linked from `SKILL.md`. Scripts are read-only
  helpers, declare their interpreters in `compatibility`, and are tested for
  success and failure.
- **Invocation policy.** Optional, linked `agents/openai.yaml` supports only
  `policy:` followed by `  allow_implicit_invocation: false` (or `true`). It
  controls native Codex discovery; other harnesses may ignore it. Explicit-only
  skills must also state their activation condition in the entrypoint. Extra
  metadata fields require a deliberate validator extension.
- **Evidence.** Every skill is selected by at least one positive case in
  [tests/routing_cases.json](tests/routing_cases.json); each group also has a
  negative and an ambiguous case. These are rubrics; the validator does not run
  a model. Claim a behavioral improvement only after comparing identical tasks
  with and without the change.

## Install

With Nix, `lib.skills` maps each skill name to its directory, and
`packages.<system>.skills` is a flat directory of all skills. Prefer the map
in modules: listing the package during evaluation imports from a derivation.

```nix
skills = inputs.unix-agent-skills.lib.skills;
# or pick some:
selected = { inherit (inputs.unix-agent-skills.lib.skills) portable-shell process-debugging; };
# a built directory, for tools that read it at build or run time:
skillsDirectory = inputs.unix-agent-skills.packages.${system}.skills;
```

Without Nix, link each skill directory into the harness's skill directory, for
example for Claude Code:

```sh
for skill in skills/*/*/; do ln -s "$PWD/$skill" ~/.claude/skills/; done
```

## Private overlay

Machine- or person-specific guidance does not belong here, and neither do
skills belong in project or host repositories. Keep personal skills in a
separate private skill repository with the same layout, install it next to
this catalog, and validate it with this catalog as a peer so it names no core
skill:

```sh
python3 scripts/validate.py --root ../my-private-skills --peer .
```

Give a personal variant the catalog skill's name to replace it, so agents see
one definition. Before publishing this catalog, run the validator with a
private term list kept outside this repository:

```sh
python3 scripts/validate.py --deny-file ~/path/to/private-terms.txt
```

## Development

```sh
devenv shell                 # project-check (Linux), python3, ruff, shellcheck, zsh, nixfmt, statix, deadnix
project-check fast          # or run the commands below directly
python3 scripts/validate.py
python3 -m unittest discover -s tests -p 'test_*.py'
nix flake check --no-build  # evaluates all three systems
```

## Support

Created and maintained by Tim Witter. If these skills save you time, please
consider starring the repository, sharing it with attribution, or supporting
its maintenance. Companies benefiting from this project are especially welcome
to sponsor continued development. Financial support is appreciated, never
required.

For sponsorship or support inquiries, contact
[hello@timwitter.com](mailto:hello@timwitter.com).

## Status

Four skills in two domains. The fast gate covers catalog and routing-fixture
validation, validator unit tests, the process snapshot's success and failure
paths, shell examples in available interpreters, Python checks, shellcheck
and Nix lint.

Routing cases are structural rubrics, not executed model comparisons.
No before/after model evaluation has established a quality improvement for
this catalog. The macOS helper paths and shell recipes are not verified by
the Linux gate; test them on macOS before claiming cross-platform behavior.
The `linux-workloads` commands need a systemd user manager and were exercised
by hand on NixOS with systemd 262; the gate does not run them.
