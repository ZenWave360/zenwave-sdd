---
name: zenwave-models-from-events
disable-model-invocation: true
description: Derive the ZDL models from event models - read the event models of a folder (Mermaid eventmodeling in Markdown, or Emlang), and the Mermaid class and state diagrams beside them, write one ZDL per module with what they say (services, commands with their input, queries, events, where each screen goes next), ask the person for what they do not say (aggregates, identity, states, rules, errors), and check the result with the linter. Use in the HITL loop when the event models come first and the ZDLs do not exist yet, or some modules lack one; when the ZDL of a module exists, use zenwave-extend-models.
---

# Derive the ZDLs from the event models

The person has drawn what people see, ask for and see next, and there is no ZDL behind it, or not for every module. This
skill writes the first version of each missing ZDL.

An event model says a part of a ZDL, and the smaller one: the commands, the events, the queries and the modules. Most of the
rest comes from the answers of the person, and what nobody sees is not there at all: the aggregate that keeps a rule under
concurrency, who creates the master data, what is erased and when. The risk is filling that in with what sounds right. So
each thing in the ZDL is one of three: **written** in the event model, **decided** by the person when asked, or marked
`TODO(question)`. Nothing else, and tell the person so at the start. What a ZDL cannot be written without, such as the name of a
service or of a command that is not drawn, gets a name of yours and its `TODO(question)`.

Follow [event-models.md](references/event-models.md) to read the source,
[modeling-rules.md](references/zenwave-languages/modeling-rules.md) and
[the ZenWave languages](references/zenwave-languages/README.md) to write the ZDL, and
[grilling.md](references/grilling.md) to ask. modeling-rules.md starts from a ZFL: here several aggregates in a module and one
service for each person are normal, and where the two differ this skill wins. Write in the language of the person and of the repository's documents.

**Who edits.** The person asked for new ZDL files by invoking this skill. It never overwrites a ZDL: a module that has
one is `zenwave-extend-models` work, and you say which ones those are. It does not change the event models without asking.
Never in the AFK loop.

## 1. Read

The paths of iterations, glossary and ADRs in this skill, and of the board, are the defaults. Where the `spec` block of
`docs/project.md` has `iterations`, `glossary` or `adrs`, what it says goes instead.

All the event models of the folder, their text included: what the person decides there, and what happens when it fails, is
often in the prose. Also `GLOSSARY.md`, `docs/adr/`, `docs/scope.md`, `docs/domain.md` and the use cases, when they exist.

**Mermaid diagrams of another kind** in those files, or in the ones the person names: a `classDiagram` says the data, and a
`stateDiagram-v2` the states. Read both, see below. The linter reads neither, so what comes from them is checked by hand.

Lint them first, as [event-models.md](references/event-models.md) says, or with
`jbang zw -p Lint eventModelFile=<file>`; add `zdlFiles=<folder>` only when that folder has ZDLs. Missing modules are expected; correct the rest with the
person before going on. A sketch, where nothing has a module, has no contexts: propose which module owns each command and
event, and write the modules into the event models once the person agrees.

## 2. What each thing becomes

| In the event model | In the ZDL |
|---|---|
| the module of a command, view or event | one ZDL, `id` ending in its name |
| an aggregate in that place, `Customer.changeEmail` or `Shop_Customer.changeEmail` | an `@aggregate` and a service for it. Which module has it is a question, unless `Shop_` or the text says it. Module or aggregate? If it is not clear, ask |
| the service, `Module.Service.command` | that service. Without it, propose the services: one for each person who uses the module is a good start |
| a command and its data | a method, and an `input` with those fields and types, `BookSlotInput` for `data BookSlot`. `id` is the parameter, not a field; any other, such as `templateId`, is a field |
| an event with an arrow from the command, of its module | `withEvents`: drawing it says that it is published. Several: see below |
| an event of another module after the command | never in its `withEvents`: a command of that module emits it, with a `@listener` |
| a type right after a command, `rmo Customer.CustomerOutput` | what the command returns: an `output` with those fields, or the entity when it has its name |
| a command without an event | nothing: no `withEvents`. Do not add one, nor ask for it |
| a view and its fields | a query that returns them. An array (`Type[]`, or a name that starts with `list`) is a list |
| a view without fields | propose the ids and data that the next command needs, and what the person decides on there, and ask |
| an event that no command emits | a command that is not drawn: ask what makes it happen. Another event, the clock, or a person whose screen is missing |
| a type with a name and no fields (`GuestContactInput`) | ask what it has. If nobody knows, `TODO(question)`; an enum too |
| a command asked for by a person | nothing: the person is in the event model. Who may call it is a question |
| `pcr`, or an event that goes to a command | a consumer: `@listener` in a modulith, `@asyncapi` in microservices |
| an event of `External` | something from outside: ask how it arrives |
| the screen that follows an event | `@ui(onSuccess)`, only when the project generates its UI and the default goes to another screen |

**Several events of one command** are drawn the same in three cases, so read the prose, or ask:

