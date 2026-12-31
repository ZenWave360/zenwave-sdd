# What the use case leaves unsaid or gets wrong

Somebody will approve this spec, and it will be built as it is written. Find what they should stop at. Do not explain
the use case: the story does that.

- `no-origin`: a number, a limit or a rule that no brief, ADR or use case asks for.
- `contradiction`: two sources that say different things.
- `unsaid`: a situation that will happen and that nothing resolves. Try: two people at the same moment, the same person
  twice, a configuration that changes halfway, a message that fails, somebody without an account, what the person sees
  after a refusal.

Before you write one, search all the sources for its answer. A rule, a comment in a model, an ADR or a guarantee may
resolve it, and then it is not a doubt. Neither is what `scope.md` leaves out on purpose. Few and certain is better than
many: at most 6, the most important first. If there are none, say so and write no file.

```markdown
---
language: en
---
# Doubts of Book a slot

## The same person can book the same slot twice
- kind: unsaid
- for: both
- at: Citizen.NewBooking/Bookings.BookingService.bookSlot
- source: models/bookings.zdl#225-231
- looked: rules (Booking), ADR 0001, G1, G3
- foundBy: <the model or person that found it>

No rule refuses a second booking of the same person. They would take places from others.
```

- The title is a fact, not a question. The text is one or two sentences: what is not said, and what would happen.
- `for` is `stakeholder` when it changes what people see or may do, `architect` when it changes how it is built, or `both`. Without
  names of code, except for the architect.
- `at` is where on the map it is noticed, and `source` the lines that show the gap. Both decide on which slide it appears.
- `looked` is where you searched for the answer.
