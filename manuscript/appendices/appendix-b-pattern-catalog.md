← [Appendix A — Worked Cases on the Reference Scenario](appendix-a-worked-cases.md) · [Contents](../../README.md) · [Appendix C — Code and Architecture Smell Catalog](appendix-c-smell-catalog.md) →

<a id="sec_app_b"></a>

# Appendix B — Design and Architecture Pattern Catalog

This catalog lists the patterns used in the handbook in one place, grouped by the level at which they act: from the shape of a whole system down to object design, then by concern. Each entry states the problem the pattern addresses, the main trade-off it introduces and the section that explains it. The catalog is a lookup aid, not a menu; <a href="../chapters/ch07-design-patterns.md#sec-pattern-concepts">Section 7.1</a> explains why a pattern is chosen for a problem and a context, and why the same structure applied without that problem is an anti-pattern. Patterns that act across systems — integration platforms, cloud deployment, platform engineering — are catalogued in the Solutions Architecture Handbook.

**Reading an entry.** The *problem* column names the force that makes the pattern useful; when that force is absent, the pattern is usually unnecessary. The *trade-off* column names what the pattern costs, which is the first thing a reviewer should check has been accepted deliberately. Section numbers point to the unit where the pattern is defined and its pitfalls are discussed.

<a id="sec_b_1"></a>

## B.1 Architectural Styles

<a id="tbl-b-1"></a>



Table B.1: Architectural style patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Layered architecture | Separate presentation, application, domain and persistence concerns | Changes to one feature cut across every layer; layers become pass-through | <a href="../chapters/ch04-architectural-styles.md#sec_4_2_1">4.2.1</a> |
| Pipes and filters | Process data in independent, composable steps | Poor fit for interactive, stateful workflows; overhead per step | <a href="../chapters/ch04-architectural-styles.md#sec_4_3_1">4.3.1</a> |
| Microkernel (plug-in) | Extend a stable core with independently developed features | Plug-in contract must stay stable; core becomes a bottleneck if it grows | <a href="../chapters/ch04-architectural-styles.md#sec_4_3_2">4.3.2</a> |
| Modular monolith | Domain-aligned boundaries with one deployment and one transaction space | Boundaries erode unless enforced; one deployment unit for all | <a href="../chapters/ch04-architectural-styles.md#sec_4_4_1">4.4.1</a> |
| Service-based architecture | A few coarse-grained services, often over a shared database | Shared data limits independent change; moderate operational cost | <a href="../chapters/ch04-architectural-styles.md#sec_4_4_2">4.4.2</a> |
| Event-driven (broker or mediator) | Decouple producers from consumers; react to change asynchronously | Harder to follow flows and to guarantee ordering and consistency | <a href="../chapters/ch04-architectural-styles.md#sec_4_5_1">4.5.1</a> |
| Space-based architecture | Remove the database as a bottleneck for extreme, variable load | In-memory data grids, complex consistency and high cost | <a href="../chapters/ch04-architectural-styles.md#sec_4_5_2">4.5.2</a> |
| Microservices | Independent deployment, scaling and ownership of fine-grained services | Distribution costs: network failure, data consistency, operations | <a href="../chapters/ch04-architectural-styles.md#sec_4_6_1">4.6.1</a> |
| Serverless functions | Event-triggered code with no server management and fine-grained scaling | Cold starts, execution limits, vendor coupling, distributed debugging | <a href="../chapters/ch04-architectural-styles.md#sec_4_6_2">4.6.2</a> |



<a id="sec_b_2"></a>

## B.2 Domain-Centric Structures

<a id="tbl-b-2"></a>



