← [Appendix D — Quality Attribute Tactics Catalog](appendix-d-tactics-catalog.md) · [Contents](../../README.md) · [Appendix F — Templates for Software Architecture Artifacts](appendix-f-templates.md) →

<a id="sec_app_e"></a>

# Appendix E — Software Design Review Checklist

This checklist consolidates the review checklists at the end of each chapter into one list for reviewing a design proposal, a significant pull request or an existing component. It is organized in the order in which a reviewer usually reads a design: purpose, structure, domain and data, contracts and distribution, built-in qualities, and evolution. Each item points to the section that explains what good looks like.

**Using the checklist.** Scale the review to the risk of the change: a new service or a change to a shared contract deserves the whole list, while a change inside one module may need only the structure and quality groups. Record each finding with a classification — Critical, Major, Minor or Optional — and a resolution, as in <a href="appendix-a-worked-cases.md#sec_a_6">Appendix A.6</a>. An item that does not apply is marked not applicable with a reason. Items that can be checked by a machine should become fitness functions or quality gates (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">3.7</a>, <a href="../chapters/ch17-code-quality.md#sec-static-analysis">17.4</a>), so that the human review concentrates on the trade-offs.

**Purpose and decisions**

□ The three to five characteristics that drive the design are named, defined and measurable (<a href="../chapters/ch01-software-architecture-foundations.md#sec-architecture-characteristics">1.3</a>).

□ Each significant decision has a record with alternatives, consequences and a revisit trigger (<a href="../chapters/ch01-software-architecture-foundations.md#sec-architectural-significance">1.2</a>, <a href="../chapters/ch22-architecture-as-code.md#sec-decision-records">22.3</a>).

□ Trade-offs are explicit: the reviewer can see what was given up and why (<a href="../chapters/ch01-software-architecture-foundations.md#sec-trade-off-analysis">1.4</a>).

□ Tactics are selected for specific scenarios, and their side effects on other scenarios are recorded (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-scenarios-to-tactics">3.1</a>).

□ The amount of up-front design matches the risk; risky assumptions are tested with spikes or a walking skeleton (<a href="../chapters/ch01-software-architecture-foundations.md#sec-just-enough-design">1.5</a>).

**Structure and boundaries**

□ The style is chosen against the characteristics, and the partitioning (technical or domain) is deliberate (<a href="../chapters/ch04-architectural-styles.md#sec-style-taxonomy">4.1</a>, <a href="../chapters/ch04-architectural-styles.md#sec-selecting-styles">4.7</a>).

□ Dependencies point toward policy: the core imports no framework, driver or SDK (<a href="../chapters/ch05-domain-centric-architectures.md#sec-dependency-rule">5.1</a>).

□ Ports are named in domain terms and owned by the core; adapters make no business decision (<a href="../chapters/ch05-domain-centric-architectures.md#sec-hexagonal-architecture">5.2</a>).

□ Modules are named for business capabilities, expose narrow interfaces and never their persistence (<a href="../chapters/ch06-modularity.md#sec-modules-boundaries">6.1</a>, <a href="../chapters/ch06-modularity.md#sec-module-interfaces">6.2</a>).

□ The dependency graph is acyclic and matches the documented module map; the build enforces it (<a href="../chapters/ch02-design-principles.md#sec-component-principles">2.5</a>, <a href="../chapters/ch06-modularity.md#sec-enforcing-boundaries">6.3</a>).

□ Patterns are used for a stated problem and are recognizable in the code (<a href="../chapters/ch07-design-patterns.md#sec-pattern-concepts">7.1</a>).

**Domain and data**

□ Bounded contexts are explicit, and each has its own model and language (<a href="../chapters/ch08-strategic-ddd.md#sec-bounded-contexts">8.3</a>).

□ Relationships between contexts are recorded in a context map, with anti-corruption layers where models differ (<a href="../chapters/ch08-strategic-ddd.md#sec-context-mapping">8.4</a>, <a href="../chapters/ch09-tactical-domain-modeling.md#sec-anti-corruption">9.6</a>).

□ Aggregates are drawn around true invariants; one transaction changes one aggregate (<a href="../chapters/ch09-tactical-domain-modeling.md#sec-aggregates">9.3</a>).

□ Domain concepts are value objects, not primitives, and invalid states are hard to represent (<a href="../chapters/ch09-tactical-domain-modeling.md#sec-entities-value-objects">9.2</a>).

□ Each piece of data has one owner and one system of record; no other module or service reads its tables (<a href="../chapters/ch06-modularity.md#sec-module-communication">6.4</a>, <a href="../chapters/ch10-data-design.md#sec-data-models">10.1</a>).

□ Read models and caches state their staleness, and the interface handles it (<a href="../chapters/ch10-data-design.md#sec-cqrs">10.4</a>, <a href="../chapters/ch10-data-design.md#sec-caching">10.6</a>).

□ Schema changes are backward compatible and staged with expand and contract (<a href="../chapters/ch10-data-design.md#sec-schema-evolution">10.7</a>).

□ In a multi-tenant product, every query carries the tenant, the tenancy model is chosen per tenant class, and a test tries to read across tenants (<a href="../chapters/ch10-data-design.md#sec_10_1_5">10.1.5</a>).

**Contracts and distribution**

□ Every process boundary is justified by a measured driver, not by preference (<a href="../chapters/ch11-decomposition.md#sec-when-to-distribute">11.1</a>, <a href="../chapters/ch11-decomposition.md#sec-granularity-drivers">11.3</a>).

□ APIs are designed from consumer goals, with stable errors, pagination and idempotent creation (<a href="../chapters/ch12-api-design.md#sec-resource-modeling">12.2</a>, <a href="../chapters/ch12-api-design.md#sec-api-errors-idempotency">12.3</a>).

□ Contract changes are compatible by default; breaking changes have a version and a retirement plan (<a href="../chapters/ch12-api-design.md#sec-api-evolution">12.4</a>).

□ Messages are classified as commands, events or queries, and their schemas are registered with compatibility checks (<a href="../chapters/ch14-messaging-events.md#sec-messages-commands-events">14.1</a>, <a href="../chapters/ch14-messaging-events.md#sec-event-schemas">14.5</a>).

□ Every consumer is idempotent, and failed messages reach a dead-letter channel with a replay procedure (<a href="../chapters/ch14-messaging-events.md#sec-delivery-semantics">14.6</a>).

□ State changes and messages are published through an outbox; no dual writes (<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-outbox-inbox">15.3</a>).

□ Multi-step operations use sagas with defined compensations and a pivot step (<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-sagas">15.2</a>).

□ Long-running workflows on a durable execution engine have deterministic workflow code and a versioning rule for running instances (<a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_6">15.2.6</a>).

□ Every remote call has a timeout and a single retry layer with backoff; ambiguous outcomes are modelled (<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-fallacies-failure-modes">15.1</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-timeouts-retries-breakers">15.4</a>).

□ Optional dependencies have breakers and fallbacks; overload is contained with bulkheads and shedding (<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-timeouts-retries-breakers">15.4</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-bulkheads-backpressure">15.5</a>).

□ Each client has a rendering model per route, a server-data cache and a backend for frontend without domain rules (<a href="../chapters/ch13-front-end-architecture.md#sec-rendering-models">13.1</a>–<a href="../chapters/ch13-front-end-architecture.md#sec-bff">13.3</a>).

**Built-in quality**

□ The design has seams at its boundaries, and the core can be tested without infrastructure (<a href="../chapters/ch16-testable-architecture.md#sec-designing-testability">16.1</a>).

□ The test portfolio favours fast tests, with contract tests at service boundaries and few end-to-end tests (<a href="../chapters/ch16-testable-architecture.md#sec-integration-component-tests">16.4</a>, <a href="../chapters/ch16-testable-architecture.md#sec-contract-testing">16.5</a>).

□ Code is readable in the domain language and consistent with the conventions of the codebase (<a href="../chapters/ch17-code-quality.md#sec-readable-code">17.1</a>).

□ Static analysis and quality gates run in the build, and their thresholds are owned (<a href="../chapters/ch17-code-quality.md#sec-static-analysis">17.4</a>).

□ Architecture tests enforce the structural rules, and code and design metrics on changed code are within agreed thresholds (<a href="../chapters/ch16-testable-architecture.md#sec_16_8_6">16.8.6</a>, <a href="../chapters/ch17-code-quality.md#sec-code-design-metrics">17.5</a>).

□ A threat model exists for the change, and its mitigations map to tests (<a href="../chapters/ch18-secure-software-design.md#sec-threat-modeling">18.1</a>).

□ Input is validated at the boundary; queries are parameterized and output encoded (<a href="../chapters/ch18-secure-software-design.md#sec-input-handling">18.3</a>).

□ Authentication is verified at the adapter; function- and object-level authorization is enforced where the resource is owned (<a href="../chapters/ch18-secure-software-design.md#sec-authn-authz">18.4</a>).

□ Secrets are outside the code; cryptography uses vetted libraries; sensitive data is minimized (<a href="../chapters/ch18-secure-software-design.md#sec-secrets-crypto">18.5</a>).

□ Dependencies are pinned and scanned, and the build produces a software bill of materials (<a href="../chapters/ch18-secure-software-design.md#sec-supply-chain">18.6</a>).

□ Performance objectives and budgets are stated, and resources are bounded (<a href="../chapters/ch19-performance-concurrency.md#sec-latency-throughput">19.1</a>, <a href="../chapters/ch19-performance-concurrency.md#sec-resource-management">19.3</a>).

□ Logs, metrics and traces are designed with the code, with context propagated across calls and messages (<a href="../chapters/ch20-observability-operability.md#sec-instrumentation">20.1</a>).

□ Health, readiness and diagnostic signals exist, and alerts link to runbooks (<a href="../chapters/ch20-observability-operability.md#sec-operability-hooks">20.2</a>).

□ The component has service-level indicators computed from its own telemetry, a small number of objectives, and alerts on burn rate rather than on causes (<a href="../chapters/ch20-observability-operability.md#sec-component-slos">20.3</a>).

□ The component is stateless or externalizes its state, starts fast and shuts down gracefully (<a href="../chapters/ch21-designing-for-deployment.md#sec-cloud-native-principles">21.1</a>).

□ Configuration is separate from the artifact; one artifact is promoted through environments, each with a stated purpose and its tests (<a href="../chapters/ch21-designing-for-deployment.md#sec-configuration">21.2</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_6">21.2.6</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec-packaging-containers">21.3</a>).

□ Risky changes are released behind flags or progressively, with automated rollback (<a href="../chapters/ch21-designing-for-deployment.md#sec-feature-flags">21.5</a>).

**Evolution and ownership**

□ Documentation lives with the code; diagrams and reference documentation are generated or checked in the build (<a href="../chapters/ch22-architecture-as-code.md#sec-docs-close-to-code">22.1</a>, <a href="../chapters/ch22-architecture-as-code.md#sec-diagrams-c4">22.2</a>, <a href="../chapters/ch22-architecture-as-code.md#sec-generated-docs">22.4</a>).

□ Fitness functions protect the characteristics that matter and run where their feedback is useful (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">3.7</a>, <a href="../chapters/ch23-evolving-architecture.md#sec-evolutionary-architecture">23.1</a>).

□ Technical debt introduced by the change is recorded, classified and owned (<a href="../chapters/ch23-evolving-architecture.md#sec-technical-debt">23.2</a>).

□ Deprecated interfaces have consumers identified, a migration path and a removal date (<a href="../chapters/ch23-evolving-architecture.md#sec-large-scale-change">23.5</a>).

□ Each component has an explicit owning team, and the change fits that team’s cognitive load (<a href="../chapters/ch24-socio-technical-architecture.md#sec-team-topologies">24.2</a>, <a href="../chapters/ch24-socio-technical-architecture.md#sec-code-ownership">24.3</a>).

□ The decision followed the team’s decision process, and the people affected were consulted (<a href="../chapters/ch24-socio-technical-architecture.md#sec-facilitating-decisions">24.5</a>).

**AI-enabled components and AI-assisted change**

□ Model calls sit behind task-named ports, with versioned prompts and validated, structured outputs (<a href="../chapters/ch25-ai-in-software-architecture.md#sec-model-backed-components">25.1</a>).

□ Retrieval and tools run with the caller’s identity, and tools that change state require confirmation by a person (<a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_1_3">25.1.3</a>, <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_1_4">25.1.4</a>).

□ An evaluation set, including adversarial cases, gates changes to prompts, models and retrieval; latency, cost and fallbacks are designed (<a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-quality">25.2</a>).

□ Generated changes have an accountable author, are small enough to review, and were specified or test-driven according to their risk (<a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_3_3">25.3.3</a>, <a href="../chapters/ch25-ai-in-software-architecture.md#sec-spec-driven-development">25.4</a>).

□ Rules given to coding agents are also enforced by fitness functions in the pipeline (<a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_5_1">25.5.1</a>).

---

← [Appendix D — Quality Attribute Tactics Catalog](appendix-d-tactics-catalog.md) · [Contents](../../README.md) · [Appendix F — Templates for Software Architecture Artifacts](appendix-f-templates.md) →
