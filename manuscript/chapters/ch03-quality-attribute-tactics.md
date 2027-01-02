← [2. Design Principles](ch02-design-principles.md) · [Contents](../../README.md) · [4. Architectural Styles](ch04-architectural-styles.md) →

<a id="sec-quality-attribute-tactics"></a>

# 3. Quality Attribute Tactics

A tactic is a single design decision that influences how a system responds to a quality-attribute stimulus. Tactics are the smallest building blocks of architecture: patterns combine them and styles combine patterns. This chapter turns the characteristics of <a href="ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a> into concrete design moves for modifiability, testability, performance, scalability, availability, security, deployability and operability, and ends with fitness functions that keep them in place.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A quality goal is stated and measured, but the team is unsure which design changes would meet it.
> - A design review needs to check whether a proposal actually addresses its quality goals.
> - A pattern is proposed and the team wants to know which characteristics it helps and harms.
> - A quality that was achieved at release is eroding and needs automated protection.

> [!TIP]
>
> ### Key Takeaway
>
> Choose tactics from the scenario, not from habit. Each tactic improves one response at a cost to something else; select the few that move the measure you care about, record what they cost, and protect them with fitness functions so they survive the next hundred changes.

<a id="sec-scenarios-to-tactics"></a>

## 3.1 From Quality Scenarios to Tactics

A quality scenario states a stimulus, its source, the artifact and environment, the expected response and a response measure. Tactics act on that chain. <a href="#fig-3-1">Figure 3.1</a> shows how a scenario leads to candidate tactics and then to a design decision.



<a id="fig-3-1"></a>

![From a quality scenario to tactics and a recorded decision](../../assets/diagrams/rendered/ch03-scenario-tactic.png)

*Figure 3.1: From a quality scenario to tactics and a recorded decision*



<a id="sec_3_1_1"></a>

### 3.1.1 Scenarios as Design Inputs

**Definition.** A quality-attribute scenario is a short, testable statement of how the system must respond to a specific stimulus, written as source, stimulus, artifact, environment, response and response measure.

**Purpose.** Scenarios make quality goals concrete enough to design against. They identify which part of the system is involved, under which conditions, and what counts as success, so that a tactic can be judged by whether it changes the response measure.

