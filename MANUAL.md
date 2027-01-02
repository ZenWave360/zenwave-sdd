# zenwave-sdd manual

The [README](README.md) is the step by step. This is the method behind it, and the reference for each piece.

```
 discovery ─► grill the domain ─► models ─► grill the models ─► verification ─► generate ─► test ─► checks ─► board ─► gate
   brief,        glossary, ADRs,    ▲ (event      │               contract     (ZenWave SDK, data    (EVC)            (tag)
   Event Storming   iteration       │ models, ZDL,│                              optional)                              │
                                    │ ZFL)        │                                                                     │
                                    └─ you decide◄┘                                                                     ▼
                                         ▲                       orchestrator: implement ─► commit ─► review slice
                                         └──── questions (model gaps) ◄───────┘             (afk/ branch)
                                                                                                  │
                                                                    done ─► you merge it, signed ◄┘
```

## 1. Principles

- **The models are the spec.** ZDL says what (aggregates, lifecycles, commands, events, listeners, calls); the event
  models say what a person sees, asks for and sees next; ZFL says when and why, for the processes the system
  coordinates (policies, outcomes, compensations, timers). A project may have no ZFL,
  and may start with event models alone: every module has its ZDL before its code is generated
  ([which model says what](templates/event-models.md)). OpenAPI and AsyncAPI are the contracts. A medium
  service fits in a couple of hundred lines that a person can read and approve, which is what prose specs cannot give
  you at the speed an LLM writes them.
- **What to demonstrate is decided first.** The verification contract says what must be proven before release, and a person
  approves it. The checks that prove it are written from the spec before there is an implementation, by an agent that does
  not see one, and the agents that implement cannot change them.
- **People decide, agents look things up.** In the HITL loop the agents find the questions and you answer them. Facts
  (what the code does, what a file says) are the agent's job; decisions (business rules, names, boundaries) are yours.
- **The approved baseline is read-only for the AFK loop.** Models, API contracts, the verification contract, its checks and the test data are tagged at the gate.
  An agent that finds them wrong writes a question and stops that task; it never edits them or codes around them.
- **Models own structure.** A missing field, event, command or state is fixed in the model and regenerated, never
  hand-added to generated code. Regeneration is a HITL step: the person runs it on their own or assisted by
  `zenwave-regenerate`, never the AFK loop.
- **Vertical slices.** Work is sliced by the outcomes of the use cases, the good one of the first use case first (the tracer bullet), so every
  slice is testable end to end. Agents left alone slice horizontally (all entities, then all services); the board
  review is where you catch it.
- **Test first, from approved data.** The implementer starts from a fixture you approved and the outcome the ZFL
  names, writes the failing test, then the code. It cannot shape the test data to fit its code.
- **Small contexts, documents as memory.** Every task runs in a fresh context sized to fit. Whatever must survive a
  session lives in files: the models, the glossary, the ADRs, the board, the questions, the scope, the
  backlog.
- **What is left out is written too.** `docs/scope.md` says what the product does not do, on purpose: "Out" is not
  built; "Not now" is not built, nor designed around. What is in neither the models nor the scope is a gap, and a gap
  is a question in `docs/questions/`, never a guess; its `blocks:` says what waits for the answer. Work no model asks for (upgrade a library, apply an outbox) goes in
  `docs/backlog.md`: only you change it, agents propose items in their reports, and an item goes to the board when you
  pick it.
- **Review by a different model.** Never review code with the model that wrote it, and review per slice, not per task.

## 2. The HITL loop

