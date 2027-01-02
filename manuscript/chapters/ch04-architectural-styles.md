← [3. Quality Attribute Tactics](ch03-quality-attribute-tactics.md) · [Contents](../../README.md) · [5. Domain-Centric Architectures](ch05-domain-centric-architectures.md) →

<a id="sec-architectural-styles"></a>

# 4. Architectural Styles

An architectural style is a named, recurring way of organizing a whole system: how it is partitioned, how its parts are deployed and how they communicate. A style sets the default answers to dozens of later decisions, and it fixes which characteristics come cheaply and which must be fought for. This chapter classifies the common styles, describes each by its structure, strengths, costs and failure modes, and ends with a method for selecting and combining them. The *Solutions Architecture Handbook* compares styles at the level of a whole solution landscape in its [Section 11.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_1); this chapter looks inside one system and at what each style asks of the code.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A new system or a major rewrite needs a top-level structure, and the team is choosing between candidate styles.
> - An existing system is struggling with a characteristic, such as deployability or scalability, and the team suspects the style is the cause.
> - A proposal to move to microservices, events or serverless needs to be tested against the system’s actual drivers.
> - Different parts of one system have different needs, and the team is considering a hybrid.

> [!TIP]
>
> ### Key Takeaway
>
> No style is best; each is a bundle of trade-offs. Start from the ranked characteristics, choose the simplest style that meets them, prefer domain partitioning so that change stays local, and distribute only the parts whose characteristics genuinely differ. A modular monolith is a legitimate destination, not just a stepping stone.

<a id="sec-style-taxonomy"></a>

## 4.1 Style Taxonomy: Partitioning and Deployment Topology

Styles are easier to compare when they are placed on two axes: how the code is partitioned, by technical role or by business domain, and how it is deployed, as one unit or as many. <a href="#fig-4-1">Figure 4.1</a> places the styles of this chapter on those axes.



<a id="fig-4-1"></a>

![Architectural styles classified by partitioning and deployment topology](../../assets/diagrams/rendered/ch04-taxonomy.png)

*Figure 4.1: Architectural styles classified by partitioning and deployment topology*



<a id="sec_4_1_1"></a>

### 4.1.1 Technical and Domain Partitioning

**Definition.** Partitioning is the top-level rule for dividing the code into parts. Technical partitioning groups code by technical role, such as presentation, business logic and persistence. Domain partitioning groups code by business capability, such as ordering, payment and catalogue, with each part containing all the technical roles it needs.

**Purpose.** The partitioning decides which changes stay local. Most changes in a business system are driven by a business capability (“add a new promotion type”), so domain partitioning keeps them inside one part, while technical partitioning spreads them across every layer.

