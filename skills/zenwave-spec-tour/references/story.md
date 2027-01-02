# The story of one use case

Someone will listen to this, slide by slide, over a map of the screens. They did not write the spec and want to understand
it. Each slide has two texts:

- **The narration**, the lines with `> `. It is the main text, and it is complete by itself: who only listens misses nothing.
- **The summary**, what is seen: one sentence and two to four bullets. It says nothing that the narration does not.

Write the narration of the whole story first, and then take each summary from it.

Aim at maximum simplicity: short sentences of about 18 words, everyday words, one idea in each slide. Write as a person would tell it aloud in
that language, not as a translation. No sales tone, and no sentence that says nothing.

## Two stories

Each mode has its own steps and its own order.

| | stakeholder | architect |
| --- | --- | --- |
| Wants to know | whether the business is so | whether the model holds it |
| The path | the person's: what they want, what they do, what can go wrong | the request's: it arrives, is checked, is stored, is announced |
| Look at | screens, rules in plain words, money, waiting, what can no longer be done, who is told and who is not, manual work | consistency, two at the same moment, what each module needs from another, failures, what it costs to change |
| Words | none of the trade, such as *event*, *command*, *entity* or *transaction*, and no names of code | those of the trade. Names of the model only in the summary, at most two in a slide, in backticks |

These are places to look, not boxes to fill. Leave out the ones with nothing to tell.

## The opening

The first slide is always the opening. It has no `at`: the whole map is seen, with the stops of the tour marked. Its narration has 80 to
120 words, in this order:

1. what the use case is for, and for whom;
2. the central idea: one decision that explains most of what comes after, for the architect one of design. Tell the decision itself. Do not say that it
   is the most important one, or that the rest depends on it, unless a source does;
3. the path, in blocks and not slide by slide;
4. what is left out, in one sentence.

Its summary is the central idea in one sentence, and the blocks as bullets.

## The steps

After it, 7 to 10 steps. Each one tells what happens, how it works and, only when its sources say so, what it implies. It is one piece of prose
that starts from where the last one ended, not three parts.

- 40 to 100 words, never more than 100. A step that only places a screen can have about 25. Do not fill in to reach 40.
- The whole story has 750 words at most, with the opening.
- One place on the map for each step. If the narration needs to point at another, make two steps.
- No backticks, ids, paths or names of the model in a narration. Say what the thing is: "the copy on the shelf", not `BookCopy`.

## Only what the sources say

Every sentence is written in the lines that the slide cites, or follows from them.

| | Example | |
| --- | --- | --- |
| Written | "The same message can arrive twice, and that is accepted", in an ADR | tell it |
| Deduced | All the loans of a title change one counter, so two loans can collide even with copies left | tell it, with its cause first, and cite the lines of the cause |
| Supposed | "With many readers this will be slow" | never |

- A deduction adds no fact: no number, volume, frequency, intention or feeling that the lines do not have.
- **Most steps imply nothing worth telling.** Then tell what happens and stop. If what follows is a gap of the spec, leave it out: another author writes
  the doubts.
- What the product is for, and why something matters to it, comes from the brief, the use case, the scope or an ADR. Never from
  the verification contract or a comment of a model, which may give a reason that nobody asked for. If they differ, follow the brief.
- Keep the exact sense of a limit, an amount or a comparison. "Three active loans at once" is not "how often they can borrow", and "another price for
  members" is not "a lower price".
- Keep the condition and the exception of a line. If it says "for reference books it is one day", a sentence about all the books is false: say which
  ones, or leave it out.
- No judgement of size or ease that the lines do not make. Tell the fact: "the form has four fields", not "the form asks for little".
- "One" and "at most one" are not the same. "A copy has one open loan" is false for a copy on the shelf: say "never more than one".
- Words that cover everything need a source that does too: *only*, *always*, *never*, *all*, *the same*, *two things change*. Most times the sentence
  is as good without them.
- A sentence that compares two things, or that repeats something from another slide, needs the lines of both in its `source`.
- Saying that something is not there ("nobody is told", "there is no way to…") needs a line that says so.
- No opinions, no doubts and no questions to the viewer. What may be missing is for the other file.

The summary is taken from the narration with its conditions: shorter must not mean broader.

When it is written, go back sentence by sentence, in the narration and in the summary, and find each one in the cited lines. Look also for a line that says
otherwise, or that has an exception. Correct the sentence, cite the line that it needs, or take it out. A shorter story is better than one with a sentence that is
not in the spec.

## The file

```markdown
---
language: en
author: <the model or person that writes it>
---
# Borrow a book

## 1. The copy is kept while you come for it
- source: brief.md#4-9, use-cases/01-borrow-a-book.md#3-11, scope.md#12-14

A copy is set aside as soon as someone asks for it.

- Asking for it, at home or at the desk
- Picking it up
- When nobody comes
- What is left out

> This is about borrowing a book without going to the library to see if it is there. A reader asks for it at home, or the
> staff do it for them at the desk. The idea behind it all is that the copy is set aside at once, and waits for the reader.
> We will first follow the reader, from the search to the message that says where to go. Then the day they pick the book up.
> After that, what happens when nobody comes for it, and when the last copy is already taken. Fines and books from
> other libraries are left out of this version.

## 2. When nobody comes
- at: command:Loans.ReservationService.expireReservation
- source: use-cases/01-borrow-a-book.md#18-19, models/loans.zdl#61-66

After three days the copy goes back to the shelf.

- The reader gets a message
- The book can be asked for again

> The copy does not wait forever. If the reader has not come after three days, the library puts it back on the shelf,
> and someone else can take it. The reader gets a message that says so. They lose nothing else: they can ask for
> the same book again.
```

| Key | |
| --- | --- |
| `at` | an id of the map, exactly. The map goes there. Not in the opening |
| `open: yes` | opens the wireframe of that screen or form |
| `view: use-case` | the text of the use case, with the lines of `highlight` marked: one range, as in `highlight: 3-4` |
| `view: source` | the lines of `source` themselves |
| `diagram: yes` | the class diagram of the command, read model or event of `at`, for the architect |
| `source` | required. `file#from-to` or `file`, separated by commas; the paths are from the folder of `project.md` |

Choose the view that shows what is being told.