| Step | Skill | Output | Who decides |
|---|---|---|---|
| Discovery and first models (new project) | `zenwave-grill-domain` | `use-cases/`, `GLOSSARY.md`, `docs/adr/`, `docs/domain.md`, then one `*.zdl` per bounded context, one event model per person and task, and one `*.zfl` per process that needs it | you, answering rounds of questions; you review the draft |
| The event models came first | `zenwave-models-from-events` | one `*.zdl` for each module that has none, linted against the event models | you, answering what they do not say, then on the table of each module before it writes |
| A new flow (existing project) | `zenwave-grill-domain`, then `zenwave-extend-models` | the new event model and `*.zfl`, glossary entries and ADRs; then the change list and additive changes to the existing `*.zdl` | you, answering the grilling, then on the change list before it edits |
| Challenge | `zenwave-grill-models` | model changes, ADRs, glossary entries | you |
| Understand or validate a spec somebody else wrote | `zenwave-spec-tour` | `docs/iterations/<id>/tour/`, played in VS Code | you, by watching: it lists the doubts and resolves none |
| Projections | ZenWave IDE plugin | diagrams, state machines, contracts | you, by looking |
| Verification contract | `zenwave-verification-contract` | `docs/iterations/<id>/verification-contract.md` | you approve it |
| Generate | ZenWave SDK (`zenwave-scripts.zw`); after a model change on existing code, on your own or with `zenwave-regenerate` | structure, APIs, test skeletons; on existing code, a curated diff plus compile stubs | deterministic; you review and commit the diff |
| Test data | `zenwave-test-data`, `zenwave-test-scenarios` | `data.sql`, JSON aggregates, scenario matrix | you approve the matrices |
| Executable verification contract | `zenwave-executable-contract` | the checks in `evc/`, failing, and `docs/iterations/<id>/evc.md` | you approve the expected results and the mutation hypotheses |
| Board | `zenwave-tasks-from-code-and-models` (code exists) / `zenwave-tasks-from-models` (none yet) | `docs/tasks.md` | you approve the slices |
| Gate | `zenwave-gate-check` | the checklist, then your tag | you |

It is not linear. Generating code shows a missing field; the test data shows a precondition no state can express;
the board shows a branch with no end. Each sends you back to the models, and the cheapest moment to find it is now.

### The iteration

The unit of both loops is the iteration, `docs/iterations/<id>/`: a group of use cases, with one contract, one board and one
baseline ([format](templates/iteration-format.md)). It used to be the flow, but a ZFL is optional: most use cases are a
person's path, told by an event model and a few commands. A use case always exists, always has outcomes, and whoever asked for it
can tell whether it is met.

The folders are a default, not a rule. The `spec` block of `docs/project.md` says where things are, and nothing about process: no
tool requires iterations, an `Actor:` line, numbers in the file names or a given folder, and without them less is shown. In
`iterations`, `board` is a path from the root of the repository, and `contract` and `report` are file names in the folder of each
iteration. For example, a project that uses OpenSpec could say this (not tried on a real one):

```yaml
spec:
  - useCases: openspec/specs/**/spec.md
    iterations:
      files: openspec/changes/*/proposal.md
```

The skills help in the loop with a person, with any AFK loop or with none. The orchestrator needs a board in a file.

### The two verification contracts