Table B.2: Domain-centric structure patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Dependency rule | Keep business policy independent of frameworks, databases and delivery | Mapping code and interfaces at each boundary | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_1_1">5.1.1</a> |
| Ports and adapters (hexagonal) | Isolate the application from every external technology, on both sides | More interfaces and wiring; over-engineered for simple CRUD | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_2_1">5.2.1</a> |
| Onion and clean architecture | Concentric rings with use cases as the unit of application logic | Ceremony when every request crosses every ring | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_3_1">5.3.1</a> |
| Vertical slice architecture | Organize code by feature so that a change stays in one place | Duplication across slices; shared rules need a domain core | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_4_1">5.4.1</a> |
| Functional core, imperative shell | Make decisions pure and testable; push effects to the edge | Requires decisions to be expressed as data; unfamiliar to some teams | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_5_1">5.5.1</a> |
| Composition root | Wire the whole object graph in one place at start-up | One place that knows every concrete type | <a href="../chapters/ch02-design-principles.md#sec_2_6_2">2.6.2</a> |



<a id="sec_b_3"></a>

## B.3 Object Design Patterns

<a id="tbl-b-3"></a>



Table B.3: Object design patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Adapter | Make an existing interface fit the one a client expects | One more indirection per foreign interface | <a href="../chapters/ch07-design-patterns.md#sec_7_2_1">7.2.1</a> |
| Facade | Give a subsystem a simple entry point | Facade can become a dumping ground for unrelated operations | <a href="../chapters/ch07-design-patterns.md#sec_7_2_1">7.2.1</a> |
| Proxy | Control access to an object (remote, lazy, protected, cached) | Hidden latency or behaviour behind a familiar interface | <a href="../chapters/ch07-design-patterns.md#sec_7_2_1">7.2.1</a> |
| Strategy | Vary an algorithm independently of its users | A family of small classes to name and select | <a href="../chapters/ch07-design-patterns.md#sec_7_2_2">7.2.2</a> |
| Template method | Fix the steps of an algorithm and vary some of them | Inheritance coupling between base and subclasses | <a href="../chapters/ch07-design-patterns.md#sec_7_2_2">7.2.2</a> |
| Decorator | Add responsibilities to an object without changing it | Many wrappers obscure the effective behaviour and order | <a href="../chapters/ch07-design-patterns.md#sec_7_2_2">7.2.2</a> |
| Observer | Notify dependents of a change without knowing them | Hidden control flow and ordering assumptions | <a href="../chapters/ch07-design-patterns.md#sec_7_2_3">7.2.3</a> |
| Command | Represent a request as an object to queue, log or undo | More types; indirection for simple calls | <a href="../chapters/ch07-design-patterns.md#sec_7_2_3">7.2.3</a> |
| Mediator | Centralize interaction among many objects | The mediator concentrates complexity | <a href="../chapters/ch07-design-patterns.md#sec_7_2_3">7.2.3</a> |
| Factory and builder | Create complex or valid objects without exposing construction | Extra types; creation logic separated from the object | <a href="../chapters/ch07-design-patterns.md#sec_7_2_4">7.2.4</a> |



<a id="sec_b_4"></a>

## B.4 Domain Logic and Domain Modeling

<a id="tbl-b-4"></a>



Table B.4: Domain logic and domain modeling patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Transaction script | Organize simple business logic as one procedure per request | Duplication grows with rule complexity | <a href="../chapters/ch07-design-patterns.md#sec_7_3_1">7.3.1</a> |
| Domain model | Express complex, interacting rules in objects of the domain | Higher design skill and mapping cost | <a href="../chapters/ch07-design-patterns.md#sec_7_3_2">7.3.2</a> |
| Table B.4 and service layer | One class per table; a layer that defines application operations | Weak fit for rich rules; service layer can absorb domain logic | <a href="../chapters/ch07-design-patterns.md#sec_7_3_3">7.3.3</a> |
| Entity | An object defined by identity and life cycle | Identity and equality must be designed explicitly | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_2_1">9.2.1</a> |
| Value object | An immutable object defined by its attributes, with its own validity | Many small types; mapping effort | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_2_2">9.2.2</a> |
| Aggregate | A consistency boundary around true invariants, changed through its root | Too large: contention; too small: invariants spread across transactions | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_3_1">9.3.1</a> |
| Domain service | Domain logic that belongs to no single entity | Risk of an anaemic model if overused | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_4_1">9.4.1</a> |
| Factory | Create aggregates in a valid state | Separate place for creation rules | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_4_2">9.4.2</a> |
| Repository | Collection-like access to whole aggregates, hiding persistence | Generic repositories leak query concerns | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_4_3">9.4.3</a> |
| Domain event | Record a business fact so that other rules can react | Dispatch must be reliable and ordered where it matters | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_5_1">9.5.1</a> |
| Anti-corruption layer | Protect a model from a foreign or legacy model by translation | Translation code to maintain at every boundary | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_6_1">9.6.1</a> |



