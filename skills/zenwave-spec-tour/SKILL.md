---
name: zenwave-spec-tour
description: Write the Spec Tour of a use case - a story of about five minutes, told slide by slide over the navigation map, one for a stakeholder and one for an architect, plus the doubts that the spec leaves open - as Markdown files that ZenWave Platform for VS Code plays. Use when the person wants to understand, present or validate a spec that somebody else (or an agent) wrote, or asks for a tour, a walkthrough or a presentation of a use case.
---

# Spec Tour

A person is about to approve a spec that they did not write. The tour shows it to them slide by slide, over the map of
the screens, read by a voice or on the screen, and points at what has no origin or is not said. The spec always wins over the tour: deleting
the tour loses no decision.

It has to be quick. One use case, a few minutes, no interview.

## 1. What to read

The paths of iterations, glossary and ADRs in this skill, and of the board, are the defaults. Where the `spec` block of
`docs/project.md` has `iterations`, `glossary` or `adrs`, what it says goes instead.

`docs/project.md` first. Then only what belongs to this use case:

- the use case, and the sequences of the event models that it links to or that send its commands;
- in the ZDLs, the services, inputs, outputs, events and aggregates that those commands reach, with their rules;
- `docs/brief.md`, `docs/scope.md`, `docs/adr/`, and the guarantees of the verification contracts that name it.

Keep the line numbers: every slide cites them.

The ids of the map are:

| What | Id |
| --- | --- |
| Screen | `Citizen.NewBooking`: the `ui` as the event model writes it |
| Form | `Citizen.NewBooking/Bookings.BookingService.bookSlot`: the screen, and the command with the module and the service of its ZDL |
| Command, read model, event | `command:Bookings.BookingService.bookSlot`, `view:Bookings.BookingService.listMyBookings`, `event:Bookings.BookingConfirmed` |

The module is the name of the ZDL's bounded context, as the map shows it.

## 2. Write three files

In the folder `tour` beside the iteration, `docs/iterations/<current>/tour/`, or in `docs/tour/` when it belongs to no iteration, with the name of the use case:

| File | Follow |
| --- | --- |
| `01-book-a-slot.stakeholder.md` | [story.md](references/story.md) |
| `01-book-a-slot.architect.md` | [story.md](references/story.md) |
| `01-book-a-slot.doubts.md` | [doubts.md](references/doubts.md) |

The story and the doubts are two different jobs. Whoever tells the story well stops looking for holes: in the trial,
one agent doing both found three doubts or none, and two agents found six. If you can start subagents, give each job to one
with a clean context, both at the same time, and give each only what step 1 lists and its reference. Otherwise write
the doubts first, and do not change the story because of them.

Neither author should be the one that wrote the spec in this conversation.

Write in the language of the spec, or in the one the person asks for.

## 3. Check it

Every id, path and line must exist. Then go through each story sentence by sentence, with the lines its slide cites: a sentence that is
neither written there nor follows from them goes. An agent with a clean context does this better than the author. The summary of a slide says nothing that
its narration does not, and no narration is over 100 words, except the opening.
The person opens the use case in VS Code and runs **ZenWave: Open Spec Tour**; the last slide lists what is wrong in the
files. When they give you those problems, correct them.

Then tell the person where the files are and the doubts, one line each. Do not resolve a doubt, and do not edit the
spec: that is `zenwave-grill-models`, with the person.
