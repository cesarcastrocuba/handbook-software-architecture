← [8. Strategic Domain-Driven Design](ch08-strategic-ddd.md) · [Contents](../../README.md) · [10. Data Design Inside the System](ch10-data-design.md) →

<a id="sec-tactical-domain-modeling"></a>

# 9. Tactical Domain Modeling

Strategic design draws the boundaries; tactical design fills them. Inside a bounded context, the tactical patterns of domain-driven design give business rules a precise structure: entities with identity, value objects that are defined by their attributes, aggregates that protect invariants, domain services, factories and repositories, domain events, and anti-corruption layers that keep foreign models out. This chapter explains each pattern with the decisions it involves, and shows how they combine in the Order context of the checkout. It builds on the domain logic patterns of <a href="ch07-design-patterns.md#sec-domain-logic-patterns">Section 7.3</a> and on the bounded contexts of <a href="ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a>.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A bounded context has rich, interacting business rules, and the team is designing its model.
> - Invariants are violated in production because rules are enforced in some code paths and not others.
> - Transactions are large, slow or deadlock-prone, and the team suspects the model’s boundaries.
> - A new context must integrate with a legacy system without adopting its model.

> [!TIP]
>
> ### Key Takeaway
>
> Put each business rule with the data it governs, make values immutable, and draw aggregates as small as the true invariants allow. Change one aggregate per transaction, reference others by identity, and let domain events carry the consequences. Use the full tactical toolkit only where the rules justify it; simpler contexts deserve simpler code.

<a id="sec-choosing-business-logic"></a>

## 9.1 Choosing a Business Logic Pattern

Before applying tactical patterns, a team decides whether a context needs them. The decision follows from the subdomain type and the complexity of the rules. <a href="#fig-9-1">Figure 9.1</a> shows a decision path for the implementation pattern of a context.



<a id="fig-9-1"></a>

![Choosing a business logic pattern for a bounded context](../../assets/diagrams/rendered/ch09-logic-decision.png)

*Figure 9.1: Choosing a business logic pattern for a bounded context*



<a id="sec_9_1_1"></a>

### 9.1.1 Matching Pattern to Rule Complexity

**Definition.** Matching the business logic pattern to rule complexity means selecting, for each bounded context, the simplest pattern that can express its rules without duplication or loss of invariants.

**Purpose.** It concentrates the cost of rich modeling where the rules require it, and avoids that cost everywhere else.

**What it includes.** Assessing the context’s rules: how many there are, how they interact, how often they change and how severe a violation is. Mapping the assessment to a pattern (Khononov): transaction script for simple, mostly sequential logic; active record for simple logic over somewhat complex data structures; domain model for complex rules with invariants; and event-sourced domain model when, in addition, the history of changes is itself needed for the business, for audit or for analysis. Recording the choice per context, with the signals that would trigger a change (<a href="ch07-design-patterns.md#sec-domain-logic-patterns">Section 7.3</a>).

**Why it is needed.** Domain-driven design’s tactical patterns are often applied uniformly, which makes simple contexts heavy and gives the approach a reputation for over-engineering. Matching pattern to complexity keeps the tactical toolkit where it pays.

<a id="sec_9_1_2"></a>

### 9.1.2 Signals for a Domain Model

**Definition.** Signals for a domain model are observable characteristics of a context’s rules that indicate a rich object model will be cheaper over time than procedural code.

**Purpose.** They give the team concrete evidence for the choice, rather than preference or fashion.

**What it includes.** Rules that depend on the state of several related objects, such as “an order may be cancelled only before all its shipments have left”; state machines with guarded transitions; invariants whose violation has financial, legal or safety consequences; rules that experts discuss in detail and change frequently; and calculations with many interacting inputs, such as pricing with stacked promotions. Weak signals include large amounts of data or many screens; these suggest complexity of presentation or volume, not of rules.

**Why it is needed.** The cost of a domain model, in design effort, mapping code and skill, is real. Using it where these signals are absent wastes that cost; omitting it where they are present spreads rules through procedures that cannot enforce them consistently.

<a id="sec_9_1_3"></a>

### 9.1.3 Event Sourcing as a Modeling Choice

**Definition.** An event-sourced domain model stores the sequence of domain events that happened to each aggregate and derives the current state by replaying them, rather than storing only the current state.

**Purpose.** It preserves the full history of business decisions, which supports audit, temporal queries (“what did we know on that date?”) and new projections of past data, and it makes domain events the primary record.

**What it includes.** Aggregates that apply events to change state and produce new events in response to commands; an event store; projections that build read models from events (<a href="ch10-data-design.md#sec-cqrs">Section 10.4</a>); snapshots for long-lived aggregates; and strategies for evolving event schemas over years. <a href="ch10-data-design.md#sec-data-design">Chapter 10</a> covers event sourcing as a persistence mechanism; the modeling decision here is whether the domain’s history is itself a first-class business concern.

**Why it is needed.** Some domains, such as finance, logistics and compliance, need to explain every past state. Retrofitting history into a state-based model is difficult; choosing event sourcing for those contexts at design time avoids that. For most contexts, its added complexity is not justified.

The business logic patterns form a ladder of complexity; each step pays off only when the rules need it.

<a id="tbl-9-1"></a>



Table 9.1: Business logic patterns by rule complexity

| Pattern | Rule complexity | Persistence | Main risk |
|:---|:---|:---|:---|
| Transaction script | Simple, mostly procedural | Direct or table gateway | Duplicated logic as rules grow |
| Active record | Simple rules on rich data | Object maps to one table | Domain tied to the schema |
| Domain model | Complex rules and invariants | Repository and data mapper | Over-engineering simple contexts |
| Event-sourced domain model | Complex rules where history matters | Stream of domain events | Event schema evolution and replay cost |