<a id="sec_b_5"></a>

## B.5 Data Source and Data Design

<a id="tbl-b-5"></a>



Table B.5: Data source and data design patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Table B.5 row data gateway | Isolate SQL access behind one object per table or row | Domain logic tends to scatter around gateways | <a href="../chapters/ch07-design-patterns.md#sec_7_4_1">7.4.1</a> |
| Active record | An object that carries both data and its persistence | Domain and database schema become coupled | <a href="../chapters/ch07-design-patterns.md#sec_7_4_1">7.4.1</a> |
| Data mapper | Keep domain objects independent of the database schema | Mapping layer complexity | <a href="../chapters/ch07-design-patterns.md#sec_7_4_2">7.4.2</a> |
| Unit of work | Track changes and commit them together | Implicit flushes and hidden queries | <a href="../chapters/ch07-design-patterns.md#sec_7_4_3">7.4.3</a> |
| Identity map | Load each object once per transaction | Memory and stale-state concerns in long sessions | <a href="../chapters/ch07-design-patterns.md#sec_7_4_3">7.4.3</a> |
| Lazy load | Defer loading of related data until used | N+1 queries and surprises outside a transaction | <a href="../chapters/ch07-design-patterns.md#sec_7_4_3">7.4.3</a> |
| Optimistic concurrency | Detect conflicting updates with a version check | Retries on conflict; user-visible conflicts | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_3_4">9.3.4</a>, <a href="../chapters/ch12-api-design.md#sec_12_3_4">12.3.4</a> |
| CQRS and read models | Optimize writes and reads separately | Eventual consistency and projection maintenance | <a href="../chapters/ch10-data-design.md#sec_10_4_1">10.4.1</a> |
| Event sourcing | Store state as a sequence of events; rebuild by replay | Event evolution, snapshots and query complexity | <a href="../chapters/ch10-data-design.md#sec_10_5_1">10.5.1</a> |
| Cache-aside and read-through | Serve frequent reads from memory | Invalidation and stale data | <a href="../chapters/ch10-data-design.md#sec_10_6_1">10.6.1</a> |
| Expand and contract | Change a schema without breaking running versions | Several deployments per change; temporary duplication | <a href="../chapters/ch10-data-design.md#sec_10_7_1">10.7.1</a> |



<a id="sec_b_6"></a>

## B.6 Distribution, Decomposition and Migration

<a id="tbl-b-6"></a>



Table B.6: Distribution, decomposition and migration patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Remote facade and data transfer object | Coarse-grained calls across a process boundary | Mapping between internal and transfer models | <a href="../chapters/ch07-design-patterns.md#sec_7_5_1">7.5.1</a> |
| Gateway and service stub | Isolate a remote service behind a local interface; replace it in tests | Stub must stay true to the real service | <a href="../chapters/ch07-design-patterns.md#sec_7_5_2">7.5.2</a> |
| Database per service | Give each service exclusive ownership of its data | Cross-service queries and consistency need new mechanisms | <a href="../chapters/ch11-decomposition.md#sec_11_4_1">11.4.1</a> |
| Strangler fig | Replace a legacy system incrementally behind a routing layer | Coexistence period with two implementations | <a href="../chapters/ch11-decomposition.md#sec_11_5_1">11.5.1</a> |
| Branch by abstraction | Replace an internal component behind an abstraction on trunk | Temporary abstraction and dual paths | <a href="../chapters/ch11-decomposition.md#sec_11_5_2">11.5.2</a> |
| Parallel run | Compare old and new implementations on real traffic | Double cost and a comparison mechanism | <a href="../chapters/ch11-decomposition.md#sec_11_5_2">11.5.2</a> |
| Backend for frontend | One server-side composition layer per client type | More components; risk of domain logic leaking into it | <a href="../chapters/ch13-front-end-architecture.md#sec_13_3_1">13.3.1</a> |
| API composition | Assemble a response from several services | Latency and partial failure in the composer | <a href="../chapters/ch13-front-end-architecture.md#sec_13_3_2">13.3.2</a> |
| Micro-frontends | Independent delivery of parts of a user interface by several teams | Consistency, performance and integration cost | <a href="../chapters/ch13-front-end-architecture.md#sec_13_5_1">13.5.1</a> |



