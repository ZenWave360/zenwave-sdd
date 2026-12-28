# Use cases: `use-cases/<name>.md`

A use case is something an actor wants to achieve with the system, and every way it can end. One Markdown file each,
in a `use-cases/` folder beside the folder of the flows. They are part of the spec: the person approves them with the
models, and the documents made for people to read start from them.

```markdown
# Place an order

- **Actor:** Customer
- **Goal:** get a piece of a limited edition before it sells out, and pay only if the order goes ahead
- **Outcomes:**
  - the order is confirmed, paid and scheduled for shipping, and the customer is told
  - the edition is sold out: no order is created and nothing is charged
  - the order is cancelled, because the payment, the shipping or the time to pay failed: nothing is charged
- **Model:** [PlaceOrderFlow](../business-flows/place-order-flow.zfl#PlaceOrderFlow)
```

- **Title**: what the actor does, in the words of the business.
- **Actor**: a person, a role or another system. Never invented: when no input names one, ask.
- **Goal**: what the actor wants, not what the system does. It is in no model, so the person decides it.
- **Outcomes**: the good one first, then all the others, in business words. Every `end` outcome of the flow is covered by
  one of them. Without a flow, they are the results of the command: its success and each business error.
- **Model**: a link to the ZFL flow or, when the use case needs no flow, straight to the ZDL element. More than one
  link is fine.

The file **points at the model and does not repeat it**: no steps, no alternative paths, no fields. Those are in the
flow and the ZDL.

## Is it a use case?

Yes, when the actor could leave satisfied at the end: "Book a slot". These are not:

- an intermediate step: "check availability" inside the booking;
- an internal reaction: `when PaymentAuthorized do confirmOrder`;
- a screen, an endpoint or a table;
- a new field or a new state: that changes an existing use case.

## Links

A Markdown link whose path is relative to the use case file, with the short name of the element after `#`. Never a
line number, which moves when the model changes:

| Element | Link target |
|---|---|
| Flow | `../business-flows/place-order-flow.zfl#PlaceOrderFlow` |
| Command | `../models/catalog-products-domain-model.zdl#ProductCatalogService.publishProduct` |
| Aggregate or entity, and a field | `...zdl#Product`, `...zdl#Product.status` |
| Event | `...zdl#ProductPublished` |

Models in a sibling repository are linked by their path in the working copy (`../../<repo>/...`).
