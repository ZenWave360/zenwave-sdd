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

The lint checks the ZDL files. It does not check the ZFL: the ZenWave editor checks ZFL files, and the ZFL page lists
those checks. Without the editor, read the flow against the ZFL guide and the example.