**What it includes.** For each driving characteristic, one to three scenarios at the points where the system is most stressed: peak load for performance, a failed dependency for availability, a new provider for modifiability, a hostile request for security. Each scenario names the artifact, such as “the Order service’s order-acceptance path”, rather than “the system”. The *Solutions Architecture Handbook* covers scenario elicitation and budgets in its Sections [1.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch01-architecture-requirements.md#sec_1_2) and [1.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch01-architecture-requirements.md#sec_1_3); here, scenarios are used as given inputs to design.

Scenarios for a component that calls a language model need a response measure that admits variation, because the same stimulus can produce different responses. They state a rate over a defined evaluation set rather than a single outcome, such as “at least 93 percent of the order questions in the evaluation set answered correctly, and none answered with another customer’s data”, next to the usual measures of latency and cost; <a href="ch25-ai-in-software-architecture.md#sec_25_2_1">Section 25.2.1</a> treats evaluation as the test that checks them.

**Why it is needed.** Without a scenario, a tactic is chosen because it is familiar. With one, the team can ask whether the tactic moves the response measure, and by how much, before writing code.

<a id="sec_3_1_2"></a>

### 3.1.2 Tactic Catalogues and Selection

**Definition.** A tactic catalogue is an organized list of known tactics for one quality attribute, grouped by the part of the stimulus–response chain they act on. Selection is the reasoned choice of a small set of tactics for a scenario.

**Purpose.** Catalogues widen the set of options a team considers and give them shared names. Selection keeps the design lean: most scenarios need two or three tactics, not twenty.

**What it includes.** For each attribute, tactics grouped by their target: reducing the stimulus, such as limiting request rates; changing how the system responds, such as caching or replication; detecting a problem, such as health monitoring; or recovering, such as retry or rollback. Selection records, per scenario, the candidate tactics, the chosen ones, their expected effect on the measure, their cost to other characteristics, and how the effect will be verified. <a href="../appendices/appendix-d-tactics-catalog.md#sec_app_d">Appendix D</a> collects the catalogues used in this book.

**Why it is needed.** Teams without catalogues reinvent tactics under different names and miss simpler options. Teams without selection discipline apply every tactic they know, paying the cost of each and gaining little.

<a id="sec_3_1_3"></a>

### 3.1.3 Tactics, Patterns and Their Side Effects

**Definition.** A side effect of a tactic is its influence on characteristics other than the one it was chosen for. Patterns bundle several tactics and inherit all their side effects.

**Purpose.** Recording side effects lets a team see the full cost of a choice and catch conflicts between tactics chosen for different scenarios, such as a cache chosen for performance that weakens consistency needed for integrity.

**What it includes.** For each selected tactic, a short list of side effects: a cache adds staleness and invalidation logic; replication adds consistency questions; an intermediary adds latency; an interface adds indirection. For patterns, the tactics they contain: a circuit breaker combines failure detection, fast failure and recovery probing. A matrix of chosen tactics against ranked characteristics, marked as helps, hurts or neutral, is usually enough to expose conflicts.

**Why it is needed.** Tactics are usually chosen one scenario at a time by different people. Without a consolidated view of side effects, the combined design can violate a characteristic that no single decision intended to harm.

**Example.** The Order service’s availability scenario reads: “When the Payments service does not respond (stimulus) during peak load (environment), the order-acceptance path (artifact) returns an order identifier with state `PAYMENT_PENDING` (response) within 2 seconds for 99.9% of requests (measure).” Candidate tactics were timeouts, retries, a circuit breaker and asynchronous authorization. The team chose a timeout, a circuit breaker and asynchronous completion, recorded that asynchronous completion hurts immediate feedback to the customer, and verified the choice with a fault-injection test.

<a id="sec_3_1_4"></a>

### 3.1.4 Making Tactics Visible in Code and Decisions

**Definition.** Making a tactic visible means recording, where developers will find it, which scenario a piece of code serves and what must not be removed. It links the scenario, the decision, the code that implements the tactic and the check that protects it.

**Purpose.** Tactics are often small pieces of code — a timeout value, a retry policy, a cache expiry, an idempotency check — whose purpose is not obvious to the next developer. Visibility prevents a well-meant clean-up from removing the mechanism that keeps a characteristic within its objective.

**What it includes.** A decision record for each tactic chosen for a priority scenario, naming the scenario, the alternatives and the side effects accepted (<a href="ch22-architecture-as-code.md#sec-decision-records">Section 22.3</a>); tactic parameters, such as timeouts, pool sizes and cache lifetimes, kept in named configuration with a comment that links to the record rather than as literal values in code; a naming convention or annotation that marks code implementing a tactic, for example `@Idempotent` on an operation or a policy object named after its scenario; and the fitness function that fails when the tactic is removed or its parameter drifts outside the range the scenario allows (<a href="#sec-fitness-functions">Section 3.7</a>). A short table of tactics per component, generated or maintained with the architecture documentation, lets reviewers see the whole set at once.

**Why it is needed.** Tactics are invisible until they fail. A timeout raised “temporarily” during an incident, a retry added at a second layer or a cache lifetime extended for performance can each undo a decision that took weeks of analysis. Developers cannot respect a decision they cannot see.

**Example.** In the Order service, the payment-call timeout lives in a configuration entry named `payment.authorization.timeout`, whose comment links to the decision record for the availability scenario and states the permitted range. A fitness function reads the deployed configuration and fails the pipeline if the value leaves that range. When an engineer proposed doubling the timeout during a provider slowdown, the comment led the discussion to the record and to the trade-off it describes.

> [!WARNING]
>
> ### Common Pitfall
>
> Selecting tactics without a response measure. “Add a cache for performance” is accepted, but nobody knows the latency target or whether the cache moved it. Every tactic should name the scenario and the measure it is expected to improve.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how formally tactics are selected.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Scenario-by-scenario selection with a side-effect matrix | Several competing characteristics, high stakes | Conflicts visible early; effort to maintain the matrix |
> | Selection recorded in decision records only | Few driving characteristics | Lightweight; conflicts between records may be missed |
> | Team conventions without per-scenario selection | Simple systems with familiar quality needs | Fast; tactics may not match the real scenarios |

<a id="sec-modifiability-testability"></a>

## 3.2 Modifiability and Testability Tactics

Modifiability is the cost and risk of making a change; testability is the ease of showing, through tests, that the system behaves as intended. They share many tactics, because both depend on how well the code is separated. Integrability, the cost of connecting to other components, rests on the same separation and is covered here too. <a href="#fig-3-2">Figure 3.2</a> groups the tactics.



<a id="fig-3-2"></a>

![Modifiability, testability and integrability tactics grouped by what they act on](../../assets/diagrams/rendered/ch03-modifiability.png)

*Figure 3.2: Modifiability, testability and integrability tactics grouped by what they act on*



<a id="sec_3_2_1"></a>

### 3.2.1 Modifiability Tactics

**Definition.** Modifiability tactics reduce the number of elements a change touches, the coupling between them, or the time at which a change is bound into the system.

**Purpose.** They make expected changes local and cheap, so that the system can absorb new requirements, providers and markets without rewrites.

**What it includes.** Reducing size, by splitting a module that serves several concerns; increasing cohesion, by moving responsibilities to the module where they change together; reducing coupling, through encapsulation, intermediaries, restricted dependencies, refactoring and abstracting common services; and deferring binding, by choosing values or behavior later, at build, deploy, start-up or run time, through configuration, plugins, feature flags or policy data. Deferred binding increases flexibility and also operational risk, because more behavior depends on configuration that may not be tested the same way as code.

**Why it is needed.** Modifiability is rarely tested until a change arrives. Choosing tactics for the changes that are known to be likely, such as new payment methods or tax rules, avoids discovering at that moment that the change touches the whole system.

<a id="sec_3_2_2"></a>

### 3.2.2 Testability Tactics

**Definition.** Testability tactics make it easier to control a system’s inputs and state and to observe its outputs and state during tests.

**Purpose.** They reduce the cost of producing evidence that the system works, which in turn reduces the cost of every change, because changes are only safe when they can be verified quickly.

**What it includes.** Control tactics: specialized interfaces for tests, such as setting a clock or seeding state; record and playback of external interactions; abstracting data sources behind ports; and sandboxes with fakes. Observation tactics: exposing state through queries or assertions, structured logs and events that tests can inspect, and built-in self-checks. Complexity-limiting tactics: reducing structural complexity, avoiding hidden global state and limiting non-determinism by passing time and randomness as inputs (<a href="ch05-domain-centric-architectures.md#sec-functional-core-imperative-shell">Section 5.5</a>). <a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a> covers how these tactics shape a test strategy.

**Why it is needed.** Systems that are hard to test are tested less. Defects then reach production, and the team becomes reluctant to change the code, which reduces modifiability in practice whatever the structure looks like.

<a id="sec_3_2_3"></a>

### 3.2.3 Integrability Tactics

**Definition.** Integrability tactics reduce the cost and risk of connecting a component to other components, including ones that do not exist yet or that are owned by other teams and vendors.

**Purpose.** They let the system add, replace and combine providers, clients and neighbors without changing its core, and they limit how far a change in one integrated party spreads into the rest.

**What it includes.** Limiting dependencies: encapsulating each external party behind an interface the component owns, and translating its model at the boundary rather than adopting it inside (an anti-corruption layer, <a href="ch09-tactical-domain-modeling.md#sec-anti-corruption">Section 9.6</a>). Using intermediaries: a message broker, an orchestrator or an adapter that absorbs differences in protocol, data format or timing. Adhering to standards and contracts: published schemas, explicit versioning rules and consumer-driven contract tests that tell a provider before it deploys that it will break a consumer. Discovering services through a registry or configuration rather than hard-coded locations. Tailoring interfaces: adding or hiding capabilities for a specific consumer without changing the underlying component, for example through a client-specific facade such as a backend for frontend (<a href="ch13-front-end-architecture.md#sec-bff">Section 13.3</a>).

**Why it is needed.** Integration is where most of the effort in a new provider or channel goes, and where most production surprises come from. A component that integrates through owned interfaces and tested contracts can change partners in days; one that has absorbed a partner’s model throughout its code needs a project each time.

**Example.** The checkout planned three new markets with different tax rules. The team applied two modifiability tactics: it moved tax calculation into its own module behind an interface (reducing coupling) and expressed per-market rates as policy data loaded at start-up (deferring binding). For testability, it made the clock an input to pricing so that time-dependent promotions could be tested deterministically. Adding the second market touched one policy file and one test fixture.

> [!WARNING]
>
> ### Common Pitfall
>
> Deferring every binding to configuration “for flexibility”. Behavior moves out of tested code into untested settings, environments diverge, and production failures come from a configuration value no test exercised. Defer binding only for variation that is real, and test the configurations that ship.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide when a variation is bound.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Compile time (code) | Variation is rare and needs strong testing | Safest and fastest; a release per change |
> | Deploy or start-up time (configuration) | Variation differs by environment or market | No code change; configuration must be versioned and tested |
> | Run time (flags, policy data) | Variation must change without a deployment | Most flexible; more states to test and operate |

<a id="sec-performance-scalability"></a>

## 3.3 Performance and Scalability Tactics

Performance is the ability to meet timing requirements; scalability is the ability to keep meeting them as load grows by adding resources. Both are about the relationship between demand and the resources that serve it. <a href="#fig-3-3">Figure 3.3</a> groups the tactics.



<a id="fig-3-3"></a>

![Performance tactics: control demand, manage resources, scale](../../assets/diagrams/rendered/ch03-performance.png)

*Figure 3.3: Performance tactics: control demand, manage resources, scale*



<a id="sec_3_3_1"></a>

### 3.3.1 Controlling Resource Demand

**Definition.** Demand-control tactics reduce the amount of work the system must do per unit of time, either by doing less work per request or by accepting fewer requests.

**Purpose.** Reducing demand is often cheaper and more reliable than adding resources. It also protects the system when demand exceeds any affordable capacity.

**What it includes.** Managing the sampling rate, such as processing every tenth telemetry event; limiting event response through rate limits and quotas; prioritizing events so that critical requests, such as order acceptance, are served before optional ones, such as recommendations; reducing overhead by removing intermediaries or batching calls; bounding execution time with timeouts; and increasing resource efficiency through better algorithms and data structures. Precomputing results, such as a denormalized order view, moves work from the request path to a background path.

**Why it is needed.** A system that serves every request with full effort collapses when demand peaks. Demand control decides in advance which work to shed and keeps the most valuable path responsive.

<a id="sec_3_3_2"></a>

### 3.3.2 Managing Resources

**Definition.** Resource-management tactics make better use of available resources: computing, memory, connections, storage and network.

**Purpose.** They improve response time and throughput without changing what the system does, by reducing waiting and contention.

**What it includes.** Increasing resources, vertically or horizontally; introducing concurrency so that independent work runs in parallel; maintaining multiple copies of computation, such as several service instances behind a load balancer; maintaining multiple copies of data, through caching and read replicas; bounding queue sizes so that backlogs fail fast instead of growing without limit; and scheduling resources fairly, for example per tenant. Each copy of data adds a consistency question that must be answered explicitly (<a href="ch10-data-design.md#sec-data-design">Chapter 10</a>). Pools for threads and connections need limits consistent with downstream capacity; an unbounded pool moves the bottleneck rather than removing it.

**Why it is needed.** Most performance problems in business systems are contention or waiting, not raw computation. Managing resources addresses the real bottleneck.

<a id="sec_3_3_3"></a>

### 3.3.3 Designing for Scalability

**Definition.** Scalability tactics shape the system so that adding resources increases capacity in proportion, without a redesign.

**Purpose.** They let a system grow with demand at predictable cost and avoid ceilings that can only be removed by rearchitecting under pressure.

**What it includes.** Statelessness in the request path, so that any instance can serve any request; partitioning data and work by a key, such as customer or region, so that load spreads evenly; asynchronous processing through queues to absorb bursts; avoiding shared, synchronized resources such as a single sequence generator or a global lock; and elasticity, adding and removing instances automatically according to load. Scalability must be tested: a load test at two and five times current peak exposes the first resource that saturates.

**Why it is needed.** A design that serves today’s load may contain a hidden serial point that caps growth. Finding it with a test is much cheaper than finding it during a campaign.

**Example.** At campaign peaks, the Order service’s p99 acknowledgment exceeded 2 seconds. Profiling showed time spent waiting for connections to the order store and in synchronous calls for product recommendations. The team bounded the connection pool to the store’s capacity, moved recommendations off the acceptance path (event prioritization), and kept order acceptance stateless so it scaled horizontally. A load test at five times the previous peak met the measure.

> [!WARNING]
>
> ### Common Pitfall
>
> Adding a cache before measuring. The cache helps a path that was not the bottleneck, adds staleness bugs, and the real problem, often a missing index or a chatty call sequence, remains. Profile under realistic load, find the saturated resource, and then choose the tactic.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to meet a performance gap.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Reduce demand | Some work is optional or can move off the critical path | Cheap and robust; less functionality under load |
> | Add copies (instances, caches, replicas) | The workload parallelizes and consistency can be relaxed | Linear gains when stateless; consistency and cost to manage |
> | Optimize the algorithm or data access | A single operation dominates the profile | Lasting gains; specialized code to maintain |

<a id="sec-availability-tactics"></a>

## 3.4 Availability and Fault-Tolerance Tactics

Availability is the ability of the system to deliver its service when required, masking or repairing faults so that they do not become failures. Its tactics detect faults, recover from them and prevent them. <a href="#fig-3-4">Figure 3.4</a> groups them.



<a id="fig-3-4"></a>

![Availability tactics: detect, recover, prevent](../../assets/diagrams/rendered/ch03-availability.png)

*Figure 3.4: Availability tactics: detect, recover, prevent*



<a id="sec_3_4_1"></a>

### 3.4.1 Detecting Faults

**Definition.** Fault-detection tactics establish, quickly and reliably, that a component or dependency is not behaving correctly.

**Purpose.** Recovery cannot start before detection. Fast, accurate detection shortens the time a fault affects users and avoids false alarms that trigger unnecessary recovery.

**What it includes.** Heartbeats and health checks, distinguishing liveness (“the process runs”) from readiness (“it can serve requests now”); timeouts on every remote call, so that a slow dependency is treated as failed after a bounded wait; monitoring of error rates and latency percentiles; sanity checks on inputs and outputs, such as rejecting a negative order total; and voting or comparison where several components compute the same result. Detection belongs in the design, not only in operations, because components must expose the signals that monitoring uses (<a href="ch20-observability-operability.md#sec-operability-hooks">Section 20.2</a>).

**Why it is needed.** Undetected faults spread: a dependency that responds slowly holds threads, which exhausts pools, which makes the caller slow, and so on. Detection with timeouts stops the chain at the first link.

<a id="sec_3_4_2"></a>

### 3.4.2 Recovering from Faults

**Definition.** Recovery tactics restore service after a fault, either by masking it with redundancy or by repairing the failed component and reintroducing it.

**Purpose.** They keep the user-visible service within its objective while faults occur, which they always do in distributed systems.

**What it includes.** Redundancy: active, where replicas process every request; passive, where a standby takes over; and spare capacity. Retry with backoff and jitter, safe only for idempotent operations. Graceful degradation, such as accepting orders with payment pending when Payments is unavailable. Rollback to a known good version, and state resynchronization for replicas returning to service. Reintroduction tactics, such as shadow traffic before full return. <a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a> covers the distributed patterns, such as circuit breakers and sagas, that combine these tactics.

**Why it is needed.** Detection without recovery only reports outages. Recovery designed in advance turns many faults into degraded but acceptable service instead of failures.

<a id="sec_3_4_3"></a>

### 3.4.3 Preventing Faults

**Definition.** Fault-prevention tactics remove components from service before they fail or make failures less likely in the first place.

**Purpose.** Prevention avoids the cost and risk of recovery for faults that are predictable, such as memory growth, certificate expiry or capacity exhaustion.

**What it includes.** Removal from service for planned maintenance or restarts; transactions that keep state consistent when a step fails; predictive models, such as alerting on disk growth before it is full; isolation of risky work in separate processes or pools; and increasing the competence set, the range of conditions a component handles correctly, for example by validating unusual inputs instead of crashing. Prevention also includes reducing change risk through progressive delivery (<a href="ch21-designing-for-deployment.md#sec-feature-flags">Section 21.5</a>), because many failures are caused by deployments.

**Why it is needed.** Some failure classes are entirely predictable. Preventing them is cheaper than recovering, and it reserves recovery mechanisms for the faults that cannot be foreseen.

The three families of tactics act at different moments of a fault’s life.

<a id="tbl-3-1"></a>



Table 3.1: Families of availability tactics by moment of a fault

| Family | When it acts | Example tactics | What it costs |
|:---|:---|:---|:---|
| Detect | As the fault appears | Heartbeats, health checks, timeouts, monitoring of error rates | Probes and alerting that must themselves be reliable |
| Recover | After the fault | Redundant instances, retries, failover, restart and reintroduction | Spare capacity and tested recovery paths |
| Prevent | Before the fault | Removal from service, transactions, predictive replacement | Lower utilization and more operational work |



**Example.** For the Payments dependency, the Order service uses a 1.5-second timeout (detection), a circuit breaker that opens after a burst of failures, and degraded acceptance with orders held in `PAYMENT_PENDING` (recovery). Retries are allowed only because each attempt carries the same `payment_attempt_id`, which Payments treats idempotently. Certificates are rotated automatically thirty days before expiry (prevention).

> [!WARNING]
>
> ### Common Pitfall
>
> Adding retries everywhere. Retries of non-idempotent operations duplicate effects, such as charges, and retries without backoff multiply load on a dependency that is already failing. Retry only idempotent operations, with bounded attempts, backoff and jitter, and only at one layer.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how the system behaves when a dependency fails.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Fail fast with an error | The dependency is essential and no partial result is useful | Simple and honest; the user sees the failure |
> | Degrade gracefully | A partial or deferred result is acceptable to the business | Service continues; more states and reconciliation |
> | Mask with redundancy | The dependency can be replicated or replaced | Failures invisible to users; cost and consistency management |

<a id="sec-security-tactics"></a>

## 3.5 Security Tactics

Security tactics protect data and services against unauthorized access and use while keeping them available to legitimate users. At this level they are design moves inside the system; <a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a> covers secure software design in depth and the *Solutions Architecture Handbook* covers security architecture across systems. <a href="#fig-3-5">Figure 3.5</a> groups the tactics.



<a id="fig-3-5"></a>

![Security tactics: resist, detect, react and recover](../../assets/diagrams/rendered/ch03-security.png)

*Figure 3.5: Security tactics: resist, detect, react and recover*



<a id="sec_3_5_1"></a>

### 3.5.1 Resisting Attacks

**Definition.** Resistance tactics make attacks harder to carry out successfully by controlling who can do what and by reducing what an attacker can reach.

**Purpose.** They are the first line of defense and, done well, prevent most attacks from succeeding. They also limit the damage when one control fails.

**What it includes.** Identifying and authenticating actors, both users and services; authorizing each action against a policy, at the point where the resource is accessed; limiting access by least privilege; limiting exposure by reducing entry points and open interfaces; encrypting data in transit and at rest; separating entities, such as tenants or trust levels, into different processes or stores; validating input at every trust boundary; and changing default settings, credentials and keys. These tactics are applied at component level as well as at the perimeter, because perimeter controls do not protect against compromised internal components.

**Why it is needed.** Every interface is a potential entry point. Without resistance tactics designed into each component, security depends entirely on the network perimeter, which a single compromised service can bypass.

<a id="sec_3_5_2"></a>

### 3.5.2 Detecting, Reacting and Recovering

**Definition.** Detection tactics identify attacks or suspicious behavior; reaction tactics limit an attack in progress; recovery tactics restore a secure state and provide evidence afterwards.

**Purpose.** No resistance is perfect. Detection and reaction shorten the time an attacker has, and recovery and audit allow the organization to understand and correct what happened.

**What it includes.** Detection: verifying message integrity, detecting unusual patterns such as many failed logins or unusual order volumes per account, and detecting service denial. Reaction: revoking access, locking accounts, throttling and informing operators. Recovery: maintaining an audit trail that records who did what, when and with which result, protected against tampering; restoring from known-good state; and rotating secrets. Audit records are a design concern because the component must emit them with the right identity and context at the moment of the action.

**Why it is needed.** Without detection, attacks are discovered by customers or auditors. Without an audit trail, the organization cannot determine the scope of an incident or prove compliance.

<a id="sec_3_5_3"></a>

### 3.5.3 Protecting Data and Secrets

**Definition.** Data-protection tactics limit what sensitive data a component holds, who can read it and how long it lives; secret-management tactics keep credentials and keys out of code and limit the damage when one leaks.

**Purpose.** They reduce the value of a successful attack and the scope of regulatory obligations. Data that a component never stores cannot be stolen from it, and a short-lived credential is worth little once its lifetime ends.

**What it includes.** Data minimization: storing only the fields a use case needs and replacing sensitive values with tokens or references, as the checkout does by keeping a payment token instead of card data. Classification: labelling fields by sensitivity so that logging, export and retention rules can be applied automatically. Masking and redaction in logs, traces and error messages. Retention and deletion designed into the data model, including for backups and derived stores. Secret management: loading credentials at run time from a dedicated store, never from source or images; granting each component its own identity and credentials; preferring short-lived, automatically rotated credentials; and separating keys from the data they protect.

**Why it is needed.** Many incidents are not sophisticated attacks but data that should not have been there: card numbers in a log file, a production password in a repository, a full customer record in an analytics export. These tactics remove the material before an attacker or a mistake can expose it.

**Example.** The Order service authenticates calling services with mutual TLS and users with tokens validated at the adapter; the `CancelOrder` use case checks that the caller owns the order. Input is validated at the REST and message adapters. The service emits an audit event for every state change with the actor and correlation identifier, and alerts when a single account places more than twenty orders in a minute, which triggers throttling for that account.

> [!WARNING]
>
> ### Common Pitfall
>
> Authorizing only at the gateway. Requests that reach the service by another path, such as a message or an internal call, bypass the check, and object-level rules (“only the owner may cancel”) are never enforced. Authorize in the component that owns the resource, using the identity propagated with the request.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where authorization decisions are made.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | In each owning component | Object-level rules, multiple entry paths | Correct and complete; logic in many places |
> | In a shared policy service consulted by components | Many services with common, centrally governed rules | Consistent policy; a runtime dependency on the policy service |
> | Only at the edge | Coarse rules and a single entry path | Simple; internal paths and object rules unprotected |

<a id="sec-deployability-operability"></a>

## 3.6 Deployability and Operability Tactics

Deployability is the ability to put a change into production quickly and safely; operability is the ability of the people running the system to understand and control it. Both are designed in, not added by operations. <a href="#fig-3-6">Figure 3.6</a> shows the tactics along the path from commit to production.



<a id="fig-3-6"></a>

![Deployability and operability tactics from commit to production](../../assets/diagrams/rendered/ch03-deployability.png)

*Figure 3.6: Deployability and operability tactics from commit to production*



<a id="sec_3_6_1"></a>

### 3.6.1 Deployability Tactics

**Definition.** Deployability tactics reduce the time, effort and risk of moving a change from version control into production, and of reversing it.

**Purpose.** Frequent, low-risk deployments shorten feedback, reduce batch size and make each change easier to diagnose. They are a precondition for most modern delivery practices.

**What it includes.** Managing the pipeline: a single automated path from commit to production, building one artifact and promoting it through environments. Scaling and rollback: deploying to a subset of instances or users first, with automated rollback when health indicators degrade. Script deployment commands so that no step is manual. Managing service interactions: deploying versions that tolerate their neighbors’ old and new versions, so that services deploy independently. Packaging dependencies with the artifact, such as containers, so that environments do not drift. Feature toggles separate deploying code from releasing behavior (<a href="ch21-designing-for-deployment.md#sec-feature-flags">Section 21.5</a>).

**Why it is needed.** When deployment is slow or risky, teams batch changes, which makes each deployment larger and riskier still. Deployability tactics break that cycle.

<a id="sec_3_6_2"></a>

### 3.6.2 Operability Tactics

**Definition.** Operability tactics make the system’s internal state visible and controllable by the people who run it, without changing code.

**Purpose.** They reduce the time to understand and resolve problems in production, and they reduce the reliance on the original developers for every incident.

**What it includes.** Structured logs with correlation identifiers; metrics for the four golden signals of latency, traffic, errors and saturation; distributed traces across components; health and readiness endpoints; administrative operations, such as draining a queue or replaying a message, that are designed, authorized and audited rather than improvised; configuration that can be inspected; and runbooks linked from alerts. <a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a> covers instrumentation in depth.

**Why it is needed.** A system that cannot be observed is operated by guesswork. Incidents last longer, fixes are riskier, and knowledge stays with the few people who remember how it works.

<a id="sec_3_6_3"></a>

### 3.6.3 Safe Schema and Data Changes

**Definition.** Safe-change tactics let a component change its database schema, its stored data and its message formats while old and new versions of the code run side by side.

**Purpose.** They remove the most common reason that deployments are slow, manual and hard to reverse: a data change that is coupled to a code change and cannot be undone once applied.

**What it includes.** Expand and contract: first add the new column, table or field alongside the old one; deploy code that writes both and reads the new one with a fallback; migrate existing data in small batches; and only remove the old structure after no running version uses it. Versioned migrations that run automatically in the pipeline and are tested against a copy of realistic data. Tolerant readers that ignore unknown fields and supply defaults for missing ones. Backward-compatible event schemas with explicit version rules. Separating long data backfills from deployment, so that a slow migration does not hold a release or a lock.

**Why it is needed.** Code can be rolled back in seconds; a dropped column cannot. Without these tactics, every schema change forces a coordinated, all-at-once deployment, which defeats progressive rollout and independent deployment of services.

**Example.** The Order service deploys through one pipeline that builds a container image once and promotes it. A new version receives five percent of traffic for ten minutes; the pipeline rolls back automatically if the error rate rises above the baseline. Event schemas are backward compatible for one version, so Notification can deploy on its own schedule. A “replay outbox” administrative operation exists, requires an operator role and is audited.

> [!WARNING]
>
> ### Common Pitfall
>
> Treating deployment and operations as someone else’s problem. The design ships without health endpoints, with manual migration steps and with logs that lack correlation identifiers, and every deployment and incident becomes a meeting. Include deployability and operability scenarios in the design review.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a new version reaches users.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Progressive rollout with automated rollback | Frequent deployments, measurable health | Limited blast radius; needs good health signals |
> | Blue–green switch | Fast full rollback needed, capacity for two environments | Instant switch; double capacity during deployment |
> | All-at-once deployment | Low-risk, internal or rarely changed components | Simplest; a defect reaches all users at once |

<a id="sec-fitness-functions"></a>

## 3.7 Fitness Functions in the Codebase

A fitness function is an automated check that measures how well the system meets an architecture characteristic. It is how tactics are protected over time. The *Solutions Architecture Handbook* covers fitness functions as a governance mechanism in its [Section 4.7](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch04-architecture-governance.md#sec_4_7); this section covers how to write them in the code base. <a href="#fig-3-7">Figure 3.7</a> shows where they run.



<a id="fig-3-7"></a>

![Fitness functions at build, deploy and run time](../../assets/diagrams/rendered/ch03-fitness.png)

*Figure 3.7: Fitness functions at build, deploy and run time*



Many fitness functions in a codebase encode rules that were not written by the team: enterprise standards on encryption, dependencies or approved technologies. Writing them as tests makes those standards a paved road instead of a review step. The *Enterprise Architecture Handbook* explains how enterprises turn standards into guardrails and paved roads in [Section 6.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch06-enterprise-principles-policies-and-standards.md#sec-guardrails-paved-roads).

<a id="sec_3_7_1"></a>

### 3.7.1 Kinds of Fitness Functions

**Definition.** Fitness functions are classified by scope, atomic or holistic; by trigger, run on every change or continuously; and by what they measure, structure, behavior or operation.

**Purpose.** The classification helps a team decide which checks to write and where to run them, so that fast checks gate every change and slow or holistic checks run where they are affordable.

**What it includes.** Atomic structural checks, such as dependency rules and cycle checks (<a href="ch05-domain-centric-architectures.md#sec_5_6_2">Section 5.6.2</a>), run in the fast build. Atomic behavioral checks, such as an idempotency test or a contract test, run in the test suite. Holistic checks, such as a load test or a fault-injection experiment, run in a pipeline stage or on a schedule. Continuous operational checks, such as service-level indicators against objectives, run in production. Each fitness function names the characteristic and scenario it protects and has a threshold that fails it.

**Why it is needed.** Tactics erode silently: a later change removes a timeout, adds a dependency or bypasses a cache. Without an automated check, the erosion is found by the next incident.

<a id="sec_3_7_2"></a>

### 3.7.2 Writing and Maintaining Fitness Functions

**Definition.** Writing a fitness function means expressing a characteristic’s threshold as code that can pass or fail. Maintaining it means keeping the threshold meaningful as the system and its goals change.

**Purpose.** A fitness function that is wrong, flaky or obsolete is worse than none, because it trains the team to ignore failures. Maintenance keeps the checks trusted.

**What it includes.** A clear failure message that names the rule and how to fix it; thresholds based on the scenario, not on current performance plus a margin; a baseline for legacy code, so that the check prevents new violations while existing ones are reduced; an owner for each check; and a review of all fitness functions when characteristics are re-ranked (<a href="ch01-software-architecture-foundations.md#sec_1_3_4">Section 1.3.4</a>). Prefer few, meaningful checks over many marginal ones.

**Why it is needed.** Fitness functions are code and decay like code. Without ownership and review, they either block delivery for obsolete reasons or are disabled, and the characteristics they protected erode again.

**Example.** The Order service runs four fitness functions: architecture tests on module dependencies in every build; an idempotency test that submits the same `payment_attempt_id` twice and asserts one charge; a nightly load test that fails if p99 acknowledgment exceeds 2 seconds at the target load; and a production alert on the availability objective. Each check’s failure message links to the decision record of the tactic it protects.

<a id="sec_3_7_3"></a>

### 3.7.3 A Starter Set of Fitness Functions

**Definition.** A starter set is a small group of fitness functions, one or two per priority characteristic, that a team can put in place in its first weeks and extend as evidence accumulates. It turns the characteristics of <a href="ch01-software-architecture-foundations.md#sec-architecture-characteristics">Section 1.3</a> into checks that run from the first increment.

**Purpose.** Teams often postpone fitness functions until the architecture is “stable”, by which time erosion has already begun. A starter set gives each priority characteristic an early guard at low cost and establishes the habit of adding a check whenever a tactic is chosen.

**What it includes.** For modifiability, a dependency rule that enforces the module map and forbids cycles (<a href="ch06-modularity.md#sec_6_3_2">Section 6.3.2</a>). For testability, a check that the core test suite runs without infrastructure and within a time limit. For integrity, a behavioural test of the most important invariant, such as one charge per payment attempt. For performance, a latency assertion on the critical path in a component test, with a full load test on a schedule (<a href="ch16-testable-architecture.md#sec-performance-testing">Section 16.7</a>). For availability, a fault-injection test that removes the most critical dependency and asserts the degraded behaviour. For security, a dependency vulnerability scan and a check that every operation declares its authorization rule (<a href="ch18-secure-software-design.md#sec_18_7_3">Section 18.7.3</a>). For deployability, a check that the artifact starts with production-like configuration and passes its readiness probe. Each check names the characteristic it protects, fails with an actionable message and has an owner.

**Why it is needed.** Most architectural erosion is gradual and silent; the first checks catch the most common forms — dependency creep, removed timeouts, broken invariants — at almost no cost. A starter set also makes the characteristics concrete for the whole team, because each one now has a test that anyone can run.

**Example.** The Order service’s first increment shipped with five checks: the module dependency rule, the idempotency test, a component test asserting p99 acceptance under 300 milliseconds for the in-process path, a dependency scan and a start-up check. The nightly load and fault-injection tests were added in the third increment, once the deployment pipeline could provide a production-like environment.

> [!WARNING]
>
> ### Common Pitfall
>
> Turning fitness functions into a wall of red that everybody ignores. Checks are added with arbitrary thresholds, several are flaky, and the team learns to merge on red. Start with two or three checks for the top characteristics, make them reliable, and add more only when each has an owner.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where a fitness function runs.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | In every build | Fast, deterministic structural or behavioral checks | Immediate feedback; must stay fast |
> | In a pipeline stage or nightly | Slow or environment-dependent checks such as load tests | Realistic evidence; violations found hours later |
> | In production monitoring | Characteristics that depend on real load and environment | Real evidence; violations affect users before detection |

<a id="sec-tactics-worked-example"></a>

## 3.8 Worked Example — Meeting the Order Service’s Scenarios with Tactics

*In practice:* Before the first campaign, the Order service team reviewed its four ranked characteristics against the tactics actually in the code.

**Scenarios.** The team wrote one scenario per characteristic: integrity (a duplicate authorization request does not charge twice), availability (Payments unavailable at peak), modifiability (a new payment provider), and performance (five times normal load).

**Selection.** <a href="#tbl-3-2">Table 3.2</a> records the tactics chosen per scenario, their cost and the fitness function that protects each.

<a id="tbl-3-2"></a>



Table 3.2: Tactics selected for the Order service’s scenarios

| Scenario | Tactics chosen | Cost accepted | Protected by |
|:---|:---|:---|:---|
| Duplicate authorization | Idempotency key; transaction with outbox | One stored key per attempt; outbox relay to operate | Idempotency test in every build |
| Payments unavailable at peak | Timeout; circuit breaker; degraded acceptance | Orders wait in `PAYMENT_PENDING`; reconciliation job | Fault-injection test nightly |
| New payment provider | Port and adapter; contract tests | Mapping code and a fake to maintain | Architecture test in every build |
| Five times normal load | Stateless acceptance; bounded pools; recommendations off the path | Recommendations may be missing at peak | Nightly load test at target load |



**Conflicts.** The side-effect matrix showed one conflict: a cache proposed for product prices would have improved performance but allowed an order to be priced with a stale promotion, which harmed integrity. The team rejected the cache and precomputed the price list at promotion change instead.

**Verification.** Each tactic was traced to a fitness function before the campaign. The nightly fault-injection test made Payments return errors for fifteen minutes and checked three things: order acceptance stayed within its latency objective, every order reached a final state after Payments recovered, and no `payment_attempt_id` produced more than one authorization. The first run failed the third check: a retry in the reconciliation job generated a new attempt identifier instead of reusing the stored one. The defect was fixed and the test kept as a regression guard. The load test at five times normal load exposed a connection pool sized for the old peak; the team set the pool from the capacity model instead of a default and added the pool size to the deployment review.

**Data and deployment.** The team also checked two tactics that are easy to forget. A field-level classification showed that customer email addresses were written to the order event, which several consumers did not need; the event now carries a customer reference instead. A planned change to the order-line table was split into expand and contract steps so that it could ship with a normal progressive rollout.

**Scenario figures.** Each scenario was written in the six parts of <a href="#sec-scenarios-to-tactics">Section 3.1</a>, with figures the team could test. For availability, the source is the Payment component, the stimulus is no response for up to fifteen minutes, the environment is campaign peak at 500 order submissions per second, the artifact is the order-acceptance path, the response is acceptance with the order held in `PAYMENT_PENDING`, and the measure is p99 acknowledgment within 2 seconds with every pending order reaching a final state within one hour of recovery. That hour assumes that no more than 300 new orders arrive per second after the recovery, because the provider accepts 600 calls per second (<a href="ch01-software-architecture-foundations.md#sec-foundations-worked-example">Section 1.6</a>). For performance, normal load was measured at about 100 submissions per second in the busiest minute of an ordinary day, so five times normal load is the 500 per second of the reference scenario. For modifiability, the measure is that a new provider changes one adapter and its contract fixtures, and nothing in the domain or application packages.

**Parameters on record.** The tactics depend on numbers, and each number was recorded with the reason for it. The payment call has a 1.5-second timeout, set above the provider’s measured p99 of 0.9 seconds and well inside the 3-second deadline of the whole request. The circuit breaker opens when half of at least twenty calls in ten seconds fail, and it tests the provider again after thirty seconds. Reconciliation queries the provider for pending orders every five minutes. Each value lives in named configuration that links to this record, so that a change to it is reviewed against the scenario it serves.

**Alternatives rejected.** Three tactics were considered and not adopted. Retrying the payment call inside the request would have hidden short failures, but at peak it multiplies load on a provider that is already struggling, and the retry budget it needed could not be met within the deadline. A second payment provider as an automatic fallback would have improved availability, but it required a second contract, a second reconciliation process and agreement from finance, which the campaign timeline did not allow; it was recorded as a later option. Queuing order submissions before acceptance would have absorbed any burst, but it would have delayed the order identifier and broken the acknowledgment measure, so acceptance stayed synchronous and only payment became asynchronous.

**Result.** During the campaign, Payments had a twelve-minute partial outage. Order acceptance stayed within its objective, 3,100 orders waited in `PAYMENT_PENDING`, and the reconciliation job completed them within forty minutes with no duplicate charge. The post-campaign review found no tactic that had been added without a scenario, and one scenario, peak search latency, that had no tactic; it was added to the backlog for the performance work in <a href="ch19-performance-concurrency.md#sec-performance-concurrency">Chapter 19</a>.

> [!NOTE]
>
> ### Review Checklist — Quality Attribute Tactics
>
> - Each driving characteristic has at least one scenario with a response measure.
> - Each selected tactic names the scenario it serves and the measure it is expected to move.
> - Side effects of tactics are recorded, and conflicts between tactics are resolved explicitly.
> - Every remote call has a timeout, and retries apply only to idempotent operations.
> - Authorization happens in the component that owns the resource.
> - Deployments are automated, progressive and reversible.
> - Tactic parameters live in named configuration that links to the decision behind them.
> - Each top characteristic is protected by at least one reliable fitness function with an owner.

<a id="sec_3_9"></a>

## 3.9 Chapter Review

<a id="sec_3_9_1"></a>

### 3.9.1 Key Takeaways

- Select tactics from quality scenarios, not from habit: a scenario names the stimulus, the response and its measure, and the tactic must move that measure.
- Every tactic has side effects; a side-effect matrix shows when a tactic that helps one characteristic harms another, as a price cache harmed integrity in the case.
- Modifiability, testability and integrability tactics share one root, separation; the binding time of a variation (code, configuration or run time) is itself a design decision.
- Performance tactics either reduce demand, add copies or make the work cheaper; availability tactics detect, recover from and prevent faults, and decide whether to fail fast, degrade or mask.
- Security, deployability and operability are designed in, from where authorization is decided to how a new version and a schema change reach production.
- Fitness functions protect tactics over time; place each one where it is cheapest to run reliably, in the build, a pipeline stage or production monitoring.

<a id="sec_3_9_2"></a>

### 3.9.2 Review Questions

1.  What are the six parts of a quality scenario, and how does writing them with figures change the choice of tactics (<a href="#sec-scenarios-to-tactics">Section 3.1</a>)?
2.  When would you bind a variation at deploy time rather than at run time with a flag, and what does each choice cost (<a href="#sec-modifiability-testability">Section 3.2</a>)?
3.  How should a component behave when a dependency fails, and which situations favour failing fast over degrading gracefully (<a href="#sec-availability-tactics">Section 3.4</a>)?
4.  Why did the Order service team reject retrying the payment call inside the request, and what kept orders correct during the twelve-minute outage (<a href="#sec-tactics-worked-example">Section 3.8</a>)?

<a id="sec_3_10"></a>

## 3.10 Further Reading

<!-- library:further-reading ch03 -->

- Bass, L., Clements, P. and Kazman, R. *Software Architecture in Practice*, 4th ed. Addison-Wesley,
  2021. Quality-attribute scenarios and tactic catalogues for each attribute.
- Ford, N., Richards, M., Sadalage, P. and Dehghani, Z. *Software Architecture: The Hard Parts*. O’Reilly Media, 2021. Trade-off analysis and fitness functions in distributed architectures.
- Atchison, L. *Architecting for Scale*, 2nd ed. O’Reilly, 2020. Availability, risk management and scalability practices.
- Ford, N., Parsons, R., Kua, P. and Sadalage, P. *Building Evolutionary Architectures*. O’Reilly Media, 2nd edition, 2022. Fitness functions in depth.

<!-- /library -->

- *Solutions Architecture Handbook*, Sections [1.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch01-architecture-requirements.md#sec_1_2)–[1.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch01-architecture-requirements.md#sec_1_3) and [4.7](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch04-architecture-governance.md#sec_4_7): quality-attribute scenarios, budgets and fitness functions as governance.

---

← [2. Design Principles](ch02-design-principles.md) · [Contents](../../README.md) · [4. Architectural Styles](ch04-architectural-styles.md) →
