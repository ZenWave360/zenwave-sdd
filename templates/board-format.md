# The task board: `docs/tasks.md`

One board per iteration ([iteration-format.md](iteration-format.md)), in the implementation repository. It is the plan of the AFK loop and its state.
The `zenwave-tasks-*` skills write it in the HITL loop, the person approves it at the gate, and from then on only
the orchestrator changes it. The person asks the orchestrator for changes (new tasks from QA, another priority); they
don't edit the board while it runs. When the iteration is done it is archived as `docs/tasks/<iteration>-<n>.md` and
`docs/tasks.md` is removed.

People, agents and `bin/check-board.sh` all read it, so the format is strict: one task per line, fields indented below
it.

## Shape

```markdown
# 01-place-an-order: tasks

iteration: docs/iterations/01-place-an-order/iteration.md
baseline: baseline/01-place-an-order-1
branch: afk/01-place-an-order

## S0 Baseline
review: [ ]

- [ ] T-01 mechanical AFK The project compiles and the test data loads
      tests: ./mvnw -q test -Dtest='*RepositoryIntegrationTest'

## S1 The order is confirmed and paid (tracer bullet)
outcomes: place-an-order.1
proves: G1
path: StartOrderCheckout > startOrderCheckout > reserveStock > OrderCreated > authorizePayment[authorized]
      > confirmOrder > confirmStockReservation > scheduleFulfillment[FulfillmentScheduled]
      > capturePayment[PaymentCaptured] > sendOrderConfirmation > end completed
review: [ ]

- [ ] T-02 bounded AFK startOrderCheckout: reserve the stock, create the order, emit OrderCreated
      model: place-order-flow.zfl:84-89, orders-checkout-domain-model.zdl:112-118
      test data: data/jpa/Order/1.json, data/jpa/StockReservation/1.json
      tests: OrdersCheckoutServiceTest
      blocked by: T-01
```

## Header

| Line | Meaning |
|---|---|
| `# <iteration>: tasks` | the id of the iteration |
| `iteration:` | path of its `iteration.md`, relative to the repository root |
| `baseline:` | the git tag the person put on the approved models, contract, checks, test data and board (empty until the gate) |
| `branch:` | the branch the orchestrator integrates into, `afk/<iteration>` |

## Slices

`## S<n> <name>` opens a vertical slice: one use case from what starts it to one of its outcomes, through every
layer it crosses (screen or API, command, events, listeners, mappers, persistence, tests). It does not matter which model
tells the path: the event model, a command of the ZDL and its `@listener`s, a ZFL, or several of them.

- **S0 Baseline**: what must hold before any behavior: the project compiles, the test data loads, the generated
  tests that should pass do. Only when there is something to do.
- **S1** is the **tracer bullet**: the good outcome of the first use case. It goes through every bounded context of its
  path with the least behavior that works, so the whole path is tested early.
- The next slices follow the order of the use cases in `iteration.md`, the good outcome of each one first. When a use case
  needs what another one creates and there is no test data for it, the other goes before.
- **Another path is another slice**: a branch, a compensation, a timer, a different actor or screen. Outcomes that are only
  refusals of the same command (a guard, a named error) go together, in the slice of the good outcome or, for S1, in the
  next one.
- What several paths share belongs to the first slice that needs it; later slices depend on it.
- **Every outcome of the iteration is in a slice, and every guarantee of the contract is proved by exactly one**: the first
  slice after which its checks can pass.
- Last, if needed, a polish slice, with no `outcomes:`: error mapping, API details, what the checks need and no path has.

Lines under the heading:

| Line | Meaning |
|---|---|
| `outcomes:` | the ids of the outcomes it delivers, comma separated, on one line: `<use case file>.<n>`. Every slice has it, except S0 and polish |
| `proves:` | the guarantees whose checks must pass when the slice is done: `G1, G3`. Only when there are any |
| `path:` | the path in the names of the models: `<Screen> (screen)`, commands, `Event`, `command[outcome]`, `end <outcome>` in a ZFL. Continuation lines are indented |
| `review:` | the slice review: `[ ]` not run, `[/]` running, `[x]` passed, `[!]` failed (see the report). A slice is done when all its tasks are `[x]` and its review is `[x]` |

## Tasks

```
- [<state>] T-<nn> <difficulty> <type> <title>
```

| Part | Values |
|---|---|
| state | `[ ]` pending, `[/]` in progress, `[\]` in review, `[x]` done, `[!]` blocked |
| id | `T-01`, `T-02`… unique in the board, never reused |
| difficulty | `mechanical`: follows a pattern already in the code, no decision. `bounded`: fully described by the model lines and the test data. `advanced`: puts together several models, contexts, ADRs or an external API |
| type | `AFK`: an agent can do it. `HITL`: needs a person (a decision, a credential, a visual check). The loop never picks a HITL task |
| title | one line: the command or behavior, and what it must do |

Fields, indented six spaces, in this order, each optional unless stated:

| Field | Meaning |
|---|---|
| `model:` | **required for behavior.** `file:line` or `file:from-to` of the lines the task implements, of the ZDL, the ZFL and the event model, comma separated |
| `test data:` | the fixtures the task's tests start from (paths under `src/test/resources/`) |
| `tests:` | the focused tests that prove the task: test classes or a command. The implementer runs only these. The last task of a slice also names the checks of `proves:` (`evc.md` says which they are) |
| `adr:` | ADRs that apply |
| `blocked by:` | task ids that must be `[x]` first. The board is a DAG: no cycles, and no task depends on a later slice |
| `blocked:` | why a `[!]` task is blocked: `Q-<nn>` (a question in `docs/questions/`) or one line for a person |
| `fixes:` | on a task added after a slice review: the review report it fixes, e.g. `.zenwave/handoff/<iteration>/reports/S1-1.md` |
| `done:` | written by the orchestrator: the agent and model that did it, e.g. `codex gpt-6.1-sol`. The commit is `git log --grep "T-<nn> "` |

## Review fixes

When a slice review says FIX, the orchestrator adds one task per accepted finding (or one per file group) at the end
of the slice, with `fixes:` pointing at the report, preferably for the same agent that implemented the original
task, and sets `review: [ ]` again. When they are done, the next review of the slice verifies the earlier report.
A third review of the same slice means the design is wrong: it becomes a HITL task for the person.

## Sizing

- A task fits a fresh context in the smart zone: the agent reads the task, the model lines, the test data and the
  code around the change, writes the test first, then the code, and runs its focused tests. If that needs more than
  one bounded context or more than a handful of files, split it.
- A slice is reviewed as one: the full suite, integration tests with containers included, runs once per slice.

## Ready tasks

A task is ready when it is `[ ]`, its type is `AFK`, every id in `blocked by:` is `[x]`, and every task of the
previous slices it depends on is done. Ready tasks of different bounded contexts can run in parallel, each in its
own worktree.
