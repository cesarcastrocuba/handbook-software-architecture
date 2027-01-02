← [18. Secure Software Design](ch18-secure-software-design.md) · [Contents](../../README.md) · [20. Observability and Operability by Design](ch20-observability-operability.md) →

<a id="sec-performance-concurrency"></a>

# 19. Performance and Concurrency by Design

Performance is often treated as a late concern: something to tune before launch, after the design is fixed. It is cheaper to design in. Where work waits, how components share resources, how many requests run at once and how much data crosses each boundary are architectural decisions, made long before anyone measures them. This chapter covers latency, throughput and contention, concurrency models, resource management patterns, data access, serialization and network efficiency, and the workflow of profiling and optimization. <a href="ch03-quality-attribute-tactics.md#sec-performance-scalability">Section 3.3</a> introduced performance and scalability tactics, <a href="ch07-design-patterns.md#sec-concurrency-patterns">Section 7.6</a> covered concurrency patterns and <a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a> covered resilience under load. <a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a> covers performance testing, and <a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a> covers the observability that makes performance visible in production; the *Solutions Architecture Handbook* covers capacity and scalability across systems. This chapter covers how the code and internal design of one system make it fast.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A component misses its latency or throughput objectives, and the cause is not obvious.
> - The team is choosing between threads, asynchronous code, actors or other concurrency models.
> - Pools, caches, queries or payloads need sizing before a peak.
> - Performance work is proposed and needs an objective, a measurement and a guard.

> [!TIP]
>
> ### Key Takeaway
>
> Measure before optimizing, and optimize where time is actually spent: usually waiting and moving data, not computing. Set objectives and budgets, choose a concurrency model that fits the workload, bound every resource pool, shape queries and payloads deliberately, and treat contention as a design problem. Profile to find the cause, change one thing at a time and guard each gain against regression.

<a id="sec-latency-throughput"></a>

## 19.1 Latency, Throughput and Contention

Performance discussions go astray when the terms are vague. Latency, throughput, utilization and contention are related by simple laws that explain most of the behaviour teams see under load. <a href="#fig-19-1">Figure 19.1</a> shows how latency rises as utilization approaches capacity.



<a id="fig-19-1"></a>

![Latency, throughput and utilization in a component under increasing load](../../assets/diagrams/rendered/ch19-latency.png)

*Figure 19.1: Latency, throughput and utilization in a component under increasing load*



<a id="sec_19_1_1"></a>

### 19.1.1 Latency and Its Distribution

**Definition.** Latency is the time between a request and its response, as experienced by the caller. Its distribution describes how latency varies across requests.

**Purpose.** Describing latency as a distribution rather than an average reveals the slow requests that users notice and that averages hide.

**What it includes.** Percentiles, such as p50, p95, p99 and p99.9, measured over defined windows; the distinction between service time, the time spent working, and waiting time, spent in queues and on dependencies; tail latency amplification, where a request that fans out to many components is as slow as the slowest of them, so a rare slow response becomes common at the top (Kleppmann); measurement at the client as well as at the server, because queues before the server are invisible to it; and histograms rather than precomputed averages, so that percentiles can be aggregated correctly.

**Why it is needed.** An average of 80 milliseconds can hide a p99 of four seconds. Objectives stated as averages are met while customers abandon their carts.

<a id="sec_19_1_2"></a>

### 19.1.2 Throughput, Utilization and Queues

**Definition.** Throughput is the number of operations completed per unit of time. Utilization is the fraction of time a resource is busy. Queues form when work arrives faster than it is served.

**Purpose.** Understanding their relationship explains why systems slow down sharply well before they reach full utilization.

**What it includes.** Little’s Law, which relates the average number of requests in a system to throughput multiplied by average time in the system, and so links concurrency limits, latency and throughput; the queueing effect by which waiting time grows steeply as utilization approaches one hundred percent; the practice of running at utilization levels that leave headroom for bursts; identification of the bottleneck, the resource whose capacity limits throughput; and the observation that adding capacity anywhere other than the bottleneck does not help.

**Why it is needed.** Teams that plan capacity for average utilization near full are surprised by latency spikes at modest bursts. Queueing behaviour is predictable once it is understood, and it guides headroom, limits and load shedding (<a href="ch15-distributed-workflows-resilience.md#sec-bulkheads-backpressure">Section 15.5</a>).

<a id="sec_19_1_3"></a>

### 19.1.3 Contention and Coherence

**Definition.** Contention is the delay caused when concurrent work competes for a shared resource, such as a lock, a database row or a connection. Coherence cost is the overhead of keeping shared state consistent among concurrent workers.

**Purpose.** It explains why adding instances or threads can stop improving throughput, or even reduce it.

**What it includes.** Serial fractions of work that cannot be parallelized, which limit speed-up however many workers are added (Amdahl’s Law); lock contention on hot rows, counters and in-memory structures; coherence costs such as cache invalidation, distributed locks and coordination between replicas; designs that remove shared mutable state, such as partitioning by key, append-only writes and per-partition aggregation; and optimistic concurrency where conflicts are rare (<a href="ch10-data-design.md#sec-transactions">Section 10.3</a> and <a href="ch07-design-patterns.md#sec-concurrency-patterns">Section 7.6</a>).