**Example.** The checkout team assessed its contexts. Catalogue management used transaction scripts: its rules were validation of fields and publishing workflow. Customer preferences used active records. Ordering and Pricing used domain models: the order’s state machine, payment attempts and cancellation rules interact, as do stacked promotions. The Payment context’s ledger of authorization, capture and refund was event-sourced, because finance required the full history of every payment decision.

> [!WARNING]
>
> ### Common Pitfall
>
> Event sourcing everywhere. A team adopts event sourcing as the system’s universal persistence model. Simple contexts then need projections for every screen, and schema evolution of events becomes a permanent burden. Use event sourcing in the contexts whose business needs history, and state-based persistence elsewhere.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the business logic pattern for a bounded context.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Transaction script or active record | Simple rules; supporting or generic subdomain | Little code; rules may be duplicated as they grow |
> | Domain model | Complex, interacting rules; core subdomain | Rules enforced in one place; design effort and mapping |
> | Event-sourced domain model | Complex rules and business need for full history | Complete audit and temporal queries; highest complexity |

<a id="sec-entities-value-objects"></a>

## 9.2 Entities and Value Objects

Domain models are built from two kinds of object: those with a lasting identity and those defined only by their attributes. <a href="#fig-9-2">Figure 9.2</a> shows the two kinds in the Order context.



<a id="fig-9-2"></a>

![Entities and value objects in the Order context](../../assets/diagrams/rendered/ch09-entities-values.png)

*Figure 9.2: Entities and value objects in the Order context*



<a id="sec_9_2_1"></a>

### 9.2.1 Entities

**Definition.** An entity is a domain object defined by a continuous identity that persists through changes to its attributes, such as an order, a customer or a payment attempt.

**Purpose.** It models things in the business that are tracked over time and must be distinguished from each other even when their attributes are identical.

**What it includes.** An identifier that is unique within the context and stable for the entity’s life, often generated by the domain rather than by the database so that the entity can be created and referenced before it is saved; behavior that changes state according to business rules, exposed as methods named for business actions; equality based on identity, not attributes; and a lifecycle with states and transitions, such as an order moving from `ACCEPTED` to `PAYMENT_PENDING` to `CONFIRMED` or `REJECTED`. Setters that change state without rules are avoided.

**Why it is needed.** Without explicit entities, identity is confused with data: two orders with the same contents might be treated as one, or one order might be duplicated after a change. Entities also give rules a home: the order’s state transitions belong to the order.

<a id="sec_9_2_2"></a>

### 9.2.2 Value Objects

**Definition.** A value object is a domain object defined entirely by its attributes, with no identity of its own, and usually immutable, such as an amount of money, an address, a date range or a quantity.

**Purpose.** It captures domain concepts precisely, with their validation and behavior, and removes a large class of defects caused by primitive values being misused or shared mutable state being changed unexpectedly.

**What it includes.** Equality by value; immutability, so that operations return new instances; validation at construction, so that an invalid value cannot exist, for example a `Money` with a negative amount where that is not allowed, or a `Quantity` of zero; behavior that belongs to the concept, such as adding two amounts in the same currency or checking whether a date falls within a range; and replacing primitive types, such as decimal numbers and strings, wherever the domain has a concept. In many languages, records or data classes make value objects cheap to write.

**Why it is needed.** Primitive obsession, representing domain concepts as raw numbers and strings, leads to amounts added across currencies, identifiers swapped between parameters and validation repeated or forgotten. Value objects turn these defects into compile-time or construction-time errors.

<a id="sec_9_2_3"></a>

### 9.2.3 Choosing Between Entity and Value

**Definition.** Choosing between entity and value object is deciding whether a concept needs identity and lifecycle, or whether it can be replaced as a whole when it changes.

**Purpose.** The choice affects persistence, equality, concurrency and how much code the concept requires. Preferring values where possible simplifies the model.

**What it includes.** Asking whether the business tracks the thing over time and distinguishes instances with identical attributes. A delivery address on an order is usually a value: if it changes, the order gets a new address. A customer’s saved address in an address book may be an entity, because the customer edits and names it. The same real-world concept may be an entity in one context and a value in another. Order lines are a common borderline case: they can be values within the order, or entities if they have their own lifecycle, such as partial cancellation.

**Why it is needed.** Modeling everything as entities, often because every table has an identifier, creates unnecessary identity, mutability and persistence complexity. Modeling a tracked thing as a value loses its history. A deliberate choice per concept avoids both errors.

<a id="sec_9_2_4"></a>

### 9.2.4 Making Invalid States Unrepresentable

**Definition.** Making invalid states unrepresentable is the practice of designing types so that the compiler or the constructors reject combinations of values that the business forbids.

**Purpose.** It moves rule enforcement from runtime checks scattered through the code into the structure of the model itself, where it cannot be forgotten.

**What it includes.** Separate types for distinct states when they carry different data, such as an `UnpaidOrder` and a `PaidOrder`, or a state field whose variants carry only the data valid in that state; optional values only where the business allows absence; constrained types such as `NonEmptyList<OrderLine>` or `PositiveQuantity`; identifiers typed per entity, such as `OrderId` and `CustomerId`, so that they cannot be swapped; and constructors or factory functions that are the only way to create these types. The technique is natural in languages with algebraic data types and possible, with more ceremony, in most others (Wlaschin).

**Why it is needed.** Many production defects are states that should never exist: a confirmed order with no payment, a shipment without an address, a negative quantity. Each runtime check that prevents them is one more place to forget. Types that cannot hold invalid states remove the category.

