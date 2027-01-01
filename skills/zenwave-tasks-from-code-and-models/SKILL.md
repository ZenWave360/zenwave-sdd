---
name: zenwave-tasks-from-code-and-models
description: Build the task board (docs/tasks.md) of one iteration from the project's existing code, its use cases, its verification contract and its models - event models, ZDL, ZFL if there is one, API contracts and test data, wherever they live - as vertical slices by use-case outcome, the tracer bullet first, each task pointing at its model lines, test data and focused tests, and each guarantee at the slice that proves it, only for the behavior the code still lacks. Also checks a finished iteration for anything still missing. Use in the HITL loop when code exists (generated with ZenWave SDK or not), when asked to plan or slice an iteration, or at the end of the AFK loop to confirm nothing is left. With no code at all use zenwave-tasks-from-models.
---

# Tasks from code and models

The project already has code: generated with ZenWave SDK (entities, services, events, listeners, mappers, controllers,
test skeletons), written by hand, or both. The tasks are the behavior the code lacks for this iteration, and nothing else.
Never plan classes, interfaces or contracts that already exist.

Two modes:

- **plan** (default): write `docs/tasks.md` for one iteration.
- **check**: at the end of the AFK loop, list what the iteration still misses. An empty list means done.

## Rules

- The models are the spec: the event models say what a person does and sees, the ZDL what exists, the ZFL when and why. Every task points at the model lines it implements.
- Never edit the models, API contracts, the verification contract, its checks or the test data, and never invent a business rule. When the models cannot
  express what an outcome needs, write a question ([question-format.md](references/question-format.md)) and block the
  tasks that depend on it.
- Read-only for code: this skill writes `docs/tasks.md` and `docs/questions/`, nothing else.
- The board is a file. With an address in `board` of the `spec` block, such as Jira or GitHub Issues, say so at the start and
  stop: the format of the board needs a file, and the AFK loop too.

## 1. Inputs

The paths of iterations, glossary and ADRs in this skill, and of the board, are the defaults. Where the `spec` block of
`docs/project.md` has `iterations`, `glossary` or `adrs`, what it says goes instead.

The person names the iteration ([iteration-format.md](references/iteration-format.md)) **and tells you where everything is**; what they do not say comes from
`docs/project.md`, referenced from `AGENTS.md`. Needed, all of them:

| Input | What |
|---|---|
| the iteration | `docs/iterations/<id>/iteration.md`, and the use cases it links to |
| the contract | `verification-contract.md`, approved, and `evc.md`: which check proves each guarantee, and what the application must offer |
| the event models | the ones its use cases link to |
| the ZDL models | the ZDL of every bounded context on the paths |
| the ZFL flows | the ones that take part, if there are any: many use cases have none |
| the API contracts | the OpenAPI and AsyncAPI files of those contexts |
| the code | the source folders that implement them: one per module or per repository |
| the test data | `data.sql` and the JSON aggregates (`src/test/resources/data*`), and the scenario matrix if there is one |
| ADRs and glossary | `docs/adr/`, `GLOSSARY.md` |

An invocation can carry them, in any form the person likes:

```text
/zenwave-tasks-from-code-and-models 01-place-an-order
    use cases: ../arcadia-editions-modulith-api/use-cases/*.md
    zfl: ../arcadia-editions-modulith-api/business-flows/place-order-flow.zfl
    zdl: ../arcadia-editions-modulith-api/*-domain-model.zdl
    apis: ../arcadia-editions-modulith-api/*-openapi.yml
    code: src/main/kotlin
    test data: src/test/resources
```

What is not given and not in `docs/project.md` (the models are in its `spec` block), look for in the conventional places; what you still cannot find, ask. Do
not guess a location, and do not plan from a subset of the inputs: say which ones are missing and stop. No contract, or no
checks yet: the steps before this one are `zenwave-verification-contract` and `zenwave-executable-contract`.

If `docs/project.md` gives both a working copy and a packaged copy of the ZDLs, run its staleness check. Generated code
reflects the packaged copy: a difference means "regenerate first" (`zenwave-regenerate`), not tasks. After a
regeneration, each compile stub (`compile stub: implemented by a task of docs/tasks.md`) and each listener the
regeneration left out (its report, or `.zenwave/handoff/<iteration>/`) is a task.

## 2. The models hold

Lint every ZDL and ZFL on the paths:

```bash
bash .zenwave/bin/lint-zdl.sh --strict      # the files of the spec block of docs/project.md; without a block, name them
```

Lint errors, and `zdl.data-lineage` warnings, are model gaps. A warning of the model checker (`zfl.explore.*`) that
nobody has decided is a question for the person, not a task. Exit code 2 is a tooling problem: report it and stop.