**Why it is needed.** A design with a single hot counter or a global lock scales until it suddenly does not. Identifying contention points at design time avoids discovering them during the busiest day of the year.

<a id="sec_19_1_4"></a>

### 19.1.4 Performance Objectives and Budgets

**Definition.** Performance objectives are measurable targets for latency, throughput and resource use. A performance budget divides an end-to-end objective among the components and steps that contribute to it.

**Purpose.** They turn “fast enough” into numbers that designs can be checked against, and give each team a share of the end-to-end target.

**What it includes.** Objectives derived from quality attribute scenarios (<a href="ch03-quality-attribute-tactics.md#sec-scenarios-to-tactics">Section 3.1</a>) and service-level objectives (the *Solutions Architecture Handbook*, [Section 14.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch14-observability-reliability-and-sre.md#sec_14_2)), stated as percentiles under stated load; budgets per step, such as 50 milliseconds for authentication and 200 for pricing within a 500-millisecond checkout objective; budgets for resource use, such as memory per instance or queries per request; front-end budgets for page weight and rendering (<a href="ch13-front-end-architecture.md#sec-front-end-architecture">Chapter 13</a>); and checks of budgets in tests and in production telemetry.

Calls to language models need budgets of their own, because their latency grows with the number of tokens generated and varies with the provider’s load. Such a budget usually states the time to the first token, which users perceive when the answer is streamed, the total time and a cost per request; the order-support assistant of <a href="ch25-ai-in-software-architecture.md#sec-ai-worked-example">Section 25.6</a> works to a four-second deadline with streaming and falls back when the deadline is missed (<a href="ch25-ai-in-software-architecture.md#sec_25_2_2">Section 25.2.2</a>).

**Why it is needed.** Without budgets, each component is “fast” by its own measure while the end-to-end journey is slow. Budgets make the trade-offs between components explicit and assign responsibility for them.

**Example.** The checkout’s objective is a p99 of 800 milliseconds for placing an order at peak load. Ordering’s budget is 300 milliseconds, of which 120 are allocated to the stock reservation call. Measurement showed that the p50 was 90 milliseconds but the p99 was 1.4 seconds, almost all of it spent waiting for database connections during bursts. The fix was not faster code but a larger, separately bounded pool for checkout writes and the removal of a global sequence used for order numbers, a contention point under peak load.

<a id="sec_19_1_5"></a>

### 19.1.5 Capacity Models

**Definition.** A capacity model is a simple quantitative description of how much work a component can do with given resources, derived from measured service times and the relationship between arrival rate, concurrency and latency. Little’s law — the average number of requests in a system equals the arrival rate times the average time each spends in it — is its basic tool.

**Purpose.** A capacity model turns performance objectives into resource decisions: how many instances, threads, connections and partitions are needed for a target load, and where the first bottleneck will appear. It replaces guesses and default settings with numbers that can be checked against load tests.

**What it includes.** Measured service time per operation and per resource on the critical path, such as CPU time per request and database time per query. The target arrival rate at peak, with headroom. Concurrency at each stage derived from Little’s law — for example, 500 requests per second with 40 milliseconds of database time each need about 20 connections busy on average — and pool sizes set above that average to absorb variation, but below the limit of the shared resource (<a href="#sec_19_3_1">Section 19.3.1</a>). Utilization targets that keep queues short, since latency grows sharply as a resource approaches saturation (<a href="#sec_19_1_2">Section 19.1.2</a>). The scaling unit and its limits: what one instance can handle, and which shared resource stops horizontal scaling. And validation of the model against a load test, adjusting it where measurements differ.

**Why it is needed.** Pool sizes, instance counts and partition numbers are often left at defaults or copied from another service. The system then fails at peak because of a pool sized for last year’s load, or wastes resources in every quiet hour. A model with explicit assumptions makes these settings reviewable and shows which measurement would change them.

**Example.** The Order service’s model showed that order placement needs about 25 milliseconds of database time per request. At the sale target of 1,500 placements per second, that is about 38 busy connections on average across the service; with twelve instances, the team set each pool to six connections, keeping the database’s connection limit of 150 well clear of other users, and the load test confirmed the model within ten percent.

> [!WARNING]
>
> ### Common Pitfall
>
> Optimizing without measuring. A developer spends a week rewriting a serialization routine that takes two percent of request time, while requests spend sixty percent waiting for a lock. Profile and trace first, then optimize the largest contributor.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to improve a component that misses its latency objective.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Remove waiting and contention | Time is spent in queues, locks or pools | Often the largest gain; may need design changes |
> | Reduce work per request | Time is spent computing or in data access | Faster service; needs profiling and careful changes |
> | Add capacity | Bottleneck is a scalable resource | Quick; costs more and does not fix contention |

<a id="sec-concurrency-models"></a>

## 19.2 Concurrency Models

How a component runs many operations at once shapes its performance, its failure modes and the code developers write. Each model fits some workloads and not others. <a href="#fig-19-2">Figure 19.2</a> compares the main models.



<a id="fig-19-2"></a>

![Concurrency models: threads, event loops, actors and data parallelism](../../assets/diagrams/rendered/ch19-concurrency.png)

*Figure 19.2: Concurrency models: threads, event loops, actors and data parallelism*



<a id="sec_19_2_1"></a>

### 19.2.1 Threads and Shared Memory

**Definition.** In the thread-per-request model, each concurrent operation runs on its own thread, and threads communicate through shared memory protected by synchronization.

**Purpose.** It lets developers write straightforward sequential code while the runtime and operating system interleave many requests.

**What it includes.** Thread pools with bounded sizes; locks, atomic operations and concurrent data structures for shared state; the hazards of race conditions, deadlocks and visibility errors; the memory and switching cost of operating-system threads, which limits how many can wait at once; and lightweight or virtual threads in some runtimes, which reduce that cost and let blocking code scale to many more concurrent waits.

**Why it is needed.** Thread-per-request is the simplest model to read and debug, and many components never need anything else. Its limits appear when many requests spend most of their time waiting on input and output.

<a id="sec_19_2_2"></a>

### 19.2.2 Asynchronous and Event-Loop Models

**Definition.** In asynchronous models, operations that wait for input or output release their thread and resume when the result is ready, typically through an event loop and constructs such as callbacks, futures or async functions.

**Purpose.** They let a small number of threads serve many concurrent operations that spend most of their time waiting.

**What it includes.** Event loops based on the reactor and proactor patterns (Schmidt et al.; <a href="ch07-design-patterns.md#sec-concurrency-patterns">Section 7.6</a>); non-blocking libraries for network, database and file access; async and await constructs that keep code readable; the rule that blocking calls must never run on the event loop; propagation of cancellation, deadlines and context through asynchronous boundaries (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>); and the difficulty of reading stack traces and profiles of asynchronous code without tool support.

**Why it is needed.** Components that call many dependencies, such as gateways and backends for front-ends, spend most of their time waiting. Asynchronous models serve them with far fewer resources, at the cost of a programming model that punishes a single blocking call.

<a id="sec_19_2_3"></a>

### 19.2.3 Actors and Message Passing

**Definition.** In the actor model, independent actors hold private state and communicate only by sending asynchronous messages; each actor processes one message at a time.

**Purpose.** It removes shared mutable state, and with it most locks, by giving each piece of state a single owner.

**What it includes.** Actors with mailboxes; location transparency, where actors may run in one process or across a cluster; supervision hierarchies that restart failed actors; designs that map aggregates or sessions to actors, so that each instance’s updates are serialized naturally; and concerns such as mailbox growth, message ordering and the difficulty of request–response interactions between actors. Channels and communicating sequential processes offer a related model built on explicit channels rather than addressed actors.

**Why it is needed.** Highly concurrent stateful workloads, such as many live sessions or devices, are hard to build safely with locks. Actors make each unit of state single-threaded by construction.

<a id="sec_19_2_4"></a>

### 19.2.4 Data Parallelism and Choosing a Model

**Definition.** Data parallelism divides a large computation into independent pieces processed at the same time on multiple cores or machines. Choosing a model means matching the concurrency model to the workload’s mix of waiting and computing.

**Purpose.** It ensures that compute-heavy work uses available cores and that the model chosen fits how the component actually spends its time.

**What it includes.** Parallel loops, map-reduce style processing and parallel streams for computation over large collections; partitioning of work to avoid shared state; the rule that parallelism helps compute-bound work and asynchrony helps input-and-output-bound work; consistency of model within a component, since mixing models adds complexity; and consideration of team familiarity and runtime support (Breshears).

**Why it is needed.** Applying an asynchronous model to compute-bound work gains nothing, and parallelizing work that is waiting on a database only increases contention. The right model depends on the workload, which must be measured.

The concurrency models suit different kinds of work.

<a id="tbl-19-1"></a>



Table 19.1: Concurrency models compared

| Model | Unit of concurrency | Best for | Main hazard |
|:---|:---|:---|:---|
| Threads and shared memory | Thread per operation | CPU work and simple blocking code | Races and deadlocks on shared state |
| Asynchronous event loop | Task suspended while waiting | Many concurrent input and output waits | Blocking calls that stall the loop |
| Actors | Actor processing one message at a time | Independent stateful entities | Mailbox growth and message ordering |
| Data parallelism | Partition of a large dataset | Large computations on independent data | Skewed partitions and merge cost |



**Example.** Ordering’s API uses a thread-per-request model with lightweight threads, because its code is mostly sequential business logic with a few dependency calls. The web BFF, which fans out to six services per page, uses an asynchronous model with deadlines propagated through each call. A pricing recalculation job that runs over the whole catalogue after a currency update uses data parallelism over partitions of products, cutting its run time from fifty minutes to seven.

> [!WARNING]
>
> ### Common Pitfall
>
> Blocking the event loop. A developer calls a synchronous library for password hashing inside an asynchronous handler. Under load, every request on that instance stalls behind it. Keep blocking and compute-heavy work off the event loop, and detect blocking calls in tests.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the concurrency model for a component.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Threads (including lightweight threads) | Sequential business logic with moderate concurrency | Simple code; careful handling of shared state |
> | Asynchronous event loop | Many concurrent waits on input and output | Efficient; blocking calls are dangerous |
> | Actors | Many independent stateful entities | No shared state; harder request–response and debugging |

<a id="sec-resource-management"></a>

## 19.3 Resource Management Patterns

Components consume finite resources: connections, threads, memory, file handles and the capacity of their dependencies. Managing them deliberately keeps performance predictable. <a href="#fig-19-3">Figure 19.3</a> shows the resources around a request and the patterns that manage them.



<a id="fig-19-3"></a>

![Resource management patterns along a request path](../../assets/diagrams/rendered/ch19-resources.png)

*Figure 19.3: Resource management patterns along a request path*



Efficient use of resources also lowers energy use and cost across the estate. The *Enterprise Architecture Handbook* covers green IT and software carbon as enterprise goals in [Section 23.2](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch23-sustainable-and-responsible-enterprise-architecture.md#sec-green-it).

<a id="sec_19_3_1"></a>

### 19.3.1 Pooling and Bounded Resources

**Definition.** Pooling keeps a set of expensive resources, such as database connections or threads, for reuse across requests. Bounding sets explicit limits on every pool and queue.

**Purpose.** Pooling avoids the cost of creating resources per request; bounding prevents one burst from consuming everything.

**What it includes.** Connection pools sized from measured concurrency and the capacity of the dependency, not from defaults; the total connections that all instances can open, compared with what the database can serve; timeouts for acquiring a resource from a pool; separate pools for workloads of different importance (<a href="ch15-distributed-workflows-resilience.md#sec-bulkheads-backpressure">Section 15.5</a>); monitoring of pool usage and wait time; and release of resources in all code paths, including errors.

**Why it is needed.** Pools that are too small create queues; pools that are too large overload the dependency, which then slows everyone. Twenty instances with a pool of fifty each can open a thousand connections to a database that serves two hundred well.

<a id="sec_19_3_2"></a>

### 19.3.2 Caching for Performance

**Definition.** Caching stores the results of expensive operations so that later requests can reuse them (<a href="ch10-data-design.md#sec-caching">Section 10.6</a>).

**Purpose.** It reduces latency and load on slow or expensive resources for data that is read more often than it changes.

**What it includes.** Caches at the levels covered in <a href="ch10-data-design.md#sec-caching">Section 10.6</a>, from the client to the database; measurement of hit rates and of latency with and without the cache; protection against stampedes, where many requests recompute the same missing entry at once, using request coalescing or early refresh; bounds on cache memory with eviction policies; and awareness that a cache that hides a slow dependency becomes a critical dependency itself, because the system cannot handle a cold cache at peak load.

**Why it is needed.** Caching is the most powerful and most frequently misused performance tactic. Designing its hit rates, invalidation and cold-start behaviour turns it from a source of incidents into a reliable tool.

<a id="sec_19_3_3"></a>

### 19.3.3 Batching, Streaming and Lazy Work

**Definition.** Batching groups many small operations into fewer large ones. Streaming processes data incrementally instead of loading it all at once. Lazy work defers computation until its result is needed.

**Purpose.** They reduce per-operation overhead, memory use and unnecessary work.

**What it includes.** Batched database writes and message publication; avoidance of query patterns that issue one query per item, such as the N+1 pattern in object-relational mapping (<a href="ch10-data-design.md#sec-persistence-orm">Section 10.2</a>); streaming responses and pagination for large results (<a href="ch12-api-design.md#sec-api-errors-idempotency">Section 12.3</a>); lazy loading used deliberately rather than by default; moving work off the request path into asynchronous processing when users need not wait for it (<a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a>); and trade-offs between batch size, latency and memory.

**Why it is needed.** Many performance problems come from doing the right work in the wrong shape: a thousand small queries instead of one, or a whole result set in memory instead of a stream. Reshaping the work often gives larger gains than optimizing it.

<a id="sec_19_3_4"></a>

### 19.3.4 Memory and Garbage Collection

**Definition.** Memory management concerns how a component allocates, retains and releases memory, and, in managed runtimes, how garbage collection affects latency.

**Purpose.** It keeps memory use predictable and avoids pauses and out-of-memory failures under load.

**What it includes.** Limits on in-memory collections and caches; avoidance of retaining references that prevent collection, such as unbounded static maps; reducing allocation on hot paths; choosing and tuning garbage collectors for latency or throughput; container memory limits aligned with runtime settings; and memory profiling as part of performance testing (Kokosa, for one managed runtime as a labelled example).

**Why it is needed.** Memory problems surface as latency spikes from collection pauses, or as instances killed for exceeding limits at peak load. Both are easier to prevent through design than to diagnose in production.

**Example.** Ordering sizes its checkout pool at twenty connections per instance for twelve instances, within the database’s tested capacity of three hundred. The product catalogue cache in the BFF coalesces concurrent misses for the same product and refreshes popular entries before expiry, so a deployment no longer causes a burst of identical queries. Order history uses keyset pagination and streams results; loading a customer’s 3,000 past orders no longer allocates a large list in memory.

> [!WARNING]
>
> ### Common Pitfall
>
> Hidden N+1 queries. An order list page loads each order’s lines with a separate query through lazy loading. It works in development with five orders and issues two thousand queries in production. Inspect the queries each use case issues, and test with realistic data volumes.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to reduce load on a slow dependency.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Cache results | Read-heavy data with tolerable staleness | Large gains; invalidation and cold-start risks |
> | Batch or reshape requests | Many small calls per operation | Less overhead; changes to code and interfaces |
> | Move work off the request path | Users need not wait for the result | Faster responses; eventual consistency |

<a id="sec-data-access-efficiency"></a>

## 19.4 Data Access, Serialization and Network Efficiency

In most business components, time is spent less on computation than on moving data: queries to a database, payloads across a network and the conversion of objects to and from wire formats. The shape of these interactions is set by the design of interfaces and repositories, long before anyone measures them. <a href="#fig-19-4">Figure 19.4</a> shows where data movement adds latency along a request.



<a id="fig-19-4"></a>

![Where data movement adds latency: queries, payloads, serialization and round trips](../../assets/diagrams/rendered/ch19-data-access.png)

*Figure 19.4: Where data movement adds latency: queries, payloads, serialization and round trips*



<a id="sec_19_4_1"></a>

### 19.4.1 Query Shape and the N+1 Problem

**Definition.** Query shape is the number, size and pattern of the database queries a use case issues. The N+1 problem is the pattern in which code loads a list with one query and then each item’s details with one query per item.

**Purpose.** Designing query shape deliberately keeps the number of round trips to the database constant per use case, so that latency does not grow with the size of the data.

**What it includes.** Repositories that load a whole aggregate in one or two queries rather than navigating object references lazily (<a href="ch09-tactical-domain-modeling.md#sec-aggregates">Section 9.3</a>); read models or purpose-built queries for screens and reports, which select only the columns they show (<a href="ch10-data-design.md#sec-cqrs">Section 10.4</a>); batched loading when a list genuinely needs related data, such as one query for all lines of fifty orders; indexes designed from the access patterns of <a href="ch10-data-design.md#sec-data-models">Section 10.1</a> and reviewed with each new query; a limit on the size of any collection returned; and a test or build check that counts the queries issued by each use case and fails when the count grows with the input.

**Why it is needed.** Object-relational mappers make the N+1 pattern easy to write and invisible in development, where lists are short and the database is local. In production, a page of fifty orders becomes fifty-one queries, each paying network latency, and the slowest use case is often the one nobody suspected.

<a id="sec_19_4_2"></a>

### 19.4.2 Payload Size and Serialization

**Definition.** Serialization is the conversion of in-memory data into a format for storage or transmission; payload design decides which data crosses the boundary and in which format.

**Purpose.** Lean payloads in an efficient format reduce the time spent encoding, transmitting and decoding data, and the memory each request needs.

**What it includes.** Representations designed for each consumer’s need rather than whole entities (<a href="ch12-api-design.md#sec-api-styles">Section 12.1</a>), with pagination for collections (<a href="ch12-api-design.md#sec-api-specifications">Section 12.5</a>); field selection or projections where consumers vary; formats chosen by boundary, such as JSON for public and browser-facing interfaces, where readability and tooling matter, and compact binary formats with schemas for high-volume internal messages, where throughput matters (<a href="ch14-messaging-events.md#sec-event-schemas">Section 14.5</a>); compression for large responses, weighed against its CPU cost; streaming of large results rather than building them in memory (<a href="#sec_19_3_3">Section 19.3.3</a>); and serialization configured once, with reflection-heavy paths avoided on hot code.

**Why it is needed.** Payloads tend to grow: a field is added for one consumer and sent to all. Serialization of large object graphs can then dominate CPU time and allocations, and a response that was 5 kilobytes at launch becomes 500 kilobytes two years later without anyone deciding it should.

<a id="sec_19_4_3"></a>

### 19.4.3 Round Trips and Chatty Interfaces

**Definition.** A chatty interface requires many small calls to complete one task; a round trip is one request and its response across a network or process boundary.

**Purpose.** Reducing round trips on the critical path removes the latency that each one adds, which no amount of server-side optimization can recover.

**What it includes.** Coarse-grained operations designed from consumer goals (<a href="ch12-api-design.md#sec-resource-modeling">Section 12.2</a>), so that a screen or use case needs one or two calls; a backend for frontend that composes several calls close to the services (<a href="ch13-front-end-architecture.md#sec-bff">Section 13.3</a>); parallel rather than sequential calls where the results are independent, each with a deadline; batching of small writes and messages where latency allows (<a href="#sec_19_3_3">Section 19.3.3</a>); connection reuse and keep-alive for every client; and a budget for the number of remote calls per use case, checked in traces (<a href="ch20-observability-operability.md#sec_20_1_3">Section 20.1.3</a>).

**Why it is needed.** Each round trip within a data centre costs from a fraction of a millisecond to several milliseconds, and across the internet tens or hundreds. A use case that makes twenty sequential calls is slow whatever each service does, and its latency multiplies under load as each call waits for a connection.

**Example.** The order history screen of the mobile app was the slowest screen in the checkout. A trace showed one call from the app to the mobile backend for frontend, which made one call for the order list and then one call per order for its lines and one for its shipment status: forty-one calls for a page of twenty orders, each issuing its own queries. The team replaced the per-order calls with the history read model, which holds the lines and the latest shipment status per order (<a href="ch10-data-design.md#sec-data-worked-example">Section 10.8</a>), so the page became one call and one query. It also trimmed the list representation from full orders to the six fields the screen shows, cutting the payload from 180 to 14 kilobytes. The screen’s p95 latency fell from 2.4 seconds to 180 milliseconds, and a query-count test now fails if the use case issues more than two queries for any page size.

> [!WARNING]
>
> ### Common Pitfall
>
> Entities on the wire. A team exposes its persistence entities directly as API responses, with lazy-loaded relationships. Each response serializes whatever the object graph reaches, triggering queries during serialization and sending fields no consumer needs. Map entities to representations designed for the consumer, and load what the representation needs explicitly.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the wire format for an internal, high-volume interface.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | JSON over HTTP | Moderate volume, many consumers, browser access | Readable and widely supported; larger payloads and slower parsing |
> | Binary format with a schema | High volume between controlled components | Compact and fast; tooling needed to inspect, schemas to manage |
> | Text format with compression | Large payloads on constrained links | Smaller transfers; CPU cost on both sides |

<a id="sec-profiling-optimization"></a>

## 19.5 Profiling and the Optimization Workflow

Optimization done by intuition often improves code that was not slow and leaves the real bottleneck untouched. A disciplined workflow measures first, changes one thing, measures again and protects the result against regression. <a href="#fig-19-5">Figure 19.5</a> shows the loop and the tools used at each step.



<a id="fig-19-5"></a>

![The optimization loop: objective, measure, locate, change, verify, guard](../../assets/diagrams/rendered/ch19-optimization.png)

*Figure 19.5: The optimization loop: objective, measure, locate, change, verify, guard*



<a id="sec_19_5_1"></a>

### 19.5.1 Profiling Where Time and Memory Go

**Definition.** Profiling is the measurement of where a program spends its resources: CPU time, wall-clock time including waiting, memory allocations and lock contention, attributed to the code that causes them.

**Purpose.** It locates the code responsible for a performance problem, so that effort goes where it changes the result.

**What it includes.** Sampling CPU profilers, which have low overhead and show hot code paths, often visualized as flame graphs; wall-clock or off-CPU profiling, which shows time spent waiting on input, locks or other services, usually the larger share in business components (<a href="#sec_19_1_1">Section 19.1.1</a>); allocation profiling, which shows the code that creates garbage and drives collection pauses (<a href="#sec_19_3_4">Section 19.3.4</a>); lock and contention profiling for shared resources (<a href="#sec_19_1_3">Section 19.1.3</a>); profiling under realistic load and data rather than on a developer machine with an empty database; and the same profilers available in production, at low overhead, through the diagnostic interface (<a href="ch20-observability-operability.md#sec_20_4_2">Section 20.4.2</a>).

**Why it is needed.** Developers’ guesses about where time goes are frequently wrong, because the cost of waiting, allocation and contention is invisible in the code. A profile turns a debate into a measurement and usually shows that one or two places account for most of the cost.

<a id="sec_19_5_2"></a>

### 19.5.2 Benchmarks

**Definition.** A benchmark is a repeatable measurement of the performance of a piece of code or a whole operation under controlled conditions. A microbenchmark measures a small unit, such as a function; a macrobenchmark measures a use case end to end.

**Purpose.** Benchmarks compare alternatives and detect regressions with numbers precise enough to trust, which profiles and load tests alone do not provide for small units of code.

**What it includes.** A benchmarking harness that handles warm-up, just-in-time compilation, garbage collection and statistical variation, rather than hand-written timing loops; inputs that resemble production data in size and shape; results reported with their variance, not a single number; microbenchmarks only for code that profiles have shown to be hot; macrobenchmarks of critical use cases run in the pipeline against a stored baseline, with a tolerance that flags significant changes (<a href="ch16-testable-architecture.md#sec_16_7_3">Section 16.7.3</a>); and a dedicated, stable environment for benchmarks whose results are compared over time.

**Why it is needed.** Naive measurements of small code are dominated by noise and by effects such as dead-code elimination, which make a slow change look fast. Without a baseline, a series of small regressions, each within noise, accumulates into a slower system that nobody decided to build.

<a id="sec_19_5_3"></a>

### 19.5.3 An Optimization Workflow

**Definition.** An optimization workflow is the team’s agreed sequence for performance work: start from an objective, measure, locate the cause, make one change, verify against the objective and guard the gain.

**Purpose.** It keeps performance work proportionate and evidence-based, and it prevents optimizations that trade maintainability for gains nobody needed.

**What it includes.** A stated objective or budget that is missed, such as the per-component budgets of <a href="#sec_19_1_4">Section 19.1.4</a>, as the trigger for work; measurement under representative load before any change; location of the cause by tracing across components and profiling within one (Sections <a href="ch20-observability-operability.md#sec_20_1_3">20.1.3</a> and 19.5.1); a preference for structural fixes, such as removing a round trip or a lock, over micro-optimizations; one change at a time, verified with the same measurement; a regression guard, such as a benchmark or a load-test threshold, added with the fix; and a record of significant optimizations and the measurements behind them, so that later changes do not undo them unknowingly.

**Why it is needed.** Performance work without an objective has no end, and work without measurement has no evidence. Teams that skip the workflow produce code that is harder to read and no faster, or faster in a place that did not matter.

**Example.** Before the annual sale, the price quote missed its 150-millisecond budget at the 99th percentile for large baskets. A trace located the time in Pricing; a CPU profile under the peak load mix showed that sixty percent of the quote’s CPU time was spent re-evaluating promotion eligibility for each pair of lines. The team rewrote the evaluation to compute eligibility once per line and group lines by promotion, verified with a macrobenchmark on recorded baskets that the 99th percentile fell from 210 to 60 milliseconds, and checked with the 2,400 recorded orders of <a href="ch02-design-principles.md#sec-design-principles-worked-example">Section 2.7</a> that every total was unchanged. The macrobenchmark now runs in the pipeline with a tolerance of fifteen percent. A proposed rewrite of the money arithmetic for speed was declined, because the profile showed it accounted for under two percent of the time.

> [!WARNING]
>
> ### Common Pitfall
>
> Optimizing the microbenchmark. A developer tunes a function until its microbenchmark is three times faster, but the function accounts for one percent of request time, and the change makes the code harder to read. Start from the objective and the profile of the whole operation; benchmark small units only after the profile shows they matter.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how performance regressions are guarded.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Macrobenchmarks of critical use cases in the pipeline | Components with tight latency budgets | Regressions caught per change; stable environment and baselines needed |
> | Load-test thresholds nightly | Most services | Catches system-level regressions; feedback a day later |
> | Production objectives only | Low-risk components | Cheap; regressions found by users or alerts |

<a id="sec-performance-worked-example"></a>

## 19.6 Worked Example — Preparing Checkout for the Annual Sale

*In practice:* During the previous annual sale, checkout latency rose from under a second to eight seconds within ten minutes of opening, and errors reached twelve percent. Diagnosis took three hours because logs were unstructured, traces stopped at the message broker and nobody could see pool usage.

**Design.** <a href="#tbl-19-2">Table 19.2</a> records the performance and observability decisions for the next sale.

<a id="tbl-19-2"></a>



Table 19.2: Performance and observability decisions for the annual sale

| Concern | Decision |
|:---|:---|
| Objectives | p99 of 800 ms for order placement at three times last year’s peak; budgets per component |
| Contention | Global order-number sequence replaced by per-partition generation; hot stock rows sharded |
| Concurrency | Lightweight threads in Ordering; asynchronous fan-out with deadlines in the BFF |
| Resources | Bounded, separate pools for checkout and history; catalogue cache with miss coalescing |
| Instrumentation | Open standard libraries; wide event per order; trace context through the broker |
| Operability | Symptom alerts with runbooks; protected diagnostics for profiles and pool inspection |
| Testing | Per-merge checks; nightly peak mix; stress test at three times peak before the sale |



**Capacity and telemetry budget.** The pool sizes and instance counts in the design came from a capacity model built from measured service times and Little’s law, which predicted the database connection need within ten percent of what the stress test later measured (<a href="#sec_19_1_5">Section 19.1.5</a>). The telemetry design was reviewed for cost at three times peak: a high-cardinality promotion label was removed from metrics, and traces were sampled at five percent while keeping every slow or failed request (<a href="ch20-observability-operability.md#sec_20_1_5">Section 20.1.5</a>).

**Verification.** The stress test reached three times last year’s peak with a p99 of 640 milliseconds for order placement. Shedding of order history started at the designed threshold, and soak tests ran for eight hours without memory growth.

**Targets and budgets.** Last year’s sale had peaked at about 500 placements per second, the design peak of the reference scenario, and the business planned for three times that, 1,500 per second. The payment provider’s limit of 600 calls per second (<a href="ch01-software-architecture-foundations.md#sec-foundations-worked-example">Section 1.6</a>) does not hold back placement, because payment follows it in the saga, but it would lengthen the wait for confirmation. The team therefore agreed a higher limit with the provider for the sale. The 800-millisecond objective for order placement was divided into budgets along the request path, each owned by the team that owns the component: 100 milliseconds for the backend for frontend, 50 for the API adapter and validation, 150 for the final price quote, 250 for the order transaction with its outbox row, and 250 held back as margin for network and queueing. Each budget is checked by a component-level test on every merge, so that a regression shows up in the component that causes it rather than as a vague slowdown of the whole path a week before the sale.

**Alternatives considered.** Three options for the contention points were compared. A larger database server would have raised throughput without code changes, but the measured limit was lock contention on the order-number sequence and on popular stock rows, which a faster machine does not remove. Accepting orders into a queue and placing them asynchronously would have absorbed any burst, but it would have delayed the order number and broken the acknowledgment objective, the same reasoning as in <a href="ch03-quality-attribute-tactics.md#sec-tactics-worked-example">Section 3.8</a>. Caching stock levels for the whole sale was rejected because overselling scarce campaign items was the outcome the business most wanted to avoid. Per-partition order numbers and sharded stock rows removed the contention where it arose.

**Operating the day.** The team prepared the sale as an operation, not only as a design. A dashboard showed placement rate, p99 per budgeted component, pool usage, broker lag and the reconciliation backlog on one page. Scaling limits were raised a day before, and instance counts were set to the capacity model’s figure for the expected peak rather than left to autoscaling alone, because scaling up takes minutes and the first minutes of the sale were the busiest. A short list of switches, such as turning off recommendations and lowering the history page’s limits, was rehearsed in the stress test, with the person who may use each one named in the runbook.

**Result.** On the day of the sale, peak traffic was 2.6 times the previous year’s. Order placement p99 stayed under 700 milliseconds and the error rate under 0.1 %. One alert fired for a slow stock partition; a trace identified it within four minutes, and the runbook’s procedure resolved it.

> [!NOTE]
>
> ### Review Checklist — Performance and Concurrency
>
> - Performance objectives are percentiles under stated load, with budgets per component.
> - Bottlenecks and contention points are identified and designed out where possible.
> - The concurrency model fits the workload, and blocking calls are kept off event loops.
> - Every pool and queue is bounded, sized from measurement and monitored.
> - Caches are designed for hit rate, invalidation, stampedes and cold starts.
> - Pool sizes and instance counts come from a capacity model validated by load tests.
> - Each use case issues a bounded number of queries, independent of the size of the data.
> - Payloads are designed per consumer, and wire formats are chosen per boundary.
> - Remote calls on the critical path are few, parallel where independent and within a budget.
> - Optimization starts from a missed objective and a profile, and each gain has a regression guard.

*Developed as a case:* [The annual sale](https://cesarcastrocuba.github.io/docforge-software-architecture/site/annual-sale/index.html).

<a id="sec_19_7"></a>

## 19.7 Chapter Review

<a id="sec_19_7_1"></a>

### 19.7.1 Key Takeaways

- Latency is a distribution, not an average; design to percentiles and to budgets split across the components of a request.
- Throughput, utilization and queueing are linked: waiting grows sharply near full utilization, and contention and coherence limit how far adding capacity helps.
- Choose the concurrency model, threads, an event loop or actors, from the workload, and keep shared mutable state small.
- Pools, caches, batching and streaming manage finite resources; in most business components the cost lies in moving data, so fix query shape, payload size and round trips first.
- Optimize by measurement: profile, change one thing, measure again and guard the result with benchmarks or load-test thresholds.

<a id="sec_19_7_2"></a>

### 19.7.2 Review Questions

1.  Why is a p99 objective more useful than an average, and how is a latency budget divided across components (<a href="#sec-latency-throughput">Section 19.1</a>)?
2.  How does Little’s law help size a connection pool, and why did the capacity model in <a href="#sec-performance-worked-example">Section 19.6</a> matter on the day of the sale?
3.  When does an asynchronous event loop serve a workload better than threads, and what risk does it bring (<a href="#sec-concurrency-models">Section 19.2</a>)?
4.  What is the N+1 query problem, and how does the design of an interface cause or prevent it (<a href="#sec-data-access-efficiency">Section 19.4</a>)?

<a id="sec_19_8"></a>

## 19.8 Further Reading

<!-- library:further-reading ch19 -->

- Kleppmann, M. *Designing Data-Intensive Applications*. O’Reilly, 2017. Latency percentiles, tail latency, load parameters and encoding formats.
- Schmidt, D. C., Stal, M., Rohnert, H. and Buschmann, F. *Pattern-Oriented Software Architecture, Volume 2: Patterns for Concurrent and Networked Objects*. Wiley, 2000. Reactor, proactor and other concurrency patterns.
- Kircher, M. and Jain, P. *Pattern-Oriented Software Architecture, Volume 3: Patterns for Resource Management*. Wiley, 2004. Patterns for resource management, such as pooling, caching and lazy acquisition.
- Breshears, C. *The Art of Concurrency*. O’Reilly, 2009. Designing parallel and concurrent programs.
- Grigorik, I. *High Performance Browser Networking*. O’Reilly, 2013. Round trips, latency and protocol costs on the network.
- Gregg, B. *Systems Performance: Enterprise and the Cloud*, 2nd ed. Addison-Wesley, 2020. Methodologies, profiling and flame graphs.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 14](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch14-observability-reliability-and-sre.md): capacity, scalability and reliability across systems.
- Section 19.4 in the data trilogy: *Data Engineering Handbook*, [Section 2.1, Row and Columnar Formats](https://github.com/cesarcastrocuba/handbook-data-engineering/blob/read/manuscript/chapters/ch02-data-formats-serialization.md#sec-row-columnar-formats).

---

← [18. Secure Software Design](ch18-secure-software-design.md) · [Contents](../../README.md) · [20. Observability and Operability by Design](ch20-observability-operability.md) →
