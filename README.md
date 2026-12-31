# zenwave-sdd

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/iterative-model-driven-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="images/iterative-model-driven-light.png">
  <img alt="Iterative model-driven development" src="images/iterative-model-driven-light.png">
</picture>

[Iterative Model-Driven development with ZenWave Domain Models and AI agents.](https://www.zenwave360.io/docs/ai-assisted-model-driven-development/) From EventStorming to working backend software in two loops:

- **Human in the loop (HITL).**
  - Discover your business with Domain-Driven Design techniques along with agentic interviews.
  - Model your domain using: ZDL for each bounded context, event models for what each person sees and does, ZFL for the processes the system coordinates, OpenAPI and AsyncAPI for the contracts.
  - Navigate and explore your models using ZenWave Platform for VSCode
  - Challenge your models assisted by your best AI agents.
  - Decide what must be demonstrated before release: the verification contract.
  - Generate Test data for each use case. Behaviour-Driven development by example.
  - Optionally generate a complete backend for Spring Boot (Java or Kotlin) with ZenWave SDK
  - Turn the contract into executable checks, before there is an implementation.
  - Ask your agent to split it into tasks sliced vertically.
  - Iterate until you are ready to approve and hand over to the agentic loop.
- **Away from keyboard (AFK).** Once you approve and tag that baseline:
  - An orchestrator hands each task to
  - an implementer agent
  - and each finished slice to a reviewer agent
  - commits the work
  - stops to ask you only when the models turn out to be wrong
  - Follow it from your phone and interact with the orchestrator to get reports and insights about its work.

## The models are the specs

Model your specs in structured languages

The models are the spec, so there is very little Markdown to read. The why is in the [MANUAL](MANUAL.md) and in the
articles [Reading Markdown is the bottleneck](https://ivangsa.com/articles/sdd-markdown-is-the-bottleneck/) and
[Two loops](https://ivangsa.com/articles/sdd-two-loops-model-driven-human-in-the-loop/).

## What you need

- Use [ZenWave Platform](https://www.zenwave360.io/zenwave-platform) to navigate your models and spec from VSCode
- [ZenWave SDK cli](https://www.zenwave360.io/docs/getting-started/) for linting your models and optionally generate complete Spring-Boot projects.
- For Spring Boot projects: a JDK, Maven, Docker.

## 1. Set up the project (once)

**1.1 Install zenwave-sdd** from a release tag. Run it again with a newer tag to upgrade, then review `git diff`:

```bash
(
  TAG="main" # tag or branch
  TMP_DIR=$(mktemp -d) || exit 1
  trap 'rm -rf "$TMP_DIR"' EXIT

  git clone -q --depth 1 --branch "$TAG" https://github.com/ZenWave360/zenwave-sdd "$TMP_DIR" &&
  bash "$TMP_DIR/install.sh" # --agents claude,codex,grok (default: all three)
)
```

It installs the skills for each agent (`.claude/skills`, `.agents/skills`, `.grok/skills`), the `orchestrator`,
`implementer` and `reviewer` agents (`.claude/agents`), and two checkers (`.zenwave/bin`: the lint of the models and the board
check). It creates, only if missing, `docs/project.md`, `.zenwave/routing.md`, `AGENTS.md` and `CLAUDE.md`.

**1.2 Fill in `docs/project.md`** and look at the routing if you plan to use a multi-agent/multi-model setup

- [`docs/project.md`](templates/project.md): where the models are (its `spec` block lists them, in this
  repository, a sibling one or an address; or a packaged jar), the shape (microservices or modulith), and the commands to compile, run the focused tests,
  run the full suite and lint the models. Every skill reads it first and stops if it is incomplete. The lines marked
  `<after generation: ...>` and `<after test data: ...>` are the exception: they are facts that do not exist yet (where
  the test data is, how long the full suite takes). The skills fill them in as the iteration goes, and the gate check
  reports what is still missing.
- [`.zenwave/routing.md`](templates/routing.md): which worker takes each kind of work (mechanical, bounded, advanced,
  review), who is the fallback, how Codex and Grok are started, how many tasks run at once, and which files no worker
  may change. Set it to the agents and subscriptions you have; change it any time.

```bash
grep -n '<' docs/project.md | grep -v '<after '    # no placeholder left, except the ones filled later
git add -A && git commit -m "chore: set up zenwave-sdd"
```

## 2. The HITL loop, for one iteration

An **iteration** is a group of use cases designed, approved, built and verified together
([format](templates/iteration-format.md)). It can be every use case of a first version, or some outcomes of one. A use case may
need a ZFL flow, an event model or only a command: the iteration does not care which.

**2.1 Discover the domain and draft the models** (a new project). Bring what you have: a brief or PRD, Event Storming
pictures, meeting transcripts.

```text
/zenwave-grill-domain docs/brief.md
```

It interviews you in rounds, with a recommended answer for every question, until the use cases, flows, bounded contexts,
commands, events, outcomes and rules are decided. When you confirm the understanding, it generates:

- one Markdown file per use case: its actor, its goal, every way it can end, and a link to its model
- `GLOSSARY.md`, with the ZFL and ZDL identifier of each term
- ADRs in `docs/adr/`
- `docs/domain.md`, a one-page summary with the list of flows
- `docs/scope.md`, what the product does not do, on purpose
- `docs/questions/`, what you could not decide yet
- `docs/iterations/<id>/iteration.md`, the use cases that are built now
- one event model per person and task: what they see, ask for and see next
- one ZFL file per business process that the system coordinates, if there are any
- one ZDL per bounded context, in your deployment shape, linted

You review and change them; nobody writes the first version by hand.

If you start from event models instead of a brief, `/zenwave-models-from-events docs/eventmodeling` derives the ZDLs from them, and
asks for what they do not say: aggregates, states, rules and errors.

**2.2 Add a flow to an existing project** (code and models already there). Instead of 2.1, grill the new flow, then
bring the existing ZDL up to it:

```text
/zenwave-grill-domain docs/refund-flow-notes.md
/zenwave-extend-models refund-flow.zfl     # or the event model, when there is no ZFL
```

`zenwave-grill-domain` interviews you about the new flow against the existing models, reusing their commands and
events where they fit. It generates:

- the new or changed use cases, `GLOSSARY.md` entries and ADRs
- the new event model, and the new ZFL flow if it needs one

`zenwave-extend-models` reads the new flow and works out what each existing ZDL needs for it. It shows you the change
list first, each change as additive, behavior or breaking and what it touches (other flows, consumers, stored data).
After your go, it generates:

- the new commands, events, listeners and calls, in each existing ZDL
- the new entities, fields, enum values, states and transitions
- a new ZDL, only if you decided on a new bounded context

It changes nothing else in the existing ZDL, and lints them.

**2.3 Challenge the models.**

```text
/zenwave-grill-models 01-place-an-order
```

The agent lints the models and looks for contradictions, missing correlations, fields with no source, branches that
never end, side effects never compensated. It asks you about each one, and generates:

- the model changes you decide (it edits a model only when you ask it to)
- new ADRs and `GLOSSARY.md` entries

Meanwhile, review the projections in the ZenWave IDE plugin: flow and sequence diagrams per branch, state machines,
the API contracts. Repeat until there are no questions left.

**2.4 The verification contract.**

```text
/zenwave-verification-contract 01-place-an-order
```

It proposes, and you decide, what must be demonstrated before release: a few falsifiable guarantees in business words, each
with the technique, the evidence you accept and the defects it must detect. It generates
`docs/iterations/<id>/verification-contract.md` ([format](templates/verification-contract-format.md)). You approve it.

**2.5 Generate** (ZenWave SDK projects).

> [ZenWave SDK](https://www.zenwave360.io/): *Model your domain. Generate the boring parts.* From ZDL, OpenAPI and
> AsyncAPI it generates Spring Boot services, event adapters (Kafka, Spring Cloud Stream, Spring Modulith), tests and
> infrastructure that stay aligned with the model. In production since 2022, Java or Kotlin, open source.
> [Getting started](https://www.zenwave360.io/docs/getting-started/).

Run the plugins of `zenwave-scripts.zw` from the IDE, or the `jbang zw`
command each one shows. It generates:

- entities, repositories, services, controllers, event producers and listeners
- the OpenAPI and AsyncAPI implementations
- unit and integration tests, with in-memory repositories and Testcontainers

Compile, look at the generated code, and if something is wrong, go back to the models: early code is throwaway code.
Commit when the structure is right.

**2.6 Test data**, the cases your tests start from (JPA projects):

```text
/zenwave-test-data
/zenwave-test-scenarios
```

`zenwave-test-data` writes one consistent example per entity. `zenwave-test-scenarios` writes a fixture for every
precondition, branch, failure and outcome of the use cases. Together they generate:

- `data.sql`, with the scenario chains and their ids (`C-01`…) in its header
- the same data as JSON aggregates, for the in-memory unit tests
- the scenario and coverage matrices, for you to review

Both skills add one row to `docs/project.md`, "Test data and scenario matrix", that points at the `data.sql` header: the
chains and the fixed test "now" stay in the header, `docs/project.md` only points at them. Once approved, agents never
change them.

**2.7 The executable verification contract.**

```text
/zenwave-executable-contract 01-place-an-order
```

An agent turns the approved contract into checks: examples, properties, generated sequences and forbidden scenarios. It works
from the spec and never looks at an implementation, so the checks cannot be bent to fit one. What the spec leaves ambiguous
shows up here, with you present. It generates:

- the checks, in `src/test/java/<package>/evc/` and `src/test/evc/`, compiling and failing because the behavior is missing
- `docs/iterations/<id>/evc.md`: which check proves each guarantee, and what the application must offer for them to run

It comes before the board, because each slice says which guarantees it proves. Once approved, agents run them and never
change them. At the end of the AFK loop, `docs/iterations/<id>/assurance-report.md` says what was demonstrated, with which evidence,
and you decide the release ([format](templates/verification-contract-format.md)).

**2.8 The board.**

```text
/zenwave-tasks-from-code-and-models 01-place-an-order      # there is code: generated with ZenWave SDK or not
/zenwave-tasks-from-models 01-place-an-order               # there is no code yet
```

Tell it where everything is, if `docs/project.md` does not say: the use cases, the event models, the ZDL and ZFL models, the API contracts, the code,
the test data.

```text
/zenwave-tasks-from-code-and-models 01-place-an-order
    use cases: ../arcadia-editions-modulith-api/use-cases/*.md
    zfl: ../arcadia-editions-modulith-api/business-flows/place-order-flow.zfl
    zdl: ../arcadia-editions-modulith-api/*-domain-model.zdl
    apis: ../arcadia-editions-modulith-api/*-openapi.yml
    code: src/main/kotlin
    test data: src/test/resources
```

It generates `docs/tasks.md` ([format](templates/board-format.md)):

- vertical slices by use-case outcome, the good outcome of the first use case first (the tracer bullet)
- each guarantee of the contract, at the slice that proves it
- each task with its model lines, its test data, its focused tests, its difficulty and what blocks it

Review it: the mistake to look for is a slice that is a layer ("all the mappers").

**2.9 The gate.**

```text
/zenwave-gate-check 01-place-an-order
```

It checks what can be checked (lint, open questions, test data, a check for every guarantee, the board's DAG and its coverage, the AFK setup, a clean tree), and that
`docs/project.md` says where the test data is, how long the full suite takes and which tests fail at the baseline (it prints the
line to add, it does not edit) and asks you
to confirm what only you can: that the models were challenged, the projections reviewed, the contract, the test data and
the board approved. It generates:

- the gate checklist, filled in
- the commands to commit, tag and push the baseline, `baseline/<iteration>-<n>`, in this repository and in each one with models

The tag is the contract: the AFK loop works from it and never changes models, contracts, checks or test data.

## 3. The AFK loop

An **orchestrator**, a Claude Code session you talk to, implements the flow from the approved board. It reads
`docs/tasks.md`, hands the ready tasks to workers, checks what they bring back, merges it, sends each finished slice to
a reviewer, and tells you how it goes. The workers are Claude subagents, Codex and Grok, and **you choose which one
takes each kind of work** in `.zenwave/routing.md`.

```bash
claude --agent orchestrator
```

**3.1 What it does.**

- It creates the branch `afk/<flow>` from the baseline tag in a worktree under `.zenwave/work/integration`, so your
  checkout is never touched.
- For every task it clones that branch into `.zenwave/work/<task>` (push disabled), writes a self-contained prompt, and
  starts the worker the routing picks for the task's difficulty, in the background. Tasks that touch different
  bounded contexts run at the same time; tasks in the same context, one after another.
- When a worker ends it does not trust the notification: it looks for the report on disk, reads it and the diff,
  checks that the approved models, contracts and test data are untouched, and runs the task's focused tests itself.
  Then it commits (unsigned, with `AI-Agent`, `AI-Model` and `AI-Orchestrator` trailers), merges into `afk/<flow>`,
  ticks the board, and deletes the clone.
- When every task of a slice is done, a reviewer runs the full suite, integration tests included, in a separate clone
  while work on the next slice goes on. It reports the model axis and the standards axis apart. A `FIX` becomes fix
  tasks on the same slice.
- A worker out of usage limit is noted with its reset time and skipped; the interrupted task goes to the next worker
  of the routing with a handoff of what was done.

Implementers write the failing test first from the approved fixtures, then the code, and run only the task's focused
tests.

**3.2 Talking to it.** It is a coworker. Ask it what runs and where, who found what in a review, what is blocked and
what waits for you; send it what you find while you test the running application, and it turns it into tasks; change
priorities, or the routing ("send the advanced tasks to Sonnet, Codex is out until six"). From your phone, with Claude
Code's remote access, it is the same conversation. Its state is the board, `.zenwave/handoff/<flow>/log.md` and the
clones, so a new session picks up from them.

**3.3 When the model is wrong.** A worker that cannot do its task with the approved models writes a question in
`docs/questions/Q-<nn>.md` (problem, evidence, options, a recommendation) and the task is blocked; the rest goes on.
The orchestrator tells you in three lines. Resolve it with `/zenwave-grill-models` on the question, change the models,
regenerate (on your own or with `/zenwave-regenerate`), update the test data and the board, and tag a new baseline.

**3.4 Done.** When every task is done, every slice reviewed and the suite green, the orchestrator checks the flow
once more against the models, archives the board to `docs/tasks/`, and tells you. Review and merge, signed:

```bash
git merge --no-ff -S afk/<flow>
```

When you tag a version of the code, add a row to a table in the README of its repository, with the tags of the specs it was
built from. The spec moves on at `main`, and the row says which one this code follows:

| Code | Models and contracts | APIs it consumes | Flow | Event models |
|---|---|---|---|---|
| `v1.0.0` | `orders-api` `release/service-all/v0.2.0` | `payments-api` `release/service-all/v0.1.0` | `orders-domain` `baseline/place-order-1` | none |

Delete the brief or PRD the models came from, if it is still around: the models are the spec now, and an outdated
requirement only misleads the next agent. First check that nothing is only there: what the models do not say belongs in
the scope, a question or the backlog. Next flow: back to 2.1, or 2.2 if the project now has code.

**Not included: unattended loops.** The orchestrator needs you to start it and, if it runs out of its own usage limit,
to restart it. If you want agents to run unattended, for a night on a server, a loop outside of this repository is the
tool for it. [Sandcastle](https://www.aihero.dev/sandcastle/branch-strategies) by Matt Pocock (MIT, TypeScript) runs
agents in a worktree inside a container and has loop templates; the board and the skills of zenwave-sdd work with it.

## Reference

The ten skills marked ✋ run only when you type their name (`disable-model-invocation: true`): they need your answers or
change what you approve, so an agent never starts one by itself. The others are also used by the agents.

| Skill | Loop | What it does |
|---|---|---|
| ✋ [zenwave-grill-domain](skills/zenwave-grill-domain/SKILL.md) | HITL | new project: interview from brief to glossary and ADRs, then a draft of every ZDL, event model and ZFL flow; existing project: the event model and ZFL of the new flow only |
| ✋ [zenwave-models-from-events](skills/zenwave-models-from-events/SKILL.md) | HITL | the event models came first: derives a ZDL for each module that has none, and asks for what an event model does not say. It reads the Mermaid class and state diagrams beside them too |
| ✋ [zenwave-extend-models](skills/zenwave-extend-models/SKILL.md) | HITL | existing project: takes a new flow, a ZFL or an event model, and adds to each existing ZDL what the flow needs, change list first |
| ✋ [zenwave-grill-models](skills/zenwave-grill-models/SKILL.md) | HITL | challenge the models; resolve open questions |
| [zenwave-spec-tour](skills/zenwave-spec-tour/SKILL.md) | HITL | a use case told slide by slide over the navigation map, for a stakeholder and for an architect, with the doubts the spec leaves open; seen in VS Code |
| ✋ [zenwave-verification-contract](skills/zenwave-verification-contract/SKILL.md) | HITL | what must be demonstrated before release: guarantees, evidence, defects to detect |
| ✋ [zenwave-regenerate](skills/zenwave-regenerate/SKILL.md) | HITL | after a model change on existing code: regenerate in a scratch worktree, merge only what the change adds, stub the rest |
| ✋ [zenwave-test-data](skills/zenwave-test-data/SKILL.md) | HITL | one consistent example per entity, `data.sql` and JSON |
| ✋ [zenwave-test-scenarios](skills/zenwave-test-scenarios/SKILL.md) | HITL | a fixture chain per precondition, branch and outcome |
| ✋ [zenwave-executable-contract](skills/zenwave-executable-contract/SKILL.md) | HITL | the checks of every guarantee, from the spec and never from the implementation |
| [zenwave-tasks-from-code-and-models](skills/zenwave-tasks-from-code-and-models/SKILL.md) | HITL, exit | the board when code exists, from the code and the models; the final check |
| [zenwave-tasks-from-models](skills/zenwave-tasks-from-models/SKILL.md) | HITL, exit | the board when there is no code yet; the final check |
| ✋ [zenwave-gate-check](skills/zenwave-gate-check/SKILL.md) | gate | the checklist before tagging the baseline |
| [zenwave-implement-task](skills/zenwave-implement-task/SKILL.md) | AFK | one task, test first, focused tests only |
| [zenwave-review-slice](skills/zenwave-review-slice/SKILL.md) | AFK | one slice, full suite, model and standards axes |
| [zenwave-model-gap](skills/zenwave-model-gap/SKILL.md) | AFK, HITL | write a question instead of changing a model |

| In your project | What it is |
|---|---|
| `use-cases/` | what each actor wants to achieve, and how it can end; in the models' repository, beside the flows |
| `GLOSSARY.md`, `docs/adr/`, `docs/domain.md` | the language, the decisions, the domain summary |
| `docs/project.md` | the files of the spec, in the block at its top; where the test data is, the shape, the commands, how long the full suite takes |
| `docs/iterations/<id>/` | the use cases of each iteration, its verification contract and the map of its checks |
| `docs/tasks.md`, `docs/tasks/` | the board of the iteration in progress, and the archived ones |
| `docs/questions/` | what nobody has decided, model gaps included; once you decide, the answer goes to the spec or an ADR and the question is deleted |
| `docs/scope.md` | what the product does not do, on purpose: "Out" and "Not now" |
| `docs/backlog.md` | work no model asks for; only you change it, agents propose items |
| `.zenwave/routing.md` | which worker and model take each kind of work, the limits, the protected files |
| `.zenwave/bin/` | the lint of ZDL files, ZFL files and event models, model checker included (`lint-zdl.sh`), and the board check (`check-board.sh`) |
| `.zenwave/work/` | the orchestrator's clones (not committed) |
| `.zenwave/handoff/<flow>/` | the record of each AFK run: `log.md` (ledger), `quota.md`, `prompts/`, `reports/` and `regen-reference-*.patch` are committed; `logs/` and raw worker output are not |

Licence: [MIT](LICENSE). The grilling skills include Matt Pocock's `grilling` skill verbatim, under its own MIT
licence ([templates/grilling/](templates/grilling/)).

Status: the skills and the orchestrator are new in this version and being validated on the Arcadia Editions and Pista
Aberta projects.