The **verification contract** says in natural language what must be demonstrated, with what technique and what evidence. The
**executable verification contract** is its projection in code: examples, properties, generated sequences and forbidden
scenarios. The names come from Sion and April, [Who Verifies the Builder?](https://arxiv.org/abs/2610.28667) (2026).

The first is written once the models are challenged. The second needs the structure to compile against and the test data to
start from, so it comes after both; and before the board, because each slice says which guarantees it proves. It stays in the
HITL loop because writing checks is where the ambiguities of the spec appear, and there you can close them.

The outcomes that no guarantee covers are proved by the tests of their slice, which the implementer writes first.

### Grilling

Both grilling skills follow Matt Pocock's [`grilling`](https://github.com/mattpocock/skills) skill, copied verbatim
(MIT) in `templates/grilling/`, plus a ZenWave layer, [templates/grilling.md](templates/grilling.md), that replaces
his `domain-modeling` with the glossary and ADR formats and the ZenWave languages. Nothing of his has to be
installed. The open decisions form a tree;
each round asks the whole frontier (the decisions whose prerequisites are settled), numbered, each with a
recommended answer, worded so that "yes" accepts it. The agent looks up facts itself, and writes the glossary and
the ADRs as decisions settle, not at the end. The ZenWave version walks a design tree specific to flows: actors and
scope, `end` outcomes, policies and branches, bounded contexts, `call` or event, compensations, timers, lifecycles,
correlation and lineage, rules, concurrency, personal data.

### The gate

The conditions start from the article [Two loops](https://ivangsa.com/articles/sdd-two-loops-model-driven-human-in-the-loop/):
the models are valid (lint, no LLM involved), reviewed by you and by the agents, covered by an approved verification
contract with a failing check for every guarantee and by test data for every branch, broken into an approved board, and
committed and tagged. `zenwave-gate-check` checks what is mechanical and
asks you for the rest. The tag `baseline/<iteration>-<n>` goes on the implementation repository and on each repository
that holds models, also the one with only the flow, its use cases or its event models, and is pushed, so "what was
approved" is one name everywhere.

### `docs/project.md` grows with the iteration

`docs/project.md` is written once, at install, and some of what the AFK loop needs does not exist yet:
where the test data and its scenario matrix are, the fixed test "now" the tests read through a `Clock`, and how long the
full suite takes (it can only be measured once generated tests run; with Testcontainers it is minutes, which is why
workers run only their focused tests). The template marks those facts `<after generation: ...>` and
`<after test data: ...>`. `zenwave-test-data` and `zenwave-test-scenarios` fill the row that points at the data;
`zenwave-gate-check` checks the three facts and the known failing tests, and prints the line to add when one is missing.
`docs/project.md` holds pointers and commands, one line per fact; the content itself stays where it was written, so it can
never contradict it. With `docs/project.md` complete, starting the orchestrator takes no briefing: "run the AFK loop for
`<iteration>`".

## 3. The AFK loop

### Roles

| Role | Who | Does | Never |
|---|---|---|---|
| You | the person | answer questions, pick backlog items, test the running application, change priorities and routing, merge | read every diff as it lands |
| Orchestrator | a Claude Code session with the `orchestrator` agent | plans from the board, hands tasks out, checks what comes back, merges, sends slices to review, writes the board, talks to you | write product code, edit the baseline, merge into your branch, sign |
| Worker | a Claude subagent, Codex or Grok, in a clone, fresh context per task | one task, test first, focused tests, a report | commit, push, edit the baseline |
| Reviewer | a worker that implemented none of the slice, a strong model | one slice, full suite, model axis and standards axis | edit anything but its report |

### The orchestrator is the scheduler

An earlier version of this repository ran the loop in a bash engine (`archive/zw-afk-engine`). It was a lot of code to
do what Claude Code already does: start agents in the background, be told when they finish, and decide what goes next.
The method that worked on ZenWave's own repositories, and the one used here, is an orchestrator session that:

- reads the plan (the board) and decides what can go in parallel;
- hands each task to a worker in its **own clone**, so no two jobs ever share a checkout;
- does not trust a process that ended: it looks for the report on disk and the commits in the clone;
- reads the report and the diff, repeats the tests itself, and only then merges;
- keeps the board and a short log current after every task, because that is what survives a restart or a compaction.

Its costs are known and accepted: it spends tokens reading reports, it cannot restart itself if it runs out of its own
usage limit, and a person has to bring it back; and when its conversation is compacted it relies on the board, the log
and the clones to recover what it knew.

### What runs in parallel

Tasks run at the same time when they touch different bounded contexts (the files in their `model:` fields), they do not
depend on each other, and they are under the limits of `.zenwave/routing.md`. Inside one flow that is often the early
slices: the calls that a command makes into three other contexts, the listeners of notifications and analytics.
Slices that extend the same command (the alternative outcomes of `bookSlot`, say) go one after another: they edit the
same method and would only produce merge conflicts. A task that depends on another starts after the other is merged, so
its clone already includes it. Codex runs one job at a time.

### Clones and merging

```
person's checkout ── .zenwave/work/integration   branch afk/<flow>, the baseline tag plus every merged task
                  ├─ .zenwave/work/T-02          clone, branch task/T-02, push disabled   (worker A)
                  ├─ .zenwave/work/T-03          clone, branch task/T-03, push disabled   (worker B)
                  └─ .zenwave/work/review-S1     throwaway clone at the slice's last commit (reviewer)
```

A worker can never push: its clone's push URL is `DISABLED`, which also makes it safe to run Grok with
`--always-approve`. The orchestrator commits what a worker brings (unsigned, with trailers), fetches the branch into
`integration` and merges it with `--no-ff`. Clones are deleted after the merge. Your own checkout is never touched.

### Routing

[`.zenwave/routing.md`](templates/routing.md) says who takes each kind of work, in order: a first choice and the
fallbacks for when it is out of quota or has failed twice. It also holds the commands that start Codex and Grok, the
limits (tasks at once, one Codex job), and the files no worker may change. The orchestrator reads it whenever it hands
work out, so you can change it in the middle of a flow, by editing the file or by telling the orchestrator.

Reviews go to a worker that implemented none of the slice when there is one. A review runs on a snapshot of the slice,
so the next slice can be implemented while it runs.

### Usage limits

Each CLI says it is out of quota in its own words (`You've hit your 5-hour limit · resets 6:30pm`, `usage limit … try
again at 9:39 AM`). A headless CLI does not wait: it prints the message and exits. The orchestrator notes the worker
and the reset in `.zenwave/handoff/<flow>/quota.md`, routes to the next worker from then on, and starts the
interrupted task again in the same clone with a handoff prompt (the original task, `git status`, the diff so far, the
last message of the previous worker). If every worker of a row is out, it tells you and schedules one wakeup at the
earliest reset.

### Git and signing

AFK commits go to `afk/<flow>` in the `integration` worktree, with `commit.gpgsign=false` there only. They carry the
trailers:

```
feat(place-order-flow): T-07 authorizePayment: emit exactly one outcome

AI-Agent: codex
AI-Model: gpt-6.1-sol
AI-Orchestrator: claude-code
```

You sign once per loop, when you have reviewed the result: `git merge --no-ff -S afk/<flow>`. Your GPG agent cache can
stay short. If your branch protection requires every commit to be signed, give the agents their own signing key (an
SSH or GPG subkey without passphrase, a distinct identity, revocable) instead.

### Exit

Every task `[x]` or `[!]`, every slice reviewed `[x]`, the full suite green, no open question that stops a task or a use case of the flow; and the check mode of
the tasks skill finds nothing missing between the models and the code. The orchestrator archives the board to
`docs/tasks/<flow>-<baseline>.md` and reports. Blocked tasks or open questions mean it is not done: they wait for you. To close without
deciding a question, change its `blocks:` from the task to the use case, or to `nothing`; only you do it. A board is not archived while a question names one of its tasks.

## 4. Tests: two levels

| Level | When | Data | Runs |
|---|---|---|---|
| Focused unit tests | each task | JSON aggregates (`src/test/resources/data/<persistence>/<Entity>/<n>.json`) loaded into in-memory repositories | the task's `tests:` only |
| Full suite | each slice review | `data.sql` loaded into Testcontainers | everything, once |

Build times grow with the project: running integration tests per task would leave the agents waiting most of the time.

## 5. Deployment shapes

Choose before writing ZDL; record it in `docs/project.md`.

| | Microservices (Kafka + AsyncAPI) | Modulith |
|---|---|---|
| Repositories | one per bounded context (plus its contracts) | one, a module per bounded context |
| ZDL consumer | `@asyncapi(api: XApi, channel: "...")` | `@listener(zdl: XZdl, event: ...)`, `@listener(event: ...)` |
| Inbound event code | `*ConsumerService` adapters over AsyncAPI consumer interfaces | `*EventsListener` with `@ApplicationModuleListener` |
| Synchronous calls | HTTP client behind a port | the other module's service interface |
| Archetype | `-Dkafka=true` | `-Dmodulith=true` |
| Unit of work | this repository's slice of each flow | the whole flow |
| Flow tests | consume and produce with a broker in Testcontainers; end to end in an environment | Spring Modulith `Scenario`, one JVM |

## 6. Known generator issues

Found with zenwave-sdk 2.7.x Kotlin templates. Check after every generation.

| Symptom | Cause | Workaround |
|---|---|---|
| Testcontainers cannot connect: database `DATABASENAME` doesn't exist | placeholder in `DockerComposeInitializer` | set the name (again after a forced regeneration) |
| "Named arguments are prohibited for non-Kotlin functions" in controller tests | Kotlin named arguments on Java OpenAPI DTOs | fluent setters |
| Repository `updateTest` fails on `Instant` fields | asserts `Instant.now()` equality | assert not null, or a fixed instant |
| OpenAPI `minLength: 1` on an array item | `X[] minlength(1)` maps to the wrong keyword | should be `minItems` |
| Unimplemented methods emit every `withEvents` alternative, never load or save | the generated-once body, by design | the board's tasks |
| Mappers pass `null` into non-null Kotlin parameters | unmapped fields | fix the lineage in the model, then `@Mapping` |

`data.sql`, the fixtures, `DockerComposeInitializer`, the `*Impl` classes, listeners and their mappers are generated
once: a normal regeneration keeps your edits but skips the methods a model change adds to them (a new `@listener`);
a forced one (`-f`) replaces them. Either way, take only what the change adds. By hand: for one class, delete it on
a clean tree, regenerate and keep the hunks you need with `git diff`; for many, regenerate with `-f` and roll back
what you don't want. Or let `zenwave-regenerate` do it in a scratch worktree: it sorts every file, merges the new
methods, stubs what has no implementation yet, runs the suite and leaves the diff for you to commit. Keep the files
your project changed on purpose (generated files you fixed or removed) in `docs/project.md`'s protected list.

## 7. Linting the models

`jbang zw -p Lint` (zenwave-sdk 2.8.0+) checks syntax, unknown types and events, unresolved clients, listener and call
targets, lifecycle states, and with `--strict` data lineage and mixed bindings. Exit 0 clean, 1 findings, 2 the tool
failed. With zenwave-sdk 2.12.0+ it takes ZFL files too: it checks the flow, then against its ZDLs, and runs a model
checker that explores every order of events and timers. Those findings are warnings that never fail the run: each one
comes with the steps that lead to it, for you to decide. It also takes event models (Mermaid `eventmodeling` diagrams, in
Markdown or alone), and checks them against the ZDL and the ZFL: see [event-models.md](templates/event-models.md). The skills call it through `.zenwave/bin/lint-zdl.sh` (installed by `install.sh`). Without files it checks, in one run, all
those of the `spec` block of `docs/project.md`, also the ones of other repositories (zenwave-sdk 2.12.1+), and writes
`target/zdl-lint/project.json`; with files, one run for each and `target/zdl-lint/<name>.json`; how to read the report is in `templates/zenwave-languages/lint.md`.

### The modeling rules

How a flow becomes ZDL (one model per bounded context, commands, events, `@calls`, multi-response results, lifecycles,
and `@asyncapi` or `@listener` by deployment shape) lives in `templates/zenwave-languages/modeling-rules.md`, with the
id and topic conventions next to it, both fetched from zenwave360.io (edited in the site repository, under
`src/content/languages/zdl/`). It came from the first skill of this repository, `zfl-to-zdl`, a scaffold generator that
`zenwave-grill-domain` and `zenwave-extend-models` replaced: the first writes the models from the decisions of the
grilling; the second takes a decided ZFL flow and brings the existing ZDL up to it, change list first.

## 8. Developing zenwave-sdd

- Shared formats live in `templates/` and are copied into each skill's `references/` (skills are installed one by
  one): `scripts/sync-references.sh` after editing them, `--check` in CI.
- `scripts/update-references.sh` refreshes the third-party and ZenWave material by fetching the latest versions:
  Matt Pocock's `grilling` (from GitHub); from zenwave360.io (`SITE_URL`, a local build works too) the generated ZFL and
  ZDL references for agents and their sources (grammars, modeling rules, lint guide, naming conventions); and the
  Arcadia Editions examples (one flow; orders and payments in both shapes). Then it syncs them into the skills. The
  language material is edited in the site repository, never here. Review `git diff` before committing.
- `bin/lint-zdl.sh` and `bin/check-board.sh` are installed into projects as `.zenwave/bin/`. The board checker
  validates the format and the graph of a board, and that it covers every outcome and guarantee of its iteration; try it on any `docs/tasks.md`.
- The bash engine of earlier versions is at the tag `archive/zw-afk-engine`.

## Credits

Grilling is Matt Pocock's skill (MIT), with a ZenWave layer; vertical slices, tracer bullets, the smart zone and the day/night
shift framing come from his workshop and from Dex Horthy (HumanLayer); the Ralph loop is Geoffrey Huntley's, and the practice of an orchestrator handing tasks to workers in clones comes from how ZenWave's own repositories were built.
