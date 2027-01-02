← [10. Data Design Inside the System](ch10-data-design.md) · [Contents](../../README.md) · [12. API and Interface Design](ch12-api-design.md) →

<a id="sec-decomposition"></a>

# 11. Decomposition and Service Granularity

Decomposition is the act of dividing a system into independently deployable services. It is one of the most consequential and least reversible decisions in software architecture, and it is often made for the wrong reasons. This chapter begins with the question of whether to distribute at all, then covers strategies for finding service boundaries, the drivers that set their size, how data is split with them, how an existing system is decomposed incrementally, and the anti-patterns that make distributed systems worse than the monoliths they replaced. <a href="ch04-architectural-styles.md#sec-architectural-styles">Chapter 4</a> introduced the distributed styles and <a href="ch06-modularity.md#sec-modularity">Chapter 6</a> the modules that make good services; the *Solutions Architecture Handbook* treats decomposition across a portfolio of systems in its Sections [11.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_1) and [18.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch18-architecture-evolution-and-economics.md#sec_18_1).

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A team is considering moving from a monolith to services, or is designing a new distributed system.
> - Services exist but change together, deploy together or fail together.
> - A service has grown so large that its teams block each other, or so small that it does nothing on its own.
> - A legacy system must be decomposed without stopping feature delivery.

> [!TIP]
>
> ### Key Takeaway
>
> Distribute only for a characteristic that a well-built modular monolith cannot provide. Draw service boundaries along bounded contexts, size them by explicit granularity drivers, split the data with the code, and decompose incrementally with a way back at every step. A service that cannot be deployed on its own is not a service.

<a id="sec-when-to-distribute"></a>

## 11.1 When (Not) to Distribute

Distribution is a means, not an end. It buys specific characteristics at a specific cost. <a href="#fig-11-1">Figure 11.1</a> shows the reasoning that leads to distribution, or away from it.



<a id="fig-11-1"></a>

![Deciding whether to distribute](../../assets/diagrams/rendered/ch11-when-distribute.png)

*Figure 11.1: Deciding whether to distribute*



<a id="sec_11_1_1"></a>

### 11.1.1 Reasons to Distribute

**Definition.** Reasons to distribute are characteristics that require parts of a system to run, deploy, scale or fail independently, and that cannot be achieved within one deployable unit.

**Purpose.** Naming the reason makes the decision testable: if the reason is real, distribution should measurably improve the characteristic; if not, it adds cost without benefit.

**What it includes.** Independent deployability, when many teams would otherwise queue for one release; different scaling needs, when one part needs far more capacity than the rest; fault isolation, when a failure in one part must not take down the others; different technology needs, such as a component that requires a specific runtime; security or compliance isolation, when one part handles data that must be segregated; and organizational boundaries, when parts are owned by groups that cannot coordinate releases. Each reason should be tied to a measurable characteristic from <a href="ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a>.

**Why it is needed.** Many distributed systems were built because distribution was fashionable or assumed to be “modern”. Without a named reason, nobody can tell whether the system is better for it, and its costs are accepted without a corresponding benefit.

<a id="sec_11_1_2"></a>

### 11.1.2 The Costs of Distribution

**Definition.** The costs of distribution are the technical and organizational burdens that arise when parts of a system communicate over a network and are deployed separately.

**Purpose.** Making the costs explicit allows them to be weighed against the reasons, and planned for when the decision is to distribute.

**What it includes.** Latency on every remote call; partial failure, where a call may succeed, fail or time out with an unknown outcome; the fallacies of distributed computing, the false assumptions that the network is reliable, latency is zero, bandwidth is infinite and the topology does not change (<a href="ch15-distributed-workflows-resilience.md#sec-fallacies-failure-modes">Section 15.1</a>); loss of local transactions, replaced by sagas and eventual consistency; operational effort for deployment, monitoring, tracing and on-call per service; testing across services; versioning of interfaces; and the platform that all of this requires (*Solutions Architecture Handbook*, [Chapter 17](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch17-platform-architecture.md)).

**Why it is needed.** The costs of distribution are paid every day, by every change and every incident, while the benefits are realized only if the reasons were real. Teams that underestimate the costs end up with a system that is slower to change than the monolith it replaced.

<a id="sec_11_1_3"></a>

### 11.1.3 The Modular Monolith Alternative

**Definition.** The modular monolith alternative is the option of meeting a system’s modularity needs with enforced modules in one deployable unit, and distributing later, part by part, only when a reason appears.

**Purpose.** It captures most of the benefit of decomposition, namely independent understanding and change, without the costs of distribution, and it keeps distribution available as a later step.

**What it includes.** Modules aligned with bounded contexts (<a href="ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a>); enforced boundaries and data ownership (<a href="ch06-modularity.md#sec-modularity">Chapter 6</a>); module interfaces designed so they could become remote; measurement of the signals that would justify extraction, such as a module’s load profile or a team’s release queue; and a recorded decision with the conditions under which it will be revisited. Many organizations that started with microservices have consolidated services into fewer, larger units after finding that the reasons did not apply.

**Why it is needed.** “Monolith” is often used to mean “big ball of mud”. A well-structured monolith is a different thing: a legitimate architecture that many successful systems use for years. Considering it seriously prevents distribution by default.

**Example.** The checkout’s architects listed reasons to distribute. Catalogue browsing needed six times the capacity of the rest at peak, a scaling reason. Receipt generation was rare and bursty, a cost reason favoring a function. Ordering, Payment and Pricing had similar load profiles, were owned by one team and needed transactional consistency; no reason applied to them. The result was the hybrid of <a href="ch04-architectural-styles.md#sec-styles-worked-example">Section 4.8</a>: two quanta and a function, not the eight services first proposed.

<a id="sec_11_1_4"></a>

### 11.1.4 Readiness to Distribute

**Definition.** Readiness to distribute is the set of engineering and organizational capabilities that a team needs before running more than one deployable unit safely: automated delivery, observability across processes, contract testing, operational ownership and the ability to handle partial failure.

**Purpose.** A valid reason to distribute (<a href="#sec_11_1_1">Section 11.1.1</a>) is necessary but not sufficient. Without the capabilities to build, observe and operate several services, the costs of distribution arrive before its benefits, and the first incidents in production are spent learning skills that should have been in place.

**What it includes.** A deployment pipeline that can build, test and deploy each unit independently, with rollback (<a href="ch21-designing-for-deployment.md#sec-trunk-based-cd">Section 21.4</a>). Distributed tracing and correlated logs, so that a request can be followed across services (<a href="ch20-observability-operability.md#sec-instrumentation">Section 20.1</a>). Contract tests between consumer and provider, so that independent deployment does not mean independent breakage (<a href="ch16-testable-architecture.md#sec-contract-testing">Section 16.5</a>). Resilience defaults in every remote call — timeouts, retries with idempotency and circuit breakers (<a href="ch15-distributed-workflows-resilience.md#sec-timeouts-retries-breakers">Section 15.4</a>). On-call ownership for each unit, with runbooks. And a modular codebase in which the candidate boundary is already enforced, so that extraction changes deployment rather than design (<a href="ch06-modularity.md#sec_6_5_3">Section 6.5.3</a>). A short readiness review checks each capability and turns gaps into prerequisites for the first extraction.

**Why it is needed.** Many distributed systems fail not because their boundaries are wrong but because the teams running them could not yet see, test or deploy them independently. Assessing readiness first turns a risky leap into a planned sequence: build the capabilities on the first extraction, then apply them to the rest.

**Example.** Before extracting Catalogue, the checkout team found two gaps: there was no tracing across the existing integration with the warehouse system, and no contract tests for any interface. Both were built on the Catalogue extraction itself — tracing through the storefront, Catalogue and the core, and consumer-driven contracts for the search API — and then reused for every later boundary.

> [!WARNING]
>
> ### Common Pitfall
>
> Distributing to enforce modularity. A team splits a codebase into services because developers keep violating module boundaries. The violations become network calls and shared databases, which are harder to fix. Enforce boundaries with build rules and architecture tests (<a href="ch06-modularity.md#sec-enforcing-boundaries">Section 6.3</a>) first.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide whether a part of the system becomes a separate service.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Keep as a module | No reason to distribute applies | Simple operation and local transactions; deploys with the rest |
> | Extract as a service | A named reason applies and is measurable | Independent deployment, scaling or isolation; distribution costs |
> | Prepare for extraction, decide later | Reason likely but not yet proven | Option kept open cheaply; some interface design effort now |

<a id="sec-decomposition-strategies"></a>

## 11.2 Decomposition Strategies

Once distribution is justified, the question is where to cut. Several strategies propose boundaries from different angles; good boundaries usually satisfy more than one. <a href="#fig-11-2">Figure 11.2</a> compares them.



<a id="fig-11-2"></a>

![Decomposition strategies converging on service boundaries](../../assets/diagrams/rendered/ch11-strategies.png)

*Figure 11.2: Decomposition strategies converging on service boundaries*



<a id="sec_11_2_1"></a>

### 11.2.1 Decomposing by Business Capability and Subdomain

**Definition.** Decomposition by business capability defines services around what the business does, such as “manage catalogue” or “take payments”; decomposition by subdomain defines services around the bounded contexts of domain-driven design (<a href="ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a>).

**Purpose.** Both align services with the way the business changes, so that most changes affect one service and one team.

**What it includes.** A capability map or context map as the starting point; one service per context or capability as the default; adjustments where a context contains parts with very different characteristics (<a href="#sec-granularity-drivers">Section 11.3</a>); and checks that the service’s language is consistent, which signals that the boundary follows a model. These strategies are complementary: capabilities describe what the business does, and contexts describe where a consistent model applies (Richardson).

**Why it is needed.** Services defined by technical layers or data entities make every business change cross several services. Capability and context boundaries are stable over years, because they change only when the business does.

<a id="sec_11_2_2"></a>

### 11.2.2 Decomposing by Volatility and Characteristics

**Definition.** Decomposition by volatility isolates parts that change often from parts that are stable; decomposition by characteristics isolates parts whose quality needs differ, such as availability, scale or security.

**Purpose.** These strategies refine capability boundaries, placing a boundary where it lets each side meet its own needs without imposing them on the other.

**What it includes.** Change-frequency analysis from version history; identification of parts with distinct quality requirements, for example a public, high-traffic read path and an internal, low-traffic administration path; architecture quanta (<a href="ch04-architectural-styles.md#sec-style-taxonomy">Section 4.1</a>) as the unit of distinct characteristics; and checks that the split does not cut through an aggregate or a transaction the business requires.

Model-backed capabilities are a frequent test of this strategy. Their prompts, evaluation sets and model versions may change every week while the business rules around them change rarely, and their latency and cost differ from the rest of the component. That difference usually argues for a separate module with its own ports and release manifest, like the Order service’s `Support` module in <a href="ch25-ai-in-software-architecture.md#sec-ai-worked-example">Section 25.6</a>, rather than for a separate service: the assistant reads the same orders under the same authorization, and moving it out would add remote calls without separating any data.

**Why it is needed.** A boundary that only follows business capability can leave a fast-changing, high-scale part and a slow, sensitive part in one service, forcing the most demanding requirements on both. Volatility and characteristics show where an extra boundary pays.

<a id="sec_11_2_3"></a>

### 11.2.3 Decomposing by Team

**Definition.** Decomposition by team aligns service boundaries with the teams that will own them, applying Conway’s law deliberately, sometimes called the inverse Conway maneuver.

**Purpose.** It makes each service ownable by one team and lets teams deliver without coordinating releases, which is the main organizational benefit of services.

**What it includes.** Team topology as an input to the boundaries: one team owns one or a few related services; no service is owned by several teams; team cognitive load considered when sizing; and, where the current organization does not fit the desired architecture, a plan to change both together (<a href="ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a>). Team boundaries are a constraint and a check, not the only criterion; a boundary that fits a team but cuts a context will cause coordination anyway.

**Why it is needed.** Services that several teams must change together reintroduce the release coordination they were meant to remove. Team alignment is what turns technical independence into delivery independence.

<a id="sec_11_2_4"></a>

### 11.2.4 Validating Candidate Boundaries

**Definition.** Validating candidate boundaries means testing proposed service boundaries against realistic changes, use cases and failure scenarios before committing to them.

**Purpose.** It exposes boundaries that look clean on a diagram but would require coordinated changes, chatty calls or distributed transactions in practice.

**What it includes.** Change scenarios: taking the last twenty significant changes, or the next ones on the roadmap, and counting how many services each would touch. Use-case walkthroughs: tracing the main use cases across the candidate services and counting remote calls and the data each needs from others. Failure scenarios: asking what each use case does when a given service is unavailable. Ownership checks: confirming that one team can own each service. A boundary where most changes touch one service, most use cases need few calls and failures degrade gracefully is a good candidate; others are revised before any code moves.

**Why it is needed.** Boundary mistakes are cheap to fix on a whiteboard and expensive in production. A few hours of structured walkthroughs can save months of untangling a distributed monolith.

**Example.** The checkout’s context map proposed five services. Volatility analysis showed that Pricing’s promotion rules changed weekly while its tax plug-ins changed monthly, but both were owned by one team and shared a model, so they stayed together. Characteristics analysis showed that Catalogue’s public browsing path and its internal product-editing path had different scale and security needs; the team kept them as one context but deployed the browsing path as a separate, read-only service fed by events.

> [!WARNING]
>
> ### Common Pitfall
>
> Decomposing by noun. Services are created for Customer, Product, Order and Invoice because those are the main tables. Every use case spans several services, and the business rules that connect them have no home. Decompose by capability and context, and let each service own the data its rules need.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the primary decomposition strategy.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Business capability or context | Business change dominates; models are known | Stable, change-local boundaries; needs domain analysis first |
> | Volatility or characteristics | Clear differences in change rate or quality needs | Each part meets its own needs; may split a model |
> | Team ownership | Organization is fixed or the bottleneck is coordination | Delivery independence; boundaries may not match the domain |

<a id="sec-granularity-drivers"></a>

## 11.3 Service Granularity Drivers

<a href="ch04-architectural-styles.md#sec-microservices-serverless">Section 4.6</a> introduced disintegrators and integrators; <a href="ch06-modularity.md#sec-module-granularity">Section 6.5</a> applied them to modules. This section turns them into a repeatable assessment for services. <a href="#fig-11-3">Figure 11.3</a> shows the assessment.



<a id="fig-11-3"></a>

![Assessing service granularity with weighted drivers](../../assets/diagrams/rendered/ch11-granularity.png)

*Figure 11.3: Assessing service granularity with weighted drivers*



<a id="sec_11_3_1"></a>

### 11.3.1 Disintegration Drivers in Practice

**Definition.** Disintegration drivers are evidence that a candidate service should be split: different scope and cohesion, code volatility, scalability and throughput, fault tolerance, security and extensibility (Ford, Richards, Sadalage and Dehghani).

**Purpose.** Assessing each driver with evidence, rather than intuition, makes a split defensible and reviewable.

**What it includes.** For each driver, a question and a measure. Scope: do the functions share a purpose and a language? Volatility: how often does each part change, from version history? Scalability: what is each part’s peak load and resource profile? Fault tolerance: must one part stay available when the other fails? Security: do the parts need different access controls or data protection? Extensibility: is one part expected to grow by adding variants? A driver counts only if the difference is significant for a ranked characteristic.

**Why it is needed.** Splits justified by “it feels too big” produce boundaries that nobody can explain a year later. Driver-based evidence records why a boundary exists, so that it can be revisited when the evidence changes.

<a id="sec_11_3_2"></a>

### 11.3.2 Integration Drivers in Practice

**Definition.** Integration drivers are evidence that functions should stay in one service: database transactions, workflow and choreography, shared code and data relationships.

**Purpose.** They counterbalance the disintegrators and identify the costs a split would create.

**What it includes.** Transactions: does a business operation need atomic changes across the parts? Workflow: how many calls between the parts does a typical request need, and would they become remote? Shared code: is there significant shared logic that would have to be duplicated or versioned as a library? Data relationships: do the parts read and write the same data with strong relationships, such as foreign keys and joins used by many queries? Each integrator is quantified where possible, for example “eight synchronous calls per checkout” or “three tables written in one transaction”.

**Why it is needed.** Integrators are easy to overlook, because their cost appears only after the split: as latency, partial failures and distributed transactions. Assessing them beforehand prevents splits that create more problems than they solve.

<a id="sec_11_3_3"></a>

### 11.3.3 Weighing the Drivers and Recording the Decision

**Definition.** Weighing the drivers is the comparison of disintegrators and integrators for a candidate boundary, weighted by the system’s ranked characteristics, leading to a recorded decision.

**Purpose.** It produces a granularity decision that reflects what matters most for this system, and leaves an explanation for future maintainers.

**What it includes.** A table of drivers for the candidate boundary with evidence and a weight derived from the characteristic each affects; a qualitative or simple numerical comparison; an architecture decision record stating the boundary, the drivers that decided it and the evidence that would reverse it (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>); and a review date. When drivers are balanced, the default is to keep functions together, because splitting later is easier than merging later.

**Why it is needed.** Granularity decisions are usually made in meetings and forgotten. When the next team proposes to split or merge, it repeats the debate without the original evidence. A recorded, weighted decision makes granularity an engineering judgment rather than a matter of taste.

**Example.** The team assessed whether Payment should be split from Ordering. Disintegrators: Payment had a stricter security scope (card-related tokens and provider credentials) and a separate compliance audit. Integrators: the payment workflow needed four calls between Ordering and Payment per checkout and a consistent view of payment attempts. Because data integrity ranked first and security second, the team kept them in one deployable unit but in separate modules with separate schemas and credentials, and recorded that a third team owning Payment, or a new compliance requirement, would trigger reassessment.

<a id="sec_11_3_4"></a>

### 11.3.4 Revisiting Granularity Over Time

**Definition.** Revisiting granularity means periodically checking whether the current service boundaries still match the drivers that justified them, and splitting or merging services when they no longer do.

**Purpose.** Granularity decisions are made under assumptions about load, team structure and rates of change that shift as the business evolves. Treating the decision as revisable keeps the system from fossilizing around boundaries that once made sense.

**What it includes.** Signals that a service should be split: one part’s scaling, availability or security needs diverge from the rest; two teams contend for the same service; or change history shows two clusters of code that rarely change together. Signals that services should be merged: they are always deployed together; most changes touch both; they call each other synchronously on every request; or one is too small to justify its operational cost (<a href="#sec_11_6_2">Section 11.6.2</a>). A review cadence, such as twice a year, using the decision records for each boundary and their revisit triggers (<a href="ch04-architectural-styles.md#sec_4_7_3">Section 4.7.3</a>). And the same incremental techniques for merging as for splitting: an anti-corruption layer or facade during the transition, data migrated with the code, and the old interface retired only when no consumer depends on it.

**Why it is needed.** Splitting is often treated as progress and merging as failure, so services that should be merged are kept apart and their coupling is paid for in every release. A neutral review, based on evidence, makes both directions normal engineering decisions.

**Example.** Two years after the decomposition, the review found that the receipt function and Notification were always changed together, because both rendered customer documents from order data. They were merged into one Customer Communication service, removing a hop and a duplicated template engine. In the same review, Payment met its extraction trigger, as described in <a href="../appendices/appendix-a-worked-cases.md#sec_a_5">Appendix A.5</a>.

> [!WARNING]
>
> ### Common Pitfall
>
> Counting drivers without weighting them. A split has five minor disintegrators and one strong integrator, a required atomic transaction, and the count wins. The result is a distributed transaction on the most important path. Weight each driver by the characteristic it affects.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the default when granularity drivers are balanced.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Keep together | Drivers are balanced or evidence is weak | Simpler now; split later along a prepared module boundary |
> | Split | Strong disintegrators on top-ranked characteristics | Independent services; distribution costs from day one |
> | Separate modules, same deployment | Disintegrators concern code and data, not run time | Clear boundaries without network costs; shared deployment |

<a id="sec-decomposing-data"></a>

## 11.4 Decomposing Data

A service boundary is only real if the data is split with it. Data is also the hardest part to split, because it is shared by queries, reports and transactions. <a href="#fig-11-4">Figure 11.4</a> shows the steps for moving a table to a new service.



<a id="fig-11-4"></a>

![Splitting data from a shared database to service-owned stores](../../assets/diagrams/rendered/ch11-data-split.png)

*Figure 11.4: Splitting data from a shared database to service-owned stores*



<a id="sec_11_4_1"></a>

### 11.4.1 Database per Service

**Definition.** Database per service is the principle that each service owns its data exclusively, and that other services obtain it only through the owner’s interface or events.

**Purpose.** It lets each service change its schema, choose its storage and scale its data independently, which is a precondition for independent deployment.

**What it includes.** Separate schemas or databases per service; no other service’s credentials on that store; data needed by others exposed through APIs, events or published read models; reference data handled by an owning service with replication to consumers; and acceptance that data is duplicated across services in the form each one needs. A shared database instance with separate schemas and credentials is acceptable as an intermediate step; shared tables are not.

**Why it is needed.** Services that share tables are coupled through the schema. Neither can change it alone, and both must be deployed in coordination, which defeats the purpose of having separate services.

<a id="sec_11_4_2"></a>

### 11.4.2 Splitting a Shared Database

**Definition.** Splitting a shared database is the process of moving tables from a common database into the stores of the services that will own them, while the system keeps running.

**Purpose.** It makes an extracted service’s boundary complete, so that it can evolve and deploy independently.

**What it includes.** Assigning an owner to each table, which may require splitting tables used by several capabilities; replacing cross-boundary joins with API calls, events or local read models; replacing foreign keys across the boundary with identifiers and application-level checks; moving tables with synchronization during the transition, for example through change data capture or dual writes, with the old copy read-only after the switch; and handling reports that relied on joins by feeding an analytical store (Newman). The order is usually code first, then data, so that the new service is proven before its data moves.

**Why it is needed.** Many decompositions stop after the code is extracted, leaving services that share a database indefinitely. The data split is harder, but without it the services are not independent.

<a id="sec_11_4_3"></a>

### 11.4.3 Consistency Across Services

**Definition.** Consistency across services is the set of guarantees and mechanisms that keep related data in several services coherent when no single transaction can cover them.

**Purpose.** It replaces the local transactions lost by decomposition with explicit, designed consistency that the business has agreed to.

**What it includes.** Identifying operations that previously relied on one transaction across the new boundary; deciding with the business which can be eventually consistent and with what delay; sagas with compensating actions for multi-step operations (<a href="ch15-distributed-workflows-resilience.md#sec-sagas">Section 15.2</a>); the transactional outbox for reliable event publication (<a href="ch15-distributed-workflows-resilience.md#sec-outbox-inbox">Section 15.3</a>); idempotent consumers; reconciliation jobs that detect and repair divergence; and user-interface states that show pending outcomes.

**Why it is needed.** Decomposition removes atomicity silently: code that used to roll back everything now leaves half-finished operations after a failure. Designing consistency explicitly turns those failures into handled states.

<a id="sec_11_4_4"></a>

### 11.4.4 Reporting and Analytics After the Split

**Definition.** Reporting after the split is the provision of cross-service queries, reports and analytics once data is spread across stores owned by different services.

**Purpose.** It keeps the business’s reporting needs met without reintroducing a shared database that would couple the services again.

**What it includes.** Operational read models in a service that needs cross-service views, fed by events (<a href="ch10-data-design.md#sec-cqrs">Section 10.4</a>); a reporting or analytical store outside the services, fed by events or change data capture from each service’s store, with its own schema designed for analysis; data contracts that tell service teams which fields downstream reporting depends on; and clear ownership of the analytical store by a data team or platform (*Solutions Architecture Handbook*, [Chapter 9](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch09-data-architecture.md)). Reports that need up-to-the-second accuracy are rare and are served by service APIs rather than by the analytical store.

**Why it is needed.** Reports are often the last reason a shared database survives a decomposition. If they are not planned for, a “temporary” reporting connection to every service’s tables becomes permanent and blocks schema changes everywhere.

**Example.** Extracting Catalogue’s browsing service required splitting the `products` table, which Ordering joined to show product names in order history. The team added product name and image to the order lines at the time of ordering, which was also more correct, because names change. The browsing service received products through `ProductChanged` events into its own document store. The join was removed, and the browsing service’s store could be rebuilt from Catalogue’s events.

> [!WARNING]
>
> ### Common Pitfall
>
> The shared database “for now”. Services are extracted but keep reading each other’s tables to save time. Months later, every schema change needs a meeting, and the services still deploy together. Plan the data split as part of the extraction, with a date.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a service obtains data owned by another service.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Synchronous API call | Fresh data needed, low volume | Simple and current; runtime dependency and latency |
> | Local copy maintained by events | High volume or availability independent of the owner | Fast and resilient; eventual consistency and storage |
> | Data captured at the time of the operation | The value at that moment is the correct one, such as a price | No later dependency; data is a snapshot by design |

<a id="sec-migration-patterns"></a>

## 11.5 Incremental Migration Patterns

Few teams decompose a system from scratch. Most decompose a running system that must keep serving the business. Incremental migration patterns make that possible in small, reversible steps. <a href="#fig-11-5">Figure 11.5</a> shows the strangler fig pattern.



<a id="fig-11-5"></a>

![Strangler fig: routing capabilities from the legacy system to a new service and a new core](../../assets/diagrams/rendered/ch11-strangler.png)

*Figure 11.5: Strangler fig: routing capabilities from the legacy system to a new service and a new core*



Incremental migration inside one system produces intermediate states that also appear in the enterprise roadmap, where they are planned as transition architectures. The *Enterprise Architecture Handbook* covers transition architectures in [Section 16.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch16-gap-analysis-roadmaps-and-transition-architectures.md#sec-transition-architectures).

<a id="sec_11_5_1"></a>

### 11.5.1 Strangler Fig

**Definition.** The strangler fig pattern replaces a legacy system incrementally by intercepting requests and routing them, capability by capability, to new implementations, until the old system can be removed (Fowler; Newman).

**Purpose.** It delivers modernization in small steps, each of which can be released, observed and reversed, while the business continues to use the system.

**What it includes.** An interception point, such as a proxy, gateway or routing layer, in front of the legacy system; selection of the first capability to move, usually one with high change rate and few dependencies; implementation of the capability in the new service; routing of its requests to the new service, optionally for a fraction of traffic first; data synchronization in both directions during the transition; and removal of the legacy code once traffic has fully moved. Anti-corruption layers (<a href="ch09-tactical-domain-modeling.md#sec-anti-corruption">Section 9.6</a>) translate between old and new models.

**Why it is needed.** Big-bang rewrites carry the risk of the whole system in one release and deliver no value until the end. Strangling spreads the risk and delivers value at each step.

<a id="sec_11_5_2"></a>

### 11.5.2 Branch by Abstraction and Parallel Run

**Definition.** Branch by abstraction introduces an abstraction inside the existing code, behind which the old and new implementations coexist until the switch; parallel run executes both implementations on the same inputs and compares their results before the new one is trusted.

**Purpose.** These patterns allow migration of capabilities that cannot be intercepted at the edge, and they provide evidence that the new implementation behaves correctly.

**What it includes.** For branch by abstraction: an interface over the capability inside the monolith, callers moved to the interface, a new implementation (possibly a remote call to a new service) behind a toggle, and removal of the old implementation after the switch. For parallel run: both implementations receive the same input, only the old one’s result is used, differences are logged and investigated, and the switch happens when differences are explained or eliminated. Parallel run suits calculations with high cost of error, such as pricing or tax.

**Why it is needed.** Not every capability sits at an HTTP edge, and some are too risky to switch without evidence. These patterns extend incremental migration into the core of the code and reduce the risk of behavioral differences.

<a id="sec_11_5_3"></a>

### 11.5.3 Sequencing and Measuring the Migration

**Definition.** Sequencing a migration is choosing the order in which capabilities move; measuring it is tracking whether the migration delivers its intended characteristics.

**Purpose.** A good sequence delivers value early and builds the platform and skills needed for harder steps; measurement shows whether to continue, adjust or stop.

**What it includes.** Starting with a capability that is valuable, relatively independent and not on the most critical path, so that the team learns safely; moving capabilities whose data can be split cleanly before entangled ones; building the platform capabilities (deployment, observability, contracts) along the way; measuring the reasons for the migration, such as deployment frequency, lead time or scaling cost, against a baseline; and defining a stopping point, because the goal is the characteristics, not the number of services.

**Why it is needed.** Migrations without measurement continue on momentum and may end with more services and no improvement. Sequencing and measuring keep the migration tied to its purpose.

<a id="sec_11_5_4"></a>

### 11.5.4 Coexistence and Rollback

**Definition.** Coexistence is the period during which old and new implementations of a capability run side by side; rollback is the ability to return traffic and data ownership to the old implementation during that period.

**Purpose.** It keeps every migration step reversible, so that a problem found in production leads to a quick return rather than an emergency fix.

**What it includes.** Routing that can be switched back per capability, ideally per customer segment; data synchronization in both directions while the new implementation is authoritative, so that the old one has current data if traffic returns; a defined coexistence period with an end date, because synchronization code is costly to keep; criteria for ending coexistence, such as a period without rollback and verified reconciliation; and rehearsing the rollback at least once before relying on it.

**Why it is needed.** A migration step that cannot be reversed puts the whole capability at risk on the day of the switch. Planned coexistence spreads that risk over time and makes the switch a routine operation.

The migration patterns work at different levels and offer different safety nets.

<a id="tbl-11-1"></a>



Table 11.1: Migration patterns compared

| Pattern | Where it acts | Safety net | Main cost |
|:---|:---|:---|:---|
| Strangler fig | At the edge, by routing requests | Route back to the legacy system | A routing layer and two systems for a while |
| Branch by abstraction | Inside the codebase | Switch the abstraction back | An abstraction that may outlive its use |
| Parallel run | Both implementations on the same input | Compare results before switching | Double processing and result comparison |
| Change data capture | At the data layer | Legacy stays the source until the switch | Synchronization and ownership rules |



**Example.** The checkout’s migration placed a routing gateway in front of the old system. Catalogue browsing moved first: it was read-only, high-traffic and easy to verify. Pricing moved next, behind a branch by abstraction inside the monolith, with a four-week parallel run that found two promotion rules the new implementation handled differently; both were confirmed with the pricing team and fixed. Ordering moved last, with its data. Lead time for pricing changes fell from three weeks to four days, the measure the migration was meant to improve.

> [!WARNING]
>
> ### Common Pitfall
>
> Starting with the hardest part. The team extracts the core order flow first, because it is the most important. It is also the most entangled, and the migration stalls for months without delivering anything. Start with a valuable, loosely coupled capability, learn, and then tackle the core.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to verify a migrated capability before switching.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Progressive traffic shift | Behavior is easy to observe; errors are cheap to reverse | Fast and simple; users exposed to differences |
> | Parallel run with comparison | Calculations where errors are costly | Strong evidence before switching; double execution and analysis effort |
> | Full switch after testing | Small, well-tested capability | Quickest; relies entirely on pre-release tests |

<a id="sec-distributed-anti-patterns"></a>

## 11.6 Distributed-System Anti-Patterns

Decomposition fails in recognizable ways. Naming the anti-patterns helps teams notice them early and choose a remedy. <a href="#fig-11-6">Figure 11.6</a> shows the most common ones and their remedies.



<a id="fig-11-6"></a>

![Distributed-system anti-patterns and their remedies](../../assets/diagrams/rendered/ch11-anti-patterns.png)

*Figure 11.6: Distributed-system anti-patterns and their remedies*



<a id="sec_11_6_1"></a>

### 11.6.1 The Distributed Monolith

**Definition.** A distributed monolith is a set of services that must be developed, tested and deployed together, combining the costs of distribution with the coupling of a monolith.

**Purpose.** Recognizing it explains why a distributed system has become slower to change than the monolith it replaced, and points to the couplings to remove.

**What it includes.** Symptoms: coordinated releases of several services; shared databases or shared domain libraries that change often; long synchronous call chains in which one slow service slows all; breaking interface changes requiring lockstep deployment; and end-to-end test environments without which nothing can be released. Remedies: merge services that always change together; split the shared database; replace synchronous chains with events where the caller does not need an answer; version interfaces; and introduce contract tests so that services can be tested independently.

**Why it is needed.** The distributed monolith is the most common outcome of decomposition by noun or by layer. It is worse than either alternative, and recognizing it is the first step to recovery.

<a id="sec_11_6_2"></a>

### 11.6.2 Chatty Services and Nanoservices

**Definition.** Chatty services exchange many fine-grained calls to complete one operation; nanoservices are services so small that their management cost exceeds their utility.

**Purpose.** Recognizing these patterns identifies boundaries drawn too finely, where integration drivers were ignored.

**What it includes.** Symptoms: a request that triggers tens of internal calls; services that are only used by one other service; services with a single function and no data of their own; and latency dominated by network hops rather than work. Remedies: merging services along integrators; coarser interfaces that return what the caller needs in one call (<a href="ch07-design-patterns.md#sec-distribution-patterns">Section 7.5</a>); local read models instead of repeated queries; and keeping fine-grained functions as modules or plain functions rather than services.

**Why it is needed.** Every service has a fixed cost in deployment, monitoring, security and on-call. Services too small to justify that cost drain capacity from the work that matters.

<a id="sec_11_6_3"></a>

### 11.6.3 Shared Libraries and Hidden Coupling

**Definition.** Hidden coupling is a dependency between services that does not appear in their interfaces, such as a shared domain library, a shared database, a shared configuration or an assumption about another service’s behavior.

**Purpose.** Making hidden coupling visible lets teams decide which shared elements are acceptable and which undermine independence.

**What it includes.** Shared technical libraries, such as logging or HTTP clients, which are usually acceptable when versioned and optional to upgrade; shared domain libraries, such as a common `Order` model, which couple services’ models and releases; shared configuration and feature flags that change behavior in several services at once; temporal assumptions, such as “the inventory service always answers within 50 milliseconds”; and ordering assumptions about events. Remedies include duplicating small domain types, publishing contracts instead of libraries, and making assumptions explicit in service-level objectives and contract tests.

**Why it is needed.** Hidden coupling explains failures that interface diagrams cannot: a library update that forces ten deployments, or an outage that spreads through an unlisted dependency. Visibility is the precondition for managing it.

<a id="sec_11_6_4"></a>

### 11.6.4 Detecting Anti-Patterns Early

**Definition.** Detecting anti-patterns early means measuring the coupling between services continuously, so that symptoms of a distributed monolith or excessive chattiness appear in data before they appear in delivery problems.

**Purpose.** It turns the anti-patterns from post-mortem diagnoses into signals the team can act on while the fix is still small.

**What it includes.** Release coupling: how often two services are deployed within the same hour for the same change, from deployment records. Call fan-out: the number of internal calls per external request, from distributed traces. Shared dependencies: shared libraries and their version spread, from build files. Change coupling: commits or pull requests that span repositories. Each metric gets a threshold and an owner, and crossing it triggers a design review rather than an automatic action. These are fitness functions (<a href="ch03-quality-attribute-tactics.md#sec-fitness-functions">Section 3.7</a>) applied to the service landscape.

**Why it is needed.** Distributed monoliths form gradually, one convenient call or shared library at a time. Without measurement, a team notices only when releases already require coordination across many services.

**Example.** A year after an earlier, unrelated decomposition in the retailer’s returns system, its team found that four of its six services shared a `ReturnsModel` library and were always deployed together. Two services called each other eleven times per return request. The team merged the four into one service with internal modules, replaced the shared library with module interfaces, and kept the two remaining services, which had distinct scaling and security needs. Deployment frequency for returns features doubled.

> [!WARNING]
>
> ### Common Pitfall
>
> Fixing a distributed monolith by adding more infrastructure. The team adds a service mesh, orchestration and more end-to-end environments to cope with coordinated releases. The coupling stays and the operational load grows. Remove the coupling, which may mean merging services.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to share code between services.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Versioned technical library | Cross-cutting technical concerns | Consistency; upgrades must stay optional per service |
> | Duplicated small domain types | Concepts used by several services but owned by each | Independence; small duplication to accept |
> | Shared domain library | Rarely; only for a stable published language | Consistency; couples releases and models |

<a id="sec-decomposition-worked-example"></a>

## 11.7 Worked Example — Decomposing the Checkout Incrementally

*In practice:* The retailer’s original checkout was a ten-year-old monolith with one database. The goal of the program was to cut lead time for pricing and promotion changes and to survive campaign peaks, not to adopt microservices as such.

**Reasons and target.** The team recorded two reasons to distribute: Catalogue browsing’s scaling profile and the need for Pricing to release independently of the monolith’s monthly cycle. The target was the hybrid of <a href="ch04-architectural-styles.md#sec-styles-worked-example">Section 4.8</a>, with Pricing as a module in the new core rather than a separate service, because the release-cycle reason disappeared once the new core deployed daily.

**Sequence.** <a href="#tbl-11-2">Table 11.2</a> shows the migration sequence and its results.

<a id="tbl-11-2"></a>



Table 11.2: Incremental decomposition of the checkout

| Step | Capability | Patterns | Duration | Measured result |
|:---|:---|:---|:---|:---|
| 1 | Catalogue browsing | Strangler routing; events into new store | 6 weeks | Page p95 from 900 ms to 120 ms |
| 2 | Pricing | Branch by abstraction; parallel run | 10 weeks | Pricing lead time from 3 weeks to 4 days |
| 3 | Ordering and Payment | Strangler routing; data split with change data capture | 16 weeks | Peak capacity 500 orders/s; no double charges |
| 4 | Legacy order screens | Removed after traffic reached zero | 2 weeks | Old database read-only, then archived |



**Readiness.** The first extraction, Catalogue, doubled as the readiness exercise of <a href="#sec_11_1_4">Section 11.1.4</a>. Tracing, contract tests, independent pipelines and on-call rotation were all built for it, and the team delayed its production cut-over by three weeks until the readiness review passed. Every later step reused those capabilities, so no later step needed new delivery or observability tooling.

**Data.** Each step moved its data with the code. Step 3 used change data capture from the old order tables into the new Ordering schema for four weeks, with a nightly reconciliation report, before the old tables became read-only.

**Alternatives considered.** The programme’s plan was chosen against two others, both recorded. A rewrite of the whole checkout, with a cut-over at the end, was estimated at eighteen months, delivered nothing until the end and carried the risk that the old system’s undocumented behaviour would be discovered in production. Decomposing into the eight microservices of the first proposal was rejected for the operating reasons of <a href="ch04-architectural-styles.md#sec-styles-worked-example">Section 4.8</a>. A third option, improving the monolith in place without any extraction, was assessed seriously: it would have solved the Pricing release problem with better modularity but not Catalogue’s scaling profile, which needed separate scaling during campaigns. The incremental hybrid was the only option that addressed both measured reasons.

**Rollback at each step.** Each step had a way back that was tested before the step went live. For Catalogue, the strangler routing could send any share of traffic back to the old pages within a minute. For Pricing, the branch by abstraction kept the old implementation behind the same interface, and the parallel run compared every quote for three weeks; 0.3 percent of quotes differed at first, all traced to rounding rules that had never been documented, and the step went live only when the difference reached zero. For Ordering and Payment, change data capture kept the old tables current during the four weeks of dual running, so that routing could be reversed without data loss; the team rehearsed the reversal once in production during a quiet hour.

**Risks and how they were handled.** The programme’s risk list held five items, each with an owner. The largest was a data mismatch between old and new order tables during step 3, handled by the nightly reconciliation report and a rule that any difference stopped the step. A slower campaign than planned was handled by scheduling step 3 to finish six weeks before the autumn campaign, with step 4 after it. Loss of knowledge of the old system was handled by pairing the two longest-serving developers with the teams that extracted each capability.

**Result.** The program took eight months instead of the eighteen estimated for a rewrite, delivered value from the second month, and ended with two services, one modular core and one function rather than the eight services of the first proposal. The decision records for each boundary list the evidence that would justify further splitting.

> [!NOTE]
>
> ### Review Checklist — Decomposition and Granularity
>
> - Each service exists for a named, measurable reason to distribute.
> - Service boundaries follow bounded contexts or capabilities, refined by volatility and characteristics.
> - Granularity decisions record weighted disintegrators and integrators, and the evidence that would reverse them.
> - Each service owns its data; no tables are shared across services.
> - Operations that lost a local transaction have designed consistency: sagas, outbox, reconciliation.
> - Migration proceeds in small, reversible steps with measured outcomes.
> - The system is checked periodically for distributed-monolith symptoms and hidden coupling.
> - Tracing, contract tests, independent pipelines and on-call ownership exist before the first extraction.
> - Service boundaries are reviewed periodically, and merging is considered as readily as splitting.

<a id="sec_11_8"></a>

## 11.8 Chapter Review

<a id="sec_11_8_1"></a>

### 11.8.1 Key Takeaways

- Distribution is a means, not an end: it buys independent scaling, release and fault isolation at the cost of latency, partial failure and operational load.
- A modular monolith is the default alternative; extract a service only when the team is ready to operate it, with tracing, contract tests, its own pipeline and on-call.
- Cut boundaries by business capability, volatility or team, and accept a candidate only when it holds from more than one angle.
- Granularity is a weighing of disintegrators against integrators; record the decision and revisit it as the drivers change.
- A service boundary is real only when its data is split with it; consistency across services then relies on events, sagas and reconciliation.
- Migrate incrementally with the strangler fig, branch by abstraction and parallel runs, each step with a tested way back; watch for the distributed monolith and chatty services.

<a id="sec_11_8_2"></a>

### 11.8.2 Review Questions

1.  Which readiness conditions should be met before a first service is extracted, and why did the checkout team delay its cut-over by three weeks (<a href="#sec-when-to-distribute">Section 11.1</a> and <a href="#sec-decomposition-worked-example">Section 11.7</a>)?
2.  How would you validate a candidate service boundary before committing to it (<a href="#sec-decomposition-strategies">Section 11.2</a>)?
3.  What are the options for a service that needs data owned by another service, and what does each cost (<a href="#sec-decomposing-data">Section 11.4</a>)?
4.  Which symptoms reveal a distributed monolith, and how can they be detected early (<a href="#sec-distributed-anti-patterns">Section 11.6</a>)?

<a id="sec_11_9"></a>

## 11.9 Further Reading

<!-- library:further-reading ch11 -->

- Newman, S. *Building Microservices*, 2nd ed. O’Reilly Media, 2021. Service boundaries, data ownership, communication and the costs of microservices.
- Newman, S. *Monolith to Microservices*. O’Reilly Media, 2019. The strangler fig, branch by abstraction, parallel run and patterns for splitting databases.
- Ford, N., Richards, M., Sadalage, P. and Dehghani, Z. *Software Architecture: The Hard Parts*. O’Reilly Media, 2021. Granularity disintegrators and integrators, data decomposition and distributed transactions.
- Richardson, C. *Microservices Patterns*. Manning, 2019. Decomposition by business capability and subdomain, sagas and the database-per-service pattern.
- Richards, M. *Microservices Antipatterns and Pitfalls*. O’Reilly, 2016. Common decomposition mistakes and their remedies.
- Tune, N. and Perrin, J.-G. *Architecture Modernization: Socio-Technical Alignment of Software, Strategy, and Structure*. Manning, 2024. Aligning the decomposition and incremental modernization of a legacy system with business strategy and team structure.

<!-- /library -->

- *Solutions Architecture Handbook*, Sections [11.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_1) and [18.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch18-architecture-evolution-and-economics.md#sec_18_1): decomposition and modernization across a portfolio of systems.
- Section 11.4 in the data trilogy: *Data Architecture Handbook*, [Section 10.4, Distributed Transactions and Sagas](https://github.com/cesarcastrocuba/handbook-data-architecture/blob/read/manuscript/chapters/ch10-distributed-data-systems.md#sec-distributed-transactions-sagas).

---

← [10. Data Design Inside the System](ch10-data-design.md) · [Contents](../../README.md) · [12. API and Interface Design](ch12-api-design.md) →