**Example.** In the Order context, `Order` and `PaymentAttempt` are entities with domain-generated identifiers. `Money`, `Quantity`, `ProductId`, `DeliveryAddress` and `OrderLine` are value objects: order lines cannot be edited individually after acceptance, so replacing the list is simpler than tracking line identity. A `Money` value rejects arithmetic across currencies, which removed a class of pricing defects found in the old system.

> [!WARNING]
>
> ### Common Pitfall
>
> Mutable value objects. A `Money` or `Address` object exposes setters and is shared between two entities. Changing it for one silently changes it for the other. Make value objects immutable and return new instances from every operation.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a domain concept is modeled.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Value object | Defined by attributes; replaced as a whole | Simple, immutable, safe to share; no history of its own |
> | Entity | Tracked over time; distinguished by identity | Lifecycle and history; identity, persistence and concurrency to manage |
> | Primitive type | Never for a domain concept, except at system edges | Least code; validation and meaning scattered |

<a id="sec-aggregates"></a>

## 9.3 Aggregates and Invariants

An aggregate is a cluster of entities and values treated as one unit for changes, with one entity as its root. Aggregates are the most important and most often misdesigned tactical pattern. <a href="#fig-9-3">Figure 9.3</a> shows the Order aggregate and its references to other aggregates.



<a id="fig-9-3"></a>

![The Order aggregate, its root and its references by identity](../../assets/diagrams/rendered/ch09-aggregate.png)

*Figure 9.3: The Order aggregate, its root and its references by identity*



<a id="sec_9_3_1"></a>

### 9.3.1 Aggregates and Their Roots

**Definition.** An aggregate is a group of domain objects that must be kept consistent together, with an aggregate root entity through which all changes are made; objects outside the aggregate may hold references only to the root (Evans).

**Purpose.** It defines the boundary of consistency: everything inside an aggregate satisfies its invariants after every change, and the root is the single place where those invariants are enforced.

**What it includes.** A root entity with a global identity; internal entities and value objects reachable only through the root; methods on the root for every change, each of which checks the invariants; no public access to internal objects that would allow them to be changed directly; and a repository per aggregate, not per internal object (<a href="#sec-domain-services">Section 9.4</a>). External objects refer to the aggregate by the root’s identifier.

**Why it is needed.** Without aggregates, any code can change any object, and invariants that span several objects are enforced only in the code paths whose authors remembered them. Aggregates make the consistency boundary explicit and enforceable.

<a id="sec_9_3_2"></a>

### 9.3.2 Designing Aggregate Boundaries

**Definition.** Designing aggregate boundaries means deciding which objects belong in one aggregate, based on the invariants that must hold immediately and atomically.

**Purpose.** It produces aggregates that are large enough to protect their true invariants and small enough to load quickly, change concurrently and fit in a single transaction.

**What it includes.** Identifying true invariants: rules that must hold at every commit, such as “the sum of payment attempts in progress never exceeds the order total”; distinguishing them from rules that can be satisfied eventually, such as “the customer’s loyalty points reflect confirmed orders”; placing objects in one aggregate only when a true invariant spans them; and favoring small aggregates, often a root with a few values (Vernon). Concurrency is a check: if many users or processes frequently change different parts of one aggregate at once, the aggregate is probably too large.

**Why it is needed.** Large aggregates cause lock contention, slow loading and transaction conflicts; aggregates that are too small cannot enforce their rules. Boundaries derived from invariants rather than from data relationships avoid both problems.

<a id="sec_9_3_3"></a>

### 9.3.3 Transactions and Referencing Between Aggregates

**Definition.** The aggregate transaction rule states that one transaction changes one aggregate; aggregates refer to each other by identity rather than by object reference.

**Purpose.** These rules keep transactions small and independent, make aggregates loadable on their own and allow them to be stored, cached or distributed separately.

**What it includes.** Use cases that load one aggregate, call one method on its root and save it; changes to other aggregates triggered by domain events and handled in separate transactions, which makes them eventually consistent (<a href="#sec-domain-events">Section 9.5</a>); references held as identifiers, such as a `CustomerId` on the order, with the other aggregate loaded through its own repository when needed; and deliberate, documented exceptions where the business truly requires atomic change across two aggregates, which usually indicates that the boundary should be reconsidered.

**Why it is needed.** Transactions spanning many aggregates are slow, prone to deadlocks and impossible once aggregates live in different services. Following the rule from the start keeps the model ready for scale and for later decomposition.

<a id="sec_9_3_4"></a>

### 9.3.4 Aggregates Under Concurrency

**Definition.** Aggregate concurrency control is the mechanism that prevents two simultaneous changes to the same aggregate from overwriting each other or jointly violating an invariant.

**Purpose.** It keeps each aggregate’s invariants true when several users, processes or retries act on it at once, without locking more than the aggregate itself.

**What it includes.** A version on the aggregate root, incremented on every change and checked when saving, so that the second of two concurrent writers fails rather than overwrites (optimistic concurrency, <a href="ch07-design-patterns.md#sec-concurrency-patterns">Section 7.6</a>); a policy for the failure, usually reloading the aggregate and re-running the command, because its rules may now give a different result; idempotency for commands that may be retried, such as payment callbacks, through identifiers stored in the aggregate; and measurement of conflict rates, because frequent conflicts indicate an aggregate that is too large or a hot spot that needs a different design, such as splitting a counter into partitions.

**Why it is needed.** Business systems are concurrent by nature: customers, operators, schedulers and external callbacks act on the same objects. Without explicit control, lost updates and invariant violations appear only under load, where they are hardest to reproduce.