- one or the other: `withEvents [PaymentCaptured | PaymentRejected]`;
- both: `withEvents OrderPlaced StockReserved`;
- the second comes later, from something that reacts to the first: it belongs to that other command.

One always and the other only sometimes (an order returned, and maybe a refund) is a question: are they two endings, `[A | B]`, or does the
second go out as well as the first? Then write both, `A B`, and the doc comment says when the second one does. A `<<choice>>` in a state diagram is
an answer: one or the other.

Look for the same field with two types, or the same view with different fields, between files. It is a question, before it
is in the ZDL.

### Class diagrams

What the diagram says is **written**, as in an event model. What it leaves open is a question of step 3.

| In the `classDiagram` | In the ZDL |
|---|---|
| a class with fields | an `entity` |
| `<<enumeration>>` | an `enum`, with its values. An enum that a field uses and nobody declares: its values are those of the state diagram, or a question |
| `<<AggregateRoot>>`, or the like | `@aggregate`. Without any, propose which classes are roots, and ask. A class with no clear owner is an entity with a `TODO(question)` |
| `<<ValueObject>>`, or the like | what the project uses for them; in a new one, `@embedded` |
| `+String name`, or `name: String` | `name String` |
| a type that ZDL does not have, `Money` | a question; meanwhile the nearest one, `BigDecimal`, with its `TODO(question)` |
| `A *-- B`, the part lives inside | a part of the aggregate of A. One: a field of type B. Many: a `OneToMany` relationship in JPA, a `B[]` field in MongoDB |
| `A --> B`, `A o-- B`, to a class that is not a part of A | the id of B in A, `bId String`, unless A already has that field. Also when B is in another module, or when it is not known yet if B is a root |
| `A <\|-- B`, inheritance | `@extends(A)`, and `@abstract` in A. With only one subclass, ask if both are needed |
| a method of a class, `cancel()` | not a command by itself. If an event model has that command, they are the same; if none has it, ask |
| an `id` field | leave it out: ZDL adds it. A type other than the usual one is a question. A natural one (`isbn`) is `@naturalId`, asked |

- **Required.** In ZDL a field is optional unless it says `required`, and a diagram has no way to say it of a field: list the fields
  of each aggregate and ask which are required. Only a multiplicity says it, and only of its relation: `1` is required, `0..1` is not.
  Check that it holds from the first state: an invoice may have a payment, but not when it is created.
- **Which module.** A `namespace` with the name of a module, or the file where the diagram is. If neither says it, ask.
- **When two places differ**, it is a question, and neither wins by itself: a field with two types, a datum of a command or a
  view that no class has, one thing with two names, a change that the text allows and the state diagram does not.

### State diagrams

A `stateDiagram-v2` says the states and the changes. The commands are in the event models, so the two have to be joined, and that is
where a wrong guess looks right. Join them in a table for each aggregate, and show it with the tables of step 4:

| Arrow | Label | Event | Command | `@transition` |
|---|---|---|---|---|
| `[*] --> CONFIRMED` | book | `BookingConfirmed` | `bookSlot` | `to: CONFIRMED` |
| `CONFIRMED --> CANCELLED` | cancel | `BookingCancelled` | `cancelBooking`, `cancelAssistedBooking` | `from: CONFIRMED, to: CANCELLED` |
| `CONFIRMED --> COMPLETED` | none | `BookingCompleted` | not drawn, `completeBooking` | `from: CONFIRMED, to: COMPLETED`; what starts it is a question |
| `COMPLETED --> ARCHIVED` | none | none | none | question |

**Joining.** By what it means, in any language: first the label with a command, then the state it goes to with an event, as
`COMPLETED` with `BookingCompleted`, and from the event to the command that emits it. If two commands or two events could be the one, ask.

- The state of `[*] -->` is the `initial` of `@lifecycle`, and the states are the enum of its field. `--> [*]` only says that a
  state is final: write nothing.
- An arrow may have several commands. A command that no arrow has either changes no state or is missing in the diagram: ask.
- All the arrows of one command go in **one** `@transition`: `from: [A, B], to: C`. An arrow from a state to itself is
  `from: A, to: A`. With several targets, `to: [C, D]` and one `@success` for each: `@success(from: A, to: C)`, or `from: [A, B]`, when the source tells them
  apart, `@success(to: C, events: E)` when the result does, which is what a `<<choice>>` is.
- `@transition` moves the aggregate of its own service. A command of another aggregate (a block that cancels bookings) has none
  for them: a command of the aggregate that changes does, and who calls it goes in the doc comment, or in a question.
- A guard, `[in time]`, is a rule in the doc comment, and what the person sees when it fails is a question.
- **States inside a state**: ZDL has none. Recommend the outer one alone when no command moves between the inner ones, and the inner ones
  instead of the outer one when some command does; then what leaves the outer one leaves from each of them. An
  arrow between inner states that are left out is one more question. Parallel regions are two fields, and only one can have the `@lifecycle`: ask.

