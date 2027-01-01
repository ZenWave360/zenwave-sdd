---
name: zenwave-tasks-from-models
description: Build the task board (docs/tasks.md) of one iteration straight from its use cases, its verification contract and its models (event models, ZDL, and ZFL if there is one), for a project with no generated code - an empty repository or a stack ZenWave SDK does not generate - as vertical slices by use-case outcome, the tracer bullet first, each task pointing at its model lines, test data and focused tests, and each guarantee at the slice that proves it. Also checks a finished iteration for anything still missing. Use in the HITL loop when the project was not generated with ZenWave SDK; for a generated one use zenwave-tasks-from-code-and-models.
---

# Tasks from the models

Nothing is generated: the tasks build the structure and the behavior together. The models are still the whole spec;
the stack, the layout and the conventions come from `AGENTS.md`, `docs/project.md` and the ADRs.

Two modes:

- **plan** (default): write `docs/tasks.md` for one iteration.
- **check**: at the end of the AFK loop, list what the iteration still misses. An empty list means done.

## Rules

- Every task points at the model lines it implements. The models are not edited here; a gap is a question
  ([question-format.md](references/question-format.md)) and the tasks that need it are blocked.
- Vertical slices, never layers. "All the entities", "the persistence layer", "the API" are not tasks. Each task
  crosses the layers it needs for one command, and a slice crosses the whole path.
- Read-only for code: this skill writes `docs/tasks.md` and `docs/questions/`, nothing else.
- The board is a file. With an address in `board` of the `spec` block, such as Jira or GitHub Issues, say so at the start and
  stop: the format of the board needs a file, and the AFK loop too.

## 1. Inputs

The paths of iterations, glossary and ADRs in this skill, and of the board, are the defaults. Where the `spec` block of
`docs/project.md` has `iterations`, `glossary` or `adrs`, what it says goes instead.

The person names the iteration ([iteration-format.md](references/iteration-format.md)) **and tells you where everything is**; what they do not say comes from
`docs/project.md`, referenced from `AGENTS.md`. Needed:

| Input | What |
|---|---|
| the iteration | `docs/iterations/<id>/iteration.md`, and the use cases it links to |
| the contract | `verification-contract.md`, approved, and `evc.md`: which check proves each guarantee, and what the application must offer |
| the event models | the ones its use cases link to |
| the ZDL models | the ZDL of every bounded context on the paths |
| the ZFL flows | the ones that take part, if there are any: many use cases have none |
| the API contracts | the OpenAPI and AsyncAPI files of those contexts, if they exist |
| the project | where the code will live (the repository or folders), the stack, the build and test commands: `AGENTS.md` and `docs/project.md` |
| the test data | `data.sql`, the JSON aggregates and the scenario matrix, if they exist yet |
| ADRs and glossary | `docs/adr/`, `GLOSSARY.md` |

An invocation can carry them, in any form the person likes:

```text
/zenwave-tasks-from-models 01-place-an-order
    use cases: architecture/use-cases/*.md
    zfl: architecture/business-flows/place-order-flow.zfl
    zdl: architecture/models/*-domain-model.zdl
    apis: architecture/apis/*.yml
    test data: src/test/resources
```

What is not given and not in `docs/project.md` (the models are in its `spec` block), look for in the conventional places; what you still cannot find, ask. Do
not guess a location, and do not plan from a subset of the inputs: say which ones are missing and stop. No contract, or no
checks yet: the steps before this one are `zenwave-verification-contract` and `zenwave-executable-contract`.

If the stack is not decided, the first questions are for the person: language, framework, persistence, how contexts
talk (in-process, broker), how tests run. Record the answers that qualify as ADRs.

Lint the models first (`bash .zenwave/bin/lint-zdl.sh --strict`; without a `spec` block in `docs/project.md`, name the files) and check the identities between models, as in
`zenwave-grill-models`. Model problems are questions, not tasks. If the folder you were given holds some code after
all, use `zenwave-tasks-from-code-and-models`.

## 2. The paths

As in [board-format.md](references/board-format.md): for each outcome of each use case, in the order of `iteration.md`, the
path that leads to it. Read it from the event model (screen, command, what comes back, screen), go on through the
`withEvents` of the command and the `@listener`s of the ZDL, and through the ZFL when one takes part, to its `end`.

S1, the tracer bullet, is the good outcome of the first use case. Another path is another slice; the refusals of one command
go together. An outcome with no path in the models is a question. Show the person the list of slices, with their outcomes and
the guarantees each one proves, before going on.

## 3. Tasks

- **S0 Baseline**, when the project is empty: the skeleton that builds and runs one test, the persistence and the
  in-process or broker setup the ADRs chose, and the test data loading in both test levels (focused unit tests and the
  integration suite). Keep it to what S1 needs; the rest arrives with the slices that use it.
- **S1**: the thinnest version of every element on the path that makes the success outcome happen end to end: the
  aggregate with only the fields and states the path uses, its persistence, the command, the event, the listener in the
  next context, the screen or API that starts it, and the test of the whole path. One task per command (with its listener), in path order.
- **Later slices** add what their path needs: new states and transitions, the branch in a command, the compensation,
  the timer, the extra fields. A task extends what an earlier slice built and depends on it.
- Each task fits a fresh context: one bounded context, a handful of files. `model:` the ZFL and ZDL lines, and those of the event model, including
  the entity and field lines it introduces; `test data:` the fixtures or scenario chains its tests start from;
  `tests:` the focused tests that prove it.
- Difficulty: `mechanical` when a previous task shows the pattern (the second listener after the first); `bounded`
  when the model lines and fixtures say everything; `advanced` for the first of each kind, cross-context calls,
  schedulers, external integrations.
- `HITL` for decisions and checks only a person can make. `blocked by:` every task it needs: the board is a DAG.
- What `evc.md` says the application must offer is a task of the first slice that needs it.
- The last task of each slice is the test of its whole path. If the slice proves a guarantee, that task also makes its checks
  pass: it names them in `tests:`. No task writes or changes a check.

Write `docs/tasks.md` (header: `iteration:`, empty `baseline:`, `branch: afk/<iteration>`). If a board exists for the
iteration, show the changes instead of overwriting. Run `bash .zenwave/bin/check-board.sh`: it also fails when an outcome is
in no slice, or a guarantee is not proved by exactly one.

## 4. Hand over

Tell the person the slices and their paths, the tasks per difficulty and type, the questions opened, the decisions
taken about the stack, and what test data is missing. What to look for when they review it: a slice that is a layer,
a task too big for one context, a tracer bullet that skips a context.

## Check mode

At the end of the AFK loop: for each path of the iteration, every command, event, listener, transition, compensation and
timer on it exists in the code and has a test, each outcome has the test of its path, and the checks of every guarantee pass. Report each gap with its
model lines and the task that should have covered it. Write nothing.