**Example.** The checkout’s first design placed the customer, the cart, the order and all payment attempts in one large aggregate. Checkout and customer-profile updates conflicted under load. The team identified the true invariants: an order’s state transitions and its in-progress payment amount. The redesigned `Order` aggregate contains the order, its lines and its payment attempts; it refers to the customer by `CustomerId`. Loyalty points are updated by a handler of `OrderConfirmed` in a separate transaction, which the business accepted after confirming that a delay of seconds was harmless.

> [!WARNING]
>
> ### Common Pitfall
>
> Aggregates modeled after the object graph. Every association in the domain becomes an object reference, and loading an order loads the customer, their other orders and their addresses. Transactions grow, and concurrent users conflict. Draw aggregates around invariants and reference other aggregates by identity.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a rule spanning two objects is enforced.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Both objects in one aggregate | The rule must hold at every commit | Immediate consistency; larger aggregate and more contention |
> | Separate aggregates with eventual consistency | A short delay is acceptable to the business | Small, independent aggregates; events and handlers to build |
> | A process or saga coordinating aggregates | Multi-step rule with compensation | Explicit workflow; more moving parts (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>) |

<a id="sec-domain-services"></a>

## 9.4 Domain Services, Factories and Repositories

Not every rule belongs to an entity or value, and creating and storing aggregates needs its own structure. Domain services, factories and repositories complete the model. <a href="#fig-9-4">Figure 9.4</a> shows their roles around the aggregates.



<a id="fig-9-4"></a>

![Domain services, factories and repositories around aggregates](../../assets/diagrams/rendered/ch09-services-factories.png)

*Figure 9.4: Domain services, factories and repositories around aggregates*



<a id="sec_9_4_1"></a>

### 9.4.1 Domain Services

**Definition.** A domain service is a stateless operation that expresses a domain rule involving several aggregates or an external capability, which does not naturally belong to any one entity or value object.

**Purpose.** It gives such rules a named home in the domain, in the ubiquitous language, instead of forcing them into an entity where they do not fit or leaving them in the application layer.

**What it includes.** Operations named for domain actions, such as `PricingService.priceCart` or `TransferService.transfer`; inputs and outputs that are domain objects; no state of its own between calls; and dependence on ports, such as a tax-rate provider, defined in the domain. Domain services are distinct from application services, which coordinate use cases, transactions and security without containing business rules (<a href="ch07-design-patterns.md#sec-domain-logic-patterns">Section 7.3</a>).

**Why it is needed.** Rules placed in application services are hard to find and are duplicated when a second use case needs them. Rules forced into an entity give that entity knowledge of others and break its cohesion.

<a id="sec_9_4_2"></a>

### 9.4.2 Factories

**Definition.** A factory encapsulates the creation of a complex aggregate or value, ensuring that the object is complete and valid from the moment it exists.

**Purpose.** It keeps creation rules in one place and keeps constructors simple, especially when creating an aggregate requires checks, defaults or data from several sources.

**What it includes.** Factory methods on an aggregate root, such as `Cart.checkout()` returning a new `Order`; static creation methods on the class, such as `Order.place(...)`, that validate inputs and emit a creation event; separate factory objects when creation needs services or ports; and reconstitution from storage, handled by the repository, kept separate from creation of a new object, so that creation rules are not re-run on load.

**Why it is needed.** When aggregates are created by setting properties one by one, partially built and invalid objects exist in the code, and creation rules are repeated wherever objects are created. A factory makes “created” mean “valid”.

<a id="sec_9_4_3"></a>

### 9.4.3 Repositories

**Definition.** A repository provides the illusion of an in-memory collection of aggregates of one type, with operations to add, retrieve by identity and query by domain criteria, while hiding persistence (<a href="ch07-design-patterns.md#sec-data-source-patterns">Section 7.4</a>).

**Purpose.** It lets the domain and application layers work with aggregates without knowing how they are stored, and it enforces the aggregate rule by loading and saving whole aggregates only.

**What it includes.** One repository per aggregate type, never per internal entity; an interface in the domain with methods named for domain needs, such as `findAwaitingPaymentOlderThan(duration)`; an implementation in infrastructure using a data mapper, documents or an event store; optimistic concurrency through a version on the aggregate (<a href="ch07-design-patterns.md#sec-concurrency-patterns">Section 7.6</a>); and a separate query path for read-only views. Repositories do not contain business rules and do not commit transactions themselves; the unit of work or application service does.

**Why it is needed.** Without repositories, persistence code spreads into the domain, aggregates are loaded in fragments and invariants are bypassed by direct updates. The repository keeps the boundary between domain and storage clean.

<a id="sec_9_4_4"></a>

### 9.4.4 Testing the Domain Model

**Definition.** Domain model testing verifies aggregates, value objects and domain services directly, in memory, by expressing business scenarios as tests that experts could read.

**Purpose.** It gives fast, precise evidence that the rules are right, and it serves as executable documentation of the model in the ubiquitous language.

**What it includes.** Tests per invariant and per state transition, written as given a state, when a command, then an outcome or event, such as “given a confirmed order, when cancellation is requested after shipment, then it is rejected”; property-based tests for value objects, checking for example that adding amounts is associative and never mixes currencies; tests for domain services with fake ports; no database, framework or network in these tests, so that thousands run in seconds; and repository and mapping tests kept separate, against a real store. For event-sourced aggregates, tests take the form “given these past events, when this command, then these new events”.

