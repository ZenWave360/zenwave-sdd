---
name: zenwave-grill-domain
disable-model-invocation: true
description: Greenfield discovery to models - interview the person about a new domain, from a brief, PRD, Event Storming photos or meeting transcripts, until the use cases, business flows, bounded contexts, commands, events, outcomes and rules are decided, writing the use cases, GLOSSARY.md (with the ZFL/ZDL identifiers) and ADRs as decisions settle, and then draft all the models - one ZDL per bounded context, one event model per person and task, and a ZFL for each process that needs one - ready to be challenged with zenwave-grill-models. Use at the start of the HITL loop of a new project. In an existing project, use it to grill a new business flow against the existing models and write only its use cases, its event model and its ZFL if it needs one; zenwave-extend-models then brings the existing ZDL up to it.
---

# Grill the domain

The first step of the HITL loop of a new project. Inputs are what discovery produced: a brief or PRD, Event Storming
pictures, a whiteboard export, meeting transcripts, notes. The output is a shared understanding, written down, and
the first draft of every model:

- `use-cases/`: one file per use case, with its actor, its goal, every way it can end, and a link to its model.
- `GLOSSARY.md`: the language, with the identifier each term will have in ZFL and ZDL.
- `docs/adr/`: the decisions that are hard to reverse, among them the deployment shape.
- `docs/domain.md`: a one-page summary: structure, rules, lifecycles, and the list of flows.
- `docs/scope.md`: what the product does not do, on purpose.
- `docs/questions/`: what the person could not decide yet.
- `docs/iterations/<id>/iteration.md`: which use cases are built now ([iteration-format.md](references/iteration-format.md)).
- **The models**, drafted after the person confirms the understanding: one ZDL per bounded context, in the shape the
  project uses; one event model per person and task; and one ZFL for each process that the system coordinates.

