← [9. Tactical Domain Modeling](ch09-tactical-domain-modeling.md) · [Contents](../../README.md) · [11. Decomposition and Service Granularity](ch11-decomposition.md) →

<a id="sec-data-design"></a>

# 10. Data Design Inside the System

Data outlives code. A component’s data model, the store it lives in and the way the code reaches it shape performance, consistency and the cost of every later change. This chapter covers data design inside one system or bounded context: choosing data models and storage engines, mapping objects to storage, transactions and consistency, separating reads from writes, event sourcing, caching, and evolving schemas without downtime. The *Solutions Architecture Handbook* covers data architecture across systems in its [Chapter 9](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch09-data-architecture.md), including data platforms, governance and analytics; this chapter stays inside the boundary of a context that owns its data (<a href="ch08-strategic-ddd.md#sec-contexts-to-architecture">Section 8.6</a>).

The data trilogy develops the subject of this chapter in three books. The *Data Governance Handbook* covers policy, privacy and the data lifecycle from [Section 1.1](https://github.com/cesarcastrocuba/handbook-data-governance/blob/read/manuscript/chapters/ch01-data-governance-foundations.md#sec-what-data-governance-is-for). The *Data Architecture Handbook* covers stores, platforms and resilience from [Section 1.1](https://github.com/cesarcastrocuba/handbook-data-architecture/blob/read/manuscript/chapters/ch01-data-architecture-foundations.md#sec-what-data-architecture-decides). The *Data Engineering Handbook* covers pipelines, data products and their operation from [Section 1.1](https://github.com/cesarcastrocuba/handbook-data-engineering/blob/read/manuscript/chapters/ch01-data-engineering-foundations.md#sec-de-lifecycle).

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A new context needs a data model and a storage engine.
> - Queries are slow or complex because one model serves both updates and very different reads.
> - Concurrent updates cause lost data, deadlocks or inconsistent reads.
> - A schema change must be made while the system keeps running.

> [!TIP]
>
> ### Key Takeaway
>
> Choose the data model from the access patterns and consistency the context needs, not from habit. Keep the write model small and consistent, give demanding reads their own models, state the isolation level and consistency of every important operation, and change schemas in backward-compatible steps so that code and data can evolve independently.

<a id="sec-data-models"></a>

## 10.1 Choosing Data Models and Storage Engines

A data model is the shape in which data is stored and queried; a storage engine is the software that stores it. The right choice follows from how the context reads and writes its data. <a href="#fig-10-1">Figure 10.1</a> maps common access patterns to data models.



<a id="fig-10-1"></a>

![Data models chosen from access patterns](../../assets/diagrams/rendered/ch10-data-models.png)

*Figure 10.1: Data models chosen from access patterns*



The data model of one system implements part of a larger set of shared concepts, such as customer, product and order, that the enterprise defines once. Aligning names and identifiers with that model makes integration and reporting cheaper. The *Enterprise Architecture Handbook* describes the enterprise information model in [Section 10.1](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch10-enterprise-information-and-data-architecture.md#sec-enterprise-information-model).

<a id="sec_10_1_1"></a>

### 10.1.1 Data Models and Access Patterns

**Definition.** A data model is the abstraction a store presents: relational tables, documents, key–value pairs, wide columns, graphs, time series or search indexes. An access pattern is a recurring way the application reads or writes data, with its frequency, latency and consistency needs.

**Purpose.** Matching the model to the access patterns makes the common operations simple and fast, and keeps the uncommon ones possible.

**What it includes.** Listing the context’s main access patterns, such as “load an order by identifier with its lines”, “list a customer’s orders by date”, “find products matching text and filters” or “update stock for a product”; estimating volume, read–write ratio and latency targets for each; and choosing a model for each pattern. Relational models suit structured data with relationships, constraints and ad hoc queries. Document models suit aggregates loaded and saved as a whole, with little joining across them. Key–value stores suit lookups by key at high volume. Graph models suit traversal of many relationships. Search indexes suit text and faceted search. Time-series stores suit append-heavy metrics and events (Kleppmann).

**Why it is needed.** Forcing every access pattern into one model leads to complex queries, denormalization by hand and poor performance. Choosing deliberately keeps the data layer simple for what the context does most.

<a id="sec_10_1_2"></a>

### 10.1.2 Choosing a Storage Engine

**Definition.** Choosing a storage engine means selecting the product and configuration that will implement the chosen data model with the required durability, consistency, performance and operability.

**Purpose.** It turns the data model decision into a running system the team can operate and trust.

**What it includes.** Criteria: support for the data model and query patterns; transaction and consistency guarantees; read and write performance at the expected volume; replication, backup and recovery; operational maturity and the team’s skills; licensing and cost; and the platform’s managed offerings. A default per organization, often one relational engine, reduces operational burden; a second engine is added only for an access pattern the default serves poorly, and with a plan for keeping the two consistent. Products are named in decision records only as examples of a category.

**Why it is needed.** Every additional storage engine adds operational effort, failure modes and skills to maintain. Choosing on evidence keeps the number small and each one justified.

<a id="sec_10_1_3"></a>

### 10.1.3 Polyglot Persistence Inside a Context

**Definition.** Polyglot persistence inside a context uses more than one data model or engine for the same context’s data, each serving the access patterns it fits best.

**Purpose.** It lets a context serve, for example, transactional updates from a relational store and full-text search from an index, without compromising either.

**What it includes.** One system of record per piece of data, usually the transactional store; secondary stores derived from it, such as search indexes, caches and read models; a synchronization mechanism, typically events or change data capture, with a known delay; rebuild procedures for each derived store; and monitoring of synchronization lag. Writes go to the system of record only, never to two stores in one operation without a reliable mechanism such as an outbox (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>).

An index of embeddings that a model-backed feature searches is another derived store and follows the same rules. The articles or records it is built from remain the system of record; the index is updated through the same events as the read models and can be rebuilt; and a change or deletion in the source must reach it, because a passage that is no longer valid, or no longer allowed, keeps appearing in answers until it does (<a href="ch25-ai-in-software-architecture.md#sec_25_1_3">Section 25.1.3</a>).

**Why it is needed.** Writing to two stores in one request without coordination leaves them inconsistent whenever one write fails. Designating a system of record and deriving the rest makes inconsistency temporary and recoverable.

Each data model fits a family of access patterns; none is best for all of them.

<a id="tbl-10-1"></a>



Table 10.1: Data models and the access patterns they fit

| Data model | Strong at | Weak at | Typical example |
|:---|:---|:---|:---|
| Relational | Joins, constraints, transactions | Very large, schema-less volumes | Orders and payments |
| Document | Aggregates read and written as a whole | Queries across many documents | Product descriptions |
| Key–value | Very fast lookups by key | Any query other than by key | Sessions and carts |
| Search index | Full-text and faceted search | Being the system of record | Product search |
| Graph | Traversing relationships | Bulk aggregation | Recommendations |



**Example.** The Order context stores orders in a relational database: orders have lines, constraints and transactional updates, and support needs ad hoc queries. Catalogue stores products as documents, because each product is read and written as a whole with variable attributes, and derives a search index for text and faceted queries. Both derived stores can be rebuilt from their system of record.

<a id="sec_10_1_4"></a>

### 10.1.4 Identifiers and Keys

**Definition.** Identifier design is the choice of how entities are identified: natural keys taken from the domain, such as an email address, or surrogate keys generated by the system, such as sequence numbers or universally unique identifiers (UUIDs), and how those identifiers are formatted and exposed.

**Purpose.** Identifiers are among the least reversible data decisions (<a href="ch01-software-architecture-foundations.md#sec_1_2_3">Section 1.2.3</a>). They appear in URLs, messages, logs, partner systems and customer communication, and they determine how records can be created, merged, sharded and referenced across contexts.

**What it includes.** Surrogate keys for entities whose natural attributes can change; natural keys only where the domain guarantees uniqueness and stability. The trade-offs between generation strategies: database sequences are compact and ordered but require a round trip and reveal volume; random UUIDs can be generated anywhere, including by clients for idempotent creation, but are large and fragment indexes; time-ordered identifiers combine generation anywhere with index locality. A distinction between internal and external identifiers: a public identifier, such as an order number shown to customers, may need to be short, readable and non-enumerable, and can differ from the internal key. Typed identifiers in code — `OrderId` rather than a raw string — so that identifiers of different entities cannot be confused (<a href="ch09-tactical-domain-modeling.md#sec_9_2_2">Section 9.2.2</a>). And a rule that identifiers from other contexts are stored as references, never reused as local primary keys.

**Why it is needed.** An identifier format chosen casually in the first sprint is hard to change once it is printed on invoices and stored by partners. Sequential public identifiers reveal business volumes and invite enumeration attacks; identifiers generated only by the database complicate idempotent creation and offline clients; and identifiers shared between contexts couple their life cycles.

**Example.** The Order service uses a time-ordered UUID as the internal key, generated by the application so that the `Idempotency-Key` and the order identifier can be checked before the insert. Customers and partners see a separate order number from a monthly sequence, because finance asked for numbers without gaps. The team recorded the price of that choice: the numbers reveal volume and can be guessed, so every read checks who owns the order, and the sequence is a point of contention at high load. It was replaced before the annual sale for that reason (<a href="ch19-performance-concurrency.md#sec-performance-worked-example">Section 19.6</a>).

<a id="sec_10_1_5"></a>

### 10.1.5 Data for Many Tenants

**Definition.** Multi-tenant data design decides how the data of several customers, or tenants, of one software product are stored and separated: in shared tables, in separate schemas or databases, or in separate deployments.

**Purpose.** It balances cost and simplicity against isolation, performance guarantees and the promises made to tenants about where and how their data live.

**What it includes.** A tenant identifier on every record and in every query, enforced by the data access layer or by row-level security in the database. A model per tenant class, as the table shows. Limits per tenant against noisy neighbours. Keys, backups, restores and deletion per tenant. Tests that try to read another tenant’s data.

<a id="tbl-10-2"></a>



Table 10.2: Tenant data models by tenant class

| Model | Separation | Fits when |
|:---|:---|:---|
| Pool | Shared tables with a tenant identifier | Many small tenants; lowest cost; isolation by code and database policies |
| Bridge | One schema or database per tenant in shared infrastructure | Tenants need separate restore, retention or keys |
| Silo | Separate deployment per tenant | Large tenants with contractual isolation, residency or performance needs |



**Why it is needed.** A missing tenant filter is one of the most damaging defects in software sold to many customers: one query shows one customer another’s data. Choosing the model late is also costly, because moving tenants between models means migrating live data. Many products mix models: pool for small tenants, silo for the few that pay for it. The *Solutions Architecture Handbook* ([Section 11.7](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_7)) covers the solution view, including tenant onboarding and cost per tenant.

**Example.** The retailer’s marketplace stores the catalogues and orders of about 400 sellers. All sellers share tables with a seller identifier, protected by row-level security that the application sets per request. Three large sellers asked for their own keys and separate restores, and moved to separate databases on the same cluster. A nightly test signs in as one seller and tries to read another’s orders through every public query; it has failed once, on a new report, before release.

> [!WARNING]
>
> ### Common Pitfall
>
> Choosing a store for the résumé. A team adopts a new database type for a context whose access patterns a relational store would serve well. It gains operational effort and loses constraints and ad hoc queries. Start from access patterns, and add an engine only when one is clearly served badly.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the primary data model of a context.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Relational | Structured data, relationships, constraints, ad hoc queries | Strong consistency and flexibility; mapping effort for rich objects |
> | Document | Aggregates read and written whole, variable structure | Natural fit for aggregates; weak cross-document queries and constraints |
> | Key–value or wide-column | Very high volume lookups by key | Scale and speed; limited queries and transactions |

<a id="sec-persistence-orm"></a>

## 10.2 Persistence and Object-Relational Mapping

When a domain model meets a relational store, objects must be mapped to tables. The mapping choices decide how much the store constrains the model and where performance problems hide. <a href="#fig-10-2">Figure 10.2</a> shows the mapping between the Order aggregate and its tables.



<a id="fig-10-2"></a>

![Mapping the Order aggregate to relational tables](../../assets/diagrams/rendered/ch10-orm-mapping.png)

*Figure 10.2: Mapping the Order aggregate to relational tables*



<a id="sec_10_2_1"></a>

### 10.2.1 Object-Relational Mapping

**Definition.** Object-relational mapping is the translation between objects in memory and rows in relational tables, done by hand or by a mapping library, usually following the data mapper pattern (<a href="ch07-design-patterns.md#sec-data-source-patterns">Section 7.4</a>).

**Purpose.** It lets the domain model use objects, values and collections while the store uses normalized tables, and it removes repetitive data-access code.

**What it includes.** Mapping aggregates to one root table and child tables; mapping value objects either as columns in the owning table, as serialized structures, or as child tables for collections; mapping identifiers, including domain-generated ones; mapping inheritance, where needed, to single tables, table per class or table per concrete class; mapping optimistic concurrency versions; and deciding which associations load eagerly and which lazily. Mapping configuration lives in the infrastructure layer, keeping annotations or attributes out of the domain classes where the language allows.

**Why it is needed.** Hand-written mapping for every object is repetitive and error-prone, and mapping libraries applied without design leak database structure into the domain. A deliberate mapping achieves the benefits of both.

<a id="sec_10_2_2"></a>

### 10.2.2 Mapping Pitfalls and Performance

**Definition.** Mapping pitfalls are recurring problems caused by the mismatch between object and relational models, most of which appear as performance problems under load.

**Purpose.** Knowing them lets a team design mappings and queries that avoid them, and recognize them quickly in production.

**What it includes.** The select N+1 problem, where loading a list and then each item’s association issues one query per item; loading large object graphs when only a few fields are needed; implicit updates of every loaded object at commit, which can write data the use case did not intend to change; long-lived sessions that accumulate objects and memory; and queries generated by the library that cannot use indexes. Remedies include eager loading for known needs, projections into views for reads, explicit transaction scopes per use case, query logging in development and tests that count queries for critical paths.

**Why it is needed.** Mapping libraries make data access look like in-memory object access, which hides its cost. A screen that is fast with ten records becomes unusable with ten thousand, and the cause is invisible in the code that calls it.

<a id="sec_10_2_3"></a>

### 10.2.3 Persisting Without a Mapper

**Definition.** Persisting without a mapper means writing explicit queries and mapping code by hand, or storing aggregates as documents, instead of relying on a mapping library.

**Purpose.** It gives full control over queries and storage shape for contexts where mapping libraries add more complexity than they remove.

**What it includes.** Lightweight query libraries that map result rows to objects with explicit SQL; aggregates serialized as documents in a document store or in a relational column, with selected fields extracted into indexed columns for queries; event-sourced aggregates stored as event streams (<a href="#sec-event-sourcing">Section 10.5</a>); and repository implementations that hide which approach is used. Explicit SQL is easier to optimize and review; serialized aggregates make loading and saving trivial and make queries across aggregates harder.

**Why it is needed.** Full mapping libraries are not always the best default. Small aggregates, performance-critical paths and teams fluent in SQL often benefit from simpler, explicit persistence, provided the repository boundary keeps the choice local.

**Example.** The `Order` aggregate maps to an `orders` table with a version column and an `order_lines` table; `Money` and `DeliveryAddress` are mapped as columns of the owning row, and payment attempts as a child table. The order-history screen originally loaded each order’s lines lazily and issued 51 queries for 50 orders; it now uses a projection query that returns `OrderSummary` rows in one query. A test asserts the query count for that path.

> [!WARNING]
>
> ### Common Pitfall
>
> Letting the mapper design the domain. Classes acquire public setters, parameterless constructors and bidirectional associations because the mapping library prefers them, and the domain model loses its invariants. Configure the mapper to fit the model, or persist that aggregate explicitly.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a context’s aggregates are persisted.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Full mapping library | Many aggregates, relational store, team familiar with the library | Little repetitive code; hidden queries to watch |
> | Explicit queries with light mapping | Performance-critical or simple persistence; SQL-fluent team | Full control and visibility; more code to write |
> | Serialized aggregate documents | Aggregates loaded whole; few cross-aggregate queries | Trivial load and save; limited querying and constraints |

<a id="sec-transactions"></a>

## 10.3 Transactions, Isolation and Consistency

Transactions make groups of changes atomic and isolate them from concurrent work. Their guarantees are often misunderstood, and the default settings rarely match what a design assumes. <a href="#fig-10-3">Figure 10.3</a> shows isolation levels and the anomalies each prevents.



<a id="fig-10-3"></a>

![Isolation levels and the anomalies they prevent](../../assets/diagrams/rendered/ch10-isolation.png)

*Figure 10.3: Isolation levels and the anomalies they prevent*



<a id="sec_10_3_1"></a>

### 10.3.1 Transaction Boundaries

**Definition.** A transaction boundary is the set of reads and writes that a store executes atomically: all succeed or none do.

**Purpose.** It ensures that the system never stores a partial change, such as an order without its lines or a payment recorded against no order.

**What it includes.** One transaction per use case and per aggregate (<a href="ch09-tactical-domain-modeling.md#sec-aggregates">Section 9.3</a>), started and committed by the application service or unit of work; no remote calls inside a transaction, because they hold locks while waiting and cannot be rolled back; short transactions, measured in milliseconds; and explicit handling of commit failures, including retries for transient errors where the operation is idempotent. Multi-step business processes that span aggregates or systems use separate transactions coordinated by events or sagas (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>), not one long transaction.

**Why it is needed.** Transactions that are too broad hold locks, cause deadlocks and fail under load; transactions that are too narrow allow partial updates. Aligning them with aggregates and use cases gives both correctness and throughput.

<a id="sec_10_3_2"></a>

### 10.3.2 Isolation Levels and Anomalies

**Definition.** An isolation level defines which effects of concurrent transactions one transaction may observe. Common levels are read committed, snapshot isolation or repeatable read, and serializable.

**Purpose.** Choosing the level deliberately prevents the anomalies that the business cannot tolerate, without paying for stronger isolation than needed.

**What it includes.** Knowledge of the anomalies: dirty reads, non-repeatable reads, lost updates, write skew and phantoms. Read committed, the default of many engines, prevents dirty reads but allows lost updates and write skew. Snapshot isolation prevents non-repeatable reads and, in many engines, lost updates, but still allows write skew. Serializable prevents all of them, at a cost in throughput or retries (Kleppmann). Remedies at lower levels include optimistic version checks, explicit locking of the rows a decision depends on, and constraints that the store enforces, such as unique indexes. The exact guarantees vary by engine and must be checked in its documentation.

**Why it is needed.** Designs often assume serializable behavior while running at read committed. Anomalies then appear only under concurrency, for example two customers both reserving the last item, and are very hard to reproduce.

<a id="sec_10_3_3"></a>

### 10.3.3 Consistency Beyond One Transaction

**Definition.** Consistency beyond one transaction is the set of guarantees a system offers when data is changed in several transactions, stores or replicas, ranging from strong to eventual.

**Purpose.** It makes explicit what a user or another component can observe after a change, so that the design and the user experience match.

**What it includes.** Read-your-writes consistency, so that a user sees their own change immediately, often by reading from the primary after a write; monotonic reads, so that a user does not see data go backwards when reads hit different replicas; eventual consistency for derived data, with a stated typical and maximum delay; and idempotent, ordered processing of events that propagate changes. User interfaces are designed for the chosen guarantees, for example by showing “processing” states rather than stale data.

**Why it is needed.** Replicas, caches and read models all introduce delays. Without stated guarantees, users see their changes disappear and reappear, and support teams receive reports of defects that are actually design gaps.

**Example.** The Order context runs at read committed. Optimistic versions on `Order` prevent lost updates. The count of sellable stock, where two orders could both take the last item, uses a conditional update that decrements it only if enough remains, enforced by the database in one statement. After placing an order, the customer’s order page reads from the primary for thirty seconds to guarantee read-your-writes; later reads use a replica.

> [!WARNING]
>
> ### Common Pitfall
>
> Check-then-act at read committed. The code reads the stock level, checks it is sufficient and then writes the reservation in a separate statement. Two concurrent requests both pass the check. Use a conditional update, a constraint, a lock on the row or a stronger isolation level for decisions that depend on what was read.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a decision that depends on current data is protected.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Optimistic version check | Conflicts are rare; aggregate-level decisions | High throughput; retries on conflict |
> | Conditional update or constraint | Simple numeric or uniqueness rules | Enforced by the store atomically; limited to expressible rules |
> | Serializable isolation or row locks | Complex rules where conflicts are frequent or costly | Strongest guarantees; lower throughput and possible deadlocks |

<a id="sec-cqrs"></a>

## 10.4 CQRS and Read Models

Command–query responsibility segregation separates the model used to change data from the models used to read it. <a href="#fig-10-4">Figure 10.4</a> shows a write model and two read models fed by events.



<a id="fig-10-4"></a>

![Command side, events and read models in CQRS](../../assets/diagrams/rendered/ch10-cqrs.png)

*Figure 10.4: Command side, events and read models in CQRS*



<a id="sec_10_4_1"></a>

### 10.4.1 Separating Commands and Queries

**Definition.** CQRS is a pattern in which commands, which change state, are handled by a write model designed for enforcing rules, and queries, which return data, are handled by one or more read models designed for the shape of each query.

**Purpose.** It lets the write model stay small and focused on invariants, while reads are fast and simple because their data is already in the shape the screen or API needs.

**What it includes.** A spectrum of separation: separate query code over the same tables, which is light and often enough; separate read tables or views in the same store, updated in the same or a following transaction; and separate read stores, such as a search index or a document store, updated asynchronously from events. Commands return little, often only an identifier or an acknowledgement; queries never change state.

**Why it is needed.** A single model that serves both rich business rules and many different queries compromises both: aggregates acquire fields only screens need, and queries must assemble data from models designed for something else.

<a id="sec_10_4_2"></a>

### 10.4.2 Building and Maintaining Read Models

**Definition.** A read model is a denormalized representation of data for a specific query or group of queries, built and kept up to date from the write model’s changes.

**Purpose.** It makes queries simple and fast, and it allows each read model to use the store and shape best suited to its access pattern.

**What it includes.** Projections that consume domain or integration events, or change data capture, and update the read model; idempotent projection logic, because events may be redelivered; tracking of the last processed position; the ability to rebuild a read model from scratch by replaying events or reloading from the system of record; monitoring of lag between write and read models; and user-interface handling of that lag. Read models owned by one context may combine data from other contexts’ events, as in the support read model of <a href="ch06-modularity.md#sec-module-communication">Section 6.4</a>.

**Why it is needed.** Read models that cannot be rebuilt become a second system of record that drifts from the first. Designing them as disposable, derived data keeps them trustworthy.

<a id="sec_10_4_3"></a>

### 10.4.3 When CQRS Is Worth It

**Definition.** Deciding whether CQRS is worth it means weighing its benefits for reads and for the write model against the cost of separate models, synchronization and eventual consistency.

**Purpose.** It prevents both the overuse of CQRS in simple contexts and its omission where reads and writes have truly divergent needs.

**What it includes.** Signals for CQRS: reads far outnumber writes and need very different shapes; queries join many aggregates or contexts; read performance targets cannot be met from the write model; or the write model is event-sourced, which requires projections anyway. Signals against: simple create-read-update-delete screens; a small team; a need for immediate consistency on every read. Light CQRS, with separate query code over the same tables, captures much of the benefit at little cost and is a sensible default for domain-model contexts.

**Why it is needed.** Full CQRS with separate stores and asynchronous projections adds real complexity. Applied everywhere, it slows development; applied where needed, it solves performance and modeling problems that are otherwise hard.

**Example.** The Order context uses light CQRS for most queries: query services read from the same tables with projections into view objects. The customer’s order-history page, with millions of rows and filters, uses a separate read table updated from order events within a second. The support dashboard, which combines orders, payments and customer data, uses a read model in a document store fed by integration events from three contexts.

> [!WARNING]
>
> ### Common Pitfall
>
> Reading your own write from an asynchronous read model. After placing an order, the confirmation page queries a read model that has not yet received the event, and the order appears missing. Return the needed data from the command, read from the write model for the immediate follow-up, or show a pending state.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how far to separate reads from writes.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Separate query code, same tables | Domain-model context with moderate read needs | Simpler aggregates and fast queries; same store limits |
> | Read tables updated synchronously | Heavy reads that need consistency with writes | Fast queries, consistent; slower writes |
> | Separate read stores updated by events | Very different read shapes or volumes; cross-context views | Best read performance; eventual consistency and rebuilds |

<a id="sec-event-sourcing"></a>

## 10.5 Event Sourcing

Event sourcing stores the history of changes as the primary record and derives current state from it. <a href="ch09-tactical-domain-modeling.md#sec-choosing-business-logic">Section 9.1</a> discussed when the business needs that history; this section covers how to build it. <a href="#fig-10-5">Figure 10.5</a> shows the elements of an event-sourced context.



<a id="fig-10-5"></a>

![Event store, aggregate rehydration, projections and snapshots](../../assets/diagrams/rendered/ch10-event-sourcing.png)

*Figure 10.5: Event store, aggregate rehydration, projections and snapshots*



<a id="sec_10_5_1"></a>

### 10.5.1 Event Stores and Streams

**Definition.** An event store is an append-only store of events organized into streams, usually one stream per aggregate instance, with ordering within each stream and optimistic concurrency on append.

**Purpose.** It provides the durable, ordered history from which aggregates are rebuilt and read models are projected.

**What it includes.** Appending new events to a stream with an expected version, which rejects concurrent writers; reading a stream to rebuild an aggregate; subscribing to all events, or to a category, in a global order for projections; immutable events that are never updated or deleted in place; and a choice of implementation, either a dedicated event store or a table in a relational or document database with an append-only discipline. Personal data in events requires a strategy for deletion requests, such as keeping it in a separate store referenced from events or encrypting it with a per-subject key that can be destroyed.

**Why it is needed.** Without a reliable, ordered, concurrency-safe store, an event-sourced system loses or reorders history, and its current state becomes untrustworthy.

<a id="sec_10_5_2"></a>

### 10.5.2 Rehydration, Snapshots and Projections

**Definition.** Rehydration rebuilds an aggregate’s state by applying its events in order; a snapshot stores the state at a given version to shorten rehydration; a projection consumes events to build a read model.

**Purpose.** These mechanisms make an event-sourced system usable: aggregates load quickly, and every query is served from a model built for it.

**What it includes.** Event-application functions on each aggregate that change state without side effects or validation, because events record facts that already happened; snapshots taken every N events for aggregates with long streams, treated as a cache that can be discarded; projections for every query need, rebuilt by replaying from the start when their logic changes; and monitoring of projection lag and failures. Most aggregates have short streams and need no snapshots.

**Why it is needed.** Without projections, an event-sourced system cannot answer ordinary queries. Without the discipline of side-effect-free rehydration, replaying history sends emails or charges payments a second time.

<a id="sec_10_5_3"></a>

### 10.5.3 Evolving Events

**Definition.** Event evolution is the set of techniques for changing event schemas while old events, which cannot be changed, remain in the store.

**Purpose.** It lets the model and its events change over years without losing the ability to replay history.

**What it includes.** Additive changes that old code ignores and new code defaults; versioned event types, such as `PaymentAuthorized.v2`, with upcasters that convert old versions to the current one when reading; weak schemas that tolerate missing and extra fields; avoiding events that carry large, volatile structures; and, rarely, copy-and-transform migrations of a whole stream into a new one, treated as a major operation.

**Why it is needed.** In a state-based system, a schema migration rewrites data once. In an event-sourced system, every version ever written stays forever. Without an evolution strategy, the model freezes or replay breaks.

**Example.** The Payment context’s ledger is event-sourced, with one stream per payment. Events include `AuthorizationRequested`, `PaymentAuthorized`, `PaymentCaptured` and `RefundIssued`. A projection builds the finance reconciliation view; another builds the customer-service payment timeline. When the team added the provider’s fee to `PaymentCaptured`, it introduced `v2` with an upcaster that sets the fee to unknown for old events, so that replay still works.

> [!WARNING]
>
> ### Common Pitfall
>
> Side effects during replay. An aggregate’s event handler sends a notification or calls a provider when it applies an event. Rebuilding a projection or rehydrating the aggregate repeats those effects for every historical event. Keep event application pure, and perform side effects in separate handlers that track what they have already processed.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how an event-sourced context changes an event schema.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Additive change with defaults | New optional information | Simple; old events lack the new data |
> | New version with upcaster | Meaning or structure changes | Replay works with one current model; upcasters to maintain |
> | Stream migration (copy and transform) | Fundamental model change, rarely | Clean new history; risky, large operation |

<a id="sec-caching"></a>

## 10.6 Caching

Caching keeps copies of data closer to where it is used, to reduce latency and load. It is also one of the main sources of stale data and subtle defects. <a href="#fig-10-6">Figure 10.6</a> shows the cache placements and strategies discussed here.



<a id="fig-10-6"></a>

![Cache placements and update strategies](../../assets/diagrams/rendered/ch10-caching.png)

*Figure 10.6: Cache placements and update strategies*



<a id="sec_10_6_1"></a>

### 10.6.1 Cache Placement and Strategies

**Definition.** Cache placement is where a cache sits: in the client, at the edge, in the process, or in a shared cache service. A cache strategy is how data enters and leaves it: cache-aside, read-through, write-through or write-behind.

**Purpose.** These choices determine how much latency and load the cache removes and how stale the cached data can become.

**What it includes.** In-process caches, fastest but duplicated per instance and inconsistent between them; shared caches, consistent across instances but adding a network hop and a dependency; edge and client caches for public, cacheable responses (<a href="ch13-front-end-architecture.md#sec-front-end-performance">Section 13.7</a>). Cache-aside, where the application reads the cache and loads from the store on a miss, is the most common strategy; read-through and write-through delegate this to the cache layer; write-behind writes to the cache first and to the store later, which risks data loss. Each cached item has a key design and a size budget.

**Why it is needed.** A cache placed or filled without design adds complexity without removing the bottleneck, or removes it at the cost of correctness. Placement and strategy follow from the access pattern and the tolerable staleness.

<a id="sec_10_6_2"></a>

### 10.6.2 Invalidation and Consistency

**Definition.** Cache invalidation is the removal or refresh of cached data when the underlying data changes; cache consistency is the guarantee about how stale cached data may be.

**Purpose.** It keeps users and components from acting on outdated data beyond what the business accepts.

**What it includes.** Time-to-live expiry, simple and bounded, with the staleness limit equal to the expiry time; event-driven invalidation, where change events remove or update entries, which is fresher but can miss events; versioned keys, where a new version of the data gets a new key; protection against stampedes when a popular entry expires and many requests load it at once, through request coalescing or early refresh; and a rule that decisions with financial or safety impact read from the system of record, not from a cache.

**Why it is needed.** Stale caches cause some of the most confusing defects: prices that differ between pages, permissions that persist after revocation. Stated staleness limits and invalidation paths make caching predictable.

**Example.** Catalogue product pages are cached at the edge for five minutes and in a shared cache for one minute, invalidated by `ProductChanged` events. Prices are not cached at the edge, because promotions change at precise times; the Pricing module caches computed price lists in process for thirty seconds and refreshes them on promotion events. The order total is always computed from the system of record when an order is placed (<a href="ch03-quality-attribute-tactics.md#sec-tactics-worked-example">Section 3.8</a>).

<a id="sec_10_6_3"></a>

### 10.6.3 Caches Under Load: Stampedes and Hot Keys

**Definition.** A cache stampede occurs when many requests miss the cache for the same key at the same moment — typically when a popular entry expires — and all of them hit the underlying store at once. A hot key is a single entry that receives a disproportionate share of traffic, concentrating load on one cache node or one database row.

**Purpose.** Caches are introduced to protect the store, but under peak load they can turn a single expiry into a burst that the store cannot absorb. Designing for stampedes and hot keys keeps the cache protective exactly when it matters.

**What it includes.** Request coalescing, so that only one request recomputes a missing entry while others wait for its result or receive the previous value. Stale-while-revalidate, in which an expired entry continues to be served for a short period while a background refresh runs. Jittered expiry times, so that entries loaded together do not expire together. Proactive refresh of known hot entries before they expire, for example the product pages of a campaign. Local in-process caches in front of a shared cache for the hottest keys, with short lifetimes. And measurement: hit ratio per key class, load on the store after expiries and the latency of recomputation, so that the cache’s protection is observed rather than assumed (<a href="ch19-performance-concurrency.md#sec_19_3_2">Section 19.3.2</a>).

**Why it is needed.** Stampedes cause some of the most surprising outages: the system works at peak until a popular entry expires, and then the database is overwhelmed within seconds. Because the trigger is a timer rather than a change, the incident is hard to connect to its cause without these signals.

**Example.** At the start of the annual sale, the campaign landing page’s product list expired from the shared cache and two thousand requests per second recomputed it, saturating the Catalogue database. The team added request coalescing and stale-while-revalidate with a thirty-second grace period, and pre-warmed campaign entries five minutes before the sale. At the next campaign the store saw one recomputation per entry per expiry.

> [!WARNING]
>
> ### Common Pitfall
>
> Caching as a fix for an unexplained slow query. A cache is added in front of a slow query without understanding why it is slow. Cache misses are still slow, invalidation is added later in a hurry, and stale data appears. Fix the query or its index first, and cache only data whose staleness is acceptable.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how cached data is kept fresh.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Time-to-live only | Staleness up to the expiry is acceptable | Simple and bounded; data may be stale for the full period |
> | Event-driven invalidation plus time-to-live | Fresh data needed, changes are published | Fresher; depends on event delivery, with expiry as a safety net |
> | No cache, read from the system of record | Decisions with financial or safety impact | Always correct; higher load and latency |

<a id="sec-schema-evolution"></a>

## 10.7 Schema Evolution and Data Migration

Schemas change as the model changes. Doing so without downtime requires that old and new code work with the data at the same time. <a href="#fig-10-7">Figure 10.7</a> shows the expand-and-contract sequence.



<a id="fig-10-7"></a>

![Expand and contract: changing a schema while the system runs](../../assets/diagrams/rendered/ch10-expand-contract.png)

*Figure 10.7: Expand and contract: changing a schema while the system runs*



<a id="sec_10_7_1"></a>

### 10.7.1 Backward-Compatible Schema Changes

**Definition.** A backward-compatible schema change is one that the currently deployed code can continue to use after it has been applied.

**Purpose.** It decouples schema deployment from code deployment, so that each can be rolled out and rolled back independently and without downtime (<a href="ch03-quality-attribute-tactics.md#sec-deployability-operability">Section 3.6</a>).

**What it includes.** Additive changes that are safe: new tables, new nullable columns or columns with defaults, new indexes created without long locks. Unsafe changes broken into steps: renaming a column becomes add, copy, switch reads, switch writes, drop; changing a type becomes a new column with a conversion; making a column required becomes add with default, backfill, then add the constraint. Migrations are versioned, applied automatically by the pipeline, and tested against a copy of production-sized data so that their locking and duration are known before release.

**Why it is needed.** A schema change that breaks the running code forces downtime or a coordinated, all-at-once release, which defeats progressive delivery and makes rollback impossible.

<a id="sec_10_7_2"></a>

### 10.7.2 Data Migrations and Backfills

**Definition.** A data migration transforms existing data to fit a new model; a backfill populates a new structure from existing data.

**Purpose.** It brings existing data into the new shape while the system continues to serve requests, without long locks or inconsistent intermediate states.

**What it includes.** Batches small enough to avoid long locks and replication lag; idempotent batch logic that can be restarted; throttling under load; dual writes from the application to old and new structures during the transition, or change data capture; verification that compares old and new data before reads switch; and a clear end state, after which the old structure is removed. Large backfills run as separate jobs, not inside deployment migrations.

**Why it is needed.** A single migration statement over millions of rows can lock tables, fill logs and stall replicas, turning a routine release into an incident. Batched, verifiable migrations make data changes routine.

<a id="sec_10_7_3"></a>

### 10.7.3 Testing Migrations and Data Quality

**Definition.** Migration testing verifies that schema changes and data transformations apply correctly, finish within acceptable time and leave the data valid; data quality checks verify that stored data continues to satisfy the model’s rules.

**Purpose.** It finds failed or slow migrations, and data that violates the model, before they reach production, where they are expensive to repair.

**What it includes.** Running every migration in the pipeline against an empty database and against a masked or synthetic copy of production-sized data, measuring duration and locks; testing that the previous code version still works against the migrated schema, which proves backward compatibility; round-trip tests that load aggregates written before the change; automated checks of invariants in stored data, such as orders without lines or payments without orders, run regularly and alerting on violations; and a rehearsed procedure for restoring data from backup if a migration corrupts it.

**Why it is needed.** Data defects persist after the code that caused them is fixed. Data written incorrectly last month still breaks reports and rules today. Testing migrations and checking data quality turns silent corruption into visible, early failures.

**Example.** The Order context replaced a free-text `delivery_address` column with structured address columns. Release one added the new columns. Release two wrote both and read the new ones with a fallback. A backfill job parsed and copied two million addresses in batches of 5,000 over two nights, logging forty that needed manual correction. Release three stopped writing the old column, and a month later release four dropped it. No release required downtime, and each could be rolled back.

> [!WARNING]
>
> ### Common Pitfall
>
> A destructive migration in the same release as the code change. The release renames a column and deploys code that uses the new name. During the rollout, old instances fail, and rolling back the code does not restore the column. Separate expanding changes, code changes and contracting changes into different releases.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how existing data reaches a new structure.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Batched backfill job | Large data, simple transformation | Controlled load and restartable; transition period with two structures |
> | Dual writes from the application | Ongoing changes must reach both structures during transition | Both stay current; extra code until contraction |
> | Migration during a maintenance window | Small data or downtime acceptable | Simple; unavailable during the window |

<a id="sec-data-worked-example"></a>

## 10.8 Worked Example — Data Design for Ordering and Search

*In practice:* The rebuild of the checkout needed a data design for the Ordering context and for the product search that the old system served with slow `LIKE` queries.

**Access patterns.** The team listed the access patterns and their targets, summarized in Table 10.3.

<a id="tbl-10-3"></a>



Table 10.3: Access patterns and data design decisions for the checkout

| Access pattern | Volume and target | Model and store | Consistency |
|:---|:---|:---|:---|
| Place and change an order | 500 per second peak; p99 \< 2 s end to end | Relational, `Order` aggregate tables | Transactional; optimistic versions |
| Reduce the count of sellable stock | Same as placing | Relational, conditional update | Atomic in one statement |
| Customer order history | 2,000 per second; p95 \< 200 ms | Read table from order events | Eventual, \< 1 s; read-your-writes for 30 s |
| Product search with filters | 3,000 per second; p95 \< 150 ms | Search index derived from Catalogue | Eventual, \< 1 min |
| Payment ledger | 600 events per second, the provider’s limit; captures wait behind authorizations | Event-sourced streams | Per-stream ordering; projections for finance |



**Design.** Ordering keeps one relational schema as system of record, with the outbox table in the same schema so that events are written in the order’s transaction. A projection builds the history read table. Catalogue publishes `ProductChanged` events, and a search projection updates the index. Payment is event-sourced, as described in Section 10.5.

**Stock at placement.** Ordering keeps a count of sellable units per item, fed by Inventory’s stock events. The placement transaction reduces it with a conditional update, and an item known to be sold out is refused at once with `409` (Section 12.7). The reservation itself is made by Inventory in the saga (Section 15.7), and Inventory stays the authority on stock.

**Identifiers and caching.** Two further decisions were recorded. Order identifiers were generated by the application as time-ordered UUIDs, with a separate customer-facing order number, so that creation could be idempotent and no partner would depend on the internal key (Section 10.1.4). The product search results were cached for popular queries with request coalescing and jittered expiry, after a load test reproduced a stampede on the most popular campaign query (Section 10.6.3).

**Verification.** A load test at peak confirmed the targets. A chaos test stopped the search projection for ten minutes; search served slightly stale results, and the projection caught up in two minutes after restart. A rebuild test recreated the history read table from events in forty minutes, which the team recorded as its recovery time for that read model.

**Alternatives considered.** Each store choice was recorded with the option it displaced. A document store for orders was proposed because an order and its lines are read together; it was rejected because the count of sellable stock and the order had to be written with the outbox in one transaction, and because the team’s operational skills and the existing backups were relational. Full-text search inside the relational database was tried first for product search; it met the latency target for simple queries but not for faceted filters at 3,000 queries per second, so a dedicated search index derived from Catalogue events was adopted. Event sourcing for orders, discussed in Section 7.7, was kept for the Payment ledger only, where the history of authorizations, captures and refunds is the record finance needs.

**Recovery and retention.** The data design also stated what happens when something is lost, with figures for each store. The Ordering database is the system of record: it is backed up continuously with point-in-time recovery, a recovery point objective of five minutes and a recovery time objective of one hour, and a restore is rehearsed every quarter on a copy. The history read table and the search index are derived and are not backed up; they are rebuilt from events, in forty minutes and about two hours respectively. The broker’s thirty-day retention bounds how far back a rebuild can start without the system of record, so a rebuild that must reach further back starts from a snapshot taken from the system of record and then replays the broker. Order data is kept for the period required by tax law, and personal data in closed orders is pseudonymized after twenty-four months.

**Sizing.** The figures that sized the stores were recorded with the design, so that growth can be compared with them. At the design peak of 500 placements per second the database receives about 2,500 writes per second, including order lines, reservations and outbox rows. A year of orders, about thirty million, occupies about 180 gigabytes with indexes, and the outbox table stays below a few thousand rows because published rows are cleaned up hourly (Section 15.7).

**Result.** Product search latency fell from seconds to under 100 milliseconds at the 95th percentile. No lost update or double reservation was observed in the first quarter, and two schema changes were released with expand-and-contract without downtime.

> [!NOTE]
>
> ### Review Checklist — Data Design
>
> - Access patterns are listed with volume, latency and consistency targets.
> - Each piece of data has one system of record; derived stores can be rebuilt.
> - Transactions are per use case and aggregate, short, and contain no remote calls.
> - The isolation level is known, and decisions that depend on reads are protected against anomalies.
> - Read models and caches state their staleness, and the user interface handles it.
> - Event-sourced contexts keep event application pure and have an event evolution strategy.
> - Schema changes are backward compatible, staged with expand and contract, and tested on realistic data.
> - Identifiers are chosen deliberately, typed in code, and public identifiers are not enumerable.
> - Hot cache entries are protected against stampedes with coalescing, jittered expiry or early refresh.

## 10.9 Chapter Review

### 10.9.1 Key Takeaways

- Choose the data model and storage engine from the context’s read and write access patterns, and keep identifiers under the application’s control.
- Object-relational mapping decides how much the store constrains the model; most performance problems hide in its defaults, so measure the queries it issues.
- Transactions and isolation levels rarely guarantee what a design assumes; protect decisions on current data with version checks, conditional updates or constraints.
- CQRS and read models pay off when reads and writes have different shapes or loads; event sourcing adds history at the cost of evolving events and projections.
- A cache trades freshness for latency and load; decide how each cached value is kept fresh and guard against stampedes and hot keys.
- Evolve schemas with backward-compatible expand-and-contract steps and batched backfills, so old and new code can run against the same data.

### 10.9.2 Review Questions

1.  Which access patterns favour a relational model over a document model, and why did the Ordering context keep a relational store (Section 10.1 and Section 10.8)?
2.  Which anomalies, such as lost updates, can occur below serializable isolation, and how would you protect a stock reservation from them (Section 10.3)?
3.  When is full CQRS with separate read stores worth its cost, and when is separate query code over the same tables enough (Section 10.4)?
4.  Why is renaming a column in the same release as the code change a destructive migration, and how would expand and contract avoid it (Section 10.7)?

## 10.10 Further Reading

<!-- library:further-reading ch10 -->

- Kleppmann, M. *Designing Data-Intensive Applications*. O’Reilly, 2017. Data models, storage engines, transactions and isolation anomalies, replication, and derived data.
- Fowler, M. *Patterns of Enterprise Application Architecture*. Addison-Wesley, 2002. Data mapper, unit of work, identity map, lazy load and offline concurrency.
- Khononov, V. *Learning Domain-Driven Design*. O’Reilly, 2022. Event-sourced domain models and CQRS.
- Ambler, S. and Sadalage, P. *Refactoring Databases: Evolutionary Database Design*. Addison-Wesley,
  2006. Evolutionary schema changes and transition periods.
- Young, G. *Versioning in an Event Sourced System*. Leanpub. Techniques for evolving events.
- Kleppmann, M. and Riccomini, C. *Designing Data-Intensive Applications*, 2nd ed. O’Reilly Media,
  2026. The revised edition, covering storage engines, replication, transactions and stream processing.
- Petrov, A. *Database Internals*. O’Reilly, 2019. How storage engines and distributed databases work, behind the choices of <a href="#sec-data-models">Section 10.1</a>.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 9](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch09-data-architecture.md): data architecture across systems, including data platforms, governance and analytics.
- <a href="#sec-data-models">Section 10.1</a> in the data trilogy: *Data Architecture Handbook*, [Section 3.1, Access Patterns First](https://github.com/cesarcastrocuba/handbook-data-architecture/blob/read/manuscript/chapters/ch03-choosing-data-stores.md#sec-access-patterns-first) and [Section 3.2, The Families of Databases](https://github.com/cesarcastrocuba/handbook-data-architecture/blob/read/manuscript/chapters/ch03-choosing-data-stores.md#sec-families-of-databases).
- <a href="#sec-persistence-orm">Section 10.2</a> in the data trilogy: *Data Engineering Handbook*, [Section 3.3, Mappers and Query Builders](https://github.com/cesarcastrocuba/handbook-data-engineering/blob/read/manuscript/chapters/ch03-working-with-databases-from-code.md#sec-mappers-query-builders).
- <a href="#sec-transactions">Section 10.3</a> in the data trilogy: *Data Architecture Handbook*, [Section 10.3, Consistency Models and Consensus](https://github.com/cesarcastrocuba/handbook-data-architecture/blob/read/manuscript/chapters/ch10-distributed-data-systems.md#sec-consistency-models-consensus).
- <a href="#sec-caching">Section 10.6</a> in the data trilogy: *Data Architecture Handbook*, [Section 8.5, In-Memory Databases and Caches](https://github.com/cesarcastrocuba/handbook-data-architecture/blob/read/manuscript/chapters/ch08-time-series-search-ledger-and-in-memory-stores.md#sec-in-memory-databases-caches).
- <a href="#sec-schema-evolution">Section 10.7</a> in the data trilogy: *Data Engineering Handbook*, [Section 3.4, Schema Migrations](https://github.com/cesarcastrocuba/handbook-data-engineering/blob/read/manuscript/chapters/ch03-working-with-databases-from-code.md#sec-schema-migrations) and [Section 2.5, Schemas and Registries](https://github.com/cesarcastrocuba/handbook-data-engineering/blob/read/manuscript/chapters/ch02-data-formats-serialization.md#sec-schemas-registries).

---

← [9. Tactical Domain Modeling](ch09-tactical-domain-modeling.md) · [Contents](../../README.md) · [11. Decomposition and Service Granularity](ch11-decomposition.md) →