**Why it is needed.** A domain model that can only be tested through the user interface or a database is tested rarely and slowly. Direct tests are the main return on the investment in a model that is free of infrastructure (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>), and they make the rules safe to change.

**Example.** In the Order context, `PricingService` is a domain service that applies stacked promotions to a cart, because the rules involve the cart, the customer’s segment and the active promotions. `Cart.checkout()` is a factory method that creates an `Order` in state `ACCEPTED` and emits `OrderAccepted`. `OrderRepository` loads and saves whole orders with an optimistic version check; the order-history screen uses a separate query service.

> [!WARNING]
>
> ### Common Pitfall
>
> Business rules in application services. Each use case’s service checks a few rules and sets properties on entities. The same rule appears in three services with small differences. Move rules into aggregates and domain services, and keep application services to coordination.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where a business rule lives.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Aggregate root method | The rule concerns one aggregate’s state | Enforced on every change; the natural default |
> | Value object | The rule concerns a concept’s validity or arithmetic | Enforced at construction; reusable everywhere |
> | Domain service | The rule spans aggregates or needs an external capability | Named and reusable; the service must stay stateless and focused |

<a id="sec-domain-events"></a>

## 9.5 Domain Events

A domain event records that something significant happened in the domain. Events connect aggregates without coupling them, and they are the natural boundary between a context and its neighbors. <a href="#fig-9-5">Figure 9.5</a> shows events flowing from an aggregate to handlers inside and outside the context.



<a id="fig-9-5"></a>

![Domain events from an aggregate to internal handlers and integration events](../../assets/diagrams/rendered/ch09-domain-events.png)

*Figure 9.5: Domain events from an aggregate to internal handlers and integration events*



<a id="sec_9_5_1"></a>

### 9.5.1 Modeling Domain Events

**Definition.** A domain event is an immutable record of a business fact that has occurred, named in the past tense, such as `OrderConfirmed` or `PaymentFailed`, with the data needed to understand it.

**Purpose.** It makes significant state changes explicit in the model and in the language, and it lets other parts of the system react without the source knowing them.

**What it includes.** Event names that experts recognize, often discovered in event storming (<a href="ch08-strategic-ddd.md#sec-collaborative-modeling">Section 8.5</a>); data including the aggregate identifier, the time it occurred and the relevant facts, but not the whole aggregate; creation by the aggregate root inside the method that changes state, so that the event and the change cannot diverge; and collection of events by the aggregate for dispatch after the transaction succeeds.

**Why it is needed.** Without events, consequences of a change are written into the method that makes the change, which accumulates calls to unrelated parts of the system. Events separate what happened from what should follow.

<a id="sec_9_5_2"></a>

### 9.5.2 Handling Domain Events

**Definition.** Handling domain events means executing the reactions to an event, such as updating another aggregate, starting a process or publishing to other contexts.

**Purpose.** It implements eventual consistency between aggregates and decouples reactions from their causes.

**What it includes.** Handlers within the context that load and change another aggregate in their own transaction; dispatch after commit, through an outbox when delivery must be guaranteed (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>); idempotent handlers, because events may be delivered more than once; handlers that start or advance long-running processes; and clear ownership of each handler. Handlers that must run in the same transaction as the change are possible but couple the aggregates’ fate and should be rare.

**Why it is needed.** If reactions are dispatched before commit and the transaction then fails, the system acts on a change that never happened. If they are dispatched after commit without a reliable mechanism, reactions are lost. Deliberate handling avoids both.

<a id="sec_9_5_3"></a>

### 9.5.3 Domain Events and Integration Events

**Definition.** A domain event is internal to a bounded context and expressed in its model; an integration event is published to other contexts in a published language (<a href="ch08-strategic-ddd.md#sec-context-mapping">Section 8.4</a>) and treated as a contract.

**Purpose.** Separating the two lets a context refactor its internal events freely while keeping its external contracts stable.

**What it includes.** Translation of selected domain events into integration events at the context’s boundary; integration event schemas that are versioned and documented, carrying the data consumers need without internal details; and decisions on whether an integration event notifies (“order confirmed, identifier 123”) or carries state (“order confirmed with these lines and totals”), which <a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a> develops.

**Why it is needed.** Publishing internal domain events directly makes every internal refactoring a breaking change for other teams. A deliberate translation keeps the context’s model private.

**Example.** The `Order` aggregate emits `OrderConfirmed` when the payment attempt succeeds. Within the context, a handler releases the inventory hold timer. At the boundary, a translator publishes an integration event `order.confirmed.v1` with the order identifier, customer identifier, lines and totals, consumed by Fulfilment, Notification and Loyalty. When the team later split the internal event into `PaymentCaptured` and `OrderConfirmed`, no consumer was affected.

<a id="sec_9_5_4"></a>

### 9.5.4 Events and Business Time

**Definition.** Business time is the time at which something happened or takes effect in the domain; recording time is the time at which the system learned about it. Modeling events with business time means carrying both, and designing rules that handle facts arriving late or taking effect in the future.

**Purpose.** Many domain rules depend on when something happened, not on when it was processed: a payment is on time if it was made before the due date, a price applies from a given date, a cancellation is valid if it was requested before shipment. Separating the two times keeps those rules correct when messages are delayed, replayed or entered after the fact.

**What it includes.** Events that carry an `occurredAt` or `effectiveFrom` value set by the domain, distinct from the infrastructure timestamp of the message (<a href="ch14-messaging-events.md#sec_14_1_3">Section 14.1.3</a>). Rules written against business time — for example, comparing the cancellation’s `requestedAt` with the shipment’s `dispatchedAt`, not with the time either message was processed. Explicit handling of late facts: deciding whether a late event changes past results, triggers a correction event, or is rejected with a reason. Value objects for time concepts, such as `Period`, `DueDate` or `EffectiveDate`, rather than raw timestamps (<a href="#sec_9_2_2">Section 9.2.2</a>). And a clock injected into the domain, so that tests can control time (<a href="ch16-testable-architecture.md#sec_16_1_3">Section 16.1.3</a>).

