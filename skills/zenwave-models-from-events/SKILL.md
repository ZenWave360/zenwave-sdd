---
name: zenwave-models-from-events
disable-model-invocation: true
description: Derive the ZDL models from event models - read the event models of a folder (Mermaid eventmodeling in Markdown, or Emlang), write one ZDL per module with what they say (services, commands with their input, queries, events, where each screen goes next), ask the person for what they do not say (aggregates, identity, states, rules, errors), and check the result with the linter. Use in the HITL loop when the event models come first and the ZDLs do not exist yet, or some modules lack one; when the ZDL of a module exists, use zenwave-extend-models.
---

# Derive the ZDLs from the event models

The person has drawn what people see, ask for and see next, and there is no ZDL behind it, or not for every module. This
skill writes the first version of each missing ZDL.

An event model says a part of a ZDL, and the smaller one: the commands, the events, the queries and the modules. Most of the
rest comes from the answers of the person, and what nobody sees is not there at all: the aggregate that keeps a rule under
concurrency, who creates the master data, what is erased and when. The risk is filling that in with what sounds right. So
each thing in the ZDL is one of three: **written** in the event model, **decided** by the person when asked, or marked
`TODO(question)`. Nothing else, and tell the person so at the start.

Follow [event-models.md](references/event-models.md) to read the source,
[modeling-rules.md](references/zenwave-languages/modeling-rules.md) and
[the ZenWave languages](references/zenwave-languages/README.md) to write the ZDL, and
[grilling.md](references/grilling.md) to ask. modeling-rules.md starts from a ZFL: here several aggregates in a module and one
service for each person are normal, and where the two differ this skill wins. Write in the language of the person and of the repository's documents.

**Who edits.** The person asked for new ZDL files by invoking this skill. It never overwrites a ZDL: a module that has
one is `zenwave-extend-models` work, and you say which ones those are. It does not change the event models without asking.
Never in the AFK loop.

## 1. Read

All the event models of the folder, their text included: what the person decides there, and what happens when it fails, is
often in the prose. Also `GLOSSARY.md`, `docs/adr/`, `docs/scope.md`, `docs/domain.md` and the use cases, when they exist.

Lint them first ([lint.md](references/zenwave-languages/lint.md)). Missing modules are expected; correct the rest with the
person before going on. A sketch, where nothing has a module, has no contexts: propose which module owns each command and
event, and write the modules into the event models once the person agrees.

## 2. What each thing becomes

| In the event model | In the ZDL |
|---|---|
| the module of a command, view or event | one ZDL, `id` ending in its name |
| the service, `Module.Service.command` | that service. Without it, propose the services: one for each person who uses the module is a good start |
| a command and its data | a method, and an `input` with those fields and types, `BookSlotInput` for `data BookSlot`. `id` is the parameter, not a field; any other, such as `templateId`, is a field |
| an event with an arrow from the command, of its module | `withEvents`. Several: see below |
| an event of another module after the command | never in its `withEvents`: a command of that module emits it, with a `@listener` |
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

Look for the same field with two types, or the same view with different fields, between files. It is a question, before it
is in the ZDL.

## 3. Ask what it does not say

In rounds, each question with a recommended answer and the place it comes from. The first round is modules, services and
aggregates, because the others depend on it. **A recommendation that comes from nowhere is marked "my guess"**, and is never
accepted in bulk: ask it on its own, or leave it undecided. An accepted guess looks like a decision for ever after.


1. **Aggregates.** What is behind the views and the commands of each module: what is one thing with its own life, and what
   is a part of it or only a summary of several. A view is not an aggregate because it has fields. Then **who creates each
   one**, and what must never happen when two people act at once ("two bookings of one slot"): that rule may need an
   aggregate that no screen shows.
2. **Identity.** The technical id, or a natural one.
3. **States.** Which ones it goes through, and which command moves it from where to where. The names of the events suggest
   them (`BookingCancelled`): propose the lifecycle, do not write it unasked.
4. **Rules**, and **errors**: what can make each command fail, and what the person sees then. The text under the diagrams
   first.
5. **Data**: required and optional, sizes, the values of each enum, what each query asks for (the day, the facility), and what
   each event carries for those who listen to it.
6. **Data with no origin**: what a command needs, no screen shows and the person cannot know by heart, such as an id or a
   version. Is a screen missing, or does the system know it?
7. **Automatic work**: must it wait, retry, join, undo or keep an order? Then it is a ZFL, and `zenwave-grill-domain` writes it:
   put its commands and events in the ZDL, without a trigger, and hand it over. For a command that only the clock starts, say
   when in its doc comment.
8. **Between modules**: a view of one module that shows data of another. Who asks whom? Two modules that need each other are a
   sign that the view, or the module, is in the wrong place.
9. **The project**, when no overlay says it: modulith or microservices, base package, persistence, the prefix of the `id`.

What is settled goes to `GLOSSARY.md` ([format](references/glossary-format.md)), to an ADR when it is hard to undo
([format](references/adr-format.md)), and to the use case when there is one ([format](references/use-case-format.md)).

What the person leaves undecided is a `TODO(question)` in a doc comment, and a file in `docs/questions/` when the project
has that folder.

## 4. Write

Show first one table for each module: aggregate, commands, queries, events, and for each row whether it is written or
decided. Wait for the person's go. Then write one ZDL per module, following modeling-rules.md in the project's shape only,
where the overlay (`docs/zenwave-sdd-overlay.md`) says the models are; without it, ask.

With `@ui`, the pages need a get and a list for each aggregate, and creates named `create<Entity>` get their code generated.
If the event models have none of those, ask.

Do not add commands or queries that no event model has, with two exceptions, which you mark in the table: what another module
needs to call, and the command behind an automatic step.

## 5. Check

1. Lint every ZDL and fix the errors and the `--strict` warnings.
2. Lint the event models again, against the new ZDLs: no `em.*` error is left, except those that a `TODO(question)` explains.
   List them. Never write a trigger or an event only to silence one. `nav.destination-conflict` says that the
   ZDL leads to another screen than the event model, and gives the text that corrects it. Show the person both ways, and
   apply the one they choose: the event model is not always the one that is right.
3. By hand, as the linter does not see it: every element of the ZDLs is written, decided or marked; every aggregate has a
   command that creates it, or a question about it; every event has who emits it; alternatives and events that go together
   (`[A | B]`, `A B`) are as the person said; each `@listener` listens to the event that was meant.

If the lint cannot run, say so: the models are not validated.

Then offer to take the fields out of the views of the event models: from now on the ZDL has them, and in two places they
drift apart.

## 6. Hand over

Tell the person: the files written, what they decided, the guesses they accepted, the `TODO(question)`s, and the next step,
`zenwave-grill-models`.
