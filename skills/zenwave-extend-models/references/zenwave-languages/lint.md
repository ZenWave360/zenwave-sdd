# Linting ZDL

The judge of what you write. Run it on every ZDL you create or change, and read its answer before anything else:

```bash
jbang zw -p Lint zdlFile=<file.zdl> format=json strict=true
```

It is the `Lint` plugin of ZenWave SDK (2.8.0 or newer), one ZDL file per run. Run it from the directory of the project,
with the real path of the file, because `zdl client` references resolve relative to the ZDL file. In a zenwave-sdd
project, `bash .zenwave/bin/lint-zdl.sh --strict <file.zdl|dir>...` runs it for each file and writes the reports to
`target/zdl-lint/<name>.json`.

Read the result like this:

- **Exit code.** `0` clean. `1` findings (errors, or warnings with `--strict`). `2` the tool failed (bad path, linter
  crash): it means "lint broke", not "the model is wrong"; read `<name>.stderr.log` (kept whenever the exit code is
  not 0) and fix the invocation.
- **The report.** One JSON document, even when clean (`diagnostics: []`). Each diagnostic has `file`, `line`,
  `column` (1-based), `severity`, `ruleId`, `message` and `modelPath`. `modelPath` (for example
  `entities.Customer.fields.name.type` or `services.X.methods.y.withEvents.0`) says which element to fix. Fix the
  first error first: `zdl.reference-unresolved` on a `zdl client` is usually a cascade of parse problems in the
  *referenced* file, so lint and fix that one first.
- **stderr.** Debug logs and the parser's own `ZDL ERROR` lines. Ignore it when the exit code is 0 or 1; read it when
  it is 2.
- **`--strict`** also fails on the warnings `zdl.data-lineage` and `zdl.mixed-event-binding`, which are worth
  resolving in any model that agents will implement.
- **Custom linters.** `linters=` *replaces* the default set (`ZdlProblems,ZdlReferences,ZdlCalls,ZdlListener`), so a
  custom list must name the built-ins it wants to keep. Add the jar with `ZW_DEPS`.

Rule ids: `zdl.syntax`, `zdl.parser`, `zdl.transition-state`, `zdl.lifecycle-initial`, `zdl.lifecycle`,
`zdl.unknown-type|event|input|output|aggregate`, `zdl.semantic`, `zdl.reference-unresolved`, `zdl.calls-command`,
`zdl.listener-event`, `zdl.mixed-event-binding`, `zdl.data-lineage`.

## ZFL files

```bash
jbang zw -p Lint zflFile=<file.zfl> format=json
```

The same plugin (ZenWave SDK 2.12.0 or newer), report and exit codes, one ZFL file per run. `lint-zdl.sh` takes `.zfl`
files too, and writes `target/zdl-lint/<name>.zfl.json`. The ZDL of each system is read from its `@zdl(...)`, relative to
the ZFL file: lint and fix the ZDLs first.

- **Errors** (`zfl.syntax`, `zfl.parser`, `zfl.semantic`, `zfl.zdl-not-found`, `zfl.zdl-invalid`): fix them. Only the
  first syntax error is reported, and nothing else is checked until it is fixed.
- **Warnings of the flow against its ZDLs** (`zfl.semantic`, `zfl.lint`, `zfl.walk`, `zfl.zdl.*`): fix them, or say why
  not. `zfl.zdl.*` is what the flow uses and the ZDL of the system lacks: a service (`service-missing`), a command
  (`command-missing`), an event (`event-missing`), an emitted event that is not in the `withEvents` of its method
  (`event-not-declared`), or a `@transition` on a command that runs on an entity with a lifecycle (`no-transition`).
- **Warnings of the model checker** (`zfl.explore.E1` to `E8`): it explores every order in which events and timers can
  happen. Each finding has `trace`, the steps that lead to it, and most have `mermaid`, the same steps as a sequence
  diagram. They are questions about the design, not errors to silence: read the trace, and let the person decide. Never
  change a model only to make one go away.

| Rule | What it found |
|---|---|
| `zfl.explore.E1` | the flow stops and no `end` was reached |
| `zfl.explore.E2` | more than one `end` outcome is reached |
| `zfl.explore.E3` | an `end` is reached while an aggregate is not in the state it expects |
| `zfl.explore.E4` | a cycle that never finishes |
| `zfl.explore.E5` | a command runs while its aggregate is in a state that no `from` covers |
| `zfl.explore.E6` | never reached: a state, a `@transition`, an `end`, a `do` block, a timer, an `on` |
| `zfl.explore.E7` | a response the called command does not declare, or an event nobody consumes that is not an `end` |
| `zfl.explore.E8` | an event triggers a transition of an aggregate that does not exist yet |
| `zfl.explore.incomplete` | a note: the flow was not fully explored, and why |

E6 is often not a problem: a flow only uses part of a lifecycle, and the states that other flows reach show up here. One
that no flow of the project reaches is worth a question.