**Why it is needed.** Systems that use processing time for business decisions behave correctly in tests and incorrectly in production, where queues, retries and outages reorder and delay messages. The resulting defects are hard to reproduce, because they depend on timing, and they often surface as customer disputes about deadlines.

**Example.** A customer cancelled an order one minute before the warehouse dispatched it, but the cancellation message was delayed in a queue and processed after `ShipmentDispatched`. The original Order aggregate rejected the cancellation because the order was already shipped. The rule now compares the cancellation’s `requestedAt` with the dispatch time; because the goods were already on their way, the late but valid cancellation becomes a return authorization instead of a rejection.

> [!WARNING]
>
> ### Common Pitfall
>
> Events as commands in disguise. An aggregate publishes `SendConfirmationEmailRequested`, which is an instruction to a specific consumer rather than a fact. The publisher is coupled to the consumer’s behavior. Name events for what happened in the domain, and let consumers decide what to do.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide when an event’s handlers run.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | After commit, through an outbox | Reaction must happen; separate aggregates or contexts | Reliable and decoupled; eventual consistency and idempotency required |
> | After commit, best effort | Reaction is optional, such as a cache refresh | Simple; reactions may be lost |
> | In the same transaction | Atomic consistency truly required | Immediate; aggregates coupled, and a boundary to reconsider |

<a id="sec-anti-corruption"></a>

## 9.6 Anti-Corruption Layers and Legacy Models

Few contexts start in empty space. Most must integrate with legacy systems or external services whose models differ from their own. <a href="#fig-9-6">Figure 9.6</a> shows an anti-corruption layer between the Fulfilment context and the legacy warehouse system.



<a id="fig-9-6"></a>

![Anti-corruption layer between a context and a legacy system](../../assets/diagrams/rendered/ch09-acl.png)

*Figure 9.6: Anti-corruption layer between a context and a legacy system*



