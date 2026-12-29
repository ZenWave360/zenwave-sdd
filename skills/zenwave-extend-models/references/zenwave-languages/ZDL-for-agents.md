---
title: "ZDL Domain Language for agents"
description: "ZDL describes one DDD Bounded Context as code: aggregates, entities, services and commands, events, inputs and outputs, and business rules in natural language. ZenWave SDK generates the deterministic backend code from it; the rules and @invariants are the spec an LLM follows for the rest."
url: https://www.zenwave360.io/docs/event-driven-design/zenwave-domain-language/for-agents/
---

# ZenWave Domain Language (ZDL) for agents

> Generated on every build from the [human page](https://www.zenwave360.io/docs/event-driven-design/zenwave-domain-language.md) and its sidecar sources. Do not edit it: edit the sources. Markdown: https://www.zenwave360.io/docs/event-driven-design/zenwave-domain-language/for-agents.md

ZDL describes one DDD Bounded Context as code: aggregates, entities, services and commands, events, inputs and outputs, and business rules in natural language. ZenWave SDK generates the deterministic backend code from it; the rules and @invariants are the spec an LLM follows for the rest.

## Syntax summary

A domain specific language (DSL) for describing one DDD Bounded Context: aggregates, commands, events and business rules. Compact and readable for business experts, developers and agents, and structured enough to generate code from. ZDL works well as an Ubiquitous Language format.

### Learn by example

#### Minimal Complete ZDL Example

This example shows the smallest complete ZDL model: an aggregate, a command acting on it that is exposed as a REST `POST`, and the domain event it emits to an AsyncAPI channel and topic, keyed by a payload field.

```zdl
@aggregate
entity Order {
  id String
  status OrderStatus
}

@rest("/orders")
service OrderService for (Order) {
  @post
  placeOrder(Order) Order withEvents OrderPlaced
}

@asyncapi({ channel: "OrdersPlacedChannel", topic: "orders.placed", key: id })
event OrderPlaced {
  id String
  dateTime Instant
}
```

### File Structure

ZDL files follow a structured format with two main sections:

#### File Types and Extensions

ZenWave supports two file types for different purposes:

- **`.zw` files** - Plugin configuration files that can be executed directly from IntelliJ using the play button in the gutter
- **`.zdl` files** - Domain model files that can include both model-related configuration and domain definitions

#### 1. Prolog Section (Optional)

Contains metadata and configuration used by ZenWave tooling:

- **`global javadoc`** - File-level documentation
- **`config`** - Plugin configuration and generation settings (for `.zw` files) or model-related configuration (for `.zdl` files)
- **`apis`** - API definitions (OpenAPI, AsyncAPI references)

#### 2. Domain Definition Section

Contains the actual domain model declarations:

- **`entities`** - Domain entities and aggregates
- **`enums`** - Enumeration types
- **`aggregates`** - Rich domain aggregates with optional lifecycle state machines
- **`services`** - Business operations and commands, also supporting lifecycle state machines
- **`inputs/outputs`** - Data transfer objects
- **`events`** - Domain events
- **`rules`** - Business rules

#### Structure Rules

- Files can be split into plugin configuration (`.zw`) and model configuration (`.zdl`)
- Prolog elements (`global javadoc`, `config`, `apis`) must appear at the top if present
- Domain elements can be declared in any order and quantity
- All prolog elements are optional

#### Syntax Pattern

```
[<global javadoc>]
[<config>]
[<apis>]

[<entity> | <enum> | <aggregate> | <rules> | <service> | <input> | <output> | <event>]*
```

### Entities and Aggregates

Entities describe your domain model and form the core of your Bounded Context. They can be grouped into aggregates using either the `@aggregate` annotation on the aggregate root (recommended) or by defining rich domain aggregates with command handlers and domain events using `aggregate` objects.

Entity declaration syntax:

```
[<entity javadoc>]
[<entity annotation>*]
entity <entity name> [(<table name>)] {
  [<field javadoc>]
  [<field annotation>*]
  <field name> <field type> [<validation>*] [<field suffix javadoc>] [,]
}
```

ZDL entities are compatible with [JHipster JDL entities](https://www.jhipster.tech/jdl/entities-fields) with additional extensions:

- Annotations with values: single/double-quoted strings, numbers, booleans, and JSON objects
- Nested entities directly on fields
- Field types that can reference other entities or custom types
- Arrays as field types

#### Annotations

Annotations are decorators that add metadata to entities, similar to Java or TypeScript. They are optional and can be applied to entities, enums, fields, relationships, services, commands, and events.

Supported parameter types: keywords, strings (single/double quoted), numbers, booleans, and JSON objects.

```zdl
@aggregate
@extends(BaseEntity)
entity ParkingLot {

}
```

#### Fields

```zdl
entity A {
  /** the name field */
  name String required unique

  age Integer min(16) /** the age field */

  /**
   * the favorite meal field
   */
  favoriteMeal String maxlength(255)

  anotherField String

  stringWithValue String = "initial value" required

  enumTypeWithValue MyEnum = "MyEnum.VALUE1"
}
```

##### Field Types and Validations

**Supported field types:**

- Primitives: `String`, `Integer`, `Long`, `int`, `long`, `BigDecimal`, `Float`, `float`, `Double`, `double`, `Boolean`, `boolean`
- Date/Time: `LocalDate`, `LocalDateTime`, `ZonedDateTime`, `Instant`, `Duration`
- Binary: `byte`, `byte[]`, `Blob`, `AnyBlob`, `ImageBlob`, `TextBlob`
- Other: `UUID`, `Enum`
- Custom: Any other entity, enum, or custom type

**Available validations:**

- `required`, `unique`
- `min(value)`, `max(value)`
- `minlength(value)`, `maxlength(value)`
- `pattern(/expression/)`
- `email`

#### Documentation Comments

ZDL supports standard comment styles:

- `// line comment (ignored)`
- `/* block comment (ignored) */`
- `/** documentation comment (preserved) */`

Fields support inline suffix documentation: `fieldName Type /** inline docs */`

#### Relationships

Relationships are mostly compatible with [JDL Relationships](https://www.jhipster.tech/jdl/relationships) with some differences:

- ZDL does not support `display field` or `with builtInEntity`
- Options are more flexible and can be any valid annotation name/value pair

**Supported relationship types:** `OneToOne`, `OneToMany`, `ManyToOne`, and `ManyToMany`

**Syntax:**

```
relationship (OneToMany | ManyToOne | OneToOne | ManyToMany) {
  [<from relationship javadoc>]
  [<from relationship annotation>*]
  <from entity>[{<relationship field name> [required]}] to
  [<to relationship javadoc>]
  [<to relationship annotation>*] <to entity>[{<relationship field name> [required]}]
}
```

Relationships can be grouped under the same `relationship` keyword or declared separately:

```zdl
relationship ManyToMany {
  EntityA{fieldPointingB} to EntityB{fieldPointingToA}
  EntityC{fieldPointingD required maxlength(10)} to EntityD{fieldPointingToC}
}

relationship OneToOne {
  EntityParent{fieldPointingChild} to @MapsId EntityChild{fieldPointingToParent}
}
```

ZenWave SDK follows DDD rules for aggregates, cascading persistence from aggregate root to dependent entities and generating unit tests to validate these cascades work as expected.

##### Relationships Between Aggregates

From a DDD perspective, aggregates should be self-contained units of consistency. Relationships between aggregates should typically be modeled by reference/id rather than rich object relationships.

However, modeling relationships by id alone loses information about the relationship being modeled. ZenWave SDK supports modeling rich relationships between aggregates while still generating code that uses reference/id for the actual relationship, plus a read-only rich relationship object for accessing the related aggregate.

This option should be explicitly activated by using `addRelationshipsById` when using `BackendApplicationDefaultPlugin`.

```zdl
@aggregate
entity Customer {
  name String required
}

@aggregate
entity CustomerOrder {
    orderDate ZonedDateTime required
    /* customerId Integer */ // modeling by id loses relationship information
}

relationship ManyToOne {
  // This generates both CustomerOrder.[get/set]CustomerId() methods
  // and a read-only CustomerOrder.getCustomer() method
  CustomerOrder{customer} to Customer
}
```

#### Nested Entities

When working with large object graphs, it's often more expressive to nest entities directly on fields rather than defining them separately.

Nested entities are supported for entities, inputs, outputs, and events.

The following two mappings are equivalent:

```zdl
entity Customer {
    name String required
    address Address[] {
        street String required
        city String required
        country String required
    }
}
```

->

```zdl
entity Customer {
    name String required
    address Address[]
}

@embedded
entity Address {
    street String required
    city String required
    country String required
}
```

NOTE: For entities, the generated code depends on the persistence technology used:

- MongoDB generates nested objects, while
- JPA generates embedded entities with all columns in the same table. Nested arrays are not supported in JPA.

#### Copying Fields

`@copy(Type)` gives an entity, input, output or event the fields of another one, so you do not write them twice.

It is part of the language: the ZDL parser copies the fields, so everything that reads a ZDL has them, as if you had written them in the type. That includes all the SDK plugins, the diagrams, the generated documentation, the editor and lint.

```zdl
input ContactData {
    name String required maxlength(100)
    email String required
}

@copy(ContactData)
input RegisterCustomerInput {
    acceptsTerms Boolean required
}

@copy(RegisterCustomerInput)
event CustomerRegistered {
    customerId String required
    email String
}
```

`CustomerRegistered` has these fields, in this order:

| Field                                 | Comes from                                                  |
| ------------------------------------- | ----------------------------------------------------------- |
| `name String required maxlength(100)` | `ContactData`, through `RegisterCustomerInput`              |
| `email String`                        | `CustomerRegistered`: its own field replaces the copied one |
| `acceptsTerms Boolean required`       | `RegisterCustomerInput`                                     |
| `customerId String required`          | `CustomerRegistered`                                        |

- **What is copied.** Each field with its type, validations, annotations and documentation. Copied fields come first, then the own ones.
- **What is not copied.** Relationships, the annotations of the type (`@aggregate`, `@lifecycle`, `@asyncapi`...) and the `id` that entities have without writing it. An event that needs the id of its entity declares it, like `customerId` above.
- **Same name.** A field written in the type replaces the copied one completely, validations included.
- **Chains.** The copied type can have its own `@copy`. The order in which the types are written does not matter.
- **No inheritance.** The types are not related. `@extends(Entity)` is for a class hierarchy, and `@skip` for a type that only exists to be copied: both are read by each plugin, not by the parser, so what they do depends on the plugin.

Tools that read the parsed model find the copied fields in `fields`, each one with `copiedFrom`, the name of the type that declares it.

### Enums

Enums are compatible with [JDL enums](https://www.jhipster.tech/jdl/enums) with some differences:

- Enum keys are not required to be uppercase
- Enum values can only be numbers

```
enum <enum name> {
  <ENUM KEY> [(<enum value>)]
}
```

### Aggregate Objects

Aggregate object combines entities, command handlers and domain events for rich domain aggregates.

They look very similar to `services`, and for simple use cases you can use `services` and an entity annotated `@aggregate` as the aggregate root.

```
[<aggregate javadoc>]
[<aggregate annotation>*]
aggregate <aggregate name> (<aggregate root entity>) {

  [<command javadoc>]
  [<command annotation>*]
  <command name>([<CommandInput>]) [withEvents <DomainEvent>*]
}
```

ZDL Example:

```zdl
aggregate DeliveryAggregate (Delivery) {

    createDelivery(DeliveryInput) withEvents DeliveryStatusUpdated

    onOrderStatusUpdated(OrderStatusUpdated) withEvents DeliveryStatusUpdated

    updateDeliveryStatus(DeliveryStatusInput) withEvents DeliveryStatusUpdated

}
```

#### Lifecycle and Transitions

Aggregates can define a lifecycle to model a state machine:

```zdl
entity Order { }

@lifecycle(field: status, initial: DRAFT)
aggregate OrderAggregate (Order) {
    @transition(from: DRAFT, to: PLACED)
    placeOrder(PlaceOrderInput) withEvents OrderPlaced
    @transition(from: [DRAFT, PLACED, PAID], to: CANCELLED)
    cancelOrder(CancelOrderInput) withEvents OrderCancelled
}
```

**Lifecycle constraints:**

- `@lifecycle` annotation can be placed in the aggregate or in the aggregate root entity
- Single status `field` per aggregate
- States must be defined in an enum
- Commands specify allowed source states (`from`) and target state (`to`)
- Multiple source states are allowed: `from: [DRAFT, PLACED, PAID]`
- Commands automatically validate current state before execution

Write one `@transition` per command, with all its source and target states. When each source state has its own target, pair them with [`@success` and `@failure`](#command-results):

```zdl
@transition(from: [PLACED, SHIPPED], to: [CANCELLED, RETURN_REQUESTED])
@success(from: PLACED, to: CANCELLED, events: OrderCancelled)
@success(from: SHIPPED, to: RETURN_REQUESTED, events: ReturnRequested)
cancelOrder(id) Order withEvents [OrderCancelled | ReturnRequested]
```

Creating and changing are two commands: the creation has `@transition(to: STATE)`, with no `from`; the change has its `from`. Never put two `@transition` on one command.

Each call of a command makes one transition. Do not chain two in one command (`to: REQUESTED`, then `from: REQUESTED`): a step that happens later is another command, with its own caller.

**Important note:** `@transition` annotations can also be placed on service commands, in case you are not using rich domain aggregates.

### Services and Commands

Services and commands are used to describe the operations, beyond CRUD, that can be performed on your domain aggregates.

Services follow this structure:

```
[<service javadoc>]
[<service annotation>*]
service <service name> for (<aggregate>[,<aggregate>]*)] {
  [<command javadoc>]
  [<command annotation>*]
  <command name>([<id>], [<CommandInput>]) [<CommandOutput>] [| <Error>]* [withEvents <DomainEvent>*]
}
```

#### Service Commands

Service commands are transactional units of work that perform operations on aggregate entities.

They represent the functionality of your inner hexagon and should connect to the outside world through APIs, Adapters, and Mappers. Commands can be documented with annotations (like `@rest` or `@asyncapi`) that indicate which adapters will expose them. The SDK interprets these annotations for code generation, but they should not be confused with actual public APIs.

Some SDK plugins can generate draft OpenAPI and AsyncAPI definitions from these annotations, but the final API specifications (OpenAPI, AsyncAPI) should be considered the source of truth.

Service commands resemble Java methods but have important differences. They support only two parameter types:

- **`id`** - Indicates the command operates on a specific aggregate entity instance
- **`CommandInput`** - Points to an `entity` or `input` type containing the command data

**Command Output:**

- Can be any `entity` or `output` type, or omitted entirely
- If an entity type, indicates the entity will be created or updated
- Can be marked optional with `?` if the command may not return output
- Can be a standard field type (`Long`, `Boolean`, `String`, `BigDecimal`...) or a `Blob` (since 2.11.0)
- Can be followed by the errors the command may end with: `Payment | VoidFailed | PaymentNotFound` (since 2.11.0, see [Command Results](#command-results))

**Events:**

- Use `withEvents` to specify domain events published after command execution

```zdl
/**
* Service for Order Attachments.
*/
@rest("/order-attachments")
service AttachmentService for (CustomerOrder) {

  @post
  @fileupload
  uploadFile(id, AttachmentFileInput) CustomerOrder? withEvents [AttachmentFileUploaded|AttachmentFileUploadFailed]

  @get("/{orderId}")
  listAttachmentFiles(id) AttachmentFileOutput[]

  @get("/{orderId}/{attachmentFileId}")
  @filedownload("file")
  downloadAttachmentFile(AttachmentFileId) AttachmentFileOutput
}

entity CustomerOrder {}
input AttachmentFileInput {}
output AttachmentFileOutput {}
```

#### Command Results

Since ZenWave SDK 2.11.0, a command declares what it returns and the errors it can end with, in its return union:

```zdl
output VoidFailed {
    reason String
    retryable Boolean
}

@rest("/payments")
service PaymentService for (Payment) {

    @post(path: "/{paymentId}/void", errors: { VoidFailed: 409, PaymentNotFound: 404 })
    @commitOn(VoidFailed)
    @success(to: VOIDED, returns: Payment, events: PaymentVoided)
    @failure(to: VOID_FAILED, error: VoidFailed, events: PaymentVoidFailed)
    @failure(error: PaymentNotFound)
    @transition(from: [AUTHORIZED, CAPTURE_FAILED], to: [VOIDED, VOID_FAILED])
    voidPayment(id, VoidPaymentInput) Payment | VoidFailed | PaymentNotFound withEvents [PaymentVoided | PaymentVoidFailed]

    @delete("/{paymentId}")
    cancel(id) void | NotCancellable

    @get("/count")
    count() Long

    @get("/{paymentId}/receipt")
    receipt(id) Blob
}
```

- **Errors.** Every name after the first type in the union is an error. An error with an `output` of the same name (`VoidFailed` above) carries that data; any other error (`PaymentNotFound`, `NotCancellable`) carries only a message. A command with no result writes `void` before its errors: `cancel(id) void | NotCancellable`.
- **`@commitOn(Error, ...)`.** The transaction commits when one of these errors is thrown; every other error rolls back.
- **`@success` / `@failure`.** Describe the outcome branches (target state, result, error, events). They are for checks and diagrams only: generators do not read them, so adding or removing outcomes never changes generated files. Use them only when a command has several target states, events or results, to say which go together. With a single target state, event and result, `@transition` and `withEvents` already say it all:

  ```zdl
  @transition(from: PLACED, to: SHIPPED)
  shipOrder(id) Order withEvents OrderShipped
  ```

  Do not add a `@failure` to say that a command does nothing outside its `from` states: `@transition` already means that.
- **Primitive returns.** Commands can return standard field types (`Long`, `Boolean`, `String`, `BigDecimal`...), with no mapper call.
- **Blob returns.** A `Blob` is returned as `byte[]` (`ByteArray` in Kotlin) and served by the REST controller as a binary download.
- **HTTP status.** `errors: { VoidFailed: 409 }` on the HTTP annotation sets the status of each error response; the default is 422. See [REST APIs](https://www.zenwave360.io/docs/zenwave-sdk/exposing-a-rest-api.md#command-errors-and-problem-details).

The backend generators create one `<Error>Exception` class per distinct error, and the REST adapters return each error as Problem Details. See [Backend Application Default](https://www.zenwave360.io/zenwave-sdk/plugins/backend-application-default.md#command-results-errors).

#### Service CRUD Commands

ZDL focuses on expressing the language and structural aspects of the domain, not on specifying behavior or implementation details. Based on this model, ZenWave SDK generates a complete codebase, including production code and tests, that reflects the declared domain structure.

When processing services, the SDK attempts to infer the intended behavior from the information available in the model. For example, an operation annotated with `@delete` and taking an `id` is interpreted as deleting an entity, while a `@post` operation is interpreted as creating one. When no behavior can be inferred from annotations or signatures, the SDK preserves the declared structure without generating a specific implementation.

In addition, when service methods follow common CRUD naming and signature conventions, ZenWave SDK recognizes these patterns and automatically generates the corresponding CRUD implementations for those methods.

Service methods matching a CRUD pattern are treated as special by the SDK and result in generated CRUD logic:

```zdl
service CustomerService for (Customer) {
    createCustomer(CustomerOrCustomerInput) Customer?
    updateCustomer(id, CustomerOrCustomerInput) Customer?
    getCustomer(id) Customer?
    listCustomers() Customer[]
    deleteCustomer(id)
}
```

CRUD commands may emit any domain events.

Command parameter type can be an aggregate entity or an input type. In some cases, and depending on configured settings, ZenWave SDK may generate input dtos even if entity types are used, following hexagonal/clean/onion architecture principles.

#### Inputs

Inputs follow the same structure as entities, but they are not persistent. They belong to the outer ring/hexagon of your application, along with the Mappers. They are used to pass data to service commands.

They can reference other entities and enums but not the other way around. They also support [nested entities](#nested-entities).

```zdl
input AttachmentFileInput {
  name String required
  file Blob required
  mimetype AttachmentFileType required
}
```

#### Outputs

Outputs follow the same structure as entities, but they are not persistent. They belong to the outer ring/hexagon of your application, along with the Mappers. They are the data that service commands return.

They can reference other entities, inputs and enums but not the other way around. They also support [nested entities](#nested-entities).

```zdl
output AttachmentFileOutput {
  customerOrderId Integer required
  name String required
  file Blob required
  mimetype AttachmentFileType required
}
```

### Domain Events

Domain events are used to describe the events that are published by your domain aggregates.

```
[<event javadoc>]
[<event annotation>*]
event <event name> [(<channel name>)] {
  [<field javadoc>]
  [<field annotation>*]
  <field name> <field type> [<validation>*] [<field suffix javadoc>] [,]
}
```

### Configuration Section

SDK plugin options can be configured in the `config` section.

This config options are inherited by all the SDK plugins, but each plugin can also define its own options.

```zdl
config {
  basePackage "com.example.myapp"
  persistence mongodb
}
```

IMPORTANT NOTE: `config` and `apis` sections should be at the top of the file, before any other declaration and after `global javadoc`.

#### SDK Plugins

Plugins configured in the config section can be executed directly from ZenWave Editor (IntelliJ IDEA).

In addition to their own configuration, they will inherit the following options:

- `zdlFile` pointing to the current file,
- `targetFolder` to the project folder (not the file folder)
- and all configuration from `config` section.

 

**ZenWave Scripts (.zw)** - `zenwave-jpa-baseline/zenwave-scripts.zw`, [source](https://github.com/ZenWave360/zenwave-playground/blob/v20260120/zenwave-jpa-baseline/zenwave-scripts.zw)

```zdl
// This is a ZenWave Scripts File (.zw)
//
// This file defines ZenWave SDK plugins and their configurations for SDK execution and code generation.
//
// Usage:
// - Execute plugins using the Play button in IntelliJ IDEA ZenWave Model Editor
// - Or Copy the generated command line hovering the play button on each plugin
// - Or Run commands directly from terminal using the generated command line
//
// Plugin: https://plugins.jetbrains.com/plugin/22858-zenwave-domain-model-editor-for-zdl
//
// There are global properties that apply to all plugins, and plugin specific properties.
// Configuration Precedence (highest to lowest):
// 1. Command line arguments always have the highest precedence
// 2. Plugin-specific properties (defined in this file)
// 3. Global properties (defined in this file)
// 4. Properties from referenced .zdl files
//
config {

    // This is a global configuration that applies to all plugins.
    zdlFile "zenwave-model.zdl"

    // these should match the values of openapi-generator-maven-plugin
    // used by the OpenAPIControllersPlugin and SpringWebTestClientPlugin
    openApiApiPackage "{{basePackage}}.adapters.web"
    openApiModelPackage "{{basePackage}}.adapters.web.model"
    openApiModelNameSuffix DTO

    plugins {
        /** Generates an OpenAPI 3.0 specification from the ZDL model. */
        ZDLToOpenAPIPlugin {
            idType integer
            idTypeFormat int64
            targetFile "src/main/resources/public/apis/openapi.yml"
        }
        /** Generates an AsyncAPI 3.0 specification from the ZDL model. */
        ZDLToAsyncAPIPlugin {
            asyncapiVersion v3
            idType integer
            idTypeFormat int64
            targetFile "src/main/resources/public/apis/asyncapi.yml"
            includeCloudEventsHeaders true
            includeKafkaCommonHeaders true
        }
        /** Generates a Backend Application from the ZDL model. (Headless Core) */
        BackendApplicationDefaultPlugin {
            useLombok false
            useJSpecify true
            includeEmitEventsImplementation true
            // --force // overwite all files
        }
        /** Generates Spring MVC controllers from the OpenAPI specification (Web Adapters). */
        OpenAPIControllersPlugin {
            openapiFile "src/main/resources/public/apis/openapi.yml"
        }

        SpringWebTestClientPlugin {
            openapiFile "src/main/resources/public/apis/openapi.yml"
        }

        SpringWebTestClientPlugin {
            openapiFile "src/main/resources/public/apis/openapi.yml"
            groupBy businessFlow
            businessFlowTestName CreateUpdateDeleteCustomerIntegrationTest
            operationIds createCustomer,updateCustomer,deleteCustomer,getCustomer
        }

        OpenAPIKaratePlugin {
            openapiFile "src/main/resources/public/apis/openapi.yml"
        }

        OpenAPIKaratePlugin {
            openapiFile "src/main/resources/public/apis/openapi.yml"
            groupBy businessFlow
            businessFlowTestName CreateUpdateDeleteCustomerKarateTest
            operationIds createCustomer,updateCustomer,deleteCustomer,getCustomer
        }
    }
}
```

### APIs Section

APIs are used to document APIs exposed by your application (provider) or Third Party APIs consumed by you (client).

Use it to document the API `uri` along with any other field/value that you want to include. It also supports javadoc comments.

```
apis {
    <api type>([provider|client]) <api name> {
        uri <api uri>
        (<field> <value>)*
    }
}
```

Example:

```zdl
apis {
    asyncapi(provider) MyEventsApi {
        uri "src/main/resources/asyncapi.yml"
    }
    openapi(provider) MyRestApi {
        uri "src/main/resources/openapi.yml"
    }
    asyncapi(client) ThirdPartyEventsApi {
        uri "https://.../asyncapi.yml"
    }
    openapi(client) ThirdPartyRestApi {
        uri "https://.../openapi.yml"
    }
}
```

### Grammar Source

For code generators, programming agents, and tools that need the exact language syntax, the canonical grammar source is available in the ZenWave DSL repository:

- [ZDL ANTLR grammar](https://github.com/ZenWave360/dsl-kotlin/blob/v1.11.0/dsl-kotlin/src/commonMain/antlr/io.zenwave360.language.antlr/Zdl.g4) (dsl-kotlin v1.11.0)

## Annotations

ZDL accepts any annotation name, and in general it is each SDK plugin that interprets them: `@skip` or `@extends` do what the plugin you run does with them. `@copy` is different: the ZDL parser resolves it, so it works the same everywhere. These are the annotations that ZenWave SDK and these docs use.

| Annotation                                                               | On                               | Meaning                                                                                                                                                                                                                             |
| ------------------------------------------------------------------------ | -------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `@aggregate`                                                             | entity                           | Aggregate root. It gets a repository, and services act on it.                                                                                                                                                                       |
| `@embedded`                                                              | entity                           | No id, no version and no repository: stored inside its owner (JPA embedded, MongoDB nested object).                                                                                                                                 |
| `@vo`                                                                    | entity                           | Value object: no id, no version and no persistence annotations.                                                                                                                                                                     |
| `@auditing`                                                              | entity                           | Adds `createdDate`/`createdBy` and `lastModifiedDate`/`lastModifiedBy`.                                                                                                                                                             |
| `@abstract`                                                              | entity                           | Abstract base of a class hierarchy.                                                                                                                                                                                                 |
| `@extends(Entity)`                                                       | entity                           | Extends another entity (Java class extension). Interpreted by each plugin.                                                                                                                                                          |
| `@copy(Type)`                                                            | entity, input, output, event     | Copies the fields of another type, without inheritance. Resolved by the parser, for every tool. See [Copying Fields](#copying-fields).                                                                                              |
| `@skip`                                                                  | entity, enum                     | Not generated, e.g. a base type used only by `@copy`. Interpreted by each plugin.                                                                                                                                                   |
| `@input`                                                                 | enum                             | Generates the enum in the input package.                                                                                                                                                                                            |
| `@inline`                                                                | input                            | Expands the input fields into the parameters of the generated command method.                                                                                                                                                       |
| `@json`                                                                  | field                            | Field stored as JSON.                                                                                                                                                                                                               |
| `@transient`                                                             | field                            | Not persisted (`@Transient`).                                                                                                                                                                                                       |
| `@lifecycle(field: f, initial: S)`                                       | aggregate, aggregate root entity | State machine over the enum field `f`, starting at `S`. See [Lifecycle and Transitions](#lifecycle-and-transitions).                                                                                                                |
| `@transition(from: S, to: T)`                                            | command                          | Allowed source state(s) and target state. `from` may be a list, and is omitted on the creation command.                                                                                                                             |
| `@rules(ruleA, ruleB)`                                                   | command                          | The [rules](#rules) the command applies.                                                                                                                                                                                            |
| `@commitOn(ErrorA, ErrorB)`                                              | command                          | Errors of the return union that commit the transaction instead of rolling it back. See [Command Results](#command-results).                                                                                                         |
| `@success(...)`, `@failure(...)`                                         | command                          | Outcome branches, only for commands with several target states, events or results. For checks and diagrams only: generators do not read them. See [Command Results](#command-results).                                              |
| `@invariant`                                                             | rule                             | A rule that always holds. See [Rules](#rules).                                                                                                                                                                                      |
| `@rest("/path")`                                                         | service                          | Base path of the REST adapter that exposes the service.                                                                                                                                                                             |
| `@get`, `@post`, `@put`, `@delete` `("/path")`                           | command                          | HTTP method and path of the command in that REST adapter. `errors: { Error: 409 }` sets the HTTP status of each error (default 422).                                                                                                |
| `@paginated`                                                             | command                          | The command returns a page of results.                                                                                                                                                                                              |
| `@async("executorName")`                                                 | command                          | Generates an asynchronous method plus a `...Sync` one.                                                                                                                                                                              |
| `@fileupload`, `@filedownload("field")`                                  | command                          | File upload or download over REST.                                                                                                                                                                                                  |
| `@ui("/path")`, `@ui(onSuccess: ..., onFailure: ...)`, `@widget("kind")` | service, command, field          | Experimental, not part of the language: annotations that the example full-stack template sets read to generate a UI. See [Full-Stack Self-Contained Systems](https://www.zenwave360.io/docs/zenwave-sdk/self-contained-systems.md). |
| `@asyncapi({ channel: "...", topic: "..." })`                            | event                            | Channel and topic the event is published to.                                                                                                                                                                                        |
| `@asyncapi(api: XApi, channel: "...")`                                   | command                          | Microservices: the command consumes an event from that channel of the `asyncapi client` API `XApi`. Omit `api` for an event of the same model.                                                                                      |
| `@listener(zdl: XZdl, event: EventName)`                                 | command                          | Modulith: the command consumes an in-process event of the `zdl client` model `XZdl`. Omit `zdl` for an event of the same model.                                                                                                     |
| `@calls(zdl: XZdl, command: Service.command)`                            | command                          | The command calls a command of another model synchronously and waits for its answer. Omit `zdl` for a command of the same model.                                                                                                    |

`@rest`, `@asyncapi` and the HTTP method annotations document how commands are exposed, and some plugins generate draft OpenAPI and AsyncAPI definitions from them. The API definitions remain the source of truth for the outside world.

## Rules

Rules are the business logic of the Bounded Context, written in natural language. They are the part of the spec that a code generator cannot write: ZenWave SDK generates the structure from the rest of the model (entities, services, commands, events, adapters, tests), and the rules are what an LLM, or a developer, implements on top of it. The last mile.

```
rules [(<aggregate>)] {
  [<rule javadoc>]
  [<rule annotation>*]
  <rule name> <rule text>
}
```

- `rules (Order) { ... }` holds the rules of one aggregate. Write it right after the aggregate root entity. The model also knows these rules by their qualified name, `Order.ruleName`.
- `rules { ... }` holds rules that are not about a single aggregate: they span several aggregates, commands or the whole context.
- A model can have any number of `rules` blocks.
- A rule name may contain `-`.
- The rule text is usually a string: `"..."` on one line or `"""..."""` across several lines. Numbers are valid too, as in `maxItems 10`.
- A rule accepts a javadoc comment and annotations, like any other element. ZDL accepts any annotation on a rule.
- `@invariant` marks a rule that is always true for the aggregate, whatever command runs. A rule without it states what a command checks or does.
- `policies` is a deprecated alias of `rules`, and gives the warning `'policies' is deprecated, use 'rules'.`

A service command names the rules it applies with `@rules(...)`, which takes one or more rule names. A rule name containing `-` is written quoted: `@rules("stock-first")`. A qualified name such as `Order.minimumAmount` can be written unquoted. A name that no `rules` block declares gives the warning `No rule 'nope' is declared.` `@policy(...)` is a deprecated alias of `@rules(...)`.

```zdl
@aggregate
entity Order {
    totalAmount BigDecimal required
    status OrderStatus required
}

rules (Order) {
    /** Recomputed on every change of the items. */
    @invariant orderTotal "totalAmount equals the sum of quantity * unitPrice over all items, in the order's currency"
    @invariant cancelledIsFinal "CANCELLED is terminal: no command takes an Order out of it"
    minimumAmount "An order total must be at least 10 EUR"
}

rules {
    reserveBeforePersist """startOrderCheckout reserves stock before persisting the Order:
        all lines are reserved or none"""
}

service OrdersCheckoutService for (Order) {
    @rules(minimumAmount, reserveBeforePersist)
    startOrderCheckout(StartOrderCheckoutInput) Order withEvents [OrderCreated | StockUnavailable]
}
```

The [Arcadia Editions models](https://github.com/arcadia-editions/arcadia-editions-modulith-api/tree/website-docs/2026-12) have a `rules (Aggregate)` block after each aggregate and a plain `rules` block for the rules across aggregates.

## Modeling rules

### From a flow to ZDL models: the modeling rules

How the elements of a ZFL flow become ZDL: one model per bounded context, commands, events, synchronous calls,
responses, lifecycles, transport annotations and identifiers. They hold for a new project and for a new flow on top of
an existing one. The deployment shape (microservices or modulith) is in the project overlay and changes the transport
annotations: use one shape only, never mix them.

Examples use the Arcadia Editions names and the organization prefix `com.arcadiaeditions`: replace it with the
project's own reverse-domain prefix (`<org>`). The grammar (`grammar/Zdl.g4`) is the source of truth for syntax, the
lint is its judge ([lint.md](https://www.zenwave360.io/languages/zdl/lint.md)), and [asyncapi-naming-conventions.md](https://www.zenwave360.io/languages/zdl/asyncapi-naming-conventions.md) is the
source of truth for ids, channels and topics. The examples in `examples/<shape>/` are for structure and idiom, never
to override the grammar or the naming rules.

#### Output path resolution

Use the first matching rule:

1. If the system has `@zdl("path/to/domain-model.zdl")`, use that exact path relative to the current working directory where the command is being run.
2. Else if `zenwave-architecture.yml` maps the service repository and ZDL spec path, use that.
3. Else default to `{kebab-case-system-name}/domain-model.zdl` relative to the current path where the command is being run.

Treat the current working directory as the root for `@zdl(...)` resolution. For example,
if the agent is invoked from the repository root, `@zdl("customer-api/model.zdl")`
must write to `./customer-api/model.zdl` under that root.

Do not overwrite an existing file blindly. If a target already exists, read it first and preserve valid existing structure unless the user explicitly asked for replacement.

#### API reference URL resolution

When generating entries for an `apis` block, resolve the AsyncAPI contract URL
in this order:

1. Apicurio Registry URL, when a registry base URL, group, artifact, and version
   can be inferred from `zenwave-architecture.yml`, environment-specific docs,
   or user input.
2. HTTP(S) URL, when the service publishes its AsyncAPI contract at a stable
   endpoint or documentation URL.
3. Local file path, only as a last resort when no registry or HTTP URL is known.

Use the newer one-line syntax for each API entry:

```zdl
apis {
    asyncapi client OrdersCheckoutApi "https://registry.example.com/apis/registry/v3/groups/orders.checkout/artifacts/orders-checkout-asyncapi/versions/1.0.0/content"
    asyncapi client PaymentsProcessingApi "https://payments.example.com/asyncapi.yml"
    asyncapi client CatalogInventoryApi "catalog-inventory-api/asyncapi.yml"
}
```

For Apicurio Registry v3, use the artifact content route:

```text
{registryBaseUrl}/apis/registry/v3/groups/{groupId}/artifacts/{artifactId}/versions/{versionExpression}/content
```

Prefer stable architecture identifiers over display names:

- `groupId`: use the producer service id from `zenwave-architecture.yml` when available, for example `orders.checkout.orders-checkout`.
- `artifactId`: use a deterministic AsyncAPI artifact id, preferably `{producer-service-kebab}-asyncapi`.
- `versionExpression`: use the producer service version when available, otherwise `latest`.

Do not invent an Apicurio or HTTP host. If the host cannot be discovered from
the repository context or user input, fall back to the local AsyncAPI artifact
path from `zenwave-architecture.yml`, for example `orders-checkout-api/asyncapi.yml`.

##### ZDL client entries for direct calls

A direct call (see Direct calls below) references the called system's ZDL, not
its AsyncAPI. Add one `zdl client` entry per called system:

```zdl
apis {
    zdl client CatalogInventoryZdl "https://raw.githubusercontent.com/arcadia-editions/catalog-inventory-api/main/domain-model.zdl"
}
```

- Name ZDL clients `{CalledSystemName}Zdl`, for example `CatalogInventoryZdl`.
- Resolve the location with the same order as AsyncAPI contracts, pointing at the
  called system's ZDL file (its `@zdl(...)` path) instead of its `asyncapi.yml`.
- A relative path is resolved against the declaring ZDL file, not the working directory.
- A system that both calls and listens to another system gets both entries:
  `asyncapi client XApi` for events and `zdl client XZdl` for calls.

#### Mapping rules

##### 1. One ZDL per system

Each `system` block becomes one `domain-model.zdl`.

The file should contain:

- `config`
- one aggregate root entity
- one lifecycle enum
- input types as needed
- one primary service for that bounded context
- event definitions for the events the service emits

Layout:

- The `rules (<Entity>)` block of an entity goes right after that entity, never before it. Write `rules`, never
  `policies`: `policies` is a deprecated alias of `rules`.
- A command that applies several rules names them in one annotation, `@rules(one, two, three)`, not in one `@rules` for each.
- Every enum value carries an explicit numeric id, consecutive from 1 in the order of declaration:
  `CONFIRMED(1)`, `CANCELLED(2)`. A value added later takes the next free id; existing ids never change
  or get reused, because they may already be persisted.

##### 2. Aggregate and entity naming

Derive the aggregate root from the bounded context, not mechanically from the service class name.

Examples:

- `OrdersCheckout` -> `Order`
- `CatalogProducts` -> `Product`
- `PaymentsProcessing` -> `Payment`
- `FulfillmentShipping` -> `Shipment`
- `NotificationsConsumer` -> `Notification`

Give the aggregate the fields that were decided with the person (in the grilling, the glossary, the ADRs, the brief)
and the ones the flow itself needs:

- identity
- lifecycle state
- timestamps implied by events
- business values the flow clearly implies

Nothing else: an invented field, rule or state is a decision nobody made. A field the flow needs and nobody has
decided is a question for the person, not a guess.

##### 3. Event-driven commands

Map every policy of this form:

```zfl
when SomeEvent do someCommand {
    service SomeSystem.SomeService
    emits EventA
    emits EventB
}
```

to a ZDL service command on that system.

`for (<Aggregate>)` goes only on the service declared in the ZFL `systems` block and on the ZDL `service`. The
`service System.Service` reference inside a `when` or `do` block never carries it.

Classification:

- If the trigger is an `@actor` start event, model the command as actor-facing and annotate it with REST semantics.
- If the trigger is another service's event, it depends on the deployment shape (see section 7):
  - **microservices** (events cross a broker, described by AsyncAPI):
    - add an `api` to `apis` block using the API reference URL resolution rules, for example `apis { asyncapi client OtherServiceApi "https://registry.example.com/apis/registry/v3/groups/orders.checkout/artifacts/orders-checkout-asyncapi/versions/1.0.0/content" }`.
    - name client APIs as `{ProducerSystemName}Api`, for example `OrdersCheckoutApi`.
    - annotate the service command with `@asyncapi(api: OtherServiceApi, channel: "<event-name>-event-v1")`, using the provider's exact channel id.
    - if the event is consumed from the same service's own AsyncAPI, omit `api` and use `@asyncapi(channel: "<event-name>-event-v1")`.
  - **modulith** (events are in-process between modules):
    - add a `zdl client {ProducerSystemName}Zdl "<relative path to the producer ZDL>"` entry to `apis`.
    - annotate the command with `@listener(zdl: ProducerSystemZdl, event: EventName)`. Add one `@listener` per triggering event.
    - if the event is emitted by the same ZDL, use `@listener(event: EventName)` without `zdl:`.
    - do not add `@asyncapi` bindings for in-process events.
- Check the **data lineage** of every event-triggered command: each required field
  of its input must exist, with the same name, in the triggering event (or be
  resolvable by a lookup inside the consuming context, e.g. by `orderId`). If it
  doesn't, add the field to the event or change the input now. Otherwise the
  generated listener or consumer mapping will pass `null` at runtime.
- If it is a standalone `do someCommand { }` block, it is the target of a direct call: model it as a plain command on the called service, `emits` becomes `withEvents` and `response` becomes the return type. See direct calls below.

The emitted outcomes become:

- `withEvents EventA` for one outcome
- `withEvents [EventA | EventB]` for multiple outcomes

##### 4. Direct calls

Map every synchronous step of this form:

```zfl
when StartOrderCheckout do startOrderCheckout {
    service OrdersCheckout.OrdersCheckoutService
    call reserveStock
    on StockReservedResult emits OrderCreated
    on StockUnavailableResult emits StockUnavailable
}

do reserveStock {
    service CatalogInventory.InventoryService
    response StockReservedResult
    response StockUnavailableResult
}
```

as two separate concerns:

1. The orchestrating command stays on the calling service and declares the call
   with `@calls`.
2. The called operation becomes a plain command on the called service.

Direct calls are declared with `@calls` on the caller, not with `@post` on the
callee and not with `@asyncapi`.

Implications:

- `startOrderCheckout` belongs to `OrdersCheckoutService` and carries
  `@calls(zdl: CatalogInventoryZdl, command: InventoryService.reserveStock)`.
- `reserveStock` belongs to `InventoryService`. It needs no transport annotation
  because it is a direct call target. Keep an existing `@post` only if the command
  is also exposed to actors over REST.
- The `response` values become the return type of the called command. See Responses below.
- The caller's `on <Response> emits <Event>` clauses become the caller's `withEvents`.

Use this pattern:

```zdl
// calling system: orders-checkout-api/domain-model.zdl
apis {
    zdl client CatalogInventoryZdl "https://raw.githubusercontent.com/arcadia-editions/catalog-inventory-api/main/domain-model.zdl"
}

@rest("/orders")
service OrdersCheckoutService for (Order) {
    @post
    @transition(to: CREATED)
    @calls(zdl: CatalogInventoryZdl, command: InventoryService.reserveStock)
    startOrderCheckout(StartOrderCheckoutInput) Order withEvents [OrderCreated | StockUnavailable]
}

// called system: catalog-inventory-api/domain-model.zdl
service InventoryService for (StockReservation) {
    @transition(to: RESERVED)
    reserveStock(ReserveStockInput) ReserveStockResult
}
```

`@calls` rules:

- `zdl:` names a `zdl client` entry in the caller's `apis` block. Add that entry
  if it is missing (see ZDL client entries above).
- `command:` is always qualified as `Service.command`, using the service name
  from the ZFL `service System.Service` line of the called `do` block. A ZDL can
  declare several services, so a bare command name may be ambiguous.
- Omit `zdl:` when the called command lives in the same ZDL, for example
  `@calls(command: InventoryBackofficeService.adjustStock)`.
- Add one `@calls` per ZFL `call` line, in the same order as the flow.
- `@calls` can sit alongside `@post`, `@asyncapi`, and `@transition`. For example,
  an event-triggered command that also makes a direct call gets both
  `@asyncapi(...)` and `@calls(...)`.
- Do not encode the `on <Response> emits <Event>` mapping in `@calls`. The
  caller's `withEvents` and the callee's return type already carry it.

##### 5. Responses and events

Treat `response` names in a direct call definition as the called command's
synchronous results, not as published events.

- Model each `response` as an `output` type in the called system's ZDL, keeping
  the flow's name.
- **One response:** that `output` is the command's return type.
- **Several responses:** a ZDL method has a single return type and no union, so
  wrap them in a `<Command>Result` output (PascalCase command name + `Result`):

  - an `<Command>Outcome` enum with one value per response, in flow order. Derive
    each value from the response name without the `Result` suffix, as
    UPPER\_SNAKE\_CASE, and shorten it to the state it names (e.g.
    `StockReservedResult` -> `RESERVED`, `StockUnavailableResult` -> `UNAVAILABLE`);
  - an `outcome <Command>Outcome required` field;
  - one optional (nullable) field per response, typed with that response's `output`,
    named after the outcome in lowerCamelCase (`reserved`, `unavailable`);
  - a javadoc stating that exactly one of those fields is set, according to `outcome`.

  The command returns the wrapper. The caller branches on `outcome` (Kotlin:
  `when (result.outcome)`), and its `on <Response> emits <Event>` clauses map one
  outcome to one event in its `withEvents [A | B]`.
- Do not add `@asyncapi` to responses and do not list them in `withEvents`.
- If the called `do` block also declares `emits`, those become the called
  command's `withEvents` and are published events as usual.

```zdl
service InventoryService for (StockReservation) {
    @transition(to: RESERVED)
    reserveStock(ReserveStockInput) ReserveStockResult
}

enum ReserveStockOutcome {
    RESERVED(1)
    UNAVAILABLE(2)
}

/**
 * Wrapper for the two ZFL responses of reserveStock (ZDL has no union return type).
 * Exactly one of `reserved` / `unavailable` is set, according to `outcome`.
 */
output ReserveStockResult {
    outcome ReserveStockOutcome required
    reserved StockReservedResult
    unavailable StockUnavailableResult
}

output StockReservedResult {
    reservationId String
    orderId String
}

output StockUnavailableResult {
    orderId String
    availableQuantity Integer
}
```

##### 6. Lifecycle and transitions

Read the flow as a state machine.

For each service:

- identify the first command that creates or takes ownership of the aggregate
- infer the initial lifecycle state
- infer subsequent states from the happy path and compensations
- annotate state-changing methods with `@transition`

Guidance:

- Use `@transition(to: STATE)` for the creation step.
- Use `@transition(from: STATE_A, to: STATE_B)` for normal progression.
- Use `@transition(from: [STATE_A, STATE_B], to: STATE_C)` when multiple source states are valid.
- Write one `@transition` per command, with all its source and target states:
  `@transition(from: AUTHORIZED, to: [CAPTURED, CAPTURE_FAILED])`. When each source state has its own target, pair them
  with `@success(from: S, to: T)` and `@failure(from: S, to: T)`.
- Never put two `@transition` on one command. Creating and changing are two commands, each with its own name and rules:
  the creation has `@transition(to: STATE)`, with no `from`; the change has its `from`.
- Never chain two `@transition` in one command (`to: REQUESTED`, then `from: REQUESTED`): each call of a command makes
  one transition. If a second step happens later, it is another command, with its own caller.
- Add `@success` and `@failure` only when a command has several target states, events or results that need pairing. With
  a single target state, event and result they are noise: `@transition` and `withEvents` are enough. Never add a
  `@failure` just to say the command does nothing outside its `from` states.

Do not force every event into a state transition. Query methods and pure notification handlers may have no transition.

##### 7. Transport annotations

Use transport annotations by interaction type:

- actor-facing command -> `@rest` on the service and `@post` on the method
- command that makes a direct call -> `@calls(zdl: CalledSystemZdl, command: Service.command)` on the calling method
- direct call target -> no transport annotation on the called method
- event-triggered command: depends on the deployment shape:

| Shape         | Event from another system                                                             | Event from the same ZDL       | `apis` entry                   | Generated consumer                                                      |
| ------------- | ------------------------------------------------------------------------------------- | ----------------------------- | ------------------------------ | ----------------------------------------------------------------------- |
| microservices | `@asyncapi(api: OtherServiceApi, channel: "<message-name>-<message-type>-<version>")` | `@asyncapi(channel: "...")`   | `asyncapi client XApi "<url>"` | AsyncAPI consumer adapter (`*ConsumerService`) over Spring Cloud Stream |
| modulith      | `@listener(zdl: OtherSystemZdl, event: EventName)`                                    | `@listener(event: EventName)` | `zdl client XZdl "<path>"`     | in-process `@ApplicationModuleListener` class                           |

Never mix the two styles for the same event in one model. In a modulith, events
may still be externalized to a broker (outbox + Spring Cloud Stream). That's
publisher configuration, not a reason to use `@asyncapi` on consumers.

Omit `@rest` on a service with no actor-facing commands.

##### 8. Naming conventions

Read and apply `asyncapi-naming-conventions.md` before generating a ZDL file.
In summary:

- model id: `urn:<org>:<domain>:<subdomain>`
- provider plugin id: `urn:<org>:<domain>:<subdomain>:asyncapi`
- client plugin id: `urn:<org>:<domain>:<subdomain>:asyncapi:client`
- base package: `<org>.<domain>.<subdomain>`

`<org>` is the organization's reverse-domain prefix from the project overlay (the
examples in this skill use `com.arcadiaeditions`).

- channel id: `<message-name>-<message-type>-<version>`
- topic: `<domain>-<subdomain>.<message-name>.<message-type>.<content-type>.<version>`
- AsyncAPI client name: `{ProducerSystemName}Api`, for example `OrdersCheckoutApi`
- ZDL client name: `{CalledSystemName}Zdl`, for example `CatalogInventoryZdl`

Use existing repository context to resolve the domain, subdomain, content type,
and version, but do not let an older example override these formats.

#### Quality checklist

Before writing each file, verify:

- Every command owned by the service appears as a service method.
- Every emitted event owned by the service appears as an event block.
- Every ZFL `call` line has a matching `@calls` on the calling command, with a qualified `Service.command`.
- A called command with several `response` values returns a `<Command>Result` wrapper with an `<Command>Outcome` enum and one optional field per response; with one response, it returns that `output` directly.
- Every `@calls(zdl: X, ...)` has a matching `zdl client X` entry in `apis`.
- Every `@calls` target exists as a command on the named service in the called system's ZDL.
- Direct call targets have no `@post` unless they are also actor-facing.
- Event-triggered commands use the style of the deployment shape (`@asyncapi` for microservices, `@listener` for a modulith), never both, and are not mislabeled as direct calls.
- Every event-triggered command's required input fields exist in the triggering event (data lineage), or are resolvable by a lookup in the consuming context.
- State-changing methods have `@transition` annotations.
- Lifecycle enum values cover every state referenced by `@lifecycle` and `@transition`.
- Every enum value has a numeric id (`CONFIRMED(1)`), consecutive within its enum, none changed or reused.
- Each `rules (<Entity>)` block sits right after its entity, and no model uses the deprecated `policies` keyword.
- `withEvents` matches the outcomes declared in the flow.
- The model id and any AsyncAPI plugin ids follow `asyncapi-naming-conventions.md`.
- Locally owned channels and topics follow `asyncapi-naming-conventions.md`.
- Consumed channel ids exactly match the provider's channel ids.
- Output paths honor `@zdl(...)` when present.
- Existing files were preserved or updated intentionally, not overwritten by accident.

#### Writing style

- Stay close to the grammar and example.
- Prefer simple, valid models over speculative completeness.
- Keep one aggregate root per file unless the user explicitly asked for a richer model.
- Use ASCII only.
- Keep comments sparse and only where structure would otherwise be unclear.

### ZDL AsyncAPI Identity and Channel Naming

> Examples use the organization prefix `com.arcadiaeditions`. Replace it with your
> own reverse-domain prefix (`<org>`, from the project overlay) everywhere it
> appears: model ids, plugin ids and packages. These AsyncAPI rules apply to
> microservices. In a modulith, consumers use `@listener` (see modeling-rules.md, section 7),
> and these rules only apply to events you externalize to a broker.

Use these rules when authoring the AsyncAPI-related parts of a `domain-model.zdl`.
They define only the identifiers, channel ids, and topic names that belong in ZDL.

#### Service identity

Derive `<domain>` and `<subdomain>` from the system's architecture identity. Use
lowercase kebab-case for both values.

The ZDL model id identifies the service model:

```zdl
config {
    id "urn:com.arcadiaeditions:<domain>:<subdomain>"
}
```

The AsyncAPI provider plugin id adds `:asyncapi`:

```zdl
ZDLToAsyncAPIPlugin {
    id "urn:com.arcadiaeditions:<domain>:<subdomain>:asyncapi"
}
```

When the ZDL has an AsyncAPI client plugin, its id adds `:asyncapi:client`:

```zdl
ZDLToAsyncAPIClientPlugin {
    id "urn:com.arcadiaeditions:<domain>:<subdomain>:asyncapi:client"
}
```

Keep the same domain and subdomain in all three ids. Do not add a separate service
name segment, environment, message name, or version to these URNs.

Example:

```zdl
config {
    id "urn:com.arcadiaeditions:orders:checkout"

    plugins {
        ZDLToAsyncAPIPlugin {
            id "urn:com.arcadiaeditions:orders:checkout:asyncapi"
            schemaFormat avro
        }
        ZDLToAsyncAPIClientPlugin {
            id "urn:com.arcadiaeditions:orders:checkout:asyncapi:client"
        }
    }
}
```

#### Service name used by topics

Build the service name by joining the domain and subdomain with a hyphen:

```text
<domain>-<subdomain>
```

For `urn:com.arcadiaeditions:orders:checkout`, the service name is
`orders-checkout`.

#### Message names

Convert the ZDL message type name from PascalCase to kebab-case without changing
its meaning:

| ZDL type                    | Message name                  |
| --------------------------- | ----------------------------- |
| `OrderCreated`              | `order-created`               |
| `AuthorizePayment`          | `authorize-payment`           |
| `StockReservationConfirmed` | `stock-reservation-confirmed` |

Events should describe facts that have already happened. Commands should describe
actions.

#### Channel ids

Use this channel id for both locally declared provider messages and references to
messages from another API:

```text
<message-name>-<message-type>-<version>
```

- `<message-name>` is kebab-case.
- `<message-type>` is `event`, `command`, `response`, `callback`, or `cdc`.
- `<version>` is `v<N>`, such as `v1`.

Examples:

```text
order-created-event-v1
authorize-payment-command-v1
payment-authorized-response-v1
```

Do not use a PascalCase name such as `OrderCreatedChannel`. Do not include the
service name or content type in the channel id.

#### Topic names

For a message owned by the current service, use:

```text
<service>.<message-name>.<message-type>.<content-type>.<version>
```

- `<service>` is `<domain>-<subdomain>` in kebab-case.
- `<message-name>`, `<message-type>`, and `<version>` match the channel id.
- `<content-type>` matches the generated payload format, normally `avro` or
  `json`. When `schemaFormat avro` is configured, use `avro`.

Examples:

```text
orders-checkout.order-created.event.avro.v1
payments-processing.authorize-payment.command.avro.v1
payments-processing.payment-authorized.response.json.v1
```

Do not include an environment such as `int`, `pre`, `uat`, or `pro` in the topic.

#### ZDL annotations

For a locally declared event, put both the channel id and topic on the event:

```zdl
@asyncapi({
    channel: "order-created-event-v1",
    topic: "orders-checkout.order-created.event.avro.v1"
})
event OrderCreated {
    id Long
    version Integer
}
```

For a service method triggered by a channel from another API, reference the exact
channel id declared by the provider and do not invent a local topic:

```zdl
@asyncapi(api: OrdersCheckoutApi, channel: "order-created-event-v1")
processOrderCreated(OrderCreatedInput) Payment withEvents PaymentAuthorized
```

For a channel owned by the same API, omit `api` but keep the same channel id:

```zdl
@asyncapi(channel: "payment-failed-event-v1")
retryPayment(PaymentFailedInput) Payment withEvents PaymentRetried
```

Client references reuse the provider's channel id exactly. The provider owns the
topic name; a consuming ZDL must not rename or redefine it.

#### Consistency checks

Before writing a ZDL file, verify:

- The model id and any provider or client plugin ids use the same domain and
  subdomain.
- Each channel id is `<message-name>-<message-type>-<version>`.
- Each locally owned topic is
  `<domain>-<subdomain>.<message-name>.<message-type>.<content-type>.<version>`.
- The message name, type, and version agree between the channel id and topic.
- Consumed channels exactly match their provider channel ids.
- No topic contains an environment segment.

## Lint rules

The ZenWave editor checks ZDL as you type. From the command line, for terminals, agents and CI, the `Lint` plugin of ZenWave SDK (2.8.0 or newer) checks one ZDL file per run, and one ZFL file per run since 2.12.0:

```shell
jbang zw -p Lint zdlFile=<file.zdl> [format=text|json|sarif] [output=<file>] [strict=true] [root=<dir>] [linters=<Linter,...>]
```

| Option    | Meaning                                                                                                                                                               |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `zdlFile` | The ZDL file to check.                                                                                                                                                |
| `zflFile` | The ZFL file to check, instead of a ZDL file (2.12.0 or newer).                                                                                                       |
| `format`  | `text` (default), `json` or `sarif`. Text lines read `file:line:column: severity ruleId message`.                                                                     |
| `output`  | Write the report to this file, UTF-8, instead of stdout.                                                                                                              |
| `strict`  | `true` fails on warnings too, not only on errors.                                                                                                                     |
| `root`    | Base directory of the file paths in the report. Defaults to the working directory.                                                                                    |
| `linters` | The checks to run, in order. It replaces the default set: `ZdlProblems,ZdlReferences,ZdlCalls,ZdlListener` for ZDL, `ZflProblems,ZflSystems,ZflModelChecker` for ZFL. |

Exit codes: `0` no findings that fail, `1` errors (or warnings with `strict=true`), `2` the tool failed. Run `jbang zw -p Lint -h` for every option.

For what it checks in a ZFL file, see the [ZFL page](https://www.zenwave360.io/docs/event-driven-design/zenwave-flow-language.md#editor-checks).

### Linting ZDL

The judge of what you write. Run it on every ZDL you create or change, and read its answer before anything else:

```bash
jbang zw -p Lint zdlFile=<file.zdl> format=json strict=true
```

It is the `Lint` plugin of ZenWave SDK (2.8.0 or newer), one ZDL file per run. Run it from the directory of the project,
with the real path of the file, because `zdl client` references resolve relative to the ZDL file. In a zenwave-sdd
project, `bash .zenwave/bin/lint-zdl.sh --strict <file.zdl|dir>...` runs it for each file and writes the reports to
`target/zdl-lint/<name>.json`.

Read the result like this:

- **Exit code.** `0` clean. `1` findings (errors, or warnings with `--strict`). `2` the tool failed (bad path, linter
  crash): it means "lint broke", not "the model is wrong"; read `<name>.stderr.log` (kept whenever the exit code is
  not 0) and fix the invocation.
- **The report.** One JSON document, even when clean (`diagnostics: []`). Each diagnostic has `file`, `line`,
  `column` (1-based), `severity`, `ruleId`, `message` and `modelPath`. `modelPath` (for example
  `entities.Customer.fields.name.type` or `services.X.methods.y.withEvents.0`) says which element to fix. Fix the
  first error first: `zdl.reference-unresolved` on a `zdl client` is usually a cascade of parse problems in the
  _referenced_ file, so lint and fix that one first.
- **stderr.** Debug logs and the parser's own `ZDL ERROR` lines. Ignore it when the exit code is 0 or 1; read it when
  it is 2.
- **`--strict`** also fails on the warnings `zdl.data-lineage` and `zdl.mixed-event-binding`, which are worth
  resolving in any model that agents will implement.
- **Custom linters.** `linters=` _replaces_ the default set (`ZdlProblems,ZdlReferences,ZdlCalls,ZdlListener`), so a
  custom list must name the built-ins it wants to keep. Add the jar with `ZW_DEPS`.

Rule ids: `zdl.syntax`, `zdl.parser`, `zdl.transition-state`, `zdl.lifecycle-initial`, `zdl.lifecycle`,
`zdl.unknown-type|event|input|output|aggregate`, `zdl.semantic`, `zdl.reference-unresolved`, `zdl.calls-command`,
`zdl.listener-event`, `zdl.mixed-event-binding`, `zdl.data-lineage`.

#### ZFL files

```bash
jbang zw -p Lint zflFile=<file.zfl> format=json
```

The same plugin (ZenWave SDK 2.12.0 or newer), report and exit codes, one ZFL file per run. `lint-zdl.sh` takes `.zfl`
files too, and writes `target/zdl-lint/<name>.zfl.json`. The ZDL of each system is read from its `@zdl(...)`, relative to
the ZFL file: lint and fix the ZDLs first.

- **Errors** (`zfl.syntax`, `zfl.parser`, `zfl.semantic`, `zfl.zdl-not-found`, `zfl.zdl-invalid`): fix them. Only the
  first syntax error is reported, and nothing else is checked until it is fixed.
- **Warnings of the flow against its ZDLs** (`zfl.semantic`, `zfl.lint`, `zfl.walk`, `zfl.zdl.*`): fix them, or say why
  not. `zfl.zdl.*` is what the flow uses and the ZDL of the system lacks: a service (`service-missing`), a command
  (`command-missing`), an event (`event-missing`), an emitted event that is not in the `withEvents` of its method
  (`event-not-declared`), or a `@transition` on a command that runs on an entity with a lifecycle (`no-transition`).
- **Warnings of the model checker** (`zfl.explore.E1` to `E8`): it explores every order in which events and timers can
  happen. Each finding has `trace`, the steps that lead to it, and most have `mermaid`, the same steps as a sequence
  diagram. They are questions about the design, not errors to silence: read the trace, and let the person decide. Never
  change a model only to make one go away.

| Rule                     | What it found                                                                                    |
| ------------------------ | ------------------------------------------------------------------------------------------------ |
| `zfl.explore.E1`         | the flow stops and no `end` was reached                                                          |
| `zfl.explore.E2`         | more than one `end` outcome is reached                                                           |
| `zfl.explore.E3`         | an `end` is reached while an aggregate is not in the state it expects                            |
| `zfl.explore.E4`         | a cycle that never finishes                                                                      |
| `zfl.explore.E5`         | a command runs while its aggregate is in a state that no `from` covers                           |
| `zfl.explore.E6`         | never reached: a state, a `@transition`, an `end`, a `do` block, a timer, an `on`                |
| `zfl.explore.E7`         | a response the called command does not declare, or an event nobody consumes that is not an `end` |
| `zfl.explore.E8`         | an event triggers a transition of an aggregate that does not exist yet                           |
| `zfl.explore.incomplete` | a note: the flow was not fully explored, and why                                                 |

E6 is often not a problem: a flow only uses part of a lifecycle, and the states that other flows reach show up here. One
that no flow of the project reaches is worth a question.

## Experimental: full-stack and self-contained systems

> Not part of the language. `@ui` and `@widget` are annotations that the example template sets read, to show how a generator can build full-stack DDD as Code from the current ZDL. They are not the canonical way to define UIs: use them only when the project generates its UI with those template sets, or with a fork of them.

From [Full-Stack Self-Contained Systems](https://www.zenwave360.io/docs/zenwave-sdk/self-contained-systems.md):

### Documenting a UI in ZDL

The UI syntax is `@ui` on a service, with its base path, `@ui(onSuccess, onFailure)` on a command, to say where it goes next, and an optional `@widget` on a field. The rest comes from what the model already says:

```zdl
enum Plan { BASIC, PRO, TEAM }
enum SubscriptionStatus { ACTIVE, PAUSED, CANCELLED }

@aggregate
@lifecycle(field: status, initial: ACTIVE)
entity Subscription {
    customerEmail String required maxlength(254)
    plan Plan required
    startDate LocalDate required
    resumeOn LocalDate
    status SubscriptionStatus required
}

input SubscribeInput {
    customerEmail String required maxlength(254)
    plan Plan required
    startDate LocalDate required
}

input PauseInput {
    resumeOn LocalDate required
}

input CancelInput {
    @widget("textarea") reason String required maxlength(500)
}

@ui("/subscriptions")
service SubscriptionService for (Subscription) {
    @transition(to: ACTIVE)
    createSubscription(SubscribeInput) Subscription

    @transition(from: ACTIVE, to: PAUSED)
    pauseSubscription(id, PauseInput) Subscription

    @transition(from: PAUSED, to: ACTIVE)
    resumeSubscription(id) Subscription

    @transition(from: [ACTIVE, PAUSED], to: CANCELLED)
    cancelSubscription(id, CancelInput) Subscription

    getSubscription(id) Subscription?

    @paginated
    listSubscriptions() Subscription[]
}
```

The full model is in the examples repository: [models/subscriptions](https://github.com/ZenWave360/zenwave-sdk-template-examples/blob/main/models/subscriptions/zenwave-model.zdl).

From this model a UI generator can produce:

- **A list page** at `/subscriptions`, paged, from `listSubscriptions`.
- **A detail page** at `/subscriptions/{id}`, from `getSubscription`, showing the current status.
- **A create form**, from `SubscribeInput`: an email field, a select for `plan` (an enum) and a date picker for `startDate`, all required, with their error messages.
- **Pause**: a button that opens a form asking for `resumeOn`.
- **Resume**: a button with a confirmation, since the method has no input.
- **Cancel**: a button that opens a form with a textarea for the `reason`.
- **Actions by state**, from `@lifecycle` and `@transition`: an active subscription shows Pause and Cancel, a paused one shows Resume and Cancel, a cancelled one shows no actions.
- **The controllers** behind all of it: one endpoint per form post, bound to the service method and its input.

The general rules:

| In the ZDL                                                               | In the UI                                                                |
| ------------------------------------------------------------------------ | ------------------------------------------------------------------------ |
| `@ui("/path")` on a service                                              | the service has a UI, under that path                                    |
| aggregate the service is `for`                                           | list page and detail page                                                |
| method with an input (`createX(XInput)`, `updateX(id, XInput)`)          | form (see [the create rule](#the-create-rule))                           |
| method with `id` and another input (`pauseSubscription(id, PauseInput)`) | action on the detail page: a button, plus a form if the input has fields |
| method with `id` and no input                                            | action button with a confirmation                                        |
| `@lifecycle(field: status, initial: ...)` on the aggregate               | the status shown on list and detail pages                                |
| `@transition(from: ..., to: ...)`                                        | the action shows only when the entity is in one of the `from` states     |
| `@paginated`, list or `Page` return types                                | pager                                                                    |
| field type, enum                                                         | kind of control: text, number, date, checkbox, select                    |
| `@widget("textarea")`                                                    | overrides the kind of control                                            |
| validations: `required`, `min`/`max`, `minlength`/`maxlength`, `pattern` | constraint attributes and error messages                                 |
| array of value objects                                                   | repeatable rows, bounded by its validations                              |
| `@naturalId`                                                             | key in the URL instead of the technical id                               |

Without `@get`, `@post`, `@put` or `@delete`, a method without input that returns something is a query (GET); any other method, or one with `@transition`, is a command (POST). After a command, the UI redirects to the form page of the entity it returns, or to the list if it returns nothing. A command can choose another page with [`@ui(onSuccess, onFailure)`](#where-a-command-goes-next).

The server stays the authority: the UI hides the actions the current state does not allow, and the service still rejects them.

#### The create rule

The UI treats a method as a create when it meets all three conditions:

- it has no `id`;
- it takes one parameter, either the entity itself or an input;
- it returns the aggregate, not a list.

For such a method the UI generates:

- the page `GET <ui>/new`, with its form;
- the submit `POST <ui>`;
- after success, a redirect to the detail page of what was just created.

If the parameter is the entity, the form is the same as the edit form. If it is an input, it has its own form.

**Name it `create<Entity>`.** The UI recognizes a create by its shape, whatever its name. But the service that the SDK generates implements the save only when the name is exactly `create<Entity>`, for example `createSubscription`. With any other name, such as `subscribe`, the method body is left with a TODO and the create returns the entity without an id. So the convention is:

- the method is called `create<Entity>`;
- the domain language stays in the input type (`SubscribeInput`) and in `@transition(to: ACTIVE)`. Creating an aggregate is its factory, not CRUD.

```zdl
@transition(to: ACTIVE)
createSubscription(SubscribeInput) Subscription
```

**UI texts.** If the name starts with `create`, the button says `New <entity>` and the success message `<Entity> created`. With another name, the UI uses the method name in natural language, for example "Subscribe: done".

#### Where a command goes next

`@ui(onSuccess, onFailure)` on a command decides the page it goes to after running: a create, an edit, an action or a delete. Without the annotation, the default holds: redirect to the detail page if the command returns the aggregate, and to the list if not.

```zdl
@ui(onSuccess: "paymentDetails", onFailure: { VoidFailed: "paymentDetails", PaymentNotFound: "redirect:paymentsList" })
voidPayment(id, VoidPaymentInput) Payment | VoidFailed | PaymentNotFound
```

**Page names.** They follow a convention and are not declared anywhere:

- `<instancePlural>List` is the list, for example `paymentsList`. It requires the service to have a list method.
- `<instance>Details` is the detail of an id, which is the form page, for example `paymentDetails`. It requires a get method.

**Redirect or forward.**

- `"redirect:<page>"` redirects to that page. The message is shown as `message` if the command succeeded, and as `error` if it failed.
- `"<page>"` without a prefix forwards: the page is rendered in the same request, with the message included.

**onFailure.**

- Each key is an error of the method's result type, for example `VoidFailed` in `Payment | VoidFailed`.
- Each error has its own `catch` in the controller, before the generic one. Errors that are not listed follow the default: an error message and back to the detail page.
- Using `<instance>Details` in a failure requires the method to have an `id`.

**Validation.** Generation fails with a clear message when:

- a page is unknown;
- an error is not one of the method's;
- a page does not exist in that service, such as the list when there is no list method.

### The stable parts

Each part derives from a name in the model, so it survives translations, copy changes and a full redesign of the page.

- **Controllers.** One endpoint per form post and per list, bound to the service method. The method's input is the form object, and its validations run on the server.
- **Controls.** Every form, control, error and action gets an id built from the model: `subscription-service.create-subscription` for the form, `create-subscription.customer-email` for a control, `create-subscription.customer-email.error` for its error. Tests, Figma handoffs and translations use these ids. The input `name` follows your framework's binding rules (`customerEmail`, or `items[0].quantity` for a row, in Spring), so the post maps to the input type without glue code.
- **i18n files.** The same ids are the message keys. Generate one bundle with every key and a default text from the field name ("Customer email"), and keep the translations your team writes in a second bundle that the generator never touches. A renamed field then shows up as a missing translation, not as a broken page.

The id grammar and the i18n bundles are described in [UI conventions](https://github.com/ZenWave360/zenwave-sdk-template-examples/blob/main/UI-CONVENTIONS.md), a proposal for any stack. The example template sets below implement the controllers, lists, forms, actions and transitions by state; the ids and the i18n bundles are not implemented in them yet.

Example models: [zenwave-sdk-template-examples/models](https://github.com/ZenWave360/zenwave-sdk-template-examples/tree/main/models): `subscriptions` (lifecycle and transitions), `ui-controls` (every kind of control, `@widget`), `payments-command-outcomes` (`@ui(onSuccess, onFailure)`).

## Full example

`orders-checkout-domain-model.zdl` from [arcadia-editions/arcadia-editions-modulith-api](https://github.com/arcadia-editions/arcadia-editions-modulith-api/blob/website-docs/2026-12/orders-checkout-domain-model.zdl) at `website-docs/2026-12`.

```zdl
config {
    id "urn:com.arcadiaeditions:orders:checkout"
    version "0.0.0"
    title "Arcadia Editions - Orders Checkout"
    moduleBasePackage "com.arcadiaeditions.orders.checkout"
    persistence jpa
    layout CleanHexagonalProjectLayout

    plugins {
        /** Generates an OpenAPI 3.0 specification from this ZDL model. */
        ZDLToOpenAPIPlugin {
            idType integer
            idTypeFormat int64
            openapiOverlayFiles "./orders-checkout-openapi-overlay.yml"
            targetFile "./orders-checkout-openapi.yml"
        }
    }
}

apis {
    zdl client PaymentsProcessingZdl "./payments-processing-domain-model.zdl"
    zdl client CatalogInventoryZdl "./catalog-inventory-domain-model.zdl"
}

@aggregate
@lifecycle(field: status, initial: CREATED)
entity Order(checkout_order) {
    orderId String required unique
    status OrderStatus required
    /** Customer snapshot taken at checkout (there is no customers bounded context yet). */
    customerId String required
    customerEmail String required maxlength(254)
    paymentMethodId String required
    @json items OrderItem[] required minlength(1) {
        sku String required
        quantity Integer required min(1)
        unitPrice BigDecimal required min(0) // client-sent (as designed for now); should come from catalog.products
    }
    @json shippingAddress ShippingAddress required {
        name String required
        line1 String required
        line2 String
        city String required
        region String
        postalCode String required
        country String required
    }
    totalAmount BigDecimal required
    currency String required maxlength(3)
    createdAt Instant
    confirmedAt Instant
    cancelledAt Instant
    cancellationReason String
}

rules (Order) {
    @invariant orderTotal "totalAmount equals the sum of quantity * unitPrice over all items, in the order's currency"
    @invariant checkoutSnapshotFixed "customerId, customerEmail, paymentMethodId, items, shippingAddress, totalAmount and currency are fixed at checkout and never change"
    @invariant orderOnlyWithReservedStock "An Order exists only if its stock was reserved: StockUnavailable persists nothing"
    @invariant cancelledIsFinal "CANCELLED is terminal: no command takes an Order out of it"
    @invariant cancelledNeverConfirmed "A CANCELLED Order is never confirmed: a late authorization is answered with OrderConfirmationRejected"
    @invariant confirmationData "confirmedAt is set exactly when the Order reaches CONFIRMED and is never cleared"
    @invariant cancellationData "cancelledAt and cancellationReason are set if and only if the Order is CANCELLED"
    singleCancellation "An Order is cancelled at most once: a redelivered cancellation is a no-op with no event"
}

enum OrderStatus {
    CREATED(1)
    CONFIRMED(2)
    CANCELLED(3)
}

input StartOrderCheckoutInput {
    customerId String required
    customerEmail String required maxlength(254)
    paymentMethodId String required
    currency String required maxlength(3)
    items OrderItemInput[] required minlength(1) {
        sku String required
        quantity Integer required min(1)
        unitPrice BigDecimal required min(0) // client-sent (as designed for now); should come from catalog.products
    }
    shippingAddress ShippingAddressInput required {
        name String required
        line1 String required
        line2 String
        city String required
        region String
        postalCode String required
        country String required
    }
}

input ConfirmOrderInput {
    orderId String required
}

input CancelOrderInput {
    orderId String required
    /** From StockReleased.reason (StockReleaseReason name). */
    reason String required
}

@rest("/orders")
service OrdersCheckoutService for (Order) {

    /** Persists the Order only on OrderCreated; StockUnavailable answers 409 and persists nothing (P-03 A). */
    @post("/start-checkout")
    @transition(to: CREATED)
    @calls(zdl: CatalogInventoryZdl, command: InventoryService.reserveStock)
    startOrderCheckout(StartOrderCheckoutInput) Order withEvents [OrderCreated | StockUnavailable]

    /**
     * No-op on CONFIRMED (redelivery). On CANCELLED, or when the stock is no longer
     * held (NOT_HELD), the Order is not confirmed and OrderConfirmationRejected asks payments to void.
     */
    @listener(zdl: PaymentsProcessingZdl, event: PaymentAuthorized)
    @transition(from: CREATED, to: CONFIRMED)
    @calls(zdl: CatalogInventoryZdl, command: InventoryService.confirmStockReservation)
    confirmOrder(ConfirmOrderInput) Order withEvents [OrderConfirmed | OrderConfirmationRejected]

    /** No-op, no event, on CANCELLED (redelivered StockReleased). */
    @listener(zdl: CatalogInventoryZdl, event: StockReleased)
    @transition(from: [CREATED, CONFIRMED], to: CANCELLED)
    cancelOrder(CancelOrderInput) Order withEvents OrderCancelled

    @get("/{id}")
    getOrder(id) Order?
}

rules {
    reserveBeforePersist "startOrderCheckout reserves stock (InventoryService.reserveStock) before persisting the Order; all lines are reserved or none"
    confirmOnlyWithHeldStock "An Order is confirmed only if InventoryService.confirmStockReservation answers CONFIRMED: every line is still RESERVED"
    rejectedConfirmationVoids "A confirmation refused because the Order is CANCELLED or its stock is NOT_HELD emits OrderConfirmationRejected, so payments voids the authorization"
    cancellationOwner "OrdersCheckout is the only owner of OrderCancelled: it cancels only in reaction to StockReleased"
    cancellationReasonFromRelease "cancellationReason is the StockReleaseReason carried by StockReleased"
    orderCreatedCarriesAmount "OrderCreated.amount and currency are Order.totalAmount and currency: they are the amount payments authorizes"
}

// @asyncapi({ channel: "order-created-event-v1", topic: "orders-checkout.order-created.event.avro.v1" })
event OrderCreated {
    orderId String
    version Integer
    customerId String
    customerEmail String
    paymentMethodId String
    /** Order total (Order.totalAmount), named to match AuthorizePaymentInput. */
    amount BigDecimal
    currency String
}

// @asyncapi({ channel: "stock-unavailable-event-v1", topic: "orders-checkout.stock-unavailable.event.avro.v1" })
event StockUnavailable {
    orderId String
    customerId String
    customerEmail String
    unavailableItems StockUnavailableItem[] {
        sku String
        requestedQuantity Integer
        availableQuantity Integer
    }
}

// @asyncapi({ channel: "order-confirmed-event-v1", topic: "orders-checkout.order-confirmed.event.avro.v1" })
event OrderConfirmed {
    orderId String
    version Integer
    customerId String
    confirmedAt Instant
    items OrderConfirmedItem[] {
        sku String
        quantity Integer
    }
    shippingAddress OrderConfirmedShippingAddress {
        name String
        line1 String
        line2 String
        city String
        region String
        postalCode String
        country String
    }
}

// @asyncapi({ channel: "order-cancelled-event-v1", topic: "orders-checkout.order-cancelled.event.avro.v1" })
event OrderCancelled {
    orderId String
    version Integer
    customerId String
    customerEmail String
    /** Order.cancellationReason */
    reason String
    cancelledAt Instant
}

/** The authorization arrived for an order that is cancelled or whose stock is no longer held; payments voids it. */
// @asyncapi({ channel: "order-confirmation-rejected-event-v1", topic: "orders-checkout.order-confirmation-rejected.event.avro.v1" })
event OrderConfirmationRejected {
    orderId String
    customerId String
    /** ORDER_CANCELLED or STOCK_NOT_HELD */
    reason String
    rejectedAt Instant
}
```

## Grammar

The ANTLR grammar of the parser that the ZenWave tools use: [Zdl.g4](https://www.zenwave360.io/languages/zdl/Zdl.g4), from [dsl-kotlin](https://github.com/ZenWave360/dsl-kotlin/blob/v1.12.0/dsl-kotlin/src/commonMain/antlr/io.zenwave360.language.antlr/Zdl.g4) at `v1.12.0`. Read it for a syntax question that this page does not answer.

## Human page

[ZDL Domain Language](https://www.zenwave360.io/docs/event-driven-design/zenwave-domain-language/) (Markdown: https://www.zenwave360.io/docs/event-driven-design/zenwave-domain-language.md): the source of truth of this page, with the tutorial parts.
