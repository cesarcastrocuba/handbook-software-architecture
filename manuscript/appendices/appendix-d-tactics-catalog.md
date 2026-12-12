← [Appendix C — Code and Architecture Smell Catalog](appendix-c-smell-catalog.md) · [Contents](../../README.md) · [Appendix E — Software Design Review Checklist](appendix-e-design-review-checklist.md) →

<a id="sec_app_d"></a>

# Appendix D — Quality Attribute Tactics Catalog

A tactic is a design decision that influences the response of a system to one quality attribute stimulus (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-scenarios-to-tactics">3.1</a>). Tactics are smaller than patterns, and a pattern usually packages several tactics with their side effects. This catalog lists the tactics used in the handbook by quality attribute, with the mechanisms that typically implement them in code and the section that discusses them. The tactic families follow the established catalogues of the software architecture literature, adapted to the internal design of a system; the Solutions Architecture Handbook covers the same attributes at solution and infrastructure level.

**Selecting tactics.** Start from a quality attribute scenario with a measurable response (<a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_1_1">3.1.1</a>), select the tactics that act on that response, and check each candidate against the other priority scenarios in a side-effect matrix (<a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_1_3">3.1.3</a>). Record the tactic, its cost and the fitness function that protects it, as the Order service did in <a href="../chapters/ch03-quality-attribute-tactics.md#sec-tactics-worked-example">Section 3.8</a>. A tactic that no scenario requires is a cost without a benefit.

<a id="sec_d_1"></a>

## D.1 Modifiability

<a id="tbl-d-1"></a>



Table D.1: Modifiability tactics

| Tactic | What it does | Typical mechanisms in code | Section |
|:---|:---|:---|:---|
| Split module | Divides a module that changes for several reasons | Extract module or class; separate by responsibility | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_2_1">3.2.1</a>, <a href="../chapters/ch06-modularity.md#sec_6_5_1">6.5.1</a> |
| Increase semantic coherence | Keeps things that change together in one place | Feature folders; bounded contexts; merge modules that always change together | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_2_1">3.2.1</a>, <a href="../chapters/ch06-modularity.md#sec_6_5_2">6.5.2</a> |
| Encapsulate | Hides a decision behind an explicit interface | Narrow module interfaces; information hiding | <a href="../chapters/ch02-design-principles.md#sec_2_3_1">2.3.1</a>, <a href="../chapters/ch06-modularity.md#sec_6_2_1">6.2.1</a> |
| Use an intermediary | Breaks a direct dependency | Adapter, facade, mediator, broker | <a href="../chapters/ch07-design-patterns.md#sec_7_2_1">7.2.1</a>, <a href="../chapters/ch07-design-patterns.md#sec_7_2_3">7.2.3</a> |
| Restrict dependencies | Limits which modules may depend on which | Dependency rules, architecture tests, build visibility | <a href="../chapters/ch06-modularity.md#sec_6_3_2">6.3.2</a> |
| Abstract common services | Gives shared behaviour one owner | Shared kernel with strict governance; platform libraries | <a href="../chapters/ch06-modularity.md#sec_6_2_3">6.2.3</a> |
| Defer binding | Chooses a variation later than compile time | Configuration, plug-ins, feature flags, policy data | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_2_1">3.2.1</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_1">21.5.1</a> |



<a id="sec_d_2"></a>

## D.2 Testability

<a id="tbl-d-2"></a>



Table D.2: Testability tactics

| Tactic | What it does | Typical mechanisms in code | Section |
|:---|:---|:---|:---|
| Specialized interfaces | Exposes state or control for testing | Test hooks behind ports; diagnostic interfaces | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_2_2">3.2.2</a> |
| Separate interface from implementation | Lets tests replace collaborators | Ports with fakes and stubs; dependency injection | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_2_3">5.2.3</a>, <a href="../chapters/ch16-testable-architecture.md#sec_16_1_2">16.1.2</a> |
| Control the environment | Makes time, randomness and concurrency deterministic | Injected clocks and random sources; controlled schedulers | <a href="../chapters/ch16-testable-architecture.md#sec_16_1_3">16.1.3</a> |
| Isolate side effects | Makes decisions testable without infrastructure | Functional core, imperative shell | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_5_1">5.5.1</a>, <a href="../chapters/ch16-testable-architecture.md#sec_16_1_4">16.1.4</a> |
| Limit complexity | Reduces the number of paths to test | Small aggregates; value objects; fewer states | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_2_4">9.2.4</a> |
| Record and play back | Reproduces interactions at a boundary | Contract fixtures; recorded provider responses | <a href="../chapters/ch16-testable-architecture.md#sec_16_5_2">16.5.2</a> |



<a id="sec_d_3"></a>

## D.3 Integrability

<a id="tbl-d-3"></a>



Table D.3: Integrability tactics

| Tactic | What it does | Typical mechanisms in code | Section |
|:---|:---|:---|:---|
| Limit dependencies | Reduces what an integration must know | Narrow contracts; event-carried state | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_2_3">3.2.3</a>, <a href="../chapters/ch14-messaging-events.md#sec_14_3_2">14.3.2</a> |
| Adapt | Translates between differing interfaces or models | Adapters; anti-corruption layers; translators | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_6_1">9.6.1</a>, <a href="../chapters/ch14-messaging-events.md#sec_14_2_2">14.2.2</a> |
| Coordinate | Manages the interaction of several components | Orchestrators; sagas; mediators | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_2">15.2.2</a> |
| Tailor the interface | Gives each consumer an interface it can use | Backends for frontends; API composition | <a href="../chapters/ch13-front-end-architecture.md#sec_13_3_1">13.3.1</a> |
| Version and evolve compatibly | Lets providers change without breaking consumers | Compatible change rules; schema registries; contract tests | <a href="../chapters/ch12-api-design.md#sec_12_4_1">12.4.1</a>, <a href="../chapters/ch14-messaging-events.md#sec_14_5_2">14.5.2</a> |



<a id="sec_d_4"></a>

## D.4 Performance and Scalability

<a id="tbl-d-4"></a>



Table D.4: Performance and scalability tactics

| Tactic | What it does | Typical mechanisms in code | Section |
|:---|:---|:---|:---|
| Reduce demand | Removes or defers work from the critical path | Asynchronous processing; optional features off the path | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_3_1">3.3.1</a> |
| Limit event response | Bounds the work accepted per unit of time | Rate limits; bounded queues; admission control | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_3">15.5.3</a> |
| Prioritize events | Serves the most valuable work first | Priority queues; shedding of low-priority requests | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_3">15.5.3</a> |
| Increase efficiency | Reduces the cost of each operation | Better algorithms; query design; avoiding N+1 | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_3_1">3.3.1</a>, <a href="../chapters/ch10-data-design.md#sec_10_2_2">10.2.2</a> |
| Introduce concurrency | Processes work in parallel | Asynchronous I/O; worker pools; actors; partitioning | <a href="../chapters/ch19-performance-concurrency.md#sec_19_2_1">19.2.1</a> |
| Maintain multiple copies of data | Serves reads close to where they are needed | Caches; read models; replicas | <a href="../chapters/ch10-data-design.md#sec_10_4_2">10.4.2</a>, <a href="../chapters/ch10-data-design.md#sec_10_6_1">10.6.1</a> |
| Bound and pool resources | Prevents exhaustion and reuses expensive resources | Connection and thread pools with limits | <a href="../chapters/ch19-performance-concurrency.md#sec_19_3_1">19.3.1</a> |
| Batch and stream | Amortizes overhead and bounds memory | Batching; streaming; pagination | <a href="../chapters/ch19-performance-concurrency.md#sec_19_3_3">19.3.3</a> |
| Scale out statelessly | Adds instances without coordination | Externalized state; disposable processes | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_3_3">3.3.3</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec_21_1_1">21.1.1</a> |



<a id="sec_d_5"></a>

## D.5 Availability and Fault Tolerance

<a id="tbl-d-5"></a>



Table D.5: Availability and fault-tolerance tactics

| Tactic | What it does | Typical mechanisms in code | Section |
|:---|:---|:---|:---|
| Detect faults | Notices a failure quickly | Health and readiness checks; timeouts; heartbeats | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_4_1">3.4.1</a>, <a href="../chapters/ch20-observability-operability.md#sec_20_2_1">20.2.1</a> |
| Time out and propagate deadlines | Bounds the wait on a dependency | Per-call timeouts; request deadlines | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_1">15.4.1</a> |
| Retry transient failures | Recovers from short-lived errors | Retries with backoff, jitter and budgets; idempotency keys | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_2">15.4.2</a> |
| Stop calling a failing dependency | Fails fast and gives the dependency time to recover | Circuit breakers | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_3">15.4.3</a> |
| Degrade gracefully | Keeps the core function with reduced capability | Fallbacks; pending states; optional features disabled | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_4">15.4.4</a> |
| Isolate failures | Prevents one failure from exhausting shared resources | Bulkheads; separate pools and deployments | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_1">15.5.1</a> |
| Recover state | Restores correct state after a failure | Outbox and inbox; reconciliation; compensations | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_4">15.2.4</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_2">15.3.2</a> |
| Prevent faults | Removes classes of failure before they happen | Immutable artifacts; validated inputs; safe schema changes | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_4_3">3.4.3</a>, <a href="../chapters/ch10-data-design.md#sec_10_7_1">10.7.1</a> |



<a id="sec_d_6"></a>

## D.6 Security

<a id="tbl-d-6"></a>



Table D.6: Security tactics

| Tactic | What it does | Typical mechanisms in code | Section |
|:---|:---|:---|:---|
| Authenticate actors | Establishes who is calling | Token validation in adapters; service-to-service identity | <a href="../chapters/ch12-api-design.md#sec_12_6_4">12.6.4</a>, <a href="../chapters/ch18-secure-software-design.md#sec_18_4_1">18.4.1</a> |
| Authorize actors | Checks what the caller may do on which object | Function- and object-level checks in the owning component | <a href="../chapters/ch18-secure-software-design.md#sec_18_4_2">18.4.2</a> |
| Limit exposure | Reduces the attack surface | Minimal interfaces; secure defaults; disabled features | <a href="../chapters/ch18-secure-software-design.md#sec_18_2_3">18.2.3</a> |
| Validate input | Rejects malformed or hostile data at the boundary | Parsing into domain types; allow-lists; size limits | <a href="../chapters/ch18-secure-software-design.md#sec_18_3_1">18.3.1</a> |
| Encode output and parameterize | Prevents injection | Parameterized queries; context-aware encoding | <a href="../chapters/ch18-secure-software-design.md#sec_18_3_2">18.3.2</a> |
| Protect data and secrets | Keeps sensitive data confidential and intact | Secret stores; vetted cryptography; data minimization | <a href="../chapters/ch18-secure-software-design.md#sec_18_5_1">18.5.1</a>, <a href="../chapters/ch18-secure-software-design.md#sec_18_5_2">18.5.2</a> |
| Detect and audit | Records security-relevant events for detection and investigation | Structured security events; audit trails; alerts | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_5_2">3.5.2</a>, <a href="../chapters/ch18-secure-software-design.md#sec_18_4_3">18.4.3</a> |
| Secure the supply chain | Prevents compromised dependencies and builds | Dependency pinning and scanning; signed artifacts; SBOMs | <a href="../chapters/ch18-secure-software-design.md#sec_18_6_1">18.6.1</a>, <a href="../chapters/ch18-secure-software-design.md#sec_18_6_3">18.6.3</a> |



<a id="sec_d_7"></a>

## D.7 Deployability

<a id="tbl-d-7"></a>



Table D.7: Deployability tactics

| Tactic | What it does | Typical mechanisms in code | Section |
|:---|:---|:---|:---|
| Build once, promote | Ensures the tested artifact is the deployed artifact | Immutable artifacts; externalized configuration | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_3_1">21.3.1</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_1">21.2.1</a> |
| Separate deployment from release | Deploys code without exposing it | Feature flags; dark launches | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_1">21.5.1</a> |
| Limit blast radius | Exposes a change to few users first | Canary; progressive delivery; automated rollback | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_3">21.5.3</a> |
| Keep versions compatible | Lets old and new versions run together | Expand and contract; tolerant readers; compatible contracts | <a href="../chapters/ch10-data-design.md#sec_10_7_1">10.7.1</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_4">21.2.4</a> |
| Integrate continuously | Keeps every change small and releasable | Trunk-based development; deployment pipeline | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_1">21.4.1</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_2">21.4.2</a> |
| Decouple deployment units | Lets components deploy independently | Stable contracts; consumer-driven contract tests | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_4">21.4.4</a>, <a href="../chapters/ch16-testable-architecture.md#sec_16_5_3">16.5.3</a> |



<a id="sec_d_8"></a>

## D.8 Operability and Observability

<a id="tbl-d-8"></a>



Table D.8: Operability and observability tactics

| Tactic | What it does | Typical mechanisms in code | Section |
|:---|:---|:---|:---|
| Instrument by design | Makes behaviour visible from outside | Structured events; metrics; distributed tracing | <a href="../chapters/ch20-observability-operability.md#sec_20_1_1">20.1.1</a>, <a href="../chapters/ch20-observability-operability.md#sec_20_1_3">20.1.3</a> |
| Propagate context | Lets a request be followed across components | Correlation and trace context on calls and messages | <a href="../chapters/ch14-messaging-events.md#sec_14_1_3">14.1.3</a>, <a href="../chapters/ch20-observability-operability.md#sec_20_1_3">20.1.3</a> |
| Expose health and diagnostics | Supports automation and investigation | Liveness, readiness and diagnostic endpoints | <a href="../chapters/ch20-observability-operability.md#sec_20_2_1">20.2.1</a>, <a href="../chapters/ch20-observability-operability.md#sec_20_2_2">20.2.2</a> |
| Control at run time | Changes behaviour without a deployment | Dynamic configuration; log levels; kill switches | <a href="../chapters/ch20-observability-operability.md#sec_20_2_2">20.2.2</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_3">21.2.3</a> |
| Start fast and stop gracefully | Makes instances disposable | Fast start-up; draining on shutdown | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_1_2">21.1.2</a> |
| Make failures actionable | Gives operators what they need to act | Alerts on user-visible symptoms; runbooks linked from alerts | <a href="../chapters/ch20-observability-operability.md#sec_20_2_3">20.2.3</a> |

---

← [Appendix C — Code and Architecture Smell Catalog](appendix-c-smell-catalog.md) · [Contents](../../README.md) · [Appendix E — Software Design Review Checklist](appendix-e-design-review-checklist.md) →