Check the identities: each command, event and view an event model shows exists in its ZDL and, when there is a ZFL, each `@zdl(...)` path resolves, each command and event it names
exists in its ZDL, each `@compensates(x)` names a command. A mismatch is a model gap.

## 3. The paths of the iteration

For each outcome of each use case, in the order of `iteration.md`, find the path that leads to it:

- what the person does, from the event model: screen, command, what comes back, screen;
- what the system does next, from the ZDL: the `withEvents` of the command, and every `@listener` (or `@asyncapi`) of those
  events, in any context;
- when a ZFL takes part, its steps to an `end`: `when <Event> do <command>`, `call`, `response`, `on <Result> emits`,
  `@outcome`, `@failure`, `@compensates` and `@time`;
- a use case that starts in a timer or in another system has no screen: start from its command.

Write each path as in the board: `<Screen> (screen) > command > Event > command[outcome] > ... > <Screen> (screen)`. Then
make the slices:

- The good outcome of the first use case is **S1, the tracer bullet**.
- Another path is another slice. When several branches reach the same outcome (declined, retries exhausted, timer expired all
  end in a cancelled order), each branch is its own slice, in the order a person would demo them.
- The refusals of one command (its guards and named errors) go together, not one slice each.
- A loop (a retry that feeds back into a command) is its own slice, after the path it retries.
- Each guarantee of the contract goes to one slice: the first one after which its checks can pass.
- An outcome that no model path reaches is a model gap.
- Show the list to the person before going on, with the outcomes and guarantees of each slice, and let them reorder or
  merge.

## 4. What is missing on each path

For each command on each path, resolve it to its ZDL lines (service method, input, `withEvents`, `@transition`,
`@listener` / `@asyncapi`, `@calls`) and to its code (the service method, the listener, the mappers, the controller,
the tests). Then check the code against what the model says: load, guard, mutate, persist, branch, call, side effects,
idempotency, external integrations, listener wiring, mapper gaps, web layer, tests and test data.

For code generated with ZenWave SDK, [generated-code.md](references/generated-code.md) tells you which files are
generated and which are the developer's, and how an unimplemented method looks (the `TODO` bodies, the "emit every
alternative" shape). For code written by hand, look for each model element in the code directly: a command with no
method, a method that ignores a `@transition`, an event never emitted, a listener never wired.

Run the project checks from `docs/project.md` (clean compile, unmapped targets, `TODO` markers) and use their output as
evidence.

Whatever needs a field, event, command, state, listener or correlation the models don't have is a model gap: write
a question, don't plan code around it.

## 5. Tasks

Turn what is missing into tasks, following [board-format.md](references/board-format.md):

- **S0 Baseline**, only if needed: it compiles, the test data loads, mapper warnings that break runtime.
- Within a slice, one task per command (or per listener plus its command), in path order, sized to fit a fresh
  context: one bounded context, a handful of files. Split anything bigger.
- A command already done by an earlier slice is not repeated; the later task depends on it.
- `model:` the lines of the ZDL, the ZFL and the event model, `test data:` the fixtures its tests start from: the chain ids of the scenario
  matrix in the `data.sql` header (`C-03`), or the JSON aggregates for the focused unit tests, `tests:` the focused tests that prove it.
  If a precondition, branch or outcome has no fixture, say so to the person: the test data is part of the gate.
- Difficulty: `mechanical` when the code next to it already shows the pattern; `bounded` when the model lines and
  the fixtures say everything; `advanced` when it combines contexts, ADRs, a scheduler or an external integration.
- `HITL` for what needs a person: a provider choice, a credential, a visual check.
- `blocked by:` every task it needs, so the board is a DAG. A task blocked by a question is `[!]` with
  `blocked: Q-<nn>`.
- What `evc.md` says the application must offer is a task of the first slice that needs it.
- The last task of each slice is the test of its whole path. If the slice proves a guarantee, that task also makes its checks
  pass: it names them in `tests:`. No task writes or changes a check.

Write `docs/tasks.md`: header with `iteration:`, empty `baseline:`, `branch: afk/<iteration>`. If a board exists for
this iteration, show the person what changes instead of overwriting their edits. Run `bash .zenwave/bin/check-board.sh`: it
also fails when an outcome is in no slice, or a guarantee is not proved by exactly one.

## 6. Hand over

Tell the person: the slices with their outcomes, paths and guarantees, the number of tasks per difficulty and type, the questions opened, the
missing fixtures, and the first slice that can start. The board is for them to review: a horizontal slice ("all the
mappers", "all of payments") is the mistake to look for.

## Check mode

At the end of the AFK loop, for the iteration on the board: steps 2 to 4 again against the code as it is now. Report
every gap still found, each with its model lines and the task that should have covered it. Write nothing. The checks
of every guarantee must pass too. Nothing found means the iteration is done.
