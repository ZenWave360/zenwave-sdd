# Event models, and which model says what

Three models, each with one job. Most projects need the first two; the third is for a few processes.

| Model | It says | Write it |
|---|---|---|
| **ZDL**, one per bounded context | what exists: aggregates, commands, events, rules, states | always, before its code is generated. It need not be the first |
| **Event model**, one per person and task | what a person sees, asks for and sees next | for every use case a person walks through |
| **ZFL**, one per process | what the system does on its own, in which order, and what it undoes | only when the question below says so |

**Where to start.** With the event models or with the ZDLs. Event models alone are fine while the business is being discovered;
`zenwave-models-from-events` derives the ZDLs from them, and asks for what they do not say.

## Who takes the next step?

Ask it at each step:

- **A person**: it goes in the event model.
- **The system**: does the business need it to **wait, retry, join, undo or keep an order** between steps?
  - No: a `@listener` in the ZDL that reacts is enough, also from one module to another ("when a booking is confirmed,
    notify the citizen").
  - Yes: a ZFL ("reserve the stock, authorize the payment, and release the stock if the payment fails or takes more
    than 15 minutes").

An event model may show as one step what a ZFL does behind it: the person asks for the order and sees it confirmed.
Do not copy the steps of the ZFL into it.

## The file

Event Modeling, in the `eventmodeling` diagram of Mermaid, inside Markdown. One file is **one person and one task**
(`citizen-booking.md`), in an `eventmodeling/` folder beside the other models. A heading for each thing the person does,
and one diagram under it. The headings and the text are for the business; the diagram is checked against the ZDL.

````markdown
# Citizen: book and play

## Find a free slot

```mermaid
eventmodeling

tf 01 rmo Facilities.listOfferedFacilities
tf 02 rmo Bookings.getSlotAvailability
```

## Book a slot

```mermaid
eventmodeling

tf 01 ui Citizen.FreeSlots
tf 02 cmd Bookings.bookSlot
tf 03 evt Bookings.BookingConfirmed ->> 02
tf 04 rmo Bookings.listMyBookings ->> 02
tf 05 ui Citizen.MyBookings
```
````

**The order is that of time**: `ui`, `cmd`, `evt`, `rmo`, `ui`. This is not event sourcing: the event is a branch of its command, not
a step of the person, and nothing comes out of it. So the `evt` and the `rmo` both have `->> <number of the command>`.

- `ui Actor.Screen` a screen, `cmd` a command, `evt` an event, `rmo` what is shown (a query of the ZDL), `pcr` a step the
  system takes on its own. `tf` is a step and its number; `rf` is a step that starts again from something that had
  already happened.
- **Names are those of the ZDL**: `Module.command`, `Module.query`, `Module.Event`. The module is the last part of the `id`
  of the ZDL. Add the service (`Module.Service.command`) only when two services have that name. An event of another
  system is `External.Name`.
- **The lane may be the aggregate** instead of the module: `Customer.changeEmail`. Modules for a process between modules,
  aggregates for the detail of one. When two modules have that aggregate, the module goes before it: `Shop_Customer.changeEmail`.
- **An event is written when it is public**: the ZDL publishes it in the `withEvents` of the command, so that anyone may subscribe,
  even if nobody does today. An event that the ZDL does not publish is not written. Before there is a ZDL, writing it means
  deciding that it will be published. It goes right after its command.
- **An event of what the system does later**, in a `@listener` or a ZFL behind the command, goes at the end, after the last `ui`,
  also with `->>` to the command.
- **A diagram starts with an event** only when that event gives the person work to do ("a guest has to be phoned"). A query needs no
  event before it: it reads what there is.
- **What comes back from a command** is the first `rmo` after it and its events:
  - `rmo Customer.CustomerOutput`, a type: the response, what the command returns in the ZDL. The page shows it.
  - `rmo Customer.getCustomer`, a query: a redirect. The page goes there and loads.

  Always with `->> <number of the command>`: without it, Mermaid draws the arrow from the event or from the screen.
- **Always write `->>`** from an event to the command that emits it. Without it Mermaid draws the arrow from the nearest
  earlier step of another lane, which may be the wrong one. Two endings of one
  command go in the same diagram, each event with its `->>` to the command.
- **An event of an ending that failed** is written as any other. Which one it is goes in the ZDL, `@failure(events: StockUnavailable)` on the
  command, and the navigation map draws it in red. Mermaid has no colour for one step. When the person then sees another screen, it goes at the
  end with `->>` to that event; without it, the person stays on the form:

  ```
  tf 05 ui Customer.OrderStatus
  tf 06 evt Orders.StockUnavailable ->> 02
  tf 07 ui Customer.SoldOut ->> 06
  ```
- **What the person needs has to be seen before**: the diagrams of a file are read in order, so show the query that
  gives the data before the command that asks for them.
- **When the person chooses something between two queries, they are two screens**, with a `ui` in between and no `cmd`, because
  nothing changes in the system. The person picks a facility and then sees its slots:

  ```
  tf 01 rmo Facilities.listOfferedFacilities
  tf 02 ui Citizen.OfferedFacilities
  tf 03 rmo Bookings.getSlotAvailability
  tf 04 ui Citizen.FreeSlots
  ```

  The clue is that the second query needs something of the first, such as its `facilityId`. Two queries that are seen together, such
  as a list with its detail beside it, are one screen: both go to the same `ui`, with `->>` from it to each one. When it is not clear
  which one it is, ask.
- The data of a command are optional. When they help, `cmd Bookings.cancelBooking { id: String }` on one line, or
  `[[Name]]` and a `data Name { ... }` block with one field per line. All the required fields, or none.
  A brace opened on the line of the command and closed some lines below is a syntax error in Mermaid.
- The fields of a view are optional too, and help before the ZDL exists: `rmo Bookings.listMyBookings { startsAt: LocalDateTime, status: String }`.
  An array is `Type[]`, or `bookings: [{ status: String }]` with its fields. Once the ZDL has the view, take them out:
  the ZDL is where they live. In Emlang, an array inside an inline list needs quotes: `players: 'Player[]'`.
- What the person decides there, and what they see when it fails, goes in the text below the diagram.

## The check

```bash
bash .zenwave/bin/lint-zdl.sh                               # all the files of the spec block of docs/project.md
bash .zenwave/bin/lint-zdl.sh <file.md|file.mmd|dir>...     # only these
```

Without files, each event model of the block is checked against the ZDLs and ZFLs of the block (ZenWave SDK 2.12.1): use it when
the project has one. With files (2.12.0), it reads the ZDL and ZFL files under the folder where it runs. When they are somewhere
else: `... -- zdlFiles=<folder>,<folder> zflFiles=<folder>`.

- **Errors**: the event model and the ZDL say different things. `em.module-missing`, `em.command-missing`,
  `em.view-missing`, `em.event-missing` and the like are a wrong name, or something the ZDL lacks. `em.event-not-emitted`
  is an event that the command does not lead to. `em.response-type` is an `rmo` with a type that its command does not return. When there is no ZDL at all, `em.module-missing` is only a note. Do not guess which side is right: if it is not a typing mistake,
  ask.
- **Warnings** are questions for the person. They never fail the run:

| Rule | The question |
|---|---|
| `em.input-not-shown` | the command needs data that no earlier step shows. Does the person type them, or is a step missing? |
| `em.output-unknown`, `em.output-type` | the view writes a field that its query does not return, or with another type. Which one is right? |
| `nav.destination-conflict` | after the command, the event model goes to one screen and the ZDL to another. The finding gives the `@ui(onSuccess)` that corrects the ZDL; if the ZDL is right, correct the event model |
| `em.view-changes-state` | a query that changes something. Is it a query? |
| `em.event-without-command` | nobody says who emits this event. Usually a `->>` is missing |
| `em.belongs-in-zfl` | several automatic steps in a row, in no ZFL. Must they wait, retry, join, undo or keep an order? |

A diagram where nothing has a module is a sketch, and is not checked: good for the first drawing with the business.

## Seeing it as screens

In VS Code, *Open Navigation Map* on an event model draws the screens of its folder: what each one shows, what the person can
do there and where each result leads. It works before there is any ZDL, with the fields that the views and the commands
write. `zenwave-models-from-events` then derives the ZDLs.
