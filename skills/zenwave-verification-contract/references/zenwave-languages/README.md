# The ZenWave languages

Reference for reading and writing ZFL and ZDL. Read what the task needs, not everything. Everything here but this
README is fetched from zenwave360.io (the examples from the Arcadia Editions repositories) with
`scripts/update-references.sh` of zenwave-sdd: don't edit the copies, edit the sources in the site repository.

| File | What it is | Read it when |
|---|---|---|
| [ZFL-for-agents.md](ZFL-for-agents.md) | the ZFL reference for agents, generated from the zenwave360.io docs page: syntax, annotations, `rules` and `@rules`, editor checks, the full place-order flow | writing or reviewing a business flow |
| [ZDL-for-agents.md](ZDL-for-agents.md) | the ZDL reference for agents, generated from the zenwave360.io docs page: syntax, annotations, `rules` and `@invariant`, and the three files below | writing or reviewing a bounded context |
| [modeling-rules.md](modeling-rules.md) | how a flow becomes ZDL models: one model per context, commands, events, direct calls with `@calls`, multi-response results, lifecycles, transport annotations per shape, `apis` entries, a quality checklist | turning flows and decisions into ZDL, in a new project or on top of an existing one |
| [asyncapi-naming-conventions.md](asyncapi-naming-conventions.md) | model ids, plugin ids, channel ids and topic names | writing `config`, events and consumers of a microservice |
| [lint.md](lint.md) | how to run the lint on ZDL and ZFL files, model checker included, and read its report | always, after writing a ZDL or a ZFL |
| [examples/place-order-flow.zfl](examples/place-order-flow.zfl) | Arcadia Editions' place-order flow: starts, policies, calls and responses, outcomes, a retry loop, compensations, a timer, end outcomes | a complete flow to imitate |
| [examples/microservices/](examples/microservices/) | orders-checkout and payments-processing as **microservices**: `@rest` services, events with `@asyncapi(channel, topic)`, consumers with `@asyncapi(api: ..., channel: ...)` | the project's shape is microservices with Kafka and AsyncAPI |
| [examples/modulith/](examples/modulith/) | the same two contexts as **modulith** modules: consumers with `@listener(zdl: ..., event: ...)` or `@listener(event: ...)`, synchronous calls with `@calls` | the project's shape is a modulith with in-process events |
| [grammar/Zfl.g4](grammar/Zfl.g4), [grammar/Zdl.g4](grammar/Zdl.g4) | the ANTLR grammars of dsl-kotlin, the parser the tools use | a syntax question the docs and the examples don't answer |

Use the examples of one shape only: the shape is in the project overlay. Mixing `@asyncapi` consumers and `@listener`
for the same event is a lint warning (`zdl.mixed-event-binding`).

Three things the tools and the examples have not caught up with yet:

- `payments-processing` still has commands with two `@transition`. Do not imitate them: the SDK reads only the last one.
  Follow [modeling-rules.md](modeling-rules.md): one `@transition` per command.
- The lint may say `<STATE> from <STATE> has no outcome` for a pair that `@success` and `@failure` leave out on purpose.
  That one is not an error of the model: say it in the report and leave the annotations as they are. If the pair can
  happen, add its outcome.
- Linting a ZFL needs ZenWave SDK 2.12.0. An older one, given `zflFile`, finds nothing and exits 0. Use
  `.zenwave/bin/lint-zdl.sh`, which fails with an older one, and say in the report that the flow is not validated.

Whatever you write, lint it ([lint.md](lint.md)). The lint is the judge of syntax, not your reading of the grammar.
