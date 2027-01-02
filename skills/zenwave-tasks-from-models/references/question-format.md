# Questions: `docs/questions/Q-<nn>.md`

A question is anything the project needs decided and nobody has decided: a model gap, a rule or a goal that no input
states, two documents that contradict each other. Agents never decide it on their own. They write the question, with
options and a recommendation, and a person decides. What `docs/scope.md` lists as "Out" or "Not now" is already
decided: it is not a question.

A model gap is the most common one: behavior a use case needs that the approved models (ZFL, ZDL, API contracts) or the approved test data
cannot express: a missing field, event, command, state, listener, call or correlation, or two model lines that
contradict each other. Agents never fix it by editing a model, a contract or the test data, and never work around
it in code.

Any skill or agent that finds one writes it the same way: during the HITL loop (model review, building the board)
or during the AFK loop (an implementer that cannot finish its task). Ids are unique in the repository and never
reused, not even the ones of deleted questions: `git log --all --format= --name-only -- docs/questions` lists them too.

**The folder has only open questions.** A closed one becomes spec (models, a use case, the contract, the glossary, `docs/scope.md`) or an
ADR, when the reasons matter later, and its file is deleted. If nothing of it is worth keeping, it is only deleted.

```markdown
# Q-01 confirmStockReservation cannot confirm an order with several lines

status: open
found by: T-08, implementer (claude sonnet), 2026-11-06
blocks: T-08, T-09

## Problem
[catalog-inventory-domain-model.zdl:27](../../models/catalog-inventory-domain-model.zdl#L27) keeps one
StockReservation per order line, but confirmStockReservation(id)
([catalog-inventory-domain-model.zdl:121](../../models/catalog-inventory-domain-model.zdl#L121)) takes the id of one
reservation. confirmOrder ([place-order-flow.zfl:132](../../business-flows/place-order-flow.zfl#L132)) has an
orderId, not reservation ids.

## Evidence
data/jpa/Order/2.json has 3 lines; the test confirmOrder_confirmsEveryReservation cannot be written against
the current command signature.

## Options
- A: confirmStockReservation(orderId) confirms every reservation of the order.
  Changes: the ZDL command input; the generated InventoryService; fixtures unchanged.
- B: one StockReservation per order, with its lines inside.
  Changes: the StockReservation aggregate, data.sql and the StockReservation fixtures.

Recommendation: A, it keeps the reservation per line that releaseStock already relies on.

```

| Field | Meaning |
|---|---|
| `status:` | always `open`: when a person decides, the answer goes to the spec and the file is deleted |
| `found by:` | the task id (or the skill) that found it, the agent and model, the date |
| `blocks:` | what cannot go on until it is decided, see below. Required |
| Problem | what is undecided; in a model gap, the model lines that cannot express the behavior, each one a link to its line (see below) |
| Evidence | the test, fixture or input that shows it |
| Options | at least one, each with what it changes in models, generated code and test data |

**What `blocks:` says.** A question does not name its iteration: an iteration is a list of use cases, so which ones it stops
follows from here.

| Value | What it stops |
|---|---|
| links to use cases, `[Book a slot](../use-cases/01-book-a-slot.md)` | the approval of every iteration that has one of them, also of one created later |
| task ids, `T-08, T-09` | only those tasks and the ones that depend on them: the orchestrator marks them `[!]` with `blocked: Q-<nn>` |
| `all` | the approval of any iteration |
| `nothing` | nobody: it is open, and no iteration waits for it |

Use cases and tasks can go together, separated by commas; `all` and `nothing` go alone. Before there is a board, name the use
cases. If you do not know which ones are affected, write `all`.

**An agent can widen `blocks:`, never narrow it.** Only the person does, and that is how they approve an iteration with a question
open on purpose: they change it to a task or to `nothing`, and the commit says who and when.

`nothing` is not a place to leave work: someone still has to decide it. "We will see, for now it is not done" is already a decision, and goes
to "Not now" of `docs/scope.md`. It stays a question only if someone who reads the spec would not know what the system does.
Work that no model asks for goes in `docs/backlog.md`.

**Every model line is a link**, so the person reviewing the question lands on it with one click, in the IDE and on
GitHub: the text is `file:line`, the target is the path relative to the question file, with `#L<line>`.
`[bookings-domain-model.zdl:377](../../architecture/models/bookings-domain-model.zdl#L377)`. Use the paths of
`docs/project.md`; a model in another repository is linked by its path in the working copy (`../../../<repo>/...`). Line
numbers move when a model changes: whoever edits a model or regenerates checks the open questions' links.

Resolving a question is HITL work. The person decides, and the answer goes where it belongs: the models, a use case, an
ADR, the glossary or `docs/scope.md`. Then the question is deleted, in the same commit, with every link to it. When it changes the models of an approved baseline, the code is regenerated, the contract
and its checks (if the behavior they prove changed), the test data and the board are updated, and a new baseline is tagged. Then the blocked tasks are released.