**What cannot be joined.** Write the `@lifecycle` and the transitions that are joined. An arrow without a command is a
`TODO(question)` in the doc comment of the enum, with its two states, and a state that only such an arrow reaches stays out of the enum
until somebody answers: the linter says `zdl.lifecycle` for a state that nothing reaches. When not even the creation can be
joined, write no lifecycle, only the enum. Never invent a command to close the table: the only one to add is the
one behind an event that is drawn.

## 3. Ask what it does not say

In rounds, each question with a recommended answer and the place it comes from. The first round is modules, services and
aggregates, because the others depend on it. **A recommendation that comes from nowhere is marked "my guess"**, and is never
accepted in bulk: ask it on its own, or leave it undecided. An accepted guess looks like a decision for ever after.


1. **Aggregates.** What is behind the views and the commands of each module: what is one thing with its own life, and what
   is a part of it or only a summary of several. A view is not an aggregate because it has fields. Then **who creates each
   one**, and what must never happen when two people act at once ("two bookings of one slot"): that rule may need an
   aggregate that no screen shows.
2. **Identity.** The technical id, or a natural one.
3. **States**, unless a state diagram says them. Which ones it goes through, and which command moves it from where to where. The names of the events suggest
   them (`BookingCancelled`): propose the lifecycle, do not write it unasked.
4. **Rules**, and **errors**: what can make each command fail, and what the person sees then. The text under the diagrams
   first.
5. **Data**: which fields are `required` (the event models do not say it, a class diagram hardly ever, and in ZDL the rest are optional), sizes, the values of each enum, what each query asks for (the day, the facility), and what
   each event carries for those who listen to it.
6. **Data with no origin**: what a command needs, no screen shows and the person cannot know by heart, such as an id or a
   version. Is a screen missing, or does the system know it?
7. **Automatic work**: must it wait, retry, join, undo or keep an order? Then it is a ZFL, and `zenwave-grill-domain` writes it:
   put its commands and events in the ZDL, without a trigger, and hand it over. For a command that only the clock starts, say
   when in its doc comment.
8. **Between modules**: a view of one module that shows data of another. Who asks whom? Two modules that need each other are a
   sign that the view, or the module, is in the wrong place.
9. **The project**, when no `docs/project.md` says it: modulith or microservices, base package, persistence, the prefix of the `id`, and whether
   its commands have `@rest`: do not write paths unasked.

What is settled goes to `GLOSSARY.md` ([format](references/glossary-format.md)), to an ADR when it is hard to undo
([format](references/adr-format.md)), and to the use case when there is one ([format](references/use-case-format.md)).

What the person leaves undecided is a `TODO(question)` in a doc comment, and a file in `docs/questions/` when the project
has that folder.

## 4. Write

Show first one table for each module, and the one of the arrows for each aggregate with states: aggregate, commands, queries, events, and for each row whether it is written or
decided. Wait for the person's go. Then write one ZDL per module, following modeling-rules.md in the project's shape only,
where `docs/project.md` says the models are (its `spec` block); without it, ask. Add each new ZDL to the block, if no `*` covers it.

A command returns its aggregate, as in the examples of the languages, unless the person says otherwise; one with `@transition` in a
service of several aggregates has to, since that says which one changes. A query returns the entity when it has all that the view
shows, and an `output` when it does not.

With `@ui`, the pages need a get and a list for each aggregate, and creates named `create<Entity>` get their code generated.
If the event models have none of those, ask.

Do not add commands or queries that no event model has, with two exceptions, which you mark in the table: what another module
needs to call, and the command behind an event that is drawn and that no command emits. Its name is yours, and what starts it is a
`TODO(question)` until the person says it.

## 5. Check

1. Lint every ZDL and fix the errors and the `--strict` warnings. A `@listener` to a module without a ZDL gives
   `zdl.reference-unresolved`: leave it, and report it.
2. Lint the event models again, against the new ZDLs (`bash .zenwave/bin/lint-zdl.sh`, with no files, for those of the `spec` block): no `em.*` error is left, except those that a `TODO(question)` explains.
   List them. Never write a trigger or an event only to silence one. `nav.destination-conflict` says that the
   ZDL leads to another screen than the event model, and gives the text that corrects it. Show the person both ways, and
   apply the one they choose: the event model is not always the one that is right.
3. By hand, as the linter does not see it: every element of the ZDLs is written, decided or marked; every aggregate has a
   command that creates it, or a question about it; every event has who emits it; every field of an entity has a command that
   writes it, in its input or because the system knows it, or a question (an inspection that takes only an `id` cannot write its result); alternatives and events that go together
   (`[A | B]`, `A B`) are as the person said; every class, field, state and arrow of the diagrams is in a ZDL or in a question; each `@listener` listens to the event that was meant.

If the lint cannot run, say so: the models are not validated.

Then offer to take the fields out of the views of the event models, and to remove the class and state diagrams or mark them as
not maintained: from now on the ZDL has all that, and in two places they drift apart.

## 6. Hand over

Tell the person: the files written, what they decided, the guesses they accepted, the `TODO(question)`s, and the next step,
`zenwave-grill-models`.