<a id="sec_b_7"></a>

## B.7 Messaging and Events

<a id="tbl-b-7"></a>



Table B.7: Messaging and event patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Point-to-point channel | Deliver each command or work item to one consumer | Producer knows the intent and the receiver | <a href="../chapters/ch14-messaging-events.md#sec_14_2_1">14.2.1</a> |
| Publish–subscribe channel | Deliver each event to every interested subscriber | Producers lose sight of consumers and their needs | <a href="../chapters/ch14-messaging-events.md#sec_14_2_1">14.2.1</a> |
| Content-based router, translator, aggregator | Route, transform and combine messages | Logic in the pipes becomes hard to test and own | <a href="../chapters/ch14-messaging-events.md#sec_14_2_2">14.2.2</a> |
| Request–reply over messaging | Get a response asynchronously with correlation | Correlation, timeouts and reply-channel management | <a href="../chapters/ch14-messaging-events.md#sec_14_2_4">14.2.4</a> |
| Event notification | Tell subscribers that something happened | Subscribers call back for details, re-coupling them | <a href="../chapters/ch14-messaging-events.md#sec_14_3_1">14.3.1</a> |
| Event-carried state transfer | Give subscribers the state they need in the event | Larger events; the contract exposes more data | <a href="../chapters/ch14-messaging-events.md#sec_14_3_2">14.3.2</a> |
| Partitioned log | Ordered, replayable streams with scalable consumption | Ordering only within a partition; retention planning | <a href="../chapters/ch14-messaging-events.md#sec_14_4_1">14.4.1</a> |
| Schema registry | Govern event schemas and their compatibility | A shared component to run and to govern | <a href="../chapters/ch14-messaging-events.md#sec_14_5_3">14.5.3</a> |
| Idempotent consumer and inbox | Make at-least-once delivery safe | Deduplication storage and its retention | <a href="../chapters/ch14-messaging-events.md#sec_14_6_3">14.6.3</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_4">15.3.4</a> |
| Dead-letter channel | Isolate messages that cannot be processed | Requires alerting, triage and replay procedures | <a href="../chapters/ch14-messaging-events.md#sec_14_6_4">14.6.4</a> |



<a id="sec_b_8"></a>

## B.8 Distributed Workflows and Resilience

<a id="tbl-b-8"></a>



Table B.8: Distributed workflow and resilience patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Orchestrated saga | Coordinate a multi-step business transaction from one place | The orchestrator concentrates workflow knowledge | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_2">15.2.2</a> |
| Choreographed saga | Coordinate steps through events without a central coordinator | The overall flow is implicit and hard to observe | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_3">15.2.3</a> |
| Compensating action and pivot step | Undo or complete a saga after partial failure | Compensations are business actions, not rollbacks | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_4">15.2.4</a> |
| Transactional outbox | Publish a message if and only if the state change commits | Relay process and at-least-once delivery | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_2">15.3.2</a> |
| Change data capture relay | Publish committed changes from the database log | Coupling to the database log format | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_3">15.3.3</a> |
| Timeout and deadline | Bound the wait for a remote call; propagate the budget | Choosing values from measured latency | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_1">15.4.1</a> |
| Retry with backoff and jitter | Recover from transient failure without amplifying load | Duplicate effects without idempotency; retry storms | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_2">15.4.2</a> |
| Circuit breaker | Stop calling a failing dependency and fail fast | Tuning thresholds; a fallback is required | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_3">15.4.3</a> |
| Fallback and graceful degradation | Keep the core function when an optional dependency fails | Reduced or stale functionality to design and test | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_4">15.4.4</a> |
| Bulkhead | Isolate resources so that one failure cannot exhaust all | Lower overall utilization | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_1">15.5.1</a> |
| Backpressure, load shedding and rate limiting | Protect a component from more work than it can do | Rejected or delayed requests, chosen by priority | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_2">15.5.2</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_3">15.5.3</a> |
| Sidecar and ambassador | Move cross-cutting connectivity concerns out of the application | Another process per instance; hidden behaviour | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_6_1">15.6.1</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_6_2">15.6.2</a> |
| Leader election with fencing | Ensure a single active instance for a task | Lease management; split-brain risk without fencing | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_6_3">15.6.3</a> |