An anti-corruption layer protects one model from a legacy system, but the legacy system’s own future is decided at portfolio level: whether it is retained, replaced or retired, and when. The *Enterprise Architecture Handbook* treats portfolio-level modernization in [Section 19.2](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch19-enterprise-transformation-and-modernization.md#sec-portfolio-modernization).

<a id="sec_9_6_1"></a>

### 9.6.1 Designing an Anti-Corruption Layer

**Definition.** An anti-corruption layer is a translation layer owned by a downstream context that converts between its own model and the model of an upstream system, so that the upstream concepts do not enter the downstream model (Evans).

**Purpose.** It protects a valuable model from the concepts, naming and quirks of a foreign model, and it concentrates all knowledge of that foreign model in one replaceable place.

**What it includes.** A port defined in the downstream context’s language, such as `ShipmentRequests.request(shipment)`; an adapter implementing it, composed of a facade over the upstream interface, translators between models, and handling of the upstream system’s errors, codes and protocols; tests that pin the translation; and no upstream types beyond the adapter. The layer can be a set of classes in the context, a separate component, or a service shared by several consumers of the same legacy system.

**Why it is needed.** When a legacy model leaks in, its concepts, such as status codes and overloaded fields, appear in the new code, and the new context inherits the old system’s limitations. Replacing the legacy system later then requires rewriting the new context too.

<a id="sec_9_6_2"></a>

### 9.6.2 Translating Concepts and Semantics

**Definition.** Translation in an anti-corruption layer is the mapping not only of data formats but of meanings: states, identifiers, units, events and errors.

**Purpose.** It ensures that the downstream model receives information it can interpret correctly, rather than values that look right and mean something else.

**What it includes.** Mapping status codes into domain states, with explicit handling of codes that have no equivalent; translating identifiers, often through a mapping table; converting units and time zones; turning upstream record changes into domain events, for example by comparing states; and reporting translation failures as visible errors rather than defaulting silently. Semantic mismatches, such as a legacy “order” that is really a shipment, are resolved here, with domain experts confirming the mapping.

**Why it is needed.** Most integration defects are semantic: a field with the same name means something different, or a status covers two business situations. Explicit translation, with tests and expert review, exposes these mismatches before they reach production.

<a id="sec_9_6_3"></a>

### 9.6.3 Strangling the Legacy Model

**Definition.** Strangling a legacy model means gradually moving capabilities from a legacy system into new contexts behind anti-corruption layers, until the legacy system can be retired.

**Purpose.** It allows modernization without a risky big-bang replacement, delivering value at each step and keeping the business running throughout.

**What it includes.** Identifying a capability to move, usually where change is frequent or the legacy model hurts most; building it in a new context; routing its requests to the new context; keeping data synchronized in both directions through the anti-corruption layer during the transition; and removing the legacy part once no consumer depends on it. <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a> covers the routing and data-migration patterns, and <a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a> the wider management of evolution.

**Why it is needed.** Legacy replacement projects that try to rebuild everything before switching over often fail or run years late. Incremental strangling, protected by anti-corruption layers, turns replacement into a series of small, reversible steps.

**Example.** The legacy warehouse system used one `ORDERS` table with a status column of twelve codes covering orders, shipments and returns. The Fulfilment context’s anti-corruption layer translates new shipments into legacy records, maps the codes into `Shipment` states, three of which had to be clarified with warehouse staff, and turns status changes polled every minute into `ShipmentDispatched` and `ShipmentDelivered` events. When the warehouse system was later replaced, only the adapter changed.

<a id="sec_9_6_4"></a>

### 9.6.4 Protecting the Model from Third-Party APIs

**Definition.** A third-party anti-corruption layer is an anti-corruption layer placed between a context and an external provider’s API, such as a payment, tax or shipping service, so that the provider’s concepts, codes and failure modes are translated into the context’s language.

**Purpose.** Third-party APIs are designed for many customers and change on the provider’s schedule. Translating them at the boundary keeps the domain model stable when the provider changes, makes it possible to support several providers and lets the domain express provider outcomes in business terms.

**What it includes.** A port in domain terms, such as `PaymentAuthorization`, whose operations and results use the context’s language (<a href="ch05-domain-centric-architectures.md#sec_5_2_2">Section 5.2.2</a>). An adapter per provider that maps requests and responses, including the translation of provider status and error codes into a small set of domain outcomes — authorized, declined with a business reason, or unknown. Translation of identifiers and units: the provider’s references are stored alongside, never instead of, the domain’s own identifiers, and amounts are converted into the domain’s `Money` type with explicit rounding. Isolation of provider quirks, such as pagination styles, rate limits and webhook formats, entirely inside the adapter. And contract tests that run the same scenarios against a fake and the provider’s sandbox, so that changes in the provider are detected before production (<a href="ch16-testable-architecture.md#sec-contract-testing">Section 16.5</a>).

**Why it is needed.** Provider codes and data structures tend to spread through a codebase: a decline code checked in the order logic, a provider reference used as a primary key, a status string compared in a report. When the provider changes its API or the business adds a second provider, every one of those places must change. An anti-corruption layer limits the change to one adapter.

**Example.** The payment provider returns more than forty decline codes. The Payment context’s adapter maps them to four domain outcomes — insufficient funds, card problem, suspected fraud and technical failure — each with a customer message and a retry rule. When a second provider was added, its adapter mapped its own codes to the same four outcomes, and no code outside the adapter changed.

> [!WARNING]
>
> ### Common Pitfall
>
> A thin pass-through called an anti-corruption layer. The layer forwards legacy objects with renamed fields, and the legacy status codes still drive the new context’s logic. Translate meanings into the context’s own model, and let no legacy type cross the layer.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where an anti-corruption layer is implemented.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Inside the consuming context | One consumer of the legacy system | Close to the model it protects; duplicated if more consumers appear |
> | Shared translation service | Several contexts consume the same legacy system | One translation to maintain; a shared component and its own model |
> | In the legacy system (an adapter it exposes) | Legacy team can change it and serve many consumers | Consumers simplified; depends on the legacy team’s capacity |

<a id="sec-tactical-worked-example"></a>

## 9.7 Worked Example — Modeling the Order Aggregate

*In practice:* The ordering team ran a design-level event-storming session (<a href="ch08-strategic-ddd.md#sec-collaborative-modeling">Section 8.5</a>) to model the Order context for the rebuild, then wrote the model in code with the domain expert reviewing names and rules.

**Rules found.** The session identified five true invariants: an order’s lines cannot change after acceptance; only one payment attempt may be in progress; the sum of successful authorizations equals the order total before confirmation; a confirmed order may be cancelled only before shipment; and a rejected order cannot be confirmed. It also found three eventual rules: loyalty points, stock reservation release and customer notification.

**Model.** <a href="#tbl-9-2">Table 9.2</a> records the resulting elements.

<a id="tbl-9-2"></a>



Table 9.2: Tactical model of the Order context

| Element | Kind | Responsibility |
|:---|:---|:---|
| `Order` | Aggregate root | State machine; lines; payment attempts; the five invariants |
| `PaymentAttempt` | Entity inside `Order` | Attempt identifier for idempotency; amount; outcome |
| `OrderLine`, `Money`, `Quantity`, `DeliveryAddress` | Value objects | Validity and arithmetic |
| `PricingService` | Domain service | Price a cart with stacked promotions |
| `Cart.checkout()` | Factory method | Create a valid `Order` in `ACCEPTED` |
| `OrderRepository` | Repository | Load and save whole orders with a version check |
| `OrderAccepted`, `OrderConfirmed`, `OrderRejected`, `OrderCancelled` | Domain events | Trigger eventual rules and integration events |



**Transactions.** Each use case changes one `Order`. Loyalty, stock release and notification run in handlers after commit through the outbox. A retried payment callback with the same `payment_attempt_id` finds the attempt already completed and makes no change, which makes the callback idempotent.

**Concurrency.** During the campaign load test, a payment callback and a customer cancellation occasionally arrived within milliseconds of each other. The version check made one of them fail; the application service reloaded the order and re-ran the command. The rules then treated it as the cancellation of a confirmed order, which is allowed before shipment and voids the authorization. The conflict rate stayed below one in ten thousand commands, which the team recorded as evidence that the aggregate was small enough.

**Time and providers.** Two refinements followed the first months of operation. A delayed cancellation exposed a rule written against processing time; the cancellation rule now compares business times, and the `OrderCancellationRequested` event carries `requestedAt` (<a href="#sec_9_5_4">Section 9.5.4</a>). The payment provider’s decline codes, which had begun to appear in the order logic, were moved behind the anti-corruption layer of the Payment context, so that the `Order` aggregate sees only the four domain outcomes (<a href="#sec_9_6_4">Section 9.6.4</a>).

**States and transitions.** The state machine at the heart of the aggregate was written down before the code, because every consumer and every screen depends on it. An order is created in `ACCEPTED`. When payment authorization starts, it moves to `PAYMENT_PENDING`. A successful authorization moves it to `CONFIRMED`, the pivot of the saga; a decline moves it to `REJECTED` and releases the stock reservation. From `CONFIRMED`, a customer cancellation before shipment moves it to `CANCELLED` and triggers a void or refund; once Fulfilment reports the shipment, the order records its shipment time and refuses cancellation. `REJECTED` and `CANCELLED` are terminal, and a shipped order changes only through the returns process of Customer Care. Every transition is a method on the aggregate that checks the invariants and records a domain event, so the state diagram generated from the code (<a href="ch22-architecture-as-code.md#sec_22_2_5">Section 22.2.5</a>) and this description cannot drift apart without a failing test.

**Alternatives considered.** The aggregate boundary was the main design decision, and two alternatives were recorded with it. A larger aggregate including the customer’s open orders, so that a limit on unpaid orders could be enforced atomically, was rejected: the limit is a soft business rule that can be checked by a query and corrected afterwards, and the larger aggregate would have made every order of a busy customer contend for the same version. Making `PaymentAttempt` an aggregate of its own was also considered, to let Payment update attempts without loading the order; it was rejected because the invariant that successful authorizations sum to the order total binds the attempts to the order and must be checked in one transaction. The record states that the boundary would be revisited if orders with more than about fifty payment attempts became common, which the gift-card feature of <a href="../appendices/appendix-a-worked-cases.md#sec_a_3">Appendix A.3</a> did not change.

**Size and load.** The team measured the aggregate under the campaign load test to confirm the choice. A typical order holds three lines and one payment attempt, and the largest observed held 140 lines from a business customer; loading and saving it took under 5 milliseconds in both cases. At 500 placements per second, each order is changed four or five times over its life, mostly by its own saga, which explains why version conflicts stayed rare.

**Result.** Unit tests of the `Order` aggregate, with no database, cover all five invariants and run in under a second. In the first six months, no invariant violation reached production, compared with eleven incidents in the previous year caused by the old system’s status updates from several code paths.

> [!NOTE]
>
> ### Review Checklist — Tactical Domain Modeling
>
> - The business logic pattern of each context is chosen from its rule complexity and recorded.
> - Domain concepts are value objects, not primitives, and value objects are immutable.
> - Each aggregate is drawn around true invariants, and all changes go through its root.
> - One transaction changes one aggregate; other aggregates are referenced by identity.
> - Business rules live in aggregates, value objects and domain services, not in application services.
> - Domain events are named as business facts and dispatched reliably after commit.
> - Foreign and legacy models reach the context only through anti-corruption layers that translate meaning.
> - Time-dependent rules use business time carried by events, not processing time.
> - Third-party codes and structures are translated into domain outcomes at the adapter.

<a id="sec_9_8"></a>

## 9.8 Chapter Review

<a id="sec_9_8_1"></a>

### 9.8.1 Key Takeaways

- Use tactical patterns only where the rules are complex enough to need them; a transaction script remains the right choice for simple contexts.
- Entities carry a lasting identity, value objects are defined by their attributes; model as values wherever possible and make invalid states unrepresentable.
- An aggregate is the unit of consistency: keep it small, protect true invariants inside it, reference other aggregates by identity and change one aggregate per transaction.
- Rules that belong to no single object go to domain services; factories create aggregates and repositories store them, so the model can be tested without a database.
- Domain events connect aggregates without coupling them; publish them after commit through an outbox and model business time separately from processing time.
- Anti-corruption layers translate legacy and third-party models into the context’s own language and let the legacy model be strangled step by step.

<a id="sec_9_8_2"></a>

### 9.8.2 Review Questions

1.  Which signals justify a domain model, and when is event sourcing a modeling choice rather than a technical one (<a href="#sec-choosing-business-logic">Section 9.1</a>)?
2.  How do you decide whether a rule spanning two objects belongs in one aggregate or is enforced with eventual consistency (<a href="#sec-aggregates">Section 9.3</a>)?
3.  Why should event handlers usually run after commit through an outbox rather than in the same transaction (<a href="#sec-domain-events">Section 9.5</a>)?
4.  In <a href="#sec-tactical-worked-example">Section 9.7</a>, how did the version check resolve a payment callback and a cancellation arriving together, and why was a larger aggregate holding the customer’s open orders rejected?

<a id="sec_9_9"></a>

## 9.9 Further Reading

<!-- library:further-reading ch09 -->

- Evans, E. *Domain-Driven Design: Tackling Complexity in the Heart of Software*. Addison-Wesley,
  2003. Entities, value objects, aggregates, services, factories, repositories and the anti-corruption layer.
- Vernon, V. *Implementing Domain-Driven Design*. Addison-Wesley, 2013. Aggregate design rules, domain events and practical implementation.
- Khononov, V. *Learning Domain-Driven Design*. O’Reilly, 2022. Choosing business logic patterns, including event-sourced domain models.
- Wlaschin, S. *Domain Modeling Made Functional*. Pragmatic Bookshelf, 2018. Modeling with types, value objects and workflows in a functional style.
- Millett, S. and Tune, N. *Patterns, Principles, and Practices of Domain-Driven Design*. Wiley,
  2015. Tactical patterns with worked code and their relation to the strategic patterns.

<!-- /library -->

- *Solutions Architecture Handbook*, [Section 11.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_2): internal structure and domain modeling at solution level.

---

← [8. Strategic Domain-Driven Design](ch08-strategic-ddd.md) · [Contents](../../README.md) · [10. Data Design Inside the System](ch10-data-design.md) →
