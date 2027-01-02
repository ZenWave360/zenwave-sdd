---
name: zenwave-grill-models
disable-model-invocation: true
description: Challenge the ZFL flows, event models and ZDL models of a project before they are approved - lint and identity checks, then a hunt for contradictions, missing correlations and lineage, events nobody handles, branches with no end, uncompensated side effects, timers with no stop, use cases the models do not fulfil, glossary drift and ADR conflicts - and grill the person on each, round by round, until every open decision is taken. Use in the HITL loop after drafting or changing models, before the verification contract, the test data and the board, and to resolve an open question (docs/questions/Q-xx.md).
---

# Grill the models

Agents are good at holding every model in context at once and finding what does not add up. People are good at
deciding what the business wants. This skill does the first and asks the second.

Follow [grilling.md](references/grilling.md) for how to ask. Write in the person's language.

**Who edits.** The person decides every change. An agent edits a ZFL or ZDL file only when the person asks for that
change in this session; otherwise it lists the change for them. Never in the AFK loop.

## 1. Inputs

The paths of iterations, glossary and ADRs in this skill, and of the board, are the defaults. Where the `spec` block of
`docs/project.md` has `iterations`, `glossary` or `adrs`, what it says goes instead.

From `docs/project.md` or the repository: the ZFL flows, the event models
([event-models.md](references/event-models.md)), the ZDL of each bounded context, the API contracts, the use cases (`use-cases/`), `GLOSSARY.md`, `docs/adr/`, `docs/domain.md`,
`docs/scope.md` (what is left out on purpose is not a finding), and the open questions in `docs/questions/`. What to
challenge: the iteration (`docs/iterations/<id>/`) or the models the person names, or all.

For what a ZFL or ZDL construct means, and how a change should be written, read
[the ZenWave languages](references/zenwave-languages/README.md): the guides, the Arcadia Editions examples in the
project's shape (microservices or modulith), and the grammars as the last word on syntax.

## 2. Deterministic checks first

```bash
bash .zenwave/bin/lint-zdl.sh --strict      # the files of the spec block of docs/project.md; without a block, name them
```

Lint errors and `zdl.data-lineage` warnings go to the top of the list. Then the identities: every `@zdl(...)` path
resolves, every command and event in a flow exists in its ZDL, every `@compensates(x)` names a command, every
`systems` entry matches a service, every link of a use case names a file and an element that exist. These are facts: fix the list, don't ask about them, except to ask whether to
apply the obvious fix.

The model checker's warnings on each ZFL (`zfl.explore.*`, [lint.md](references/zenwave-languages/lint.md)) are not:
each one is a path the flow can take. Read its `trace`, discard the ones that another flow of the project answers (a
state that only that flow reaches), and add the rest to the findings of step 3. Ask about each with the path in the
words of the business, and show its `mermaid` diagram when the order of the steps matters.