Follow [grilling.md](references/grilling.md) for how to ask (it includes Matt Pocock's skill verbatim),
[use-case-format.md](references/use-case-format.md), [glossary-format.md](references/glossary-format.md),
[adr-format.md](references/adr-format.md) and [question-format.md](references/question-format.md) for what to write,
[event-models.md](references/event-models.md) for which model says what and for the event models, and [the ZenWave languages](references/zenwave-languages/README.md) for the models. Write in the language of the
person and of the repository's documents; identifiers stay in English unless an ADR says otherwise.

## Before the first round

Read every input, and the existing `GLOSSARY.md`, `docs/adr/`, `docs/scope.md`, `docs/questions/` and models, if any.
Look up facts yourself. Then show the person, in a few lines, what you understood: the actors, the use cases and flows
you can see, and the open branches. The first round starts from there.

**A new flow in an existing project.** When the project already has ZDL models and the person wants a new flow on top
of them, grill only that flow, against what exists:

- skip the branches already settled for the project (scope, bounded contexts, deployment shape) unless the new flow
  reopens them;
- for each step, ask whether an existing command or event already does it before naming a new one: reuse beats a near
  copy;
- when a step needs a context nobody owns yet, that is a new bounded context and an ADR.

Ask first which use case it serves: a new one, or one that exists and changes. When the change needs no flow, only a
command or a field, write or update the use case and hand over the change; do not invent a ZFL for it.

Write the use cases, glossary entries and ADRs as usual, then only the new or changed event model and, if the flow needs
one, the new ZFL. Do not edit the existing ZDL: hand over to `zenwave-extend-models`, which takes them and brings each ZDL
up to them.

## The design tree for a ZenWave domain

Walk these branches. Each answer opens the next ones; the order is a guide, not a script.

1. **Scope**: what is in and what is explicitly out. Write what is out in `docs/scope.md` as it is settled, there and in
   any later branch: under "Out" (decided, do not build it) or "Not now" (postponed: do not build it, and do not design
   around it). When an input leaves something out without saying which, ask. Who the actors are (people, other systems, the Scheduler).
2. **Use cases**: what each actor wants to achieve, in business words, and every way it can end
   ([use-case-format.md](references/use-case-format.md)). The goal is in no model: ask for it. Challenge the list: a
   step, an internal reaction or a screen is not a use case. For each one, walk what the person sees, asks for and sees
   next, and ask at each step **who takes the next one**
   ([event-models.md](references/event-models.md#who-takes-the-next-step)): a person (event model), or the system
   (a `@listener`, or a ZFL when it has to wait, retry, join, undo or keep an order).
3. **Business flows**: only the processes that this question sends to a ZFL; there may be none. Each from the actor's intent (`start`) to every way it can end
   (`end` outcomes: success, rejection, cancellation, expiry). Name them. One flow per process that a person would
   explain separately. Every `end` outcome is covered by an outcome of its use case. A flow that serves no use case is a
   question.
4. **Policies**: in each flow, every `when <event> do <command>`, the business rule behind it, and what it may emit.
   Every branch: `@outcome`, `@failure` (technical, retried) versus a business rejection (not retried).
5. **Bounded contexts**: who owns each command and each aggregate; which context is the single owner of each
   transition ("only OrdersCheckout cancels an order").
6. **Deployment shape**: microservices (one repository per context, Kafka and AsyncAPI) or a modulith (modules,
   in-process events). It decides the ZDL annotations; an ADR records it. Also: the organization prefix for ids and
   packages, the persistence, and where the models will live (this repository, a sibling one, a packaged artifact).
   And whether the project generates a UI from the models (branch 15): an ADR records it.
7. **Synchronous or not**: a `call` when the answer is needed inside the same step, an event when a failure there must
   not fail this step. Where a transaction must span two aggregates, decide which.
8. **Compensations**: after each side effect (stock reserved, payment authorized), what undoes it on each later
   failure path. `@compensates`.
9. **Time**: timers, deadlines, expiries (`@time`), what starts them and what stops them.
10. **Aggregates and lifecycles**: states and transitions, who triggers each, which states are terminal.
11. **Correlation and lineage**: how each event finds the aggregate it acts on (which id); for each command input,
    where every field comes from. A field that exists nowhere upstream is a missing decision.
12. **Rules and limits**: invariants, who enforces them, the numbers (capacities, windows, retry counts).
13. **Concurrency and repetition**: two actors on the last place, the same event delivered twice.
14. **Data**: personal data, retention, erasure; what each context may keep.
15. **UI** (only when branch 6 decided the project generates one; experimental, see the
    [full-stack section](references/zenwave-languages/ZDL-for-agents.md#experimental-full-stack-and-self-contained-systems) and ask nothing about it otherwise). Per service that has a UI:
    - its base path, and which commands the person sees as a **create** (no id, one parameter, returns the aggregate:
      named `create<Entity>`), as an **action** on an entity (`id`, and an input if it asks for data), or as neither;
    - the states in which each action is available (the `from` of its `@transition`): an action nobody can reach, or
      one shown in every state, is a missing decision;
    - where each command lands after it runs, and after each business error it can return: the default (the detail
      page, or the list when nothing is returned) or somewhere else;
    - the form: which fields are asked, which are required and their limits, which need more than the default control
      (a long text is a `@widget("textarea")`);
    - the list: how it is searched (the criteria input), whether it pages, and what it shows (the status);
    - the key the URL uses: the technical id or a `@naturalId`.

## Summary of the domain

When the frontier is empty, write the use case files, without the links to models that do not exist yet, and
`docs/domain.md`: structure, rules, lifecycles (states and transitions as a short block), and the flows table:

```markdown
| Flow | Start (actor) | End outcomes | Contexts |
|---|---|---|---|
| place-order | StartOrderCheckout (Customer) | completed, stockGone, orderCancelled | orders, inventory, payments, shipping, notifications |
```

Link terms to the glossary and decisions to their ADRs; don't repeat them. Show the person the summary and the list
of use cases, flows and contexts, and ask for their confirmation of the shared understanding. Nothing is drafted before it.

## Draft the models

After the confirmation, draft every model. This is the work of this skill, not an extra: the person reviews and
challenges the result, and nobody has to write the first version of a model by hand.

**Where.** The locations decided in branch 6, or `docs/project.md`'s. Without a decision, these defaults (say which you
used): use cases in `architecture/use-cases/<name>.md`; flows in `architecture/business-flows/<flow>.zfl`; ZDL in `architecture/models/<context>-domain-model.zdl`
for a modulith, or `<context>-api/domain-model.zdl` for microservices (one folder per context, as the examples do);
event models in `architecture/eventmodeling/<person>-<task>.md`.
Never overwrite a model that exists without the person's say.

**Flows first**, if there are any. For each flow, write the ZFL with the guide and the example open:

- the `systems` block with every context the flow touches, each with its `@zdl("...")` path and its services and
  commands; a policy whose owner is still undecided leaves `service` out;
- the `start`s with their actors and payload fields, the policies, `call`s and `response`s, `@outcome` and `@failure`
  branches, `@compensates`, `@time`, and the `end` outcomes;
- each business rule of the flow in a `rules` block inside the flow, `rules (<Aggregate>)` when it is about one
  aggregate, with a short name and its text in the language of the glossary, with the glossary's identifiers for
  every command and event; the policy that applies a rule carries one `@rules(<name>, <name>, ...)`
  with all of them, not one `@rules` for each. A rule is not a policy:
  a policy is `when <event> do <command>`.

**Then one ZDL per bounded context.** Apply [modeling-rules.md](references/zenwave-languages/modeling-rules.md) to
every system of every flow, in the project's shape only (follow `examples/<shape>/`), and
[asyncapi-naming-conventions.md](references/zenwave-languages/asyncapi-naming-conventions.md) for ids, channels and
topics in microservices:

- the aggregates, entities, enums and lifecycles decided in the grilling, with the fields, the validations and the
  rules that were decided, and nothing that was not: a field the flow needs and nobody decided goes back to the person
  as a question, and the draft says so in a doc comment marked `TODO(question)`. If it stays undecided, it is a
  question in `docs/questions/`, and the comment names it: `TODO(question) Q-<nn>`;
- the services with their commands, inputs, outputs and `withEvents`; `@transition` for every state change;
- when branch 15 applies: `@ui("/path")` on each service with a UI, the creates named `create<Entity>` (the SDK
  implements the save only with that name; the domain language stays in the input type and the `@transition`), a
  get and a list method for every service (the pages need them), `@widget` where decided, and `@ui(onSuccess,
  onFailure)` only where the default is not what the person decided. Follow the
  [full-stack section](references/zenwave-languages/ZDL-for-agents.md#experimental-full-stack-and-self-contained-systems) and its `subscriptions` example;
- the events, and the consumers and synchronous calls in the shape's annotations (`@asyncapi` or `@listener`,
  `@calls`), with the `apis` entries they need;
- the data lineage of every event-triggered command: every required input field exists in the triggering event, or is
  resolvable by a lookup in the consuming context.

When a context takes part in several flows, write it once with the union of what the flows need.

**Then the event models**, one Markdown file per person and task ([event-models.md](references/event-models.md)), with the
names of the ZDLs just written. Writing them shows what the ZDL lacks: a screen with no query behind it, a command that
asks for data nobody has shown. Those are questions for the person, not fields to invent. The steps go in
the order of time: screen, command, the events that the ZDL publishes in its `withEvents`, what comes back (a type for a response,
a query for a redirect), screen. The events are a branch: they and what comes back both have `->>` to the command.

When the person prefers to start by what people see, write the event models first, with the fields in the diagram where they
help, and hand over to `zenwave-models-from-events` for the ZDLs.

**Describe in business words.** A doc comment (`/** */`) on every flow, every step (`when`, `do`, `timer`) and every
aggregate says what it is or why it happens, for someone who does not read code: the documents made for stakeholders
print it as it is. No status codes, no-ops, retries of the transport or other elements' names there: that goes in `//`
comments beside it. When the grilling did not give the words, ask for them; never write one that only repeats the name
("the Order aggregate").

**Then link the use cases.** Fill in the `Model` of each one, to its flow or straight to its ZDL element.

**Then list the files** in the `spec` block of `docs/project.md`, when the project has that file: use cases, event models, ZFL,
ZDL and API contracts, with the place of those of another repository.

**Lint**, with `bash .zenwave/bin/lint-zdl.sh --strict` for all the files of the block, or naming them. Every ZDL ([lint.md](references/zenwave-languages/lint.md)): fix the errors and the `--strict` warnings
until it is clean. Then lint every ZFL: fix the errors, and take each warning of the model checker (`zfl.explore.*`) to the
person, with the steps that lead to it. Then lint the event models: fix the wrong names, and take each warning to the
person. If the lint cannot run (no `jbang zw` with the `Lint` plugin), say so: the models are not
validated.

**Quality pass.** Run the checklist at the end of modeling-rules.md on each ZDL, and check every ZFL against the
glossary: every identifier in a model is in the glossary and the other way round, and no model contradicts an ADR. Every link of a use case names a file and an element that exist,
and every `end` outcome of a flow is covered by an outcome of its use case.

## Hand over

Tell the person: the files written, the open questions (`docs/questions/`, and every `TODO(question)`), the assumptions
you had to make, and the work no model asks for that you would put in `docs/backlog.md`: only the person changes that
file.
Ask which use cases go in this iteration, with your recommendation, and write its `iteration.md`: all of them is a fine
answer.

For a new flow in an existing project, the next step is `zenwave-extend-models` on the new event model and ZFL. Otherwise, the next
step is `zenwave-grill-models`, which challenges the models and asks the person about each finding. After it come the
verification contract (`zenwave-verification-contract`), generating the code (ZenWave SDK projects), the test data, the
executable contract and the board.

The brief or PRD this started from is not kept as a spec: once the models are approved, the models are the spec.
An outdated requirement read as current misleads the next agent, so it is deleted then, but first check that nothing
is only there: go through it statement by statement and find each one in the use cases, the models, the glossary, an
ADR, the scope, a question or the backlog. Show the person what is nowhere else, with where you would put it. Suggest
deleting the brief only when nothing is left.