**What it includes.** The choice of top-level part; the naming of parts in the code and in the repository; the mapping of parts to teams; and the rules for dependencies between parts. Domain partitioning aligns with bounded contexts (<a href="ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a>) and with stream-aligned teams; technical partitioning aligns with specialist teams, such as a database team or a front-end team. A system can use domain partitioning at the top and technical partitioning inside each domain part, which is the usual and recommended combination.

**Why it is needed.** Partitioning is the most expensive structural decision to reverse because every file sits under it. Choosing it explicitly, rather than inheriting it from a framework’s default folder structure, avoids building a system whose shape fights the way it changes.

<a id="sec_4_1_2"></a>

### 4.1.2 Monolithic and Distributed Deployment

**Definition.** Deployment topology is the number of independently deployable units a system has and how they communicate. A monolithic topology deploys the system as one unit with in-process calls; a distributed topology deploys several units that communicate over a network.

**Purpose.** Topology determines the operational characteristics. Distribution buys independent deployment, independent scaling and fault isolation; it costs network latency, partial failure, distributed data and operational effort.

**What it includes.** The deployable units and their boundaries; the communication style between them, synchronous or asynchronous; the data each unit owns; and the architecture quantum, the smallest independently deployable part with high functional cohesion and its own set of characteristics (Richards and Ford). A monolith has one quantum. A distributed system that shares one database or calls synchronously in long chains may still have one quantum, because no part can operate or deploy on its own.

**Why it is needed.** Teams often treat distribution as a modularity technique. It is not: a system can be well modularized and monolithic, or badly modularized and distributed. Separating the two axes avoids paying the costs of distribution to get a benefit that modularity alone would have delivered.

<a id="sec_4_1_3"></a>

### 4.1.3 Styles, Patterns and Metapatterns

**Definition.** A style describes the shape of a whole system; an architectural pattern solves a recurring structural problem inside it; a metapattern is a structural form, such as layers, a pipeline or a hub, that recurs at every scale from a class to a system landscape (Poltorak).

**Purpose.** The distinction tells a team at which level a decision is made. Choosing event-driven architecture is a style decision; adding an outbox to publish events reliably is a pattern decision inside it.

**What it includes.** A small vocabulary of shapes: layers, which stack parts by abstraction or dependency; pipelines, which chain transformations; a core with plug-ins; services, which divide by subdomain; shared infrastructure, such as a broker or data grid; and combinations of these. Each style in this chapter is one of these shapes applied at system level, and most real systems combine several, such as services that are each layered inside.

**Why it is needed.** Style names are used loosely, and two people saying “microservices” may mean different structures. Describing a style by its shape, partitioning, topology and communication makes the comparison precise and shows what is really being proposed.

**Example.** A retailer’s existing back office was a three-layer application: a user interface project, a business-logic project and a data-access project. Every feature touched all three, and the three teams aligned with the layers had to coordinate every release. Placing the system on the two axes showed that the problem was technical partitioning, not the monolithic topology. The team reorganized into domain modules inside the same deployable unit and cut cross-team coordination for most features without introducing any network calls.

> [!WARNING]
>
> ### Common Pitfall
>
> Choosing a distributed style to fix a partitioning problem. The team splits a technically partitioned monolith into “services” that mirror its layers, such as a user-interface service, a business service and a data service. Every change still crosses all of them, now over the network. Fix the partitioning first; distribute only when a characteristic requires it.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the top-level partitioning.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Domain partitioning | Change is driven by business capabilities; teams are stream-aligned | Changes stay local; shared technical concerns need explicit homes |
> | Technical partitioning | Small system, or change is driven by technology rather than business rules | Familiar and simple; business changes cross every part |
> | Domain at the top, technical inside each domain | Most business systems of medium size or more | Local change with clear internal structure; needs discipline at both levels |

<a id="sec-layered"></a>

## 4.2 Layered Architecture

The layered style is the most familiar and often the default. It is technically partitioned and usually monolithic, and it remains a sound choice inside a domain module or a small application. <a href="#fig-4-2">Figure 4.2</a> shows a typical layered structure with closed and open layers.



<a id="fig-4-2"></a>

![Layered architecture with closed layers and one open layer](../../assets/diagrams/rendered/ch04-layered.png)

*Figure 4.2: Layered architecture with closed layers and one open layer*



<a id="sec_4_2_1"></a>

### 4.2.1 Layers and Their Rules

**Definition.** A layered architecture organizes code into horizontal layers, each providing services to the layer above and using only the layer below. Typical layers are presentation, application or business, persistence and database.

**Purpose.** Layering separates concerns by technical role, so that each layer can be understood, developed and replaced with limited knowledge of the others. It gives developers a predictable place for each kind of code.

**What it includes.** A defined set of layers and their responsibilities; a dependency rule stating which layers may call which; the data passed between layers, often separate objects per layer; and a convention for cross-cutting concerns such as logging, transactions and security. In the classic form the business layer depends on the persistence layer; the domain-centric variants of <a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a> invert that dependency so that business logic depends on nothing technical.

**Why it is needed.** Without explicit layers, presentation code queries the database directly and business rules spread into screens and stored procedures. Layers are the simplest structure that prevents this, and they are understood by almost every developer without training.

<a id="sec_4_2_2"></a>

### 4.2.2 Closed and Open Layers

**Definition.** A closed layer must be passed through: a request from the layer above cannot skip it. An open layer may be bypassed: layers above may call the layer below it directly.

**Purpose.** Closed layers provide layers of isolation, so that a change inside one layer does not affect layers that do not depend on it directly. Open layers allow shared services, such as a common utilities layer, to be used without adding pass-through code in every layer.

**What it includes.** A statement, for each layer, of whether it is open or closed; the reason for each open layer; and enforcement through architecture tests (<a href="ch05-domain-centric-architectures.md#sec-architecture-code-mapping">Section 5.6</a>) or module visibility. Typically presentation, business and persistence are closed, and a services layer of shared utilities below business is open so that presentation can also use it.

**Why it is needed.** If the open or closed status of layers is not stated, developers bypass layers whenever it is convenient, the dependency graph becomes arbitrary, and the isolation that justified layering is lost without anyone deciding to lose it.

<a id="sec_4_2_3"></a>

### 4.2.3 Where Layering Fails

**Definition.** Layering fails when its technical partitioning works against the way the system changes or when layers add cost without adding behavior.

**Purpose.** Recognizing the failure modes early tells a team when to keep layering inside smaller parts and when to change the top-level structure.

**What it includes.** The architecture sinkhole: most requests pass through layers that do nothing but forward them, a sign that the layers do not hold real responsibilities. A common rule of thumb is that some sinkhole requests are normal and a large majority is a warning sign. Cross-layer change: every feature touches every layer, and in a large codebase every team. Monolithic deployment and scaling: the whole system deploys and scales as one, even if only one function needs it. Database coupling: layers built around one shared schema make the schema the real interface.

**Why it is needed.** Layered architecture is often chosen by default and kept long after the system outgrows it. Naming the failure modes gives the team measurable signals, such as the share of features touching every layer, to decide when to move to domain partitioning.

**Example.** The checkout’s administrative application for customer service agents is small, changed by one team, and has modest load. The team chose a layered structure with closed presentation, application and persistence layers and an open shared-utilities layer, enforced by an architecture test. The same team builds the Order service in a domain-centric style (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>), because its rules are richer and change more often.

> [!WARNING]
>
> ### Common Pitfall
>
> Using a layered monolith as the top-level structure of a large business system. Every feature crosses every layer, teams form around layers, and the system can only be released as one. Use layers inside domain modules or small applications, not as the outermost partition of a growing system.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide whether layering is the top-level structure.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Layered system | Small application, one team, limited and stable rules | Fast to start and familiar; scales poorly with size and teams |
> | Layers inside domain modules | Larger system with several capabilities | Local change per domain; two levels of rules to enforce |
> | Domain-centric layering (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>) | Rich business rules, long life, many integrations | Isolated, testable core; more interfaces and mapping |

<a id="sec-pipeline-microkernel"></a>

## 4.3 Pipeline and Microkernel

Two styles organize a system around a fixed shape of processing rather than around business capabilities. A pipeline chains transformations; a microkernel keeps a small core and adds behavior through plug-ins. <a href="#fig-4-3">Figure 4.3</a> shows both.



<a id="fig-4-3"></a>

![Pipeline (pipes and filters) and microkernel (core with plug-ins)](../../assets/diagrams/rendered/ch04-pipeline-microkernel.png)

*Figure 4.3: Pipeline (pipes and filters) and microkernel (core with plug-ins)*



<a id="sec_4_3_1"></a>

### 4.3.1 Pipes and Filters

**Definition.** The pipeline style, also called pipes and filters, structures processing as a sequence of independent filters, each of which reads input, transforms it and writes output to a pipe that feeds the next filter (Buschmann and others, POSA volume 1).

**Purpose.** It makes each processing step simple, independently testable and replaceable, and it allows steps to be reordered, added or run in parallel without changing the others.

**What it includes.** Filter types: producers, which start the flow; transformers, which change data; testers, which pass or drop items; and consumers, which end the flow. Pipes, which carry data in one direction, usually in a defined format. A decision on whether filters run in one process, as function composition or streams, or as separate processes connected by queues. Error handling, such as a dead-letter path for items a filter cannot process, and the handling of shared state, which the style tries to avoid.

**Why it is needed.** Many system functions are naturally sequences of transformations: importing files, processing payments in batches, preparing data for analytics, compiling. Forcing them into a request–response or object model hides the flow; the pipeline makes it the structure.

<a id="sec_4_3_2"></a>

### 4.3.2 Microkernel (Plug-in) Architecture

**Definition.** The microkernel style separates a minimal core system, which provides the stable general flow, from plug-in components, which provide variable or specialized behavior through a contract defined by the core.

**Purpose.** It lets a product be extended, customized per customer or market, and evolved by adding plug-ins rather than changing the core.

**What it includes.** The core and its plug-in contract; a registry that tells the core which plug-ins exist and how to reach them; the binding mechanism, at build time, start-up or run time; the rules for plug-in independence, ideally plug-ins that do not depend on each other; and versioning of the contract. Plug-ins may run in process or remotely, and may own data or receive it from the core. Integrated development environments, browsers and rule engines are well-known examples; so are business systems with per-jurisdiction rules, such as tax or claims processing.

**Why it is needed.** When most change is variation of the same process, such as new markets, new document types or new rules, a microkernel keeps that variation out of the core. Without it, the core fills with conditional logic for each variant.

**Example.** The checkout calculates taxes for several markets. The team implemented tax calculation as a microkernel inside the Pricing module of the core: the core computes line totals and invokes a tax plug-in selected by market through a registry loaded at start-up. Adding a market means adding one plug-in and its tests. Separately, the nightly settlement export is a pipeline: read confirmed orders, enrich with payment references, group by provider, format and transfer, each step a filter with its own tests.

> [!WARNING]
>
> ### Common Pitfall
>
> A plug-in contract that is too narrow or too leaky. If the contract exposes the core’s internals, every core change breaks plug-ins; if it is too narrow, plug-ins reach around it. Design the contract from the variation that is known to occur, version it, and test every plug-in against it.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how processing is structured.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Pipeline | Processing is a sequence of transformations on a stream or batch | Simple, testable steps; poor fit for interactive, stateful work |
> | Microkernel | Stable core flow with many variants by customer, market or rule | Variation stays out of the core; contract design and versioning effort |
> | Neither: domain modules | Behavior varies by capability rather than by variant of one flow | Normal modularity; no extension mechanism to maintain |

<a id="sec-modular-monolith-service-based"></a>

## 4.4 Modular Monolith and Service-Based Architecture

Between a layered monolith and fine-grained services sit two pragmatic, domain-partitioned styles. A modular monolith keeps one deployable unit with strong internal modules; service-based architecture deploys a handful of coarse-grained domain services, often sharing a database. <a href="#fig-4-4">Figure 4.4</a> compares them.



<a id="fig-4-4"></a>

![Modular monolith and service-based architecture](../../assets/diagrams/rendered/ch04-modular-service-based.png)

*Figure 4.4: Modular monolith and service-based architecture*



<a id="sec_4_4_1"></a>

### 4.4.1 Modular Monolith

**Definition.** A modular monolith is a single deployable unit divided into domain modules, each with a public interface, private internals and its own data, and with dependencies between modules controlled and enforced.

**Purpose.** It provides most of the change isolation of services without the costs of distribution: in-process calls, one deployment, local transactions and simple operations.

**What it includes.** Modules aligned with bounded contexts; a public interface per module, such as a facade, commands and queries, or published events; enforcement of module boundaries through the language’s module system, separate build units or architecture tests; data ownership per module, typically a separate schema per module in one database with no cross-schema queries; and in-process messaging between modules for asynchronous collaboration. <a href="ch06-modularity.md#sec-modularity">Chapter 6</a> covers modularity in depth.

**Why it is needed.** Many systems do not need independent deployment or scaling of their parts, but they do need parts that can be understood and changed independently. A modular monolith provides exactly that and keeps the option to extract a module into a service later, because its boundary already exists.

<a id="sec_4_4_2"></a>

### 4.4.2 Service-Based Architecture

**Definition.** Service-based architecture is a distributed style with a small number, typically four to twelve, of coarse-grained, separately deployed domain services, usually behind a shared user interface and often sharing one database (Richards and Ford).

**Purpose.** It gains some of the deployability, fault isolation and scalability of distribution while avoiding most of the complexity of fine-grained services.

**What it includes.** Domain services, each containing several related capabilities and usually layered internally; one or several user interfaces; an optional gateway; a shared database or a few databases partitioned by domain; synchronous calls between services kept to a minimum; and local ACID transactions within a service, because each service holds a whole business workflow.

**Why it is needed.** It is a practical step for teams that need separate deployment for a few parts of the system but cannot justify the infrastructure, skills and coordination that dozens of fine-grained services require.

<a id="sec_4_4_3"></a>

### 4.4.3 Data in Coarse-Grained Styles

**Definition.** Data ownership in coarse-grained styles is the set of rules stating which module or service may read and write which tables, and how other parts obtain that data.

**Purpose.** It keeps module or service boundaries real. If any part may read any table, the database schema becomes the actual interface, and the boundaries in the code are cosmetic.

**What it includes.** An owner for each table or schema; access by other parts only through the owner’s interface or published events; separate database users or schemas per module to make violations fail; shared reference data, such as currencies, either owned by one part or replicated; and a plan for a part that may later be extracted, so that its data can move with it. In service-based architecture with a shared database, a common practice is to split the persistence model into per-service libraries so that a schema change affects only the services that use those tables.

**Why it is needed.** Shared databases are the most common reason that a “modular” or “service-based” system still behaves like a single tightly coupled unit. Ownership rules let the team keep the simplicity of one database without its coupling.

**Example.** The checkout’s first production version was a modular monolith with Catalogue, Cart, Order, Payment and Notification modules, one schema each, and an architecture test that fails the build on a cross-module reference to internals. When marketing campaigns made catalogue browsing the dominant load, the team extracted Catalogue into a separate service; the extraction took two weeks because the module already had its own interface and schema.

> [!WARNING]
>
> ### Common Pitfall
>
> A “modular” monolith with no enforcement. Modules exist as folders, but any class can call any other and any query can join any table. Within a year, the modules are fiction. Enforce boundaries in the build from the first day; a boundary that is not checked is not a boundary.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the deployment granularity of a domain-partitioned system.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Modular monolith | One or a few teams; uniform characteristics; simplicity valued | Simple operations and local transactions; deploys and scales as one |
> | Service-based | A few parts need separate deployment or scaling | Partial independence at moderate cost; a shared database to govern |
> | Fine-grained services (<a href="#sec-microservices-serverless">Section 4.6</a>) | Many teams, very different characteristics per capability | Maximum independence; highest operational and data complexity |

<a id="sec-event-driven-space-based"></a>

## 4.5 Event-Driven and Space-Based Architecture

Event-driven architecture coordinates components through asynchronous events rather than direct requests; space-based architecture removes the central database from the transactional path to handle extreme and variable load. <a href="#fig-4-5">Figure 4.5</a> shows the two event-driven topologies.



<a id="fig-4-5"></a>

![Event-driven broker and mediator topologies](../../assets/diagrams/rendered/ch04-event-driven.png)

*Figure 4.5: Event-driven broker and mediator topologies*



<a id="sec_4_5_1"></a>

### 4.5.1 Broker and Mediator Topologies

**Definition.** Event-driven architecture is a distributed style in which components react to events, notifications that something happened, and publish further events. In the broker topology, components publish events to a broker and others subscribe, with no central coordinator. In the mediator topology, an event mediator receives an initiating event and orchestrates the steps of a workflow.

**Purpose.** It decouples producers from consumers in time and knowledge, so that components can be added, scaled and fail independently, and so that the system can absorb bursts of work.

**What it includes.** Event types and schemas; the choice of topology per workflow; delivery guarantees, usually at least once, and therefore idempotent consumers; ordering where it matters; error handling, such as retries and dead-letter queues; and the visibility of workflow state, which in the broker topology is spread across components and must be reconstructed through tracing. <a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a> covers messaging and event design inside a system.

**Why it is needed.** Workflows with many independent reactions, such as “order confirmed” triggering notification, analytics, loyalty and fulfilment, become brittle when expressed as synchronous call chains. Events let each reaction evolve and fail on its own.

<a id="sec_4_5_2"></a>

### 4.5.2 Space-Based Architecture

**Definition.** Space-based architecture is a distributed style that keeps the working data set in replicated in-memory data grids within processing units and writes changes to the database asynchronously, so that the database is not on the transactional path (Richards and Ford).

**Purpose.** It removes the database as the scalability bottleneck for workloads with very high or unpredictable concurrency, such as ticket sales or auctions, where adding application instances alone does not help because they all contend for one database.

**What it includes.** Processing units containing application logic and an in-memory data grid; a virtualized middleware that manages request routing, data replication and processing-unit scaling; data pumps that send updates asynchronously to the database; data writers and readers that move data between the database and the grid; and rules for data collisions when the same item is changed in two units before replication.

**Why it is needed.** Some workloads exceed what any single database can serve during peaks, and the peaks are too short to justify permanent capacity. Space-based architecture trades consistency, cost and complexity for elastic scalability; it is a specialist style, not a default.

Both styles avoid a central bottleneck, but they do so for different reasons and at different costs.

<a id="tbl-4-1"></a>



Table 4.1: Event-driven and space-based styles compared

| Aspect | Event-driven | Space-based |
|:---|:---|:---|
| Main driver | Decoupled, asynchronous reaction to business events | Extreme and variable load on shared data |
| Data | Owned by each event processor | Replicated in memory across processing units, written to the database asynchronously |
| Consistency | Eventual, through events | Eventual between grid and database |
| Main risk | Hard-to-follow flows and error handling | Data collisions and the cost of the in-memory grid |



**Example.** In the checkout, the Order service publishes `OrderConfirmed`, and Notification, Loyalty and Fulfilment subscribe through a broker; none of them is known to the Order service. The payment workflow, by contrast, uses a mediator: an orchestrator in the Order service drives reserve inventory, authorize payment and confirm, because the steps must run in order and their state must be visible. The team considered space-based architecture for flash sales and rejected it: the measured peak of 500 orders per second is within the capacity of a partitioned relational database.

<a id="sec_4_5_3"></a>

### 4.5.3 Events Inside a Single Deployable

**Definition.** In-process event-driven design applies the event-driven style inside one deployable unit: modules publish domain events to an in-memory dispatcher or a local outbox, and other modules react to them, without a network broker between them.

**Purpose.** It gives modules of a monolith the decoupling benefits of events — a publisher that does not know its subscribers, side effects that can be added without changing the publisher — while keeping one deployment, one process and, where needed, one transaction. It is also a stepping stone: modules that already communicate by events can later be separated with less redesign.

**What it includes.** A clear choice of dispatch timing for each event: *before commit*, inside the publisher’s transaction, for reactions that must succeed or fail together with the change; or *after commit*, for side effects that must not roll back the business change, such as notifications. A durable local outbox when after-commit reactions must survive a crash, because an in-memory dispatcher loses events when the process stops (<a href="ch15-distributed-workflows-resilience.md#sec-outbox-inbox">Section 15.3</a>). The same naming and contract discipline as for integration events, so that the event describes a business fact rather than an internal call (<a href="ch09-tactical-domain-modeling.md#sec-domain-events">Section 9.5</a>). Observability of handlers — which ran, how long they took and which failed — because control flow is no longer visible in the call stack. And a rule that handlers in other modules depend on the event contract only, never on the publisher’s internals.

**Why it is needed.** Many systems adopt a broker to decouple modules that live in the same process, and pay for network failure modes, serialization and operations they did not need. Others call every reacting module directly from the publisher, which couples the core flow to every side effect. In-process events are the middle path, and the choice of timing decides whether they are safe.

**Example.** In the checkout core, `OrderConfirmed` is dispatched after commit to Loyalty and Notification handlers inside the modular monolith through a local outbox table, and the same outbox rows are relayed to the broker for other quanta. When Notification later moved to its own deployment, its handler was replaced by a broker subscription with no change to Ordering.

> [!WARNING]
>
> ### Common Pitfall
>
> Using events for request–response. A component publishes an event and waits for a reply event to continue the user’s request. It gains the complexity of asynchronous messaging and none of its decoupling. Use a direct call when the caller needs an answer to proceed; use events for reactions the caller does not wait for.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a multi-step workflow is coordinated.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Broker (choreography) | Independent reactions that may grow in number | High decoupling and scalability; workflow state is hard to see |
> | Mediator (orchestration) | Ordered steps, compensation and visible state needed | Clear control and error handling; the mediator is a coupling point |
> | Synchronous calls | Few steps, caller needs the result immediately | Simple to follow; temporal coupling and cascading failure |

<a id="sec-microservices-serverless"></a>

## 4.6 Microservices and Serverless

Microservices take domain partitioning and distribution to their most fine-grained form; serverless functions take it further by removing servers from the team’s concerns. Both are powerful and both are often adopted for the wrong reasons. <a href="#fig-4-6">Figure 4.6</a> shows the forces that push service granularity in each direction.



<a id="fig-4-6"></a>

![Granularity disintegrators and integrators for services](../../assets/diagrams/rendered/ch04-granularity.png)

*Figure 4.6: Granularity disintegrators and integrators for services*



<a id="sec_4_6_1"></a>

### 4.6.1 Microservices

**Definition.** Microservices is a distributed, domain-partitioned style in which each service implements one bounded context or a part of one, owns its data exclusively, and is deployed, scaled and changed independently by one team.

**Purpose.** It maximizes independence: of deployment, of scaling, of technology choice, of failure and of team decision-making. It allows many teams to work in parallel on one system without coordinating releases.

**What it includes.** Services sized to a bounded context; a database per service; communication through well-defined APIs and events, with no shared tables; operational infrastructure for service discovery, configuration, observability and deployment, often provided by a platform team (*Solutions Architecture Handbook*, [Chapter 17](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch17-platform-architecture.md)); patterns for distributed data, such as sagas and the outbox (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>); and contracts and versioning between services. A service is only independent if it can be deployed without coordinating with others, which is the practical test.

**Why it is needed.** At a certain scale of teams and rate of change, coordinating releases of one deployable unit becomes the bottleneck. Microservices remove that bottleneck at the cost of distributed-systems complexity, which is only worth paying when the bottleneck is real.

<a id="sec_4_6_2"></a>

### 4.6.2 Serverless Functions

**Definition.** Serverless functions, often called functions as a service, are units of code deployed to a platform that runs them on demand in response to events or requests, scales them automatically and charges per execution.

**Purpose.** They remove server and capacity management from the team and match cost to usage, which suits event-driven, bursty or low-volume workloads.

**What it includes.** Functions triggered by requests, messages, schedules or storage events; state held outside the function, in managed stores; limits on execution time, memory and concurrency; cold-start latency when a new instance starts; and the binding of code to the platform’s event and configuration model. Functions can implement one service’s operations, glue between managed services, or the whole of a small system. Keeping business logic in plain modules behind a thin function adapter, as in the hexagonal style of <a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>, limits lock-in and makes local testing possible.

**Why it is needed.** Many workloads, such as image processing on upload, scheduled reports or webhooks, run rarely or unpredictably. Running servers for them wastes money and attention; functions fit them well.

<a id="sec_4_6_3"></a>

### 4.6.3 Granularity: Disintegrators and Integrators

**Definition.** Granularity drivers are the forces that justify splitting a service, called disintegrators, and the forces that justify keeping or putting functions together, called integrators (Ford, Richards, Sadalage and Dehghani, *Software Architecture: The Hard Parts*).

**Purpose.** They replace intuition (“this feels too big”) with explicit reasons, so that a service boundary can be defended or challenged on evidence.

**What it includes.** Disintegrators: different scope and cohesion of function, different rates of change, different scalability and throughput needs, fault tolerance, security boundaries and extensibility. Integrators: the need for an ACID transaction across the functions, a shared workflow with frequent synchronous calls between them, shared code that changes together, and strong data relationships. A split is justified when its disintegrators outweigh its integrators for the characteristics that rank highest. <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a> applies these drivers to decomposition in depth.

**Why it is needed.** Services that are too large lose the benefits of distribution; services that are too small turn every operation into a distributed transaction. Most painful microservice architectures are too fine-grained, not too coarse.

**Example.** The checkout’s Payment capability was a candidate for splitting into “authorization”, “capture” and “refund” services. Their rates of change and scaling needs were similar, and capture and refund needed transactional consistency with authorization records. The integrators dominated, so Payment stayed one service. By contrast, Catalogue search had very different scaling and change rates from Order, which justified a separate service. Receipt generation became a serverless function triggered by `OrderConfirmed`, because it runs only on that event and has no latency objective.

> [!WARNING]
>
> ### Common Pitfall
>
> Services per entity. The team creates a Customer service, an Order service, an OrderLine service and a Product service, mirroring tables. Every use case spans several services, needs distributed transactions and fails when any of them is slow. Size services by business capability and by granularity drivers, not by data entities.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide whether a capability becomes its own service.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Separate service | Disintegrators dominate: different scaling, change rate, security or fault needs | Independent deployment and scaling; network, data and operational costs |
> | Module in an existing service | Integrators dominate: shared transactions, chatty workflow | Local consistency and simplicity; shares the service’s deployment |
> | Serverless function | Event-triggered, bursty or rare work with no tight latency objective | Pay per use and no servers; platform limits, cold starts and lock-in |

<a id="sec-selecting-styles"></a>

## 4.7 Selecting and Combining Styles

Selecting a style is a trade-off analysis against the ranked characteristics of <a href="ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a>, not a choice of fashion. Most systems end up with a primary style and local variations. <a href="#fig-4-7">Figure 4.7</a> shows the selection process.



<a id="fig-4-7"></a>

![Selecting a style from characteristics, constraints and quanta](../../assets/diagrams/rendered/ch04-selection.png)

*Figure 4.7: Selecting a style from characteristics, constraints and quanta*



Style selection is rarely free. The organization’s technology standards often state which runtimes, data stores and messaging products are adopted, held or retired, and a style that depends on a retired technology carries a cost from the first day. The *Enterprise Architecture Handbook* describes the enterprise standards catalogue and technology radar in [Section 13.2](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch13-technology-architecture-and-standards.md#sec-standards-catalogue-radar).

<a id="sec_4_7_1"></a>

### 4.7.1 Comparing Styles Against Characteristics

**Definition.** A style comparison rates candidate styles against the system’s driving characteristics and constraints, so that the strengths and weaknesses of each are visible side by side.

**Purpose.** It narrows the candidates quickly and makes the reasoning reviewable. A reviewer can disagree with one rating instead of with the whole conclusion.

**What it includes.** The ranked characteristics from <a href="ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a>; indicative strengths of each style, such as those in <a href="#tbl-4-2">Table 4.2</a>; the constraints that eliminate options, such as team size, skills, budget and operating platform; and a short written argument for the shortlisted styles. Ratings are starting points: an excellent team can make a weak style work for a characteristic, and a poor implementation can waste a style’s strength.

<a id="tbl-4-2"></a>



Table 4.2: Indicative strengths of architectural styles, adapted from the comparisons in Richards and Ford

| Style | Partitioning | Deployability | Scalability | Fault tolerance | Simplicity and cost |
|:---|:---|:---|:---|:---|:---|
| Layered | Technical | Low | Low | Low | High |
| Pipeline | Technical | Low to medium | Low to medium | Low | High |
| Microkernel | Technical or domain | Medium | Low | Low | High |
| Modular monolith | Domain | Low to medium | Low to medium | Low | High |
| Service-based | Domain | Medium to high | Medium | Medium to high | Medium |
| Event-driven | Technical or domain | High | High | High | Low |
| Space-based | Domain and technical | Medium | Very high | Medium to high | Low |
| Microservices | Domain | Very high | Very high | High | Low |



**Why it is needed.** Without a comparison, style choices are made by familiarity or trend, and the team discovers the style’s weaknesses in production. Writing the comparison down also makes the decision record (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>) easy to produce.

<a id="sec_4_7_2"></a>

### 4.7.2 Hybrids and Architecture Quanta

**Definition.** A hybrid architecture uses different styles for different parts of a system, usually one per architecture quantum, combined with a consistent communication style between the parts.

**Purpose.** Real systems have parts with different characteristics. Hybrids let each part use the style its characteristics need, instead of forcing the most demanding style on everything.

**What it includes.** Identifying quanta, parts that need different characteristics and can deploy independently; choosing a style for each quantum; choosing the integration style between quanta, typically events or APIs; and keeping the number of distinct styles small enough for the team to master. Common combinations include microservices that are each hexagonal or layered inside, a modular monolith with a few extracted services, and event-driven integration between otherwise independent applications.

**Why it is needed.** The single-style answer is usually wrong for a system of any size. Treating style as a per-quantum decision lets the architecture spend complexity only where the characteristics demand it.

**Example.** The checkout team compared a modular monolith, service-based architecture and microservices against its ranked characteristics: data integrity, availability at peak, modifiability and scalability. Microservices rated highest on scalability but lowest on integrity, because the order flow would span several services. The team chose a hybrid: a modular core of Cart, Order and Payment deployed together, a separate Catalogue service for read-heavy scaling, event-driven integration for Notification and Loyalty, and one serverless function for receipts.

<a id="sec_4_7_3"></a>

### 4.7.3 Recording and Revisiting the Style Decision

**Definition.** The style decision is the choice of partitioning, deployment topology and dominant interaction model for a system or quantum. Recording it means writing down the characteristics that drove it, the alternatives rejected and the conditions under which it should be revisited; revisiting it means checking those conditions as the system grows.

**Purpose.** The style is the most expensive decision to reverse, and it is often made under assumptions about load, team size and rate of change that do not hold for long. A recorded decision with explicit triggers turns a future, painful debate about “re-architecting” into a planned review against criteria agreed in advance.

**What it includes.** A decision record that lists the ranked characteristics and how each candidate style scores against them (<a href="#sec_4_7_1">Section 4.7.1</a>); the quanta and the reason each exists; the known weaknesses of the chosen style and the mitigations in place; revisit triggers stated as observable conditions — for example, a team count, a deployment frequency that the single pipeline cannot sustain, a component whose scaling profile diverges from the rest, or a recurring class of incident; and the expected migration path if a trigger fires, such as extracting a module along its existing boundary (<a href="ch06-modularity.md#sec_6_5_3">Section 6.5.3</a>) or merging services that always change together (<a href="ch11-decomposition.md#sec_11_6_1">Section 11.6.1</a>). The record is reviewed at a fixed interval and whenever a trigger is observed.

**Why it is needed.** Without recorded triggers, style changes are driven by fashion or frustration rather than evidence, and either happen too late, after the old style has become a bottleneck, or too early, adding distribution costs that the system did not need. Stating the migration path in advance also keeps the current design compatible with it, for example by avoiding cross-module transactions in a monolith that may later be split.

**Example.** The checkout’s style record names three triggers: a third team owning part of the core, a regulatory requirement to isolate payment data, or core deployments blocked more than twice a month by unrelated changes. Eighteen months later the second trigger fired, and Payment was extracted along its existing module boundary, as described in <a href="../appendices/appendix-a-worked-cases.md#sec_a_5">Appendix A.5</a>.

> [!WARNING]
>
> ### Common Pitfall
>
> Selecting a style by what other companies use. A team adopts microservices because large technology companies use them, without having their team count, platform or rate of change. Select from your own ranked characteristics and constraints, and record why the alternatives lost.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how many styles the system uses.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | One style throughout | Uniform characteristics; small or single team | Consistent and easy to learn; some parts over- or under-served |
> | A primary style with local variations | A few parts with distinct characteristics | Complexity where needed; integration between styles to design |
> | Different styles per team or quantum | Large system, many teams, very different needs | Optimal per part; risk of fragmentation and skills spread thin |

<a id="sec-styles-worked-example"></a>

## 4.8 Worked Example — Choosing the Checkout’s Style

*In practice:* The checkout platform was being rebuilt to support three new markets and twice-yearly campaigns with five times normal load. The team had eight developers in two teams.

**Characteristics and constraints.** The ranked characteristics were data integrity, availability at peak (99.9%), modifiability for new markets and payment providers, and scalability to 500 orders per second with p99 below two seconds. Constraints were two teams, an existing relational database skill set and a container platform already operated by a platform team.

**Candidates.** The team shortlisted three styles and summarized them in <a href="#tbl-4-3">Table 4.3</a>.

<a id="tbl-4-3"></a>



Table 4.3: Candidate styles for the checkout platform

| Candidate | Strength for this system | Weakness for this system | Verdict |
|:---|:---|:---|:---|
| Modular monolith | Local transactions for order and payment; simple operations for two teams | Catalogue browsing load forces scaling the whole system | Basis of the core |
| Service-based (five services, shared database) | Separate scaling for catalogue | Shared database couples schemas; little gain over modules for the core | Rejected |
| Microservices (eight services) | Maximum independence and scaling | Order flow spans services; two teams cannot operate eight services well | Rejected |



**Decision.** The team chose a hybrid with two quanta and event-driven integration. The core quantum is a modular monolith containing Cart, Order and Payment, each a domain module with its own schema, structured internally in the hexagonal style of <a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>. The Catalogue quantum is a separate service with a read-optimized store, scaled independently. Notification and Loyalty subscribe to events from the core through a broker. Tax rules use a microkernel inside Pricing, and receipt generation is a serverless function.

**Rejected alternatives on record.** The decision record keeps the reasoning for the two rejected candidates. Microservices were rejected because two teams could not operate eight services with their pipelines, data stores and on-call duties, and because order placement needed transactional consistency across Cart, Order and Payment that would have required sagas from day one. The service-based option was rejected because its shared database would have coupled the schemas of all five services, giving separate deployment without separate change. The record also states the triggers for revisiting the decision (<a href="#sec_4_7_3">Section 4.7.3</a>), so that the question raised after the first year had criteria to be judged against.

**Fitness functions.** Architecture tests fail the build on any cross-module reference to internals or cross-schema query. A contract test checks that every event the core publishes matches its schema. A nightly load test checks the core at 500 orders per second and Catalogue at its own peak.

**The decision record.** The choice was recorded as the first decision of the rebuild, in the form of <a href="../appendices/appendix-f-templates.md#sec_app_f">Appendix F</a>. Its context section restated the ranked characteristics, the two teams of four developers and the container platform. Its decision section named the two quanta, the modules of the core and the integration by events. Its consequences section listed what the team accepted: one deployable unit for the core, which means one release for Cart, Order and Payment; a shared database server with separate schemas, which keeps local transactions but makes the database a single point of failure for the core; and an event broker to operate from the first release. The record also listed the work it created, such as the architecture tests and the broker’s runbook, so that the cost of the choice was visible in the plan.

**Revisit triggers.** The record named four conditions that would reopen the decision, each with a measure. A third team formed to own one module would make independent deployment worth its cost. A module whose release cadence differed from the rest for two consecutive quarters would be a candidate for extraction. A regulatory requirement for separate access controls or audit on one module would justify a separate deployment. And core load above 1,500 orders per second, three times the design peak, would require a new capacity analysis, because the single database would then be the limit. The second and third triggers were both met eighteen months later for Payment, which led to the extraction described in <a href="../appendices/appendix-a-worked-cases.md#sec_a_5">Appendix A.5</a>; the record of that extraction cites this one.

**Cost comparison.** The team also estimated the running cost of each candidate, because the business had asked whether the hybrid was cheaper or only simpler. The modular monolith with a separate Catalogue needed three production deployments, one relational database server and one broker. The microservices candidate needed eight deployments, eight databases or schemas with separate credentials, the same broker and a service mesh for the traffic between services. The estimate put the operating cost of the microservices candidate at about two and a half times the hybrid’s, before counting on-call duty, and the team included the figure in the record as one reason among several, not as the deciding one.

**Result after one year.** Two new markets were added through tax plug-ins and configuration. During the autumn campaign, Catalogue scaled to six times its normal instance count while the core needed only twice; no cross-module violation reached the main branch. The team recorded one open question for review at the next growth step: whether Payment should become a separate quantum if a third team is formed to own it.

> [!NOTE]
>
> ### Review Checklist — Architectural Styles
>
> - The top-level partitioning is stated and is domain-based unless there is a recorded reason.
> - The deployment topology is justified by characteristics, not by modularity alone.
> - Architecture quanta are identified, with the characteristics each must meet.
> - Each distributed boundary has its disintegrators and integrators recorded.
> - Data ownership is defined for every table or schema, and enforced.
> - The chosen style is compared against at least two alternatives, with the reasons they lost.
> - Fitness functions protect the boundaries and characteristics the style was chosen for.
> - The style decision is recorded with its revisit triggers and the expected migration path.

<a id="sec_4_9"></a>

## 4.9 Chapter Review

<a id="sec_4_9_1"></a>

### 4.9.1 Key Takeaways

- Compare styles on two axes, technical or domain partitioning and monolithic or distributed deployment, before comparing their names.
- Layering is sound inside a domain module or a small application, but as the top-level structure it spreads most features across every layer.
- A modular monolith or a few coarse-grained services give domain partitioning without the operating cost of fine-grained services; event-driven and space-based styles trade simplicity for decoupling and extreme load.
- Microservices and serverless functions pay off only when granularity disintegrators outweigh integrators such as shared transactions and team capacity.
- Most systems need one primary style with local variations; choose it by trade-off analysis against ranked characteristics, record the decision and name the triggers that would reopen it.

<a id="sec_4_9_2"></a>

### 4.9.2 Review Questions

1.  Why does the top-level partitioning, by technical role or by domain, matter more for everyday change than the choice of deployment topology (<a href="#sec-style-taxonomy">Section 4.1</a>)?
2.  When is a modular monolith a better choice than service-based architecture, and how does each handle data (<a href="#sec-modular-monolith-service-based">Section 4.4</a>)?
3.  Which granularity disintegrators and integrators would you weigh before making a capability its own service (<a href="#sec-microservices-serverless">Section 4.6</a>)?
4.  Why did the checkout team reject microservices, and which revisit triggers in its decision record would justify reconsidering them (<a href="#sec-styles-worked-example">Section 4.8</a>)?

<a id="sec_4_10"></a>

## 4.10 Further Reading

<!-- library:further-reading ch04 -->

- Richards, M. and Ford, N. *Fundamentals of Software Architecture*. O’Reilly, 2020. The style taxonomy, architecture quanta and the comparison of layered, pipeline, microkernel, service-based, event-driven, space-based and microservices styles.
- Ford, N., Richards, M., Sadalage, P. and Dehghani, Z. *Software Architecture: The Hard Parts*. O’Reilly Media, 2021. Service granularity, disintegrators and integrators, and distributed data.
- Poltorak, D. *Architectural Metapatterns: The Pattern Language of Software Architecture*. Self-published, 2025. Structural forms that recur at every scale and how styles combine.
- Buschmann, F., Meunier, R., Rohnert, H., Sommerlad, P. and Stal, M. *Pattern-Oriented Software Architecture, Volume 1: A System of Patterns*. Wiley, 1996. Layers, pipes and filters, broker and microkernel as architectural patterns.
- Richards, M. and Ford, N. *Fundamentals of Software Architecture*, 2nd ed. O’Reilly Media, 2025. The style catalogue revised, with updated comparisons against characteristics.

<!-- /library -->

- *Solutions Architecture Handbook*, [Section 11.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_1): architectural styles at solution level, and [Chapter 17](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch17-platform-architecture.md) on the platforms that distributed styles depend on.

---

← [3. Quality Attribute Tactics](ch03-quality-attribute-tactics.md) · [Contents](../../README.md) · [5. Domain-Centric Architectures](ch05-domain-centric-architectures.md) →