<a id="sec_b_9"></a>

## B.9 Concurrency and Performance

<a id="tbl-b-9"></a>



Table B.9: Concurrency and performance patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Reactor and proactor | Handle many concurrent I/O events with few threads | Callback-driven code; blocking calls stall the loop | <a href="../chapters/ch07-design-patterns.md#sec_7_6_1">7.6.1</a> |
| Half-sync/half-async and active object | Combine asynchronous I/O with synchronous processing | Queues between layers add latency and complexity | <a href="../chapters/ch07-design-patterns.md#sec_7_6_2">7.6.2</a> |
| Actor model | Concurrency through isolated state and message passing | Debugging and ordering across actors | <a href="../chapters/ch19-performance-concurrency.md#sec_19_2_3">19.2.3</a> |
| Resource pool | Reuse expensive resources with a bound | Pool sizing; queueing when exhausted | <a href="../chapters/ch19-performance-concurrency.md#sec_19_3_1">19.3.1</a> |
| Batching and streaming | Amortize overhead; bound memory for large data | Added latency per item; partial-failure handling | <a href="../chapters/ch19-performance-concurrency.md#sec_19_3_3">19.3.3</a> |



<a id="sec_b_10"></a>

## B.10 Testing, Security and Delivery

<a id="tbl-b-10"></a>



Table B.10: Testing, security and delivery patterns

| Pattern | Problem it addresses | Main trade-off | Section |
|:---|:---|:---|:---|
| Seam | Change behaviour for a test without editing the code | Seams must be designed in; legacy code lacks them | <a href="../chapters/ch16-testable-architecture.md#sec_16_1_1">16.1.1</a> |
| Test double (fake, stub, mock, spy) | Replace a collaborator in a test | Doubles drift from real behaviour without contract tests | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_4">16.2.4</a> |
| Walking skeleton | Prove the end-to-end architecture with a thin slice first | Early infrastructure effort before features | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_5_3">1.5.3</a>, <a href="../chapters/ch16-testable-architecture.md#sec_16_3_2">16.3.2</a> |
| Consumer-driven contract | Let consumers state and verify what they need from a provider | Contract management and broker tooling | <a href="../chapters/ch16-testable-architecture.md#sec_16_5_1">16.5.1</a> |
| Characterization test | Pin the current behaviour of legacy code before changing it | Pins bugs as well as features | <a href="../chapters/ch23-evolving-architecture.md#sec_23_3_2">23.3.2</a> |
| Policy enforcement point | Check access where the resource is owned | Authorization logic in each owning component | <a href="../chapters/ch18-secure-software-design.md#sec_18_4_2">18.4.2</a> |
| Feature flag | Separate deployment from release | Flag debt and combinatorial testing | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_1">21.5.1</a> |
| Canary and progressive delivery | Expose a change to a growing share of traffic | Requires good telemetry and automated rollback | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_3">21.5.3</a> |
| Immutable artifact | Build once and promote the same artifact through environments | Configuration must be fully externalized | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_3_1">21.3.1</a> |

---

← [Appendix A — Worked Cases on the Reference Scenario](appendix-a-worked-cases.md) · [Contents](../../README.md) · [Appendix C — Code and Architecture Smell Catalog](appendix-c-smell-catalog.md) →
