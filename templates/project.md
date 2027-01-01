---
spec:
  - from: ["../<models repository>", "https://raw.githubusercontent.com/<org>/<models repository>/main"]
    useCases: [use-cases/<name>.md]
    eventModels: [eventmodeling/<person>-<task>.md]
    zfl: business-flows/<flow>.zfl
    zdl: [<context>-domain-model.zdl]
    openapi: [<context>-openapi.yml]
    asyncapi: [<context>-asyncapi.yml]
  # Only when they are somewhere else than these defaults (ZenWave SDK 2.14.0 or newer):
  # - iterations: docs/iterations/*/iteration.md
  #   glossary: GLOSSARY.md
  #   adrs: docs/adr/*.md
---

# <Project>

What every zenwave-sdd skill and agent needs to know about this project: where the models are, its shape, its
commands, and where its test data is. `AGENTS.md` points here. Replace every `<placeholder>`; the skills stop when
this file is incomplete.

The placeholders marked `<after generation: ...>` and `<after test data: ...>` are the exception. They name facts that
do not exist at install time. The skill that produces the fact fills them in (`zenwave-test-data` and
`zenwave-test-scenarios` the test data row, `zenwave-executable-contract` the one of its checks; `zenwave-gate-check` reports the duration of the full suite as missing and
suggests the line). Skills do not stop for them. Each one is a pointer or a number on one line, never a copy of what
it points at.

## Where things are

**The files of the spec are in the `spec` block at the top of this file**, and only there: the editor, the linter and the
agents read it. Each entry is a place, `from`, with its files by kind. Leave out the kinds the project does not have.

- The places of `from` are tried in order for each file, and the first that has it wins: a folder, from this repository's
  root, or an address. With the models' repository cloned next to this one its files are used; without it, the ones of the
  address, which are only to read.
- Files in this repository go in an entry without `from`, and may use `*`: `zdl: docs/models/*.zdl`, or `**` for any
  number of folders: `useCases: docs/use-cases/**/*.md` (ZenWave SDK 2.14.0 or newer). An entry with an address names each file.
- The address is at `main` for the current spec. An implementation that stays at an old version lists only addresses, with
  the tag, and no folder.
- A ZDL of the block goes before the copy with the same `id` that the `@zdl(...)` of a flow names.
- `iterations`, `glossary` and `adrs` have a default, so they are in the block only when they are somewhere else. The skills write
  the defaults, and take the path of the block instead. `iterations` may be a group, with the file names of its contract and its
  report, and the board:

  ```yaml
  iterations:
    files: docs/releases/*/release.md
    contract: contract.md          # a file name, in the folder of each iteration
    report: report.md              # the same
    board: planning/board.md       # a path from the root of this repository, or an address
  ```

  The agents need a board that is a file. With an address, only the skills of the loop with a person work.

Everything else is in this table, with paths from this repository's root:

| What | Path |
|---|---|
| Domain summary | `docs/domain.md` |
| Archived boards | `docs/tasks/` |
| Questions nobody has decided yet | `docs/questions/` |
| Scope: what is left out on purpose | `docs/scope.md` |
| Backlog: work no model asks for | `docs/backlog.md` |
| Test data and scenario matrix | `<after test data: src/test/resources/data.sql, and what its header holds: the chains, the fixed test "now" and how tests read it (a Clock)>` |
| Executable verification contract | `<after generation: src/test/java/<package>/evc/, src/test/evc/ for the browser, and the commands that run them>` |
| Generation script | `zenwave-scripts.zw` (projects generated with ZenWave SDK) |
| Protected files | `<generated files the project changed or removed on purpose; a regeneration never takes them (zenwave-regenerate)>` |

**If `zenwave-scripts.zw` reads the models from a packaged artifact** (`@import(...)` and `classpath:/...`):

- the artifact (`groupId:artifactId:version`) and the folder inside it;
- how to extract the models when their repository is not cloned:
  `unzip -o -q -j <jar> '<folder>/*.zdl' -d target/models`;
- the staleness check, which must print nothing when the packaged copy matches the working copy (the generated code
  reflects the packaged one): `for f in <zdl dir>/*.zdl; do diff -q "$f" "target/models/$(basename "$f")"; done`;
- the command that repackages them.

## Shape

- Deployment: **microservices** (one bounded context per repository; Kafka and AsyncAPI; ZDL consumers use
  `@asyncapi`) or **modulith** (bounded contexts are modules; in-process events; ZDL consumers use `@listener`).
- Code already in place: yes (`zenwave-tasks-from-code-and-models`) or no (`zenwave-tasks-from-models`). Generated with ZenWave SDK: yes or no.
- Stack: `<Java or Kotlin, Spring Boot version, or another stack>`.
- Persistence: `jpa` or `mongodb`.
- Organization prefix and packages: `<com.example>`, modules `<...>`.

## Commands

```bash
# JDK and tools
export JAVA_HOME=<jdk>
# regenerate after a model change: a HITL step, by the person or assisted by zenwave-regenerate
# (scratch worktree, --force there, merge only what the change adds); never the orchestrator or its workers
<commands>
# compile, and collect MapStruct warnings
./mvnw -q -DskipTests clean compile 2>&1 | tee target/compile.log
# focused tests of a task (the implementer runs only these)
./mvnw -q test -Dtest='<TestClass>'
# full suite with integration tests and containers (once per slice review)
# <after generation: full suite takes about N minutes, needs Docker / Testcontainers / ...>
./mvnw -q verify
# lint the models of the spec block (ZenWave SDK 2.12.1 or newer)
bash .zenwave/bin/lint-zdl.sh --strict
# export the Hibernate DDL (JPA)
bash .claude/skills/zenwave-test-data/scripts/export-ddl.sh
```

The orchestrator gives the workers the focused command (with the task's `tests:`) and the reviewer the full one.

## Project rules

- Naming conventions (ids, channels, topics): `<link or list>`
- Decisions already taken that the models don't show: `<list, or the ADRs>`