The warnings of an event model (`em.*`, [event-models.md](references/event-models.md#the-check)) are questions too: add them
to the findings.

## 3. Hunt

Read every model together and build the list of findings. For each flow path (from a `start` to each `end`):

- **Correlation**: how each event reaches the aggregate it acts on. A command that takes the id of one entity when
  the event carries the id of its parent (an order with three reservations, confirmed by one reservation id).
- **Lineage**: every required field of every command input has a source upstream: the start payload, an event, a
  call result, or a lookup in the context. A field with no source is a missing decision.
- **Handled**: every emitted event is either handled by a policy, ends the flow, or is published on purpose (say for
  whom). Every command is triggered by something.
- **Ended**: every branch (`@outcome`, `@failure`, `on <Result>`) reaches an `end` outcome or a deliberate wait.
- **Compensated**: after each side effect, every later failure path undoes it (`@compensates`), exactly once, even
  when two failure paths converge.
- **Timers**: what starts each `@time`, what stops it, and what happens when it fires after the flow already ended.
- **Lifecycle**: every `@transition` is reachable, the `from` states agree with the flow order, terminal states are
  terminal, no two flows fight over one transition.
- **Ownership**: one context owns each transition and each aggregate; a `call` into a context does not mutate an
  aggregate another context owns.
- **Repetition and concurrency**: redelivered events, two actors on the same resource, a retry that races a timer.
- **Contracts**: OpenAPI and AsyncAPI agree with the ZDL services and events; an asynchronous flow lets the actor see
  its outcome.
- **UI** (only for services with `@ui`; experimental, see the [full-stack section](references/zenwave-languages/ZDL-for-agents.md#experimental-full-stack-and-self-contained-systems)): a create not named
  `create<Entity>` (its generated body is a TODO and it returns the entity without an id); a service with no get or no
  list method, which the pages need; an `onSuccess` or `onFailure` page that does not exist in the service
  (`<plural>List` needs a list method, `<instance>Details` a get method and, in a failure, an `id`); an `onFailure`
  key that is not an error of the method's result; an action no state of its `@transition` reaches, or one available
  in every state; a long text field without `@widget("textarea")`.
- **Use cases** ([use-case-format.md](references/use-case-format.md)): an `end` outcome of a flow that no outcome of its
  use case covers, or an outcome no branch reaches; a goal the good outcome does not achieve; an actor that is not the
  `@actor` of the flow's `start`; a flow no use case links to. A project without use cases is one finding, not many:
  offer to write them, asking for each goal.
- **Event models**, when the project has them: a use case a person walks through that has none; a screen with nothing
  to show; a command after which the person sees nothing; a view on no screen; an ending or a business error of the
  command that the person would meet and neither the diagram nor its text tells; a place where the event model and
  `@ui(onSuccess)` send the person to different pages; an event that the next step comes out of, when it should be a branch of
  its command; an event at the start of a diagram that only feeds a query; an event of `withEvents` that the diagram of
  its command leaves out.
- **The right model** ([who takes the next step](references/event-models.md#who-takes-the-next-step)): a ZFL that only
  repeats what a `@listener` says, or automatic steps that must wait, retry, join, undo or keep an order and are in no
  ZFL.
- **Descriptions**: a flow, step or aggregate with no doc comment, one that only repeats its name, or one a person from
  the business would not understand (status codes, no-ops, event names). Ask for the words; the technical part moves
  to a `//` comment.
- **Language**: identifiers missing from the glossary, glossary terms missing from the models, synonyms the glossary
  says to avoid.
- **Decisions**: anything that contradicts an ADR, or that `docs/scope.md` leaves out.
- **Test data**: an `@outcome` or precondition that no fixture can represent with the current fields.

Each finding names the model lines (`file:line`), a concrete scenario that shows it, and the options.

## 4. Grill

Turn the findings into the design tree and ask in rounds. Each answer becomes one of:

- a model change: applied by the person, or by you when they ask, then lint again;
- an ADR, when it qualifies ([adr-format.md](references/adr-format.md));
- a use case, written or changed;
- a glossary entry ([glossary-format.md](references/glossary-format.md));
- a scenario the test data must cover;
- a line in `docs/scope.md`, when the person leaves something out: "Out" (do not build it) or "Not now" (do not build
  it, and do not design around it);
- a question in `docs/questions/` ([question-format.md](references/question-format.md)), when the person cannot decide
  it yet;
- "as designed": record why in a doc comment of the model element when a reader would wonder.

A model change can open new findings: rerun step 2 and the affected part of step 3 before the next round.

Work no model asks for (upgrade a library, apply an outbox) is not a finding: propose it for `docs/backlog.md` at the
end. Only the person changes that file.

## 5. Resolving a question

When you start on an iteration, look first at the questions that stop nobody (`blocks: nothing`) and touch its models or its
use cases. For each one the person decides it, moves it to "Not now" of `docs/scope.md`, or leaves it.

For an open `docs/questions/Q-<nn>.md` (from the board or the AFK loop): read it, check its evidence against the
models, grill the person on its options and anything they touch, and when they decide, write the answer where it
belongs (the models, a use case, the glossary, `docs/scope.md`, or an ADR when the reasons matter later) and delete the question,
with the links to it. Then tell them what follows: regenerate, update the contract
and its checks if the behavior they prove changed, the test data and the board, tag a new baseline.

If they do not decide, they may want the work to go on with it open: then its `blocks:` is narrowed, to a task, a use case or `nothing`. Change
it only when they say so, and never propose it just to pass the gate.

## Done

The frontier is empty, lint is clean, and every finding is decided or written as a question. Summarise: model changes
(with their commits if the person committed), use cases, ADRs, glossary and scope entries written, questions left
open, items proposed for the backlog, scenarios for the test data. Next step: `zenwave-verification-contract`; then the code is generated, and then come the test
data, the executable contract and the board.
