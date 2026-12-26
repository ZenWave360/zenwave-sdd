---
title: "ZFL Flow Language for agents"
description: "ZFL describes a business flow across Bounded Contexts, the textual counterpart of an Event Storming board: the instance view, starts, policies (when ... do ...), commands, calls and responses, outcomes, timers and end states with the expected state of each aggregate, the systems that own the work, plus the flow's business rules in natural language. ZDL then describes each Bounded Context of the flow."
url: https://www.zenwave360.io/docs/event-driven-design/zenwave-flow-language/for-agents/
---

# ZenWave Flow Language (ZFL) for agents

> Generated on every build from the [human page](https://www.zenwave360.io/docs/event-driven-design/zenwave-flow-language.md) and its sidecar sources. Do not edit it: edit the sources. Markdown: https://www.zenwave360.io/docs/event-driven-design/zenwave-flow-language/for-agents.md

ZFL describes a business flow across Bounded Contexts, the textual counterpart of an Event Storming board: the instance view, starts, policies (when ... do ...), commands, calls and responses, outcomes, timers and end states with the expected state of each aggregate, the systems that own the work, plus the flow's business rules in natural language. ZDL then describes each Bounded Context of the flow.

## Syntax summary

A domain specific language (DSL) for modeling business flows discovered with Event Storming. A ZFL model describes the events, commands, policies, systems and outcomes that cross Bounded Contexts: the textual counterpart of an Event Storming board, readable by humans and parseable by tools and agents.

### Learn by example

#### Minimal Complete ZFL Example

This example captures a very small checkout flow: a customer starts checkout, the system authorizes payment, and the flow ends either completed or cancelled.

```zfl
flow CheckoutFlow {

    @actor(Customer)
    start StartCheckout {
        orderId String
    }

    when StartCheckout do authorizePayment {
        service Payments.PaymentService
        emits PaymentAuthorized
        emits PaymentDeclined
    }

    when PaymentDeclined do cancelOrder {
        service Orders.OrderService
        emits OrderCancelled
    }

    end {
        completed: PaymentAuthorized
        cancelled: OrderCancelled
    }
}
```

### Building a Flow Incrementally with ZFL

#### Starts and Actors

A `start` block describes something that opens the flow. It can be initiated by a user, an external system, a scheduler, or any other actor.

```zfl
@actor(Customer)
start StartOrderCheckout {
    items SKU[]
}
```

`@actor(Customer)` tells readers who starts the flow. The body describes the data that enters the flow.

#### The Instance View

A flow runs once per business object: one place-order flow per order. A `view` says which aggregates take part in one run of the flow, the flow instance, and how each one finds it.

```zfl
flow PlaceOrderFlow {

    view PlaceOrderView by Order.orderId {
        Order
        StockReservation[].orderId
        Payment.orderId
        Fulfillment.orderId
    }

    // rules, starts, policies, timers and end
}
```

`by Order.orderId` is the instance key: one instance per `Order`. `Order`, the root, is listed without a path. Every other member gives the path of its field that points to the key, so `Payment.orderId` reads "the `Payment` whose `orderId` is the key". `StockReservation[]` means several stock reservations per order.

The view is optional. With it, rules can talk about the whole order (`rules (PlaceOrderView)`), timers can fire at a date of a member (`timer at`), and end outcomes can state the expected state of each aggregate. See [Views](#views) for the full syntax.

#### Policies

Policies are the main building block of ZFL. They translate the Event Storming pattern "when this happens, do that".

```zfl
when OrderCreated do authorizePayment {
    service PaymentsProcessing.PaymentsProcessingService
    emits PaymentAuthorized
    emits PaymentDeclined
    emits PaymentFailed
}
```

The left side is the trigger. The right side is the command. The body lists the service responsible for the work and the possible outcomes.

#### Branches

Business flows rarely have only one outcome. ZFL keeps branches explicit by naming each event that a command can emit.

```zfl
when PaymentFailed do retryPayment {
    service PaymentsProcessing.PaymentsProcessingService
    emits PaymentRetried
    emits PaymentRetryExhausted
}

when PaymentDeclined, PaymentRetryExhausted do releaseStock {
    service CatalogProducts.CatalogProductsService
    emits StockReleased
}
```

Multiple triggers can be separated by commas, pipes, or `and` depending on the relationship you want to express.

#### Outcome Grouping

When you want to make emission branches explicit, use `@outcome` to group related `emits` statements.

```zfl
when OrderCreated do authorizePayment {
    service PaymentsProcessing.PaymentsProcessingService

    @outcome("authorized")
    emits PaymentAuthorized, OrderUpdated

    @outcome("declined")
    emits PaymentDeclined

    @outcome("failed")
    emits PaymentFailed
}
```

- Events on the same `emits` line are emitted together.
- Different `@outcome` values in the same block represent alternative branches.
- Without `@outcome`, rendering stays as it is today: one edge per `emits`.

This keeps AND and OR semantics visible in diagrams and generated views without changing the underlying event model.

#### Direct Calls and Responses

Most flow steps are modeled as event-to-command policies. Sometimes a command needs an immediate response from another command. ZFL uses `call` for that.

```zfl
when StartOrderCheckout do startOrderCheckout {
    service OrdersCheckout.OrdersCheckoutService
    call reserveStock
    on StockReserved emits OrderCreated
    on StockUnavailable emits StockUnavailable
}

do reserveStock {
    service CatalogProducts.CatalogProductsService
    emits response StockReserved
    response StockUnavailable
}
```

Use `call` when the caller waits for an answer. Use `response` for outcomes returned directly to the caller. Use `emits response` when the same outcome is both returned synchronously and published as an event.

#### Early Exits with `on`

An `on` line handles one response of the `call` just before it. When the `on` answers with `response`, `emits` or `emits response`, it is an exit: the command ends there and the steps after it do not run on that path. A response that no `on` handles is the happy path, and the command goes on to the next line.

```zfl
when RequestBooking, RequestAssistedBooking do bookSlot {
    service Bookings.BookingService

    call getBookingTerms
    on SlotNotBookable response SlotNotBookable

    call checkBookingHolder
    on HolderNotEligible, HolderBlocked response BookingRejected

    @outcome(confirmed)
    emits response BookingConfirmed
}

do getBookingTerms {
    service Facilities.FacilityCatalogService
    response BookingTermsResult
    response SlotNotBookable
}

do checkBookingHolder {
    service Accounts.AccountService
    response HolderEligibleResult
    response HolderNotEligible
    response HolderBlocked
}
```

Read it as plain language: "call `getBookingTerms`; if the slot cannot be booked, answer `SlotNotBookable`". When `getBookingTerms` answers `SlotNotBookable`, the command answers `SlotNotBookable` and `checkBookingHolder` does not run. When it answers `BookingTermsResult`, which no `on` handles, the command goes on to `checkBookingHolder`.

`on <Event> call <commandName>` is different: it chains. The `on` lines after it handle the responses of that second call, not of the first one.

**Several events in one `on`.** Separate the events with commas when they lead to the same exit, as in `on HolderNotEligible, HolderBlocked response BookingRejected`. Annotations placed before `on` apply to it, for example `@outcome("holder-rejected")` to name an early exit.

**Checks in the editor.**

- It is an error when an event in an `on` is not a declared response of the `call` before it. For example, writing `on SlotNotBookable` after `call checkBookingHolder` gives `Action 'bookSlot' handles event 'SlotNotBookable' that is not a declared response of action 'checkBookingHolder'.`
- It is a warning when the `on` lines cover every response the call declares and more lines follow them, because those lines cannot run: `Action 'bookSlot' handles every response from action 'getBookingTerms', so subsequent lines are unreachable.`

**Diagrams.** The flowchart and the sequence diagrams draw an `on` that answers as an exit of the command, not as one more step.

#### Async Calls for Asynchronous Commands

When the caller should not wait for an inline response, use `async call`.

```zfl
when OrderCreated do authorizePayment {
    service PaymentsProcessing.PaymentsProcessingService
    async call authorizePayment
}

when PaymentAuthorized do confirmOrder { ... }
when PaymentDeclined do releaseStock { ... }
when PaymentFailed do retryPayment { ... }
```

`async call` sends the command to another service and ends the step. The continuation happens later in separate `when` blocks reacting to the response events.

This also changes message ownership:

| Statement    | Ownership                                   | Response                 |
| ------------ | ------------------------------------------- | ------------------------ |
| `emits`      | this service publishes the message          | none                     |
| `call`       | this service invokes and waits              | inline, same transaction |
| `async call` | the target service owns the command channel | separate `when` block    |

#### Time-Based Policies

Timers and deadlines are part of the business flow. A `timer` is a step of the flow, like a `when`, that runs its command when the time comes.

```zfl
timer after OrderCreated "10 minutes" unless PaymentAuthorized, PaymentDeclined do releaseStock {
    service CatalogInventory.InventoryService
    emits StockReleased
}

timer at Booking.endsAt unless BookingCancelled do completeBooking {
    service Bookings.BookingService
    emits BookingCompleted
}
```

- `after OrderCreated "10 minutes"` arms the timer when `OrderCreated` is emitted. The duration is free text.
- `at Booking.endsAt` arms it for the instant held in a field of a view member. It needs a [view](#the-instance-view).
- `unless PaymentAuthorized, PaymentDeclined` disarms it when any of those events is emitted for the same flow instance. It is optional.
- The body is read as the body of a `when ... do` block. Without a body, the command is a `do` block of the flow.

Firing and disarming are atomic: once one of the `unless` events is emitted, the timer never fires for that instance.

The flowchart draws a timer as a timer policy, an hourglass hexagon. Sequence diagrams draw a `timer after` as a note on its arming event; a `timer at` has no arming event, so it appears in no sequence.

The older form, an `@time("10 minutes after OrderCreated")` annotation on a `start` or on a `when`, stays valid. It is a description only: the tools cannot check its events. Prefer `timer`.

#### Compensations

Compensating actions can be documented with annotations. The syntax is intentionally lightweight, so teams can keep the business reason visible without forcing an implementation strategy too early.

```zfl
@compensates(reserveStock)
when PaymentDeclined, PaymentRetryExhausted, ReservationExpired do releaseStock {
    service CatalogProducts.CatalogProductsService
    emits StockReleased
}
```

#### End States

Every flow should make its terminal outcomes explicit.

```zfl
end {
    completed: PaymentCaptured
    stockGone: StockUnavailableNotificationSent
    orderCancelled: OrderCancelledNotificationSent
}
```

Each key is a business-friendly outcome name. Each value is an event that marks that outcome.

A flow with no `end` block, or with no `completed` outcome, is still valid: the editor gives a warning, `Flow 'Checkout' must define a 'completed' endOutcome.` An outcome that names an event the flow does not declare is an error.

With a [view](#the-instance-view), an outcome can also state the expected state of each aggregate once the flow instance is at rest:

```zfl
end {
    completed: OrderConfirmationSent { Order: CONFIRMED, Payment: CAPTURED }
    stockGone: StockUnavailableNotificationSent { Order: none, Payment: none }
    orderCancelled: OrderCancelledNotificationSent { Order: CANCELLED, Payment: [none, DECLINED, VOIDED] }
}
```

A state is a value of the aggregate's `@lifecycle` in its ZDL, `none` when the aggregate does not exist, or a list `[A, B]` for any of them. See [End Blocks](#end-blocks).

### Systems

The optional `systems` block connects the flow to the systems and services that own the work.

```zfl
systems {
    @zdl("orders-checkout-api/domain-model.zdl")
    OrdersCheckout {
        service OrdersCheckoutService for (Order) {
            commands: startOrderCheckout, confirmOrder, cancelOrder
        }
    }

    @zdl("payments-processing-api/domain-model.zdl")
    PaymentsProcessing {
        service PaymentsProcessingService for (Payment) {
            commands: authorizePayment, capturePayment, voidPayment
        }
    }
}
```

You do not write this block by hand. Once the flow has its commands and the `service` of each step, the ZenWave plugins for IntelliJ and VS Code generate or update it: one system per system name, one service per service, and the `commands:` each service runs in the flow (in IntelliJ: **Code > Organize ZFL Services**). You can start without systems while the Event Storming model is still fluid.

The step that needs a human is `@zdl(...)` on each system: the path of the model file of that Bounded Context, relative to the ZFL file. With it, the editor navigates from the flow to the model, checks the flow against the ZDL, and agents know where to write the model. `@zdl(...)` accepts several values, for instance the ZDL model file(s) and the `.http` file of that system:

```zfl
@zdl("orders-checkout-api/domain-model.zdl", "orders-checkout-api/orders-checkout.http")
OrdersCheckout {
    service OrdersCheckoutService for (Order)
}
```

Service references inside flow steps use the same names:

```zfl
when OrderCreated do authorizePayment {
    service PaymentsProcessing.PaymentsProcessingService
    emits PaymentAuthorized
}
```

### File Structure

ZFL files follow a structured format:

#### File Types and Extensions

- **`.zfl` files** - Flow model files that describe business flows, systems, policies, commands, events, and terminal outcomes

#### 1. Imports Section (Optional)

Imports can be declared at the top of the file.

```zfl
@import("shared-types.zfl")
@import(name: "shared-types.zfl")
```

#### 2. Configuration Section (Optional)

The `config` block can contain options for tooling.

```zfl
config {
    namespace "arcadia"
}
```

#### 3. Systems Section (Optional)

The `systems` block describes participating systems and their services. See [Systems](#systems-block) below.

```zfl
systems {
    @zdl("orders-checkout-api/domain-model.zdl")
    OrdersCheckout {
        service OrdersCheckoutService for (Order) {
            commands: startOrderCheckout, cancelOrder
        }
    }
}
```

#### 4. Flow Definitions

A file can contain one or more `flow` blocks.

```zfl
flow PlaceOrderFlow {
    start StartOrderCheckout {
        items SKU[]
    }

    when StartOrderCheckout do startOrderCheckout {
        emits OrderCreated
    }

    end {
        completed: OrderCreated
    }
}
```

#### Syntax Pattern

```text
[<import>*]
[<config>]
[<systems>]
[<flow>*]
```

### Annotations

Annotations decorate systems, services, starts, policies, commands, fields, and flow elements.

```zfl
@actor(Customer)
@time("10 minutes after OrderCreated")
@compensates(reserveStock)
@rules(minimumAmount, "stock-first")
```

Annotation values can be simple values, arrays, objects, or key-value pairs depending on the annotation.

### Comments

ZFL supports standard comment styles:

- `// line comment`
- `/* block comment */`
- `/** documentation comment */`

Documentation comments are useful for preserving business context directly in the model.

```zfl
/**
 * Payment is captured only when the order is ready to ship.
 */
when FulfillmentScheduled do capturePayment {
    emits PaymentCaptured
}
```

### Fields

`start` blocks can declare fields using a compact name-type syntax.

```zfl
start StartOrderCheckout {
    orderId String
    items SKU[]
    couponCode String?
}
```

Field types can be custom identifiers. Arrays use `[]`. Optional fields use `?`.

Available validations:

- `required`, `unique`
- `min`, `max`
- `minlength`, `maxlength`
- `email`
- `pattern`

### Flows

A flow groups its view, starts, policies, timers, command definitions, rules, and end states.

```zfl
flow <FlowName> {
    [<view>]
    [<start> | <when> | <timer> | <do> | <rules> | <end>]*
}
```

An empty flow such as `flow Booking { }` is valid, so you can name a flow first and fill it in later.

`view`, `timer`, `by`, `after`, `at` and `unless` are contextual words: they open a view or a timer where one is expected, and they stay usable as names everywhere else.

### Views

A view lists the aggregates of one flow instance and how each one reaches the instance key.

```zfl
[<javadoc>]
[<annotation>*]
view <ViewName> by <RootAggregate>.<keyPath> {
    <RootAggregate>
    [<Aggregate>[[]].<path>]*
}
```

Example:

```zfl
view PlaceOrderView by Order.orderId {
    Order
    StockReservation[].orderId
    Payment.orderId
    Fulfillment.order.id
}
```

- `by Order.orderId` is the instance key: one flow instance per value of it, so one per `Order`.
- The root, the aggregate in `by`, is listed without a path. Every other member gives the path of a field that points to the key. Paths may be nested: `Fulfillment.order.id`.
- `[]` after a member means several instances per key: every `StockReservation` of the order.
- Members may be separated by new lines or commas. Each aggregate is listed once.
- A flow has at most one view, and it is the first block of the flow.
- An event belongs to an instance when it carries the key or the key of a member: `orderId`, or `<member>Id` such as `paymentId`. The fields of a `start` are part of the instance too.

A view also gives a name to the whole instance: `rules (PlaceOrderView) { ... }` holds rules across all its aggregates, `timer at <Member>.<field>` fires at a date of a member, and `end` outcomes state the expected state of its members.

### Timers

A timer is a step of the flow that runs a command when the time comes.

```zfl
[<javadoc>]
[<annotation>*]
timer after <EventName> "<duration>" [unless <EventName>[, <EventName>]*] do <commandName> [{ <body> }]
timer at <Aggregate>.<field> [unless <EventName>[, <EventName>]*] do <commandName> [{ <body> }]
```

- `after <EventName> "<duration>"` arms the timer when that event is emitted. The duration is free text: `"10 minutes"`.
- `at <Aggregate>.<field>` arms it at the instant held in a date or time field of a view member. It needs a view.
- `unless` disarms the timer when any of its events is emitted for the same flow instance. Firing and disarming are atomic.
- The body is the body of a `when ... do` block: `service`, `call`, `on`, `emits`, `response`. Without a body, the command is a `do` block of the flow.
- Annotations such as `@compensates` and `@rules` go before `timer`, as before `when`.

```zfl
@compensates(reserveStock)
timer after OrderCreated "10 minutes" unless PaymentAuthorized, PaymentDeclined do expireReservation {
    service CatalogInventory.InventoryService
    emits StockReleased
}
```

The older `@time("...")` annotation on a `start` or a `when` stays valid as a description, but the tools cannot check it. Prefer `timer`.

### Starts

Starts are triggers that open or inject work into a flow.

```zfl
[<javadoc>]
[<annotation>*]
start <StartName> {
    [<field>*]
}
```

### When Blocks

When blocks model event-to-command policies.

```zfl
[<javadoc>]
[<annotation>*]
when <Trigger> do <commandName> {
    [service <SystemName>.<ServiceName>]
    [call <commandName>]
    [async call <commandName>]
    [on <EventName>[, <EventName>]* call <commandName>]
    [on <EventName>[, <EventName>]* response <EventName>]
    [on <EventName>[, <EventName>]* emits <EventName>]
    [emits <EventName>]
    [emits response <EventName>]
    [response <EventName>]
}
```

Triggers can be grouped:

```zfl
when PaymentDeclined, PaymentRetryExhausted do releaseStock {
    emits StockReleased
}

when InventoryReserved and PaymentAuthorized do confirmOrder {
    emits OrderConfirmed
}
```

### Do Blocks

Do blocks define commands that can be called directly or documented independently.

```zfl
do reserveStock {
    service CatalogProducts.CatalogProductsService
    emits response StockReserved
    response StockUnavailable
}
```

A `do` block that no `when … do` triggers and no `call` or `on … call` calls is valid, and the editor gives a warning: `Action 'reserveStock' is never triggered nor called.` The diagrams draw it on its own, with no arrow into it.

### Service References

Service references connect a flow command to the service that owns it, as `<SystemName>.<ServiceName>`.

```zfl
service OrdersCheckout.OrdersCheckoutService
```

The `service` line is optional. A command without it is valid, and the editor gives a warning: `Action 'bookSlot' does not declare a service.` The diagrams draw such a command by its system or its name.

A service reference in a flow step has no `for (...)` clause. The aggregates a service works with are declared only in the `systems` block, where `for (...)` is optional and accepts several aggregates:

```zfl
systems {
    CatalogProducts {
        service CatalogProductsService for (Product, StockReservation)
    }
}
```

### Systems Block

The `systems` block lists the systems of the flow, their services, and the commands each service runs in the flow.

```zfl
systems {
    [<javadoc>]
    [@zdl("<path>"[, "<path>"]*)]
    <SystemName> {
        service <ServiceName> [[for] (<Aggregate>[, <Aggregate>]*)] [{
            commands: <commandName>[, <commandName>]*
        }]
    }
}
```

- A flow step names its service as `service <SystemName>.<ServiceName>`.
- `commands:` lists the commands of the flow that the service runs.
- The ZenWave plugins for IntelliJ and VS Code generate and update this block from the `service` lines of the flow. Write it by hand only to add what they cannot know: `@zdl(...)`.
- `@zdl(...)` takes one or more paths, relative to the ZFL file: the ZDL model file(s) of the system and, for instance, its `.http` file. With it the editor navigates from the flow to the model and checks the flow against it.

### End Blocks

End blocks name the terminal outcomes of a flow.

```zfl
end {
    <outcomeName>: <EventName>[, <EventName>]* [{ <Aggregate>: <state>[, <Aggregate>: <state>]* }]
}
```

Example:

```zfl
end {
    completed: PaymentCaptured
    cancelled: OrderCancelled
}
```

- A comma between events means "or": any of them ends the flow with that outcome.
- An event ends one outcome only.
- With a [view](#views), each line can state the expected state of view members once the flow instance is at rest, after the event and every step it triggers. A state is a value of the aggregate's `@lifecycle` in its ZDL, `none` when the aggregate does not exist, or a list `[A, B]` for any of them. An aggregate the line does not name is not checked.
- The same outcome may take several lines, with different events and states. It is still one outcome.

```zfl
end {
    completed: OrderConfirmationSent { Order: CONFIRMED, Payment: CAPTURED }
    stockGone: StockUnavailableNotificationSent { Order: none, Payment: none }
    orderCancelled: OrderCancelledNotificationSent { Order: CANCELLED, Payment: [none, DECLINED, VOIDED], StockReservation: RELEASED }
    notificationFailed: NotificationDeliveryFailed
}
```

### Grammar Source

For code generators, programming agents, and tools that need the exact language syntax, the canonical grammar source is available in the ZenWave DSL repository:

- [ZFL ANTLR grammar](https://github.com/ZenWave360/dsl-kotlin/blob/v1.11.0/dsl-kotlin/src/commonMain/antlr/io.zenwave360.language.antlr/Zfl.g4) (dsl-kotlin v1.11.0)

## Annotations

| Annotation                              | On                           | Meaning                                                                                                                                                                  |
| --------------------------------------- | ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `@import("file.zfl")`                   | file                         | Imports another ZFL file. Goes at the top of the file.                                                                                                                   |
| `@zdl("path/to/domain-model.zdl", ...)` | system                       | The model file(s) of the system, relative to the ZFL file. Several values are allowed, for instance the ZDL file(s) and the `.http` file. See [Systems](#systems-block). |
| `@actor(Name)`                          | start, `when ... do`         | Who starts the flow, or who acts on the event: a user role, an external system, `Scheduler`...                                                                           |
| `@title("...")`                         | `when ... do`                | The text drawn for the policy in the diagrams and docs.                                                                                                                  |
| `@time("...")`, `@timer("...")`         | start, `when ... do`         | Older form of a timer: when it fires, in words. A policy takes `@actor` or `@time`, not both. Prefer [`timer`](#timers).                                                 |
| `@rules(ruleA, ruleB)`                  | `when ... do`, `do`, `timer` | The [rules](#rules) the step applies.                                                                                                                                    |
| `@invariant`                            | rule                         | A rule that always holds. See [Rules](#rules).                                                                                                                           |
| `@outcome("name")`                      | `emits`, `on`                | Names a branch: `emits` lines with different outcomes are alternatives. See [Outcome Grouping](#outcome-grouping).                                                       |
| `@failure`                              | `emits`                      | The event is a failure. A failure event that no step consumes and no `end` names is a warning.                                                                           |
| `@compensates(command)`                 | `when ... do`, `timer`       | The step undoes the effect of that command. See [Compensations](#compensations).                                                                                         |

## Rules

A flow lists the business rules it follows, in natural language, in one or more `rules` blocks. Rules are the part of the flow that no generator turns into code: the structure (policies, commands, events, calls) becomes ZDL models and generated code, and the rules are the spec that an LLM, or a developer, implements on top of it. The last mile.

```zfl
rules [(<AggregateName>)] {
    [<javadoc>]
    [<annotation>*]
    [<ruleName> "<text>"]*
}
```

- A `rules` block goes anywhere inside a `flow`, and a flow can have several.
- The name in parentheses is optional, and it is not checked against the flow's services. It is an aggregate, `rules (Order)`, or the flow's [view](#views), `rules (PlaceOrderView)`, for rules across all the aggregates of one flow instance. With it, a rule is also known by its qualified name, `Order.minimumAmount`.
- A rule name may contain `-`. The text is a string, on one line or several.
- A rule accepts a javadoc comment and any annotations. `@invariant` marks a rule that is always true for the flow, whatever step runs. A rule without it states what a step checks or does.

Rules are not policies. A policy (`when ... do ...`) links an event to a command; a rule states business logic that the flow must respect.

```zfl
flow PlaceOrderFlow {
    view PlaceOrderView by Order.orderId {
        Order
        Payment.orderId
    }

    rules (PlaceOrderView) {
        @invariant neverChargedAndCancelled "An order is never both CANCELLED and with a CAPTURED Payment"
    }

    rules (Order) {
        /** Checked by placeOrder, before any stock is reserved. */
        minimumAmount "An order total must be at least 10 EUR"
        stock-first "Stock is reserved before payment is taken"
    }

    // starts, policies, timers and end
}
```

A `when ... do` or `do` block names the rules it applies with `@rules(...)`, which takes one or more rule names from the same flow:

```zfl
@rules(<ruleName>[, <ruleName>]*)
```

A rule name containing `-` is written quoted: `@rules("stock-first")`. A qualified name such as `Order.minimumAmount` can be written unquoted. A name that the flow does not declare gives the warning `Flow 'PlaceOrderFlow' has no rule 'nope'.`

```zfl
@rules(minimumAmount, "stock-first")
when PlaceOrderRequested do placeOrder {
    service OrdersCheckout.OrdersCheckoutService
    emits OrderPlaced
}
```

The [Arcadia Editions place-order flow](https://github.com/arcadia-editions/arcadia-editions-architecture/blob/website-docs/2026-12/business-flows/place-order-flow.zfl) opens with a `rules (PlaceOrderView)` block of `@invariant` rules over the whole order and a plain `rules` block with the decisions of the flow.

## Modeling rules

### Modeling Guidelines

- Use past-tense names for events: `OrderCreated`, `PaymentCaptured`
- Use imperative command names: `authorizePayment`, `releaseStock`
- Start with the flow before assigning systems if ownership is not clear yet
- Add `systems` and `service` references when Bounded Contexts are discovered
- Keep failure paths explicit instead of hiding them in prose
- Use `call` only when the caller needs an immediate response
- Use `end` to make the terminal business outcomes visible
- Declare a `view` once the aggregates of the flow are known, and state rules over the whole instance with `rules (<ViewName>)`
- Model deadlines with `timer`, and list in `unless` the events that make the deadline pointless
- Mark failure events with `@failure`, and give each one a consumer or an `end`
- Let the editor plugins write the `systems` block; add `@zdl(...)` by hand

### ZFL to ZDL

ZFL is often the input for creating ZDL models.

The mapping is not purely mechanical, but the structure gives strong guidance:

- Each system can become a Bounded Context or service repository
- Each service reference identifies the command surface owned by that system
- Each emitted event can become a ZDL `event`
- Each `start` or command payload can become a ZDL `input`
- Flow sequencing can suggest aggregate lifecycle transitions
- Each view member is an aggregate of one of the systems, with the field of its view path
- The expected end states are states of the aggregate's `@lifecycle`, and some command's `@transition` must reach them

ZFL tells the story of the whole flow. ZDL describes each part in detail.

For how a flow becomes ZDL models (one model per system, commands, events, direct calls, responses, lifecycles), see the [ZDL modeling rules](https://www.zenwave360.io/docs/event-driven-design/zenwave-domain-language/for-agents.md#modeling-rules).

## Lint rules

ZFL is checked by the ZenWave editor (the IntelliJ and VS Code plugins), as you type, and from the command line, for terminals, agents and CI, by the `Lint` plugin of ZenWave SDK (2.12.0 or newer), one ZFL file per run:

```shell
jbang zw -p Lint zflFile=<file.zfl> [format=text|json|sarif] [strict=true]
```

It reads the ZDL of each system from its `@zdl(...)`, relative to the ZFL file; one that cannot be read is an error. The options and exit codes are those of the [ZDL lint](https://www.zenwave360.io/docs/event-driven-design/zenwave-domain-language.md#lint).

After these checks it runs a model checker: it explores every order in which the events and timers of the flow can happen, over the lifecycles of its ZDLs. Its findings are warnings: a flow that stops with no `end` reached, an `end` reached with an unexpected state, a command that runs in a state none of its transitions covers, an event nobody handles, a state or outcome never reached. Each one lists the steps that lead to it; with `format=json` they also come as a Mermaid sequence diagram.

These are the checks on the ZFL file alone:

| Severity | Message                                                                                                             | When                                                                                               |
| -------- | ------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| error    | `Action 'bookSlot' handles event 'SlotNotBookable' that is not a declared response of action 'checkBookingHolder'.` | an `on` names an event that the `call` before it does not declare as a response                    |
| warning  | `Action 'bookSlot' handles every response from action 'getBookingTerms', so subsequent lines are unreachable.`      | the `on` lines cover every response of a call and more lines follow                                |
| warning  | `Flow 'Checkout' must define a 'completed' endOutcome.`                                                             | a flow without `end`, or without a `completed` outcome                                             |
| error    | `Flow 'Checkout' endOutcome 'cancelled' references unknown event 'OrderCanceled'.`                                  | an `end` outcome names an event that the flow does not declare                                     |
| warning  | `Action 'reserveStock' is never triggered nor called.`                                                              | a `do` block that no `when ... do`, `timer`, `call` or `on ... call` reaches                       |
| warning  | `Action 'bookSlot' does not declare a service.`                                                                     | a command without a `service` line                                                                 |
| warning  | `Flow 'PlaceOrderFlow' has no rule 'nope'.`                                                                         | `@rules(...)` names a rule that the flow does not declare                                          |
| warning  | `View 'PlaceOrderView' must be the first block of flow 'PlaceOrderFlow'.`                                           | the view is not the first block; a second view is also a warning                                   |
| warning  | `Member 'Payment' of view 'PlaceOrderView' needs the path of a field pointing to the key.`                          | a member other than the root has no path; the root with a path, or with `[]`, is also a warning    |
| warning  | `Timer of 'expireReservation' is armed by 'OrderPlaced', which flow 'PlaceOrderFlow' does not emit.`                | a `timer after` or `unless` event that the flow does not emit                                      |
| warning  | `Timer runs 'expireReservation', which flow 'PlaceOrderFlow' does not define.`                                      | a timer without a body whose command has no `do` block                                             |
| warning  | `Timer of 'completeBooking' fires at 'Booking.endsAt', but flow 'Booking' has no view.`                             | a `timer at` without a view, or on an aggregate that is not a view member                          |
| warning  | `Event 'OrderCancelled' ends both outcome 'cancelled' and outcome 'completed'.`                                     | an event on more than one `end` line                                                               |
| warning  | `Outcome 'completed' expects a state of 'Shipment', which is not a member of view 'PlaceOrderView'.`                | an expected end state of an aggregate that is not a view member, or expected states without a view |
| warning  | `Failure event 'PaymentFailed' of flow 'PlaceOrderFlow' has no consumer and is not an end.`                         | an `@failure` event that no step consumes and no `end` names                                       |

When a system has `@zdl(...)`, the editor also checks the flow against that ZDL. These findings are warnings: a service, command or event of the flow that the ZDL lacks; an emitted event that the method does not declare in `withEvents`; a view key or member path that does not exist in the ZDL, or that does not match the type of the key; an event that carries no key of the view; a `start` field that a later command needs but no event carries; a `timer at` field that is not a date or time; an expected end state that is not a state of the aggregate's `@lifecycle`, or that no command reaches.

## Full example

`business-flows/place-order-flow.zfl` from [arcadia-editions/arcadia-editions-architecture](https://github.com/arcadia-editions/arcadia-editions-architecture/blob/website-docs/2026-12/business-flows/place-order-flow.zfl) at `website-docs/2026-12`.

```zfl
config {
    version "0.0.0"
}

systems {

    @zdl("../../arcadia-editions-modulith-api/orders-checkout-domain-model.zdl")
    OrdersCheckout {
        service OrdersCheckoutService {
            commands: startOrderCheckout, confirmOrder, cancelOrder
        }
    }
    @zdl("../../arcadia-editions-modulith-api/catalog-inventory-domain-model.zdl")
    CatalogInventory {
        service InventoryService for (StockReservation) {
            commands: reserveStock, confirmStockReservation, releaseStock, expireReservation
        }
    }

    @zdl("../../arcadia-editions-modulith-api/payments-processing-domain-model.zdl")
    PaymentsProcessing {
        service PaymentsProcessingService {
            commands: authorizePayment, reauthorizePayment, retryPayment, capturePayment, voidPayment, getPaymentStatus
        }
    }

    @zdl("../../arcadia-editions-modulith-api/fulfillment-shipping-domain-model.zdl")
    FulfillmentShipping {
        service FulfillmentShippingService {
            commands: scheduleFulfillment, recordPaymentCaptured, cancelFulfillment
        }
    }

    @zdl("../../arcadia-editions-modulith-api/notifications-consumer-domain-model.zdl")
    NotificationsConsumer {
        service NotificationsConsumerService {
            commands: sendOrderConfirmation, sendStockUnavailableNotification, sendOrderCancelledNotification
        }
    }
}

/**
 * Place Order Flow
 *
 * Covers the full lifecycle of a customer order during a limited edition drop,
 * from the moment the customer submits their intent through payment capture and
 * shipping confirmation — or cancellation if any step fails.
 *
 * Stock reservation happens before payment. In a scarcity-driven drop, inventory
 * is the binding constraint. We hold the item first and charge second.
 *
 * Payment runs in two phases. Authorization at checkout places a hold on the
 * customer's funds without moving money. Capture happens later, as soon as
 * fulfillment is scheduled (FulfillmentScheduled); the warehouse may mark the
 * order ready to ship only after capture. If fulfillment fails after
 * authorization but before capture, the hold is voided — no charge ever appears
 * on the customer's statement.
 *
 * Transient payment errors are retried a bounded number of times. A hard
 * decline from the processor is not retried — it goes straight to cancellation.
 *
 * Reservation expiry is owned by the Scheduler. If payment has not started ten
 * minutes after the order was created, the stock is returned to the pool. Once
 * payment has started, payment owns the end: at most 3 attempts of at most
 * 30 seconds each, with 5 and 15 seconds of backoff between them.
 *
 * Redelivery: every policy is a no-op, with no event, when the aggregate is
 * already in a target state of that command.
 */
flow PlaceOrderFlow {

    view PlaceOrderView by Order.orderId {
        Order
        StockReservation[].orderId
        Payment.orderId
        Fulfillment.orderId
    }

    rules (PlaceOrderView) {
        @invariant neverChargedAndCancelled "An order is never both CANCELLED and with a CAPTURED Payment"
        @invariant confirmedHoldsStock "A CONFIRMED Order has every StockReservation line CONFIRMED"
        @invariant cancelledReleasesStock "A CANCELLED Order has every StockReservation line RELEASED and no READY_TO_SHIP Fulfillment"
        @invariant noShipWithoutCapture "A Fulfillment is READY_TO_SHIP only if the Payment is CAPTURED"
        @invariant noCaptureWithoutFulfillment "A Payment is CAPTURED only if the Order is CONFIRMED and has a Fulfillment"
        @invariant noOrderWithoutStock "When stock is unavailable there is neither an Order nor a Payment"
        @invariant amountsMatch "Payment.amount and currency equal Order.totalAmount and currency"
        @invariant contentsMatch "Fulfillment.items and shippingAddress equal those of the Order"
    }

    rules {
        stockBeforePayment "Stock is reserved before any payment is attempted: inventory is the binding constraint of a drop"
        authorizeThenCapture "Funds are held at checkout and captured only once fulfillment is scheduled"
        voidNotRefund "If the order fails after authorization and before capture, the hold is voided: no charge ever appears on the statement"
        reservationExpiry "Stock reserved for an order with no payment started after 10 minutes goes back to the pool and the order is cancelled"
        paymentOwnsEnd "Once payment has started, payment decides the end: at most 3 attempts of 30 seconds, 5 and 15 seconds apart"
        singleOutcome "Every order ends in exactly one outcome: completed, stockGone, orderCancelled or notificationFailed"
        customerToldOnce "The customer is told the outcome of the order exactly once, and the confirmation only after capture"
        cancelOnce "An order is cancelled at most once, however many paths lead to the release of its stock"
        idempotentSteps "Every step is a no-op, with no event, when its aggregate is already in a target state of that command"
    }

    /**
     * The customer submits their intent to purchase. This is the command that
     * opens the flow. Stock is reserved first. The Order is persisted only when
     * the stock is reserved (OrderCreated); otherwise the customer gets 409
     * (StockUnavailable) and no order record is created.
     */
    @actor(Customer)
    start StartOrderCheckout {
        customerId String
        customerEmail String
        paymentMethodId String
        currency String
        items OrderItem[]
        shippingAddress ShippingAddress
    }

    when StartOrderCheckout do startOrderCheckout {
        service OrdersCheckout.OrdersCheckoutService
        call reserveStock
        on StockReservedResult emits OrderCreated
        on StockUnavailableResult emits StockUnavailable
    }

    /**
     * Stock is reserved immediately on receipt of the customer's request.
     * In a limited edition drop, inventory sells out in seconds. Holding the
     * item now, before payment, is what guarantees the customer gets what they
     * came for. If stock is gone, we tell the customer immediately and stop here.
     */
    do reserveStock {
        service CatalogInventory.InventoryService
        response StockReservedResult
        response StockUnavailableResult
    }

    /**
     * We place an authorization hold on the customer's payment method. Funds
     * are reserved at the processor but not yet transferred to us. A decline
     * means the processor rejected the card outright and we will not retry —
     * the customer needs to act. A failure means a technical error on our side
     * or the processor's, which we will retry a bounded number of times.
     */
    when OrderCreated do authorizePayment {
        service PaymentsProcessing.PaymentsProcessingService
        @outcome(authorized)
        emits PaymentAuthorized
        @outcome(declined)
        emits PaymentDeclined
        @failure @outcome(failed)
        emits PaymentFailed
    }

    /**
     * A technical failure during authorization is eligible for retry: at most 3
     * attempts in all, 5 and 15 seconds apart. If all retry attempts are spent,
     * PaymentRetryExhausted is emitted and the order moves to cancellation.
     * PaymentRetried feeds back into reauthorizePayment for the next attempt.
     */
    when PaymentFailed do retryPayment {
        service PaymentsProcessing.PaymentsProcessingService
        @outcome(retried)
        emits PaymentRetried
        @outcome("retry-exhausted")
        emits PaymentRetryExhausted
    }

    when PaymentRetried do reauthorizePayment {
        service PaymentsProcessing.PaymentsProcessingService
        @outcome(authorized)
        emits PaymentAuthorized
        @outcome(declined)
        emits PaymentDeclined
        @failure @outcome(failed)
        emits PaymentFailed
    }

    /**
     * Authorization succeeded. We update the order status so the rest of the
     * system knows this order is payment-backed and ready for fulfillment.
     * An authorization that arrives for a cancelled order, or after the timer
     * released the stock, is rejected: OrderConfirmationRejected asks payments
     * to void it.
     */
    when PaymentAuthorized do confirmOrder {
        service OrdersCheckout.OrdersCheckoutService
        call confirmStockReservation
        @outcome("stock-not-held")
        on StockReservationNotHeldResult emits OrderConfirmationRejected
        @outcome(confirmed)
        emits OrderConfirmed
        @outcome("order-cancelled")
        emits OrderConfirmationRejected
    }

    /**
     * Stock Reservation is confirmed. NOT_HELD when some line is no longer
     * RESERVED. StockReservationConfirmed is published on purpose; no step of
     * this flow consumes it.
     */
    do confirmStockReservation {
        service CatalogInventory.InventoryService
        emits StockReservationConfirmed
        response StockReservationConfirmedResult
        response StockReservationNotHeldResult
    }

    /**
     * The confirmed order is handed to the fulfillment team for picking,
     * packing, and dispatch scheduling. If fulfillment cannot be arranged —
     * warehouse issue, carrier problem, item damage — we void the payment
     * authorization rather than capturing it.
     */
    when OrderConfirmed do scheduleFulfillment {
        service FulfillmentShipping.FulfillmentShippingService
        emits FulfillmentScheduled
        emits FulfillmentFailed
    }

    /**
     * Money moves here, not at checkout. We capture the authorization hold
     * once fulfillment is scheduled, before the order is ready to ship. If capture
     * fails, we void the authorization; the cancellation that follows also
     * cancels the fulfillment.
     */
    when FulfillmentScheduled do capturePayment {
        service PaymentsProcessing.PaymentsProcessingService
        emits PaymentCaptured
        emits PaymentCaptureFailed
    }

    /**
     * Payment has been captured and the order is on its way. Only now do we
     * send the customer their order confirmation. Sending it earlier — at
     * authorization — would risk confirming an order we later have to cancel.
     */
    when PaymentCaptured do sendOrderConfirmation {
        service NotificationsConsumer.NotificationsConsumerService
        @outcome(sent)
        emits OrderConfirmationSent
        @failure @outcome(failed)
        emits NotificationDeliveryFailed
    }

    /**
     * Capture succeeded: the warehouse may now mark the order ready to ship.
     * markReadyToShip is refused until this is recorded.
     */
    when PaymentCaptured do recordPaymentCaptured {
        service FulfillmentShipping.FulfillmentShippingService
    }

    /**
     * The item the customer wanted is no longer available. We notify them
     * immediately so they can look for alternatives. No payment was attempted
     * and no order record was created.
     */
    when StockUnavailable do sendStockUnavailableNotification {
        service NotificationsConsumer.NotificationsConsumerService
        @outcome(sent)
        emits StockUnavailableNotificationSent
        @failure @outcome(failed)
        emits NotificationDeliveryFailed
    }

    /**
     * Fulfillment could not be completed after we had already authorized
     * payment. We void the authorization rather than capturing and then
     * refunding — a void is cleaner, faster, and never appears as a charge
     * on the customer's statement.
     * OrderConfirmationRejected voids an authorization that arrived after the
     * order was cancelled or its stock released. No-op when there is nothing to void.
     * A refused void (PaymentVoidFailed) is left to ops; the order is cancelled anyway.
     */
    @compensates(authorizePayment)
    when FulfillmentFailed, PaymentCaptureFailed, OrderConfirmationRejected do voidPayment {
        service PaymentsProcessing.PaymentsProcessingService
        @outcome(voided)
        emits PaymentVoided
        @failure @outcome("void-failed")
        emits PaymentVoidFailed
    }

    /**
     * All payment failure paths converge here. Whether payment was declined,
     * retries were exhausted, or the authorization was voided (or the void was
     * refused) — the outcome is the same: stock goes back to the pool.
     * The type of the event that triggered this step sets the release reason.
     * No-op, no event, when the stock is already RELEASED (a late authorization
     * voided after the timer released it): the order is cancelled only once.
     */
    @compensates(reserveStock)
    when PaymentDeclined, PaymentRetryExhausted, PaymentVoided, PaymentVoidFailed do releaseStock {
        service CatalogInventory.InventoryService
        emits StockReleased
    }

    /**
     * Releases the RESERVED lines (RESERVATION_EXPIRED) only on NoPaymentResult.
     * PaymentStartedResult is not handled: the step ends and payment owns the end.
     * No-op, no event, when no line is RESERVED (late fire).
     */
    @compensates(reserveStock)
    timer after OrderCreated "10 minutes" do expireReservation {
        service CatalogInventory.InventoryService
        call getPaymentStatus
        @outcome(expired)
        on NoPaymentResult emits StockReleased
    }

    do getPaymentStatus {
        service PaymentsProcessing.PaymentsProcessingService
        response NoPaymentResult
        response PaymentStartedResult
    }

    /**
     * Once stock is released, the order has no inventory backing it and must
     * be cancelled. OrdersCheckout is the single owner of this transition —
     * no other part of the system should emit OrderCancelled directly.
     * No-op, no event, when the order is already CANCELLED.
     */
    @compensates(startOrderCheckout)
    when StockReleased do cancelOrder {
        service OrdersCheckout.OrdersCheckoutService
        emits OrderCancelled
    }

    /**
     * A cancelled order may already have a fulfillment (capture failed, void refused).
     * We stop the warehouse. No-op when there is no Fulfillment, or it is FAILED or
     * CANCELLED. FulfillmentCancelled is published for the warehouse.
     */
    @compensates(scheduleFulfillment)
    when OrderCancelled do cancelFulfillment {
        service FulfillmentShipping.FulfillmentShippingService
        emits FulfillmentCancelled
    }

    /**
     * The customer is informed that their order has been cancelled and why.
     * At this point the reservation is gone and the order is closed. No payment
     * was captured; when the void was refused (PAYMENT_VOID_FAILED) the hold may
     * still show until ops release it, and the message must say so.
     */
    when OrderCancelled do sendOrderCancelledNotification {
        service NotificationsConsumer.NotificationsConsumerService
        @outcome(sent)
        emits OrderCancelledNotificationSent
        @failure @outcome(failed)
        emits NotificationDeliveryFailed
    }

    /**
     * notificationFailed hides the business outcome: NotificationDeliveryFailed.type
     * says which one (ORDER_CONFIRMATION, STOCK_UNAVAILABLE, ORDER_CANCELLED).
     */
    end {
        completed: OrderConfirmationSent { Order: CONFIRMED, Payment: CAPTURED }
        stockGone: StockUnavailableNotificationSent { Order: none, Payment: none }
        orderCancelled: OrderCancelledNotificationSent { Order: CANCELLED, Payment: [none, DECLINED, FAILED, RETRY_EXHAUSTED, VOIDED, VOID_FAILED], StockReservation: RELEASED }
        notificationFailed: NotificationDeliveryFailed
    }
}
```

## Grammar

The ANTLR grammar of the parser that the ZenWave tools use: [Zfl.g4](https://www.zenwave360.io/languages/zfl/Zfl.g4), from [dsl-kotlin](https://github.com/ZenWave360/dsl-kotlin/blob/v1.12.0/dsl-kotlin/src/commonMain/antlr/io.zenwave360.language.antlr/Zfl.g4) at `v1.12.0`. Read it for a syntax question that this page does not answer.

## Human page

[ZFL Flow Language](https://www.zenwave360.io/docs/event-driven-design/zenwave-flow-language/) (Markdown: https://www.zenwave360.io/docs/event-driven-design/zenwave-flow-language.md): the source of truth of this page, with the tutorial parts.
