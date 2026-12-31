# The story of one use case

Someone will see this slide by slide, over a map of the screens, and may hear the notes. They did not write the spec and
want to understand it. Aim at maximum simplicity: short sentences, everyday words, one idea per slide. Tell it as a
story, from what the person wants to what can go wrong and what is left out. No sales tone, and no sentence that says
nothing.

- **stakeholder**: whether the business is so. Screens, rules in plain words, what happens when something fails, what is
  left out. No names of code, and no words of the trade such as *event*, *command*, *entity* or *transaction*.
- **architect**: whether the model holds it. Commands, events, aggregates, consistency, limits between modules, errors. At
  most two names of the model in a slide, in backticks: first what happens, then its name.

Each has 8 to 12 slides:

```markdown
---
language: en
author: <the model or person that writes it>
---
# Book a slot

## 1. What the person wants
- view: use-case
- highlight: 3-4
- source: use-cases/01-book-a-slot.md#3-4

Someone wants a court at a given time. Nobody has to approve it.

> For example, a swimming lane on Tuesday.

## 2. How many people
- at: Citizen.NewBooking/Bookings.BookingService.bookSlot
- open: yes
- source: models/bookings.zdl#49-51, scope.md

They say how many are coming, and accept the rules of use.

> The rules can change, so the version that each person accepted is kept.
```

| Key | |
| --- | --- |
| `at` | an id of the map, exactly. The map goes there |
| `open: yes` | opens the wireframe of that screen or form |
| `view: use-case` | the text of the use case, with the lines of `highlight` marked |
| `view: source` | the lines of `source` themselves |
| `diagram: yes` | the class diagram of the command, read model or event of `at`. Once, for the architect |
| `source` | required. `file#from-to` or `file`, separated by commas; the paths are from the folder of `project.md` |

- The text is two or three sentences of at most 18 words. The note, a single line with `> `, is read aloud: it adds the why
  or an example, and does not repeat the text.
- The `source` must support what the slide says. Do not say more than it does.
- Never ask the viewer a question. No opinions and no doubts: another file has them, and they are put on your slides.
- Write as a person would tell it aloud in that language, not as a translation.
