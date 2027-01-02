← [Appendix H — Software Architecture Artifact Catalog](appendix-h-artifact-catalog.md) · [Contents](../../README.md) · [Appendix J — Answers to the Review Questions](appendix-j-answers-to-the-review-questions.md) →

<a id="sec_app_i"></a>

# Appendix I — Glossary of Terms and Acronyms

The glossary is **<a href="#tbl-i-1">Table I.1</a>**. Terms are listed alphabetically; the last column links to the section that defines or discusses each term. Terms that belong to the solution level — governance, enterprise frameworks, cloud infrastructure, platform engineering and AI solution architecture — are defined in the glossary of the Solutions Architecture Handbook.

<!-- library:glossary terms -->

<a id="tbl-i-1"></a>



Table I.1: Glossary of terms and acronyms

| Term | Meaning | Defined in |
|:---|:---|:---|
| **A** |  |  |
| <span id="gl-abstraction">Abstraction</span> | A simplified view of an entity that omits details irrelevant to a given purpose. | <a href="../chapters/ch02-design-principles.md#sec_2_3_3">2.3.3</a> |
| <span id="gl-abuse-case">Abuse case</span> | A description of how an actor could misuse a feature to cause harm, used to derive security acceptance criteria. | <a href="../chapters/ch18-secure-software-design.md#sec_18_1_4">18.1.4</a> |
| <span id="gl-accidental-complexity">Accidental complexity</span> | Complexity introduced by the chosen tools, structure or code rather than by the problem itself. | <a href="../chapters/ch02-design-principles.md#sec_2_1_1">2.1.1</a> |
| <span id="gl-active-record">Active record</span> | A data source pattern in which an object carries both its data and the logic to persist it. | <a href="../chapters/ch07-design-patterns.md#sec_7_4_1">7.4.1</a> |
| <span id="gl-actor-model">Actor model</span> | A concurrency model in which isolated actors hold private state and communicate only by messages. | <a href="../chapters/ch19-performance-concurrency.md#sec_19_2_3">19.2.3</a> |
| <span id="gl-adapter">Adapter</span> | A component that translates between an external technology or interface and a port of the application. | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_2_1">5.2.1</a>, <a href="../chapters/ch07-design-patterns.md#sec_7_2_1">7.2.1</a> |
| <span id="gl-adr">ADR</span> | Architecture decision record: a short record of one significant decision with its context, alternatives, consequences and revisit trigger. | <a href="../chapters/ch22-architecture-as-code.md#sec_22_3_1">22.3.1</a> |
| <span id="gl-advice-process">Advice process</span> | A decentralized decision practice in which anyone may decide after seeking advice from those affected and those with expertise. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_5_2">24.5.2</a> |
| <span id="gl-afferent-coupling">Afferent coupling</span> | The number of modules that depend on a given module. | <a href="../chapters/ch17-code-quality.md#sec_17_5_2">17.5.2</a> |
| <span id="gl-agent">Agent</span> | A loop in which a model chooses tools, observes their results and continues until a goal or a limit is reached. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_1_4">25.1.4</a> |
| <span id="gl-agent-instruction-file">Agent instruction file</span> | A file in the repository that gives AI coding assistants the system’s structure, rules, commands and conventions before they act. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_3_2">25.3.2</a> |
| <span id="gl-aggregate">Aggregate</span> | A cluster of domain objects treated as one consistency boundary, changed only through its root. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_3_1">9.3.1</a> |
| <span id="gl-ai-assisted-code-review">AI-assisted code review</span> | Using a model to comment on a change before or alongside human review, with findings confirmed by people. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_5">25.4.5</a> |
| <span id="gl-ambassador">Ambassador</span> | A helper process that handles outbound connectivity concerns, such as retries and routing, on behalf of an application. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_6_2">15.6.2</a> |
| <span id="gl-anti-corruption-layer">Anti-corruption layer</span> | A translation layer that protects a model from the concepts of a foreign or legacy model. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_6_1">9.6.1</a> |
| <span id="gl-anti-pattern">Anti-pattern</span> | A commonly used structure that looks like a solution but produces more problems than it solves in its context. | <a href="../chapters/ch07-design-patterns.md#sec_7_1_3">7.1.3</a> |
| <span id="gl-api">API</span> | Application programming interface: the contract through which a component offers operations to other software. | <a href="../chapters/ch12-api-design.md#sec-api-styles">12.1</a> |
| <span id="gl-api-composition">API composition</span> | Assembling one response from several services in a composing component. | <a href="../chapters/ch13-front-end-architecture.md#sec_13_3_2">13.3.2</a> |
| <span id="gl-approval-testing">Approval testing</span> | Testing output by comparing it with a previously reviewed and approved version, also called snapshot testing. | <a href="../chapters/ch16-testable-architecture.md#sec_16_8_4">16.8.4</a> |
| <span id="gl-arc42">arc42</span> | A lightweight, open template for documenting software architecture in twelve sections. | <a href="../chapters/ch22-architecture-as-code.md#sec_22_5_1">22.5.1</a> |
| <span id="gl-architecturally-significant-decision">Architecturally significant decision</span> | A decision about structure that is expensive to reverse or that strongly affects a priority characteristic. | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_2_1">1.2.1</a> |
| <span id="gl-architectural-runway">Architectural runway</span> | The existing structure and infrastructure needed to implement near-term features without excessive redesign. | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_5_2">1.5.2</a> |
| <span id="gl-architecture-characteristic">Architecture characteristic</span> | A quality the system must exhibit, such as performance or modifiability, defined with a measure. | <a href="../chapters/ch01-software-architecture-foundations.md#sec-architecture-characteristics">1.3</a> |
| <span id="gl-architecture-evaluation">Architecture evaluation</span> | A structured check of whether a design is likely to meet its priority characteristics, by walking scenarios through its structure. | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_5_4">1.5.4</a> |
| <span id="gl-architecture-kata">Architecture kata</span> | A short practice exercise in which a small group designs a system for a brief and presents its trade-offs for critique. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_5_5">24.5.5</a> |
| <span id="gl-architecture-quantum">Architecture quantum</span> | An independently deployable unit with high functional cohesion and its own characteristics. | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_3_3">1.3.3</a>, <a href="../chapters/ch04-architectural-styles.md#sec_4_7_2">4.7.2</a> |
| <span id="gl-architecture-test">Architecture test</span> | An automated test that checks structural rules of the code, such as allowed dependencies. | <a href="../chapters/ch16-testable-architecture.md#sec_16_8_6">16.8.6</a>, <a href="../chapters/ch17-code-quality.md#sec_17_4_2">17.4.2</a> |
| <span id="gl-asvs">ASVS</span> | Application Security Verification Standard: OWASP’s catalogue of verifiable application security requirements, organized by level. | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_1">18.7.1</a> |
| <span id="gl-at-least-once-delivery">At-least-once delivery</span> | A delivery guarantee under which a message may be delivered more than once but is not lost. | <a href="../chapters/ch14-messaging-events.md#sec_14_6_1">14.6.1</a> |
| **B** |  |  |
| <span id="gl-backpressure">Backpressure</span> | A mechanism by which a consumer signals a producer to slow down when it cannot keep up. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_2">15.5.2</a> |
| <span id="gl-bdd">BDD</span> | Behaviour-driven development: specifying behaviour with concrete examples in a shared language and automating them as tests. | <a href="../chapters/ch16-testable-architecture.md#sec-executable-specifications">16.6</a> |
| <span id="gl-benchmark">Benchmark</span> | A repeatable measurement of the performance of a small piece of code under controlled conditions. | <a href="../chapters/ch19-performance-concurrency.md#sec_19_5_2">19.5.2</a> |
| <span id="gl-bff">BFF</span> | A server-side component dedicated to one client type that composes and adapts backend APIs for it. | <a href="../chapters/ch13-front-end-architecture.md#sec_13_3_1">13.3.1</a> |
| <span id="gl-bounded-context">Bounded context</span> | An explicit boundary within which a domain model and its language are consistent. | <a href="../chapters/ch08-strategic-ddd.md#sec_8_3_1">8.3.1</a> |
| <span id="gl-branch-by-abstraction">Branch by abstraction</span> | Replacing a component on the main branch by introducing an abstraction, building the new implementation behind it and switching over. | <a href="../chapters/ch11-decomposition.md#sec_11_5_2">11.5.2</a> |
| <span id="gl-bulkhead">Bulkhead</span> | Isolation of resources so that a failure or overload in one part cannot exhaust the resources of another. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_1">15.5.1</a> |
| <span id="gl-burn-rate">Burn rate</span> | The speed at which a component consumes its error budget relative to the rate that would exhaust it exactly at the end of the window. | <a href="../chapters/ch20-observability-operability.md#sec_20_3_3">20.3.3</a> |
| <span id="gl-bus-factor">Bus factor</span> | The number of people who would have to leave before a component could no longer be maintained safely. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_3_5">24.3.5</a> |
| <span id="gl-business-time">Business time</span> | The time at which something happened or takes effect in the domain, as distinct from the time the system recorded it. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_5_4">9.5.4</a> |
| **C** |  |  |
| <span id="gl-c4">C4</span> | A hierarchical set of diagrams — context, container, component and code — for describing software architecture. | <a href="../chapters/ch22-architecture-as-code.md#sec_22_2_1">22.2.1</a> |
| <span id="gl-cache-aside">Cache-aside</span> | A caching strategy in which the application reads from the cache and loads from the store on a miss. | <a href="../chapters/ch10-data-design.md#sec_10_6_1">10.6.1</a> |
| <span id="gl-cache-stampede">Cache stampede</span> | A burst of requests that miss the cache for the same key at once, typically when a popular entry expires, and overload the store. | <a href="../chapters/ch10-data-design.md#sec_10_6_3">10.6.3</a> |
| <span id="gl-canary-release">Canary release</span> | Releasing a change to a small share of traffic and widening it as health signals confirm it. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_3">21.5.3</a> |
| <span id="gl-capacity-model">Capacity model</span> | A quantitative description of how much work a component can do with given resources, derived from measured service times. | <a href="../chapters/ch19-performance-concurrency.md#sec_19_1_5">19.1.5</a> |
| <span id="gl-cardinality">Cardinality</span> | The number of distinct label combinations of a metric; each combination becomes a separate time series. | <a href="../chapters/ch20-observability-operability.md#sec_20_1_5">20.1.5</a> |
| <span id="gl-cd">CD</span> | A practice in which every change is kept releasable through an automated deployment pipeline. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_3">21.4.3</a> |
| <span id="gl-cdc">CDC</span> | Change data capture: reading committed changes from a database’s log to publish them elsewhere. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_3">15.3.3</a> |
| <span id="gl-change-coupling">Change coupling</span> | The tendency of files or modules to be changed together in the same commits, also called temporal coupling. | <a href="../chapters/ch17-code-quality.md#sec_17_5_3">17.5.3</a> |
| <span id="gl-characterization-test">Characterization test</span> | A test that records the current behaviour of existing code so that it can be changed safely. | <a href="../chapters/ch23-evolving-architecture.md#sec_23_3_2">23.3.2</a> |
| <span id="gl-choreography">Choreography</span> | Coordination of a multi-step process through events, without a central coordinator. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_3">15.2.3</a> |
| <span id="gl-circuit-breaker">Circuit breaker</span> | A mechanism that stops calls to a failing dependency for a period and fails fast instead. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_3">15.4.3</a> |
| <span id="gl-clean-architecture">Clean architecture</span> | A domain-centric structure of concentric rings with entities and use cases at the centre and the dependency rule pointing inward. | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_3_1">5.3.1</a> |
| <span id="gl-code-review">Code review</span> | Examination of a change by people other than its author before it is merged. | <a href="../chapters/ch17-code-quality.md#sec-code-review">17.3</a> |
| <span id="gl-code-smell">Code smell</span> | A surface symptom in code that usually indicates a deeper design problem. | <a href="../chapters/ch17-code-quality.md#sec_17_2_2">17.2.2</a> |
| <span id="gl-cognitive-complexity">Cognitive complexity</span> | A measure of how hard a function is for a person to follow, weighted for nesting and breaks in linear flow. | <a href="../chapters/ch17-code-quality.md#sec_17_5_1">17.5.1</a> |
| <span id="gl-cognitive-load">Cognitive load</span> | The amount of information a team must hold to deliver and operate its software. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_2_3">24.2.3</a> |
| <span id="gl-cohesion">Cohesion</span> | The degree to which the elements of a module belong together. | <a href="../chapters/ch02-design-principles.md#sec_2_2_1">2.2.1</a> |
| <span id="gl-command">Command</span> | A message that asks a specific receiver to perform an action. | <a href="../chapters/ch14-messaging-events.md#sec_14_1_1">14.1.1</a> |
| <span id="gl-compensating-action">Compensating action</span> | A business action that semantically undoes the effect of an earlier saga step. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_4">15.2.4</a> |
| <span id="gl-composition-over-inheritance">Composition over inheritance</span> | The guideline to obtain reuse and variation by combining collaborating objects rather than by extending classes. | <a href="../chapters/ch02-design-principles.md#sec_2_4_4">2.4.4</a> |
| <span id="gl-composition-root">Composition root</span> | The single place at start-up where the object graph of an application is assembled. | <a href="../chapters/ch02-design-principles.md#sec_2_6_2">2.6.2</a> |
| <span id="gl-connascence">Connascence</span> | A measure of coupling: two elements are connascent if a change in one requires a change in the other. | <a href="../chapters/ch02-design-principles.md#sec_2_2_3">2.2.3</a> |
| <span id="gl-consumer-driven-contract">Consumer-driven contract</span> | A contract written by a consumer of an interface, stating what it needs, and verified against the provider. | <a href="../chapters/ch16-testable-architecture.md#sec-contract-testing">16.5</a> |
| <span id="gl-context-engineering">Context engineering</span> | Designing the instructions, files, examples and tools an AI assistant receives for a task. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_4">25.4.4</a> |
| <span id="gl-context-map">Context map</span> | A description of the bounded contexts of a system and the relationships between them. | <a href="../chapters/ch08-strategic-ddd.md#sec-context-mapping">8.4</a> |
| <span id="gl-continuous-deployment">Continuous deployment</span> | Continuous delivery in which every change that passes the pipeline is deployed to production automatically. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_3">21.4.3</a> |
| <span id="gl-conway-s-law">Conway’s law</span> | The observation that systems tend to mirror the communication structures of the organizations that design them. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_1_1">24.1.1</a> |
| <span id="gl-core-domain">Core domain</span> | The subdomain that differentiates the business and deserves the most design investment. | <a href="../chapters/ch08-strategic-ddd.md#sec_8_1_2">8.1.2</a> |
| <span id="gl-core-web-vitals">Core Web Vitals</span> | Field metrics of user-perceived web performance, such as largest contentful paint and interaction responsiveness. | <a href="../chapters/ch13-front-end-architecture.md#sec_13_7_1">13.7.1</a> |
| <span id="gl-coupling">Coupling</span> | The degree to which a change in one element forces changes in another. | <a href="../chapters/ch02-design-principles.md#sec_2_2_2">2.2.2</a> |
| <span id="gl-cqrs">CQRS</span> | Command query responsibility segregation: separating the model that changes state from the models used to read it. | <a href="../chapters/ch10-data-design.md#sec_10_4_1">10.4.1</a> |
| <span id="gl-crap-score">CRAP score</span> | Change Risk Anti-Patterns: a method-level score combining cyclomatic complexity and test coverage. | <a href="../chapters/ch17-code-quality.md#sec_17_5_1">17.5.1</a> |
| <span id="gl-cvss">CVSS</span> | Common Vulnerability Scoring System: an open standard for rating the severity of a software vulnerability on a scale from 0 to 10. | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_5">18.7.5</a> |
| <span id="gl-cyclomatic-complexity">Cyclomatic complexity</span> | The number of independent paths through a function, one plus its decision points. | <a href="../chapters/ch17-code-quality.md#sec_17_5_1">17.5.1</a> |
| **D** |  |  |
| <span id="gl-data-mapper">Data mapper</span> | A data source pattern that moves data between objects and a database while keeping them independent. | <a href="../chapters/ch07-design-patterns.md#sec_7_4_2">7.4.2</a> |
| <span id="gl-data-transfer-object-dto">Data transfer object (DTO)</span> | An object that carries data across a process boundary, with no behaviour. | <a href="../chapters/ch07-design-patterns.md#sec_7_5_1">7.5.1</a> |
| <span id="gl-dead-letter-channel">Dead-letter channel</span> | A channel to which messages that cannot be processed are moved for later inspection and replay. | <a href="../chapters/ch14-messaging-events.md#sec_14_6_4">14.6.4</a> |
| <span id="gl-deadline">Deadline</span> | The absolute time by which a request must complete, propagated across calls. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_1">15.4.1</a> |
| <span id="gl-decorator">Decorator</span> | A pattern that adds responsibilities to an object by wrapping it with the same interface. | <a href="../chapters/ch07-design-patterns.md#sec_7_2_2">7.2.2</a> |
| <span id="gl-deep-module">Deep module</span> | A module that hides much functionality behind a simple interface. | <a href="../chapters/ch02-design-principles.md#sec_2_1_3">2.1.3</a> |
| <span id="gl-dependency-injection">Dependency injection</span> | Supplying a component’s dependencies from outside rather than having it create them. | <a href="../chapters/ch02-design-principles.md#sec_2_6_2">2.6.2</a> |
| <span id="gl-dependency-inversion-principle">Dependency inversion principle</span> | High-level policy and low-level detail both depend on abstractions owned by the policy. | <a href="../chapters/ch02-design-principles.md#sec_2_4_3">2.4.3</a> |
| <span id="gl-dependency-rule">Dependency rule</span> | The rule that source-code dependencies point only toward higher-level policy, never outward to details. | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_1_1">5.1.1</a> |
| <span id="gl-deprecation">Deprecation</span> | Announcing that an interface or feature will be removed, with a migration path and a date. | <a href="../chapters/ch23-evolving-architecture.md#sec_23_5_2">23.5.2</a> |
| <span id="gl-design-system">Design system</span> | A shared set of interface components, patterns and guidelines that gives clients a consistent look and behaviour. | <a href="../chapters/ch13-front-end-architecture.md#sec_13_4_2">13.4.2</a> |
| <span id="gl-distributed-monolith">Distributed monolith</span> | A set of services that must be changed and deployed together, combining the costs of distribution and of a monolith. | <a href="../chapters/ch11-decomposition.md#sec_11_6_1">11.6.1</a> |
| <span id="gl-distributed-tracing">Distributed tracing</span> | Recording the path and timing of a request across components as a tree of spans linked by a propagated context. | <a href="../chapters/ch20-observability-operability.md#sec_20_1_3">20.1.3</a> |
| <span id="gl-domain-event">Domain event</span> | A record of a business fact that happened in the domain, named in the past tense. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_5_1">9.5.1</a> |
| <span id="gl-domain-model">Domain model</span> | A domain logic pattern that expresses business rules in objects of the domain with behaviour and data. | <a href="../chapters/ch07-design-patterns.md#sec_7_3_2">7.3.2</a> |
| <span id="gl-domain-service">Domain service</span> | A stateless operation of domain logic that does not belong to a single entity or value object. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_4_1">9.4.1</a> |
| <span id="gl-dora-metrics">DORA metrics</span> | Delivery performance measures in DORA’s current model: change lead time, deployment frequency and failed deployment recovery time (throughput); change fail rate and deployment rework rate (instability). | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_4_1">24.4.1</a> |
| <span id="gl-dry">DRY</span> | Don’t repeat yourself: each piece of knowledge should have one authoritative representation. | <a href="../chapters/ch02-design-principles.md#sec_2_1_4">2.1.4</a> |
| <span id="gl-dual-write">Dual write</span> | Writing to two systems, such as a database and a broker, without a shared transaction; a source of inconsistency. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_1">15.3.1</a> |
| <span id="gl-durable-execution">Durable execution</span> | Running workflow code so that its progress is recorded step by step and it resumes from the last completed step after a failure or a long wait. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_6">15.2.6</a> |
| <span id="gl-dynamic-testing-dast">Dynamic testing (DAST)</span> | Testing a running application by sending it crafted requests, ideally authenticated, to find exploitable weaknesses. | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_3">18.7.3</a> |
| **E** |  |  |
| <span id="gl-efferent-coupling">Efferent coupling</span> | The number of modules that a given module depends on. | <a href="../chapters/ch17-code-quality.md#sec_17_5_2">17.5.2</a> |
| <span id="gl-encapsulation">Encapsulation</span> | Bundling data with the operations on it and restricting direct access to the data. | <a href="../chapters/ch02-design-principles.md#sec_2_3_2">2.3.2</a> |
| <span id="gl-end-to-end-test">End-to-end test</span> | A test that exercises a complete user journey through all deployed components. | <a href="../chapters/ch16-testable-architecture.md#sec_16_4_3">16.4.3</a> |
| <span id="gl-entity">Entity</span> | A domain object defined by its identity, which persists through changes to its attributes. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_2_1">9.2.1</a> |
| <span id="gl-environment-parity">Environment parity</span> | Keeping development, test and production environments as similar as practical. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_2">21.2.2</a> |
| <span id="gl-ephemeral-environment">Ephemeral environment</span> | A short-lived, complete environment created on demand, for example per pull request, and destroyed after use. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_6">21.2.6</a> |
| <span id="gl-error-budget">Error budget</span> | The amount of unreliability that a service-level objective allows over its window, used to balance change against stability. | <a href="../chapters/ch20-observability-operability.md#sec_20_3_2">20.3.2</a> |
| <span id="gl-essential-complexity">Essential complexity</span> | Complexity inherent in the problem being solved. | <a href="../chapters/ch02-design-principles.md#sec_2_1_1">2.1.1</a> |
| <span id="gl-evaluation-set">Evaluation set</span> | Representative inputs with known expectations used to measure the output quality of a model-backed component repeatably. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_2_1">25.2.1</a> |
| <span id="gl-event">Event</span> | A message announcing that something has happened, published without knowledge of who will react. | <a href="../chapters/ch14-messaging-events.md#sec_14_1_1">14.1.1</a> |
| <span id="gl-event-carried-state-transfer">Event-carried state transfer</span> | An event form that carries the state subscribers need, so they do not call back. | <a href="../chapters/ch14-messaging-events.md#sec_14_3_2">14.3.2</a> |
| <span id="gl-event-notification">Event notification</span> | An event form that signals a change and carries little data, so subscribers fetch details if needed. | <a href="../chapters/ch14-messaging-events.md#sec_14_3_1">14.3.1</a> |
| <span id="gl-event-sourcing">Event sourcing</span> | Storing the state of an entity as the sequence of events that changed it and rebuilding state by replay. | <a href="../chapters/ch10-data-design.md#sec-event-sourcing">10.5</a> |
| <span id="gl-event-storming">Event Storming</span> | A collaborative workshop that models a domain by placing domain events on a timeline. | <a href="../chapters/ch08-strategic-ddd.md#sec_8_5_1">8.5.1</a> |
| <span id="gl-eventual-consistency">Eventual consistency</span> | A guarantee that replicas or derived data converge to the same state if no new updates occur. | <a href="../chapters/ch10-data-design.md#sec_10_3_3">10.3.3</a> |
| <span id="gl-evolutionary-architecture">Evolutionary architecture</span> | An architecture that supports guided, incremental change across several dimensions. | <a href="../chapters/ch23-evolving-architecture.md#sec-evolutionary-architecture">23.1</a> |
| <span id="gl-expand-migrate-contract">Expand-migrate-contract</span> | Changing a schema or contract in compatible steps: add the new form, migrate users, then remove the old form. | <a href="../chapters/ch10-data-design.md#sec_10_7_1">10.7.1</a> |
| <span id="gl-exploratory-testing">Exploratory testing</span> | Simultaneous learning, test design and execution by a person investigating the behaviour of a system. | <a href="../chapters/ch16-testable-architecture.md#sec_16_8_5">16.8.5</a> |
| <span id="gl-extreme-programming-xp">Extreme Programming (XP)</span> | An agile method that combines short iterations with engineering practices such as pair programming, test-driven development and continuous integration. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_4_5">24.4.5</a> |
| **F** |  |  |
| <span id="gl-facade">Facade</span> | A pattern that provides a simple interface to a subsystem. | <a href="../chapters/ch07-design-patterns.md#sec_7_2_1">7.2.1</a> |
| <span id="gl-factory">Factory</span> | A domain object or method responsible for creating valid aggregates or complex objects. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_4_2">9.4.2</a> |
| <span id="gl-fake">Fake</span> | A test double with a working but simplified implementation, such as an in-memory repository. | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_4">16.2.4</a> |
| <span id="gl-fallacies-of-distributed-computing">Fallacies of distributed computing</span> | False assumptions about networks, such as zero latency and reliability, that lead to fragile distributed designs. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_1_1">15.1.1</a> |
| <span id="gl-fault-injection">Fault injection</span> | Deliberately introducing failures, such as latency or errors in a dependency, to verify that a component handles them. | <a href="../chapters/ch16-testable-architecture.md#sec_16_8_2">16.8.2</a> |
| <span id="gl-feature-flag">Feature flag</span> | A runtime switch that enables or disables a code path without a deployment. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_1">21.5.1</a> |
| <span id="gl-fencing-token">Fencing token</span> | A monotonically increasing number that lets a resource reject requests from a former leader. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_6_3">15.6.3</a> |
| <span id="gl-fitness-function">Fitness function</span> | An objective, automated check of how well the architecture meets a characteristic. | <a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">3.7</a>, <a href="../chapters/ch23-evolving-architecture.md#sec_23_1_2">23.1.2</a> |
| <span id="gl-functional-core-imperative-shell">Functional core, imperative shell</span> | A structure that keeps decisions in pure functions and confines side effects to a thin outer shell. | <a href="../chapters/ch05-domain-centric-architectures.md#sec-functional-core-imperative-shell">5.5</a> |
| **G** |  |  |
| <span id="gl-gateway">Gateway</span> | An object that encapsulates access to an external system or resource. | <a href="../chapters/ch07-design-patterns.md#sec_7_4_1">7.4.1</a>, <a href="../chapters/ch07-design-patterns.md#sec_7_5_2">7.5.2</a> |
| <span id="gl-generic-subdomain">Generic subdomain</span> | A subdomain that every business needs in a similar way, usually bought or reused rather than built. | <a href="../chapters/ch08-strategic-ddd.md#sec_8_1_2">8.1.2</a> |
| <span id="gl-gitflow">GitFlow</span> | A branching strategy with long-lived develop and main branches and separate feature, release and hotfix branches, suited to versioned releases. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_6">21.4.6</a> |
| <span id="gl-github-flow">GitHub Flow</span> | A branching strategy with a single always-deployable main branch, short-lived branches and review in pull requests. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_6">21.4.6</a> |
| <span id="gl-graceful-degradation">Graceful degradation</span> | Continuing to provide the core function with reduced capability when a part fails. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_4">15.4.4</a> |
| **H** |  |  |
| <span id="gl-hexagonal-architecture">Hexagonal architecture</span> | A domain-centric structure that isolates the application behind ports, implemented by adapters for each technology. | <a href="../chapters/ch05-domain-centric-architectures.md#sec-hexagonal-architecture">5.2</a> |
| <span id="gl-hotspot">Hotspot</span> | Code that is both complex and changed often, identified from version-control history. | <a href="../chapters/ch17-code-quality.md#sec_17_5_3">17.5.3</a> |
| **I** |  |  |
| <span id="gl-idempotency-key">Idempotency key</span> | A client-supplied identifier that lets a server recognize and safely ignore a repeated request. | <a href="../chapters/ch12-api-design.md#sec_12_3_3">12.3.3</a> |
| <span id="gl-idempotent-consumer">Idempotent consumer</span> | A message consumer that produces the same effect however many times a message is delivered. | <a href="../chapters/ch14-messaging-events.md#sec_14_6_3">14.6.3</a> |
| <span id="gl-identity-map">Identity map</span> | A pattern that ensures each object is loaded only once per transaction. | <a href="../chapters/ch07-design-patterns.md#sec_7_4_3">7.4.3</a> |
| <span id="gl-immutable-artifact">Immutable artifact</span> | A build output that is never modified after creation and is promoted unchanged through environments. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_3_1">21.3.1</a> |
| <span id="gl-inbox">Inbox</span> | A table recording processed message identifiers so that duplicate deliveries are ignored. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_4">15.3.4</a> |
| <span id="gl-information-hiding">Information hiding</span> | Designing modules so that each hides a design decision likely to change. | <a href="../chapters/ch02-design-principles.md#sec_2_3_1">2.3.1</a> |
| <span id="gl-instability">Instability</span> | The ratio of efferent coupling to total coupling of a module, from 0 for stable to 1 for unstable. | <a href="../chapters/ch17-code-quality.md#sec_17_5_2">17.5.2</a> |
| <span id="gl-integration-event">Integration event</span> | An event published across context or service boundaries as part of a stable contract. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_5_3">9.5.3</a>, <a href="../chapters/ch14-messaging-events.md#sec_14_3_4">14.3.4</a> |
| <span id="gl-integration-test">Integration test</span> | A test that checks an adapter against the real technology it connects to. | <a href="../chapters/ch16-testable-architecture.md#sec_16_4_1">16.4.1</a> |
| <span id="gl-interface-segregation-principle">Interface segregation principle</span> | Clients should not depend on operations they do not use. | <a href="../chapters/ch02-design-principles.md#sec_2_4_2">2.4.2</a> |
| <span id="gl-invariant">Invariant</span> | A business rule that must always hold for a consistency boundary. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_3_1">9.3.1</a> |
| <span id="gl-inverse-conway-maneuver">Inverse Conway maneuver</span> | Shaping team structure deliberately so that the desired architecture emerges. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_1_2">24.1.2</a> |
| **K** |  |  |
| <span id="gl-kanban">Kanban</span> | A work method that visualizes flow and limits work in progress, without fixed iterations. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_4_5">24.4.5</a> |
| <span id="gl-kill-switch">Kill switch</span> | A flag that disables a feature or dependency at run time without a deployment. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_5">21.5.5</a> |
| **L** |  |  |
| <span id="gl-lack-of-cohesion-in-methods-lcom">Lack of cohesion in methods (LCOM)</span> | A class-level metric of how far the methods of a class use different data. | <a href="../chapters/ch17-code-quality.md#sec_17_5_2">17.5.2</a> |
| <span id="gl-law-of-demeter">Law of Demeter</span> | A guideline that an object should talk only to its immediate collaborators. | <a href="../chapters/ch02-design-principles.md#sec_2_3_4">2.3.4</a> |
| <span id="gl-layered-architecture">Layered architecture</span> | A style that organizes code into horizontal layers, each depending only on the layer below. | <a href="../chapters/ch04-architectural-styles.md#sec-layered">4.2</a> |
| <span id="gl-lazy-load">Lazy load</span> | Deferring the loading of related data until it is accessed. | <a href="../chapters/ch07-design-patterns.md#sec_7_4_3">7.4.3</a> |
| <span id="gl-leader-election">Leader election</span> | A mechanism that chooses one instance among several to perform a task. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_6_3">15.6.3</a> |
| <span id="gl-legacy-code">Legacy code</span> | Code that the team must change but cannot change safely, often because it lacks tests. | <a href="../chapters/ch23-evolving-architecture.md#sec-legacy-code">23.3</a> |
| <span id="gl-liskov-substitution-principle">Liskov substitution principle</span> | Subtypes must be usable wherever their base type is expected without altering correctness. | <a href="../chapters/ch02-design-principles.md#sec_2_4_2">2.4.2</a> |
| <span id="gl-little-s-law">Little’s law</span> | The relation that the average number of requests in a system equals the arrival rate times the average time each spends in it. | <a href="../chapters/ch19-performance-concurrency.md#sec_19_1_5">19.1.5</a> |
| <span id="gl-living-documentation">Living documentation</span> | Documentation that evolves with the code, generated or checked automatically where possible. | <a href="../chapters/ch22-architecture-as-code.md#sec_22_1_3">22.1.3</a> |
| <span id="gl-load-shedding">Load shedding</span> | Rejecting low-priority work under overload to protect high-priority work. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_3">15.5.3</a> |
| <span id="gl-load-test">Load test</span> | A performance test that applies the expected production load to check response times and resource use against objectives. | <a href="../chapters/ch16-testable-architecture.md#sec_16_7_1">16.7.1</a> |
| <span id="gl-local-first-software">Local-first software</span> | Software in which the copy on the device is primary and the server helps with synchronization, backup and sharing. | <a href="../chapters/ch13-front-end-architecture.md#sec_13_6_2">13.6.2</a> |
| <span id="gl-long-running-operation">Long-running operation</span> | A request whose work outlasts one connection; the API returns a reference to the work and the outcome is retrieved later. | <a href="../chapters/ch12-api-design.md#sec_12_3_5">12.3.5</a> |
| **M** |  |  |
| <span id="gl-mediator">Mediator</span> | A pattern that centralizes interaction among objects; also an event-driven topology with a central coordinator. | <a href="../chapters/ch07-design-patterns.md#sec_7_2_3">7.2.3</a>, <a href="../chapters/ch04-architectural-styles.md#sec_4_5_1">4.5.1</a> |
| <span id="gl-micro-frontend">Micro-frontend</span> | A user interface composed of parts that are built and deployed independently by different teams. | <a href="../chapters/ch13-front-end-architecture.md#sec-micro-frontends">13.5</a> |
| <span id="gl-microkernel">Microkernel</span> | A style with a minimal core extended by plug-ins. | <a href="../chapters/ch04-architectural-styles.md#sec_4_3_2">4.3.2</a> |
| <span id="gl-microservices">Microservices</span> | A style of small, independently deployable services, each owning its data. | <a href="../chapters/ch04-architectural-styles.md#sec_4_6_1">4.6.1</a> |
| <span id="gl-mock">Mock</span> | A test double that verifies the interactions made with it. | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_4">16.2.4</a> |
| <span id="gl-model-backed-component">Model-backed component</span> | A component whose behaviour depends on a learned model, usually reached through a remote inference service. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec-model-backed-components">25.1</a> |
| <span id="gl-modular-monolith">Modular monolith</span> | A single deployment unit internally divided into enforced, domain-aligned modules. | <a href="../chapters/ch04-architectural-styles.md#sec_4_4_1">4.4.1</a> |
| <span id="gl-module">Module</span> | A unit of code with an interface that hides its implementation. | <a href="../chapters/ch06-modularity.md#sec_6_1_1">6.1.1</a> |
| <span id="gl-monorepo">Monorepo</span> | A single repository holding the code of many components or teams. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_3_3">24.3.3</a> |
| <span id="gl-multi-tenancy">Multi-tenancy</span> | Serving several customers (tenants) from one product, with their data and load separated by a chosen model: pool, bridge or silo. | <a href="../chapters/ch10-data-design.md#sec_10_1_5">10.1.5</a> |
| <span id="gl-mutation-testing">Mutation testing</span> | Measuring test-suite strength by injecting small faults into the code and checking that some test fails. | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_5">16.2.5</a> |
| **N** |  |  |
| <span id="gl-n-1-query-problem">N+1 query problem</span> | Issuing one query for a list and then one more for each item. | <a href="../chapters/ch10-data-design.md#sec_10_2_2">10.2.2</a> |
| **O** |  |  |
| <span id="gl-observability">Observability</span> | The ability to understand a system’s internal state from its external outputs. | <a href="../chapters/ch20-observability-operability.md#sec-instrumentation">20.1</a> |
| <span id="gl-observability-driven-development">Observability-driven development</span> | Deciding, as part of building a change, which signals will show that it works in production and checking them after release. | <a href="../chapters/ch20-observability-operability.md#sec_20_5_1">20.5.1</a> |
| <span id="gl-onion-architecture">Onion architecture</span> | A domain-centric structure with the domain model at the centre and infrastructure in the outer ring. | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_3_1">5.3.1</a> |
| <span id="gl-open-closed-principle">Open–closed principle</span> | Software entities should be open for extension but closed for modification. | <a href="../chapters/ch02-design-principles.md#sec_2_4_1">2.4.1</a> |
| <span id="gl-opentelemetry">OpenTelemetry</span> | A vendor-neutral standard and toolkit for producing traces, metrics and logs. | <a href="../chapters/ch20-observability-operability.md#sec_20_1_4">20.1.4</a> |
| <span id="gl-optimistic-concurrency">Optimistic concurrency</span> | Detecting conflicting updates at write time with a version check rather than locking. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_3_4">9.3.4</a> |
| <span id="gl-orchestration">Orchestration</span> | Coordination of a multi-step process by a central coordinator that tells participants what to do. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_2">15.2.2</a> |
| <span id="gl-orm">ORM</span> | Object-relational mapping: translating between objects and relational tables. | <a href="../chapters/ch10-data-design.md#sec_10_2_1">10.2.1</a> |
| <span id="gl-owasp">OWASP</span> | Open Worldwide Application Security Project: a community that publishes application security standards and guides. | <a href="../chapters/ch18-secure-software-design.md#sec-verification-standards">18.7</a> |
| **P** |  |  |
| <span id="gl-parallel-run">Parallel run</span> | Running old and new implementations side by side and comparing their results. | <a href="../chapters/ch11-decomposition.md#sec_11_5_2">11.5.2</a> |
| <span id="gl-partition">Partition</span> | A subset of a log or data set; ordering is guaranteed within a partition, not across partitions. | <a href="../chapters/ch14-messaging-events.md#sec_14_4_1">14.4.1</a> |
| <span id="gl-pattern">Pattern</span> | A named, reusable solution to a recurring problem in a context. | <a href="../chapters/ch07-design-patterns.md#sec_7_1_1">7.1.1</a> |
| <span id="gl-pattern-language">Pattern language</span> | A set of related patterns in which each pattern sets the context for others. | <a href="../chapters/ch07-design-patterns.md#sec_7_1_2">7.1.2</a> |
| <span id="gl-performance-budget">Performance budget</span> | A limit on a measure, such as script size or latency, checked in the build. | <a href="../chapters/ch13-front-end-architecture.md#sec_13_7_1">13.7.1</a>, <a href="../chapters/ch19-performance-concurrency.md#sec_19_1_4">19.1.4</a> |
| <span id="gl-pipes-and-filters">Pipes and filters</span> | A style that processes data through a chain of independent processing steps. | <a href="../chapters/ch04-architectural-styles.md#sec_4_3_1">4.3.1</a> |
| <span id="gl-pivot-step">Pivot step</span> | The saga step after which the transaction can only move forward. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_4">15.2.4</a> |
| <span id="gl-plan-then-execute">Plan-then-execute</span> | A way of working in which an agent proposes a plan that a person approves before any code is changed. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_3">25.4.3</a> |
| <span id="gl-port">Port</span> | An interface owned by the application through which it is driven or drives external technology. | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_2_1">5.2.1</a> |
| <span id="gl-problem-details">Problem details</span> | A standard, machine-readable format for HTTP API errors (RFC 9457). | <a href="../chapters/ch12-api-design.md#sec_12_3_1">12.3.1</a> |
| <span id="gl-profiling">Profiling</span> | Measuring where a running program spends time or allocates memory, by sampling or instrumentation. | <a href="../chapters/ch19-performance-concurrency.md#sec_19_5_1">19.5.1</a> |
| <span id="gl-progressive-delivery">Progressive delivery</span> | Releasing a change gradually to growing audiences, with automated checks and rollback. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_3">21.5.3</a> |
| <span id="gl-projection">Projection</span> | A process that builds a read model from a stream of events. | <a href="../chapters/ch10-data-design.md#sec_10_5_2">10.5.2</a> |
| <span id="gl-promotion">Promotion</span> | Moving the same immutable build artifact from one environment to the next as its evidence accumulates. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_6">21.2.6</a> |
| <span id="gl-prompt-contract">Prompt contract</span> | The versioned definition of what a component sends to a model and of the structured output it accepts back. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_1_2">25.1.2</a> |
| <span id="gl-prompt-injection">Prompt injection</span> | An attack in which text that reaches a model contains instructions that override the component’s intended behaviour. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_2_3">25.2.3</a> |
| <span id="gl-property-based-testing">Property-based testing</span> | Testing that a stated property holds for many generated inputs, shrinking failures to minimal counterexamples. | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_5">16.2.5</a> |
| <span id="gl-proxy">Proxy</span> | A pattern that provides a placeholder controlling access to another object. | <a href="../chapters/ch07-design-patterns.md#sec_7_2_1">7.2.1</a> |
| **Q** |  |  |
| <span id="gl-quality-gate">Quality gate</span> | An automated pass-or-fail check that a change must meet before it can proceed. | <a href="../chapters/ch17-code-quality.md#sec_17_4_4">17.4.4</a> |
| <span id="gl-quality-ratchet">Quality ratchet</span> | A gate that records the current level of a quality measure and fails the build if a change makes it worse. | <a href="../chapters/ch17-code-quality.md#sec_17_4_5">17.4.5</a> |
| <span id="gl-quality-scenario">Quality scenario</span> | A structured statement of a quality requirement: source, stimulus, environment, artifact, response and measure. | <a href="../chapters/ch03-quality-attribute-tactics.md#sec_3_1_1">3.1.1</a> |
| **R** |  |  |
| <span id="gl-rag">RAG</span> | Supplying a model with information retrieved at request time so that its answers are grounded in the system’s own data. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_1_3">25.1.3</a> |
| <span id="gl-rate-limiting">Rate limiting</span> | Restricting the number of requests a caller may make in a period. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_5_3">15.5.3</a> |
| <span id="gl-readiness-check">Readiness check</span> | A signal that an instance is ready to receive traffic. | <a href="../chapters/ch20-observability-operability.md#sec_20_2_1">20.2.1</a> |
| <span id="gl-read-model">Read model</span> | A data structure optimized for a specific query, derived from the system of record. | <a href="../chapters/ch10-data-design.md#sec_10_4_2">10.4.2</a> |
| <span id="gl-refactoring">Refactoring</span> | Changing the structure of code without changing its observable behaviour. | <a href="../chapters/ch17-code-quality.md#sec_17_2_1">17.2.1</a> |
| <span id="gl-replay">Replay</span> | Re-delivery of past events from a retained log, used to rebuild state or feed a new consumer. | <a href="../chapters/ch14-messaging-events.md#sec_14_4_4">14.4.4</a> |
| <span id="gl-repository">Repository</span> | A collection-like interface for loading and saving whole aggregates. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_4_3">9.4.3</a> |
| <span id="gl-retry-budget">Retry budget</span> | A limit on the share of requests that may be retried, to avoid amplifying an outage. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_2">15.4.2</a> |
| <span id="gl-rule-of-three">Rule of three</span> | The heuristic to tolerate a second copy of similar code and abstract on the third, when the variation is known. | <a href="../chapters/ch02-design-principles.md#sec_2_1_4">2.1.4</a> |
| <span id="gl-runbook">Runbook</span> | A documented procedure for diagnosing and responding to a specific alert or operational situation. | <a href="../chapters/ch20-observability-operability.md#sec_20_2_3">20.2.3</a> |
| **S** |  |  |
| <span id="gl-saga">Saga</span> | A sequence of local transactions with compensating actions that implements a business transaction across boundaries. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-sagas">15.2</a> |
| <span id="gl-sbom">SBOM</span> | Software bill of materials: an inventory of the components and dependencies in a software artifact. | <a href="../chapters/ch18-secure-software-design.md#sec_18_6_3">18.6.3</a> |
| <span id="gl-schema-registry">Schema registry</span> | A service that stores message schemas and checks the compatibility of new versions. | <a href="../chapters/ch14-messaging-events.md#sec_14_5_3">14.5.3</a> |
| <span id="gl-scrum">Scrum</span> | A work method with fixed sprints, a product owner who orders the backlog, and planning, review and retrospective events. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_4_5">24.4.5</a> |
| <span id="gl-seam">Seam</span> | A place where behaviour can be changed without editing the code at that place. | <a href="../chapters/ch16-testable-architecture.md#sec_16_1_1">16.1.1</a> |
| <span id="gl-secure-by-design">Secure by design</span> | Building security into the design of the domain and code rather than adding it afterwards. | <a href="../chapters/ch18-secure-software-design.md#sec_18_2_1">18.2.1</a> |
| <span id="gl-secure-coding-standard">Secure coding standard</span> | A named, versioned set of rules for writing code that resists known classes of attack, such as the SEI CERT standards. | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_4">18.7.4</a> |
| <span id="gl-security-champion">Security champion</span> | A developer in a team who receives deeper security training and acts as first reviewer for security-relevant changes. | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_4">18.7.4</a> |
| <span id="gl-serverless">Serverless</span> | A deployment model in which functions run on demand without managed servers. | <a href="../chapters/ch04-architectural-styles.md#sec_4_6_2">4.6.2</a> |
| <span id="gl-service-based-architecture">Service-based architecture</span> | A style of a few coarse-grained, separately deployed services, often sharing a database. | <a href="../chapters/ch04-architectural-styles.md#sec_4_4_2">4.4.2</a> |
| <span id="gl-service-layer">Service layer</span> | A layer that defines an application’s operations and coordinates the domain for each. | <a href="../chapters/ch07-design-patterns.md#sec_7_3_3">7.3.3</a> |
| <span id="gl-service-level-indicator">Service-level indicator</span> | A measured quantity of the service as its users experience it, such as the share of successful requests. | <a href="../chapters/ch20-observability-operability.md#sec_20_3_1">20.3.1</a> |
| <span id="gl-service-level-objective">Service-level objective</span> | A target value or range for a service-level indicator over a time window. | <a href="../chapters/ch20-observability-operability.md#sec_20_3_2">20.3.2</a> |
| <span id="gl-shared-kernel">Shared kernel</span> | A small part of a model shared by two contexts under joint ownership. | <a href="../chapters/ch06-modularity.md#sec_6_2_3">6.2.3</a>, <a href="../chapters/ch08-strategic-ddd.md#sec_8_4_1">8.4.1</a> |
| <span id="gl-sidecar">Sidecar</span> | A helper process deployed alongside an application to provide cross-cutting capabilities. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_6_1">15.6.1</a> |
| <span id="gl-single-responsibility-principle">Single responsibility principle</span> | A module should have one reason to change, that is, serve one actor. | <a href="../chapters/ch02-design-principles.md#sec_2_4_1">2.4.1</a> |
| <span id="gl-smoke-test">Smoke test</span> | A small, fast set of checks run after a deployment to confirm that the main paths work. | <a href="../chapters/ch16-testable-architecture.md#sec_16_8_5">16.8.5</a> |
| <span id="gl-solid">SOLID</span> | Five class-level design principles: single responsibility, open–closed, Liskov substitution, interface segregation and dependency inversion. | <a href="../chapters/ch02-design-principles.md#sec-solid">2.4</a> |
| <span id="gl-space-based-architecture">Space-based architecture</span> | A style that removes the central database bottleneck with replicated in-memory data grids. | <a href="../chapters/ch04-architectural-styles.md#sec_4_5_2">4.5.2</a> |
| <span id="gl-spec-driven-development">Spec-driven development</span> | A method in which a reviewed specification, refined into a plan and small tasks, is the primary artifact from which coding agents implement code. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_1">25.4.1</a> |
| <span id="gl-specification-pattern">Specification (pattern)</span> | An object that encapsulates a named business condition and can be combined with others or translated into a query. | <a href="../chapters/ch07-design-patterns.md#sec_7_4_4">7.4.4</a> |
| <span id="gl-strangler-fig">Strangler Fig</span> | Replacing a system incrementally by routing functionality to a new implementation piece by piece. | <a href="../chapters/ch11-decomposition.md#sec_11_5_1">11.5.1</a> |
| <span id="gl-stream-processing">Stream processing</span> | Continuous computation over unbounded streams of events. | <a href="../chapters/ch14-messaging-events.md#sec_14_4_2">14.4.2</a> |
| <span id="gl-stub">Stub</span> | A test double that returns predefined answers. | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_4">16.2.4</a> |
| <span id="gl-subdomain">Subdomain</span> | A part of the business domain with its own concerns and rules. | <a href="../chapters/ch08-strategic-ddd.md#sec_8_1_1">8.1.1</a> |
| <span id="gl-supporting-subdomain">Supporting subdomain</span> | A subdomain needed by the business but not a differentiator. | <a href="../chapters/ch08-strategic-ddd.md#sec_8_1_2">8.1.2</a> |
| <span id="gl-synthetic-monitoring">Synthetic monitoring</span> | Running scripted transactions against a deployed system at intervals to detect failures before users do. | <a href="../chapters/ch16-testable-architecture.md#sec_16_8_5">16.8.5</a> |
| **T** |  |  |
| <span id="gl-tactic">Tactic</span> | A design decision that influences the response of a system to one quality attribute stimulus. | <a href="../chapters/ch03-quality-attribute-tactics.md#sec-scenarios-to-tactics">3.1</a>, <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_1_4">1.1.4</a> |
| <span id="gl-tdd">TDD</span> | Test-driven development: writing a failing test before the code that makes it pass, then refactoring. | <a href="../chapters/ch16-testable-architecture.md#sec_16_3_1">16.3.1</a> |
| <span id="gl-team-topologies">Team Topologies</span> | A model of four team types and three interaction modes for designing teams around flow. | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_2_1">24.2.1</a> |
| <span id="gl-technical-debt">Technical debt</span> | The future cost of change caused by design or code choices that were expedient at the time. | <a href="../chapters/ch23-evolving-architecture.md#sec_23_2_1">23.2.1</a> |
| <span id="gl-test-double">Test double</span> | Any object that stands in for a real collaborator in a test. | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_4">16.2.4</a> |
| <span id="gl-test-pyramid">Test pyramid</span> | A test portfolio with many fast unit tests, fewer integration tests and very few end-to-end tests. | <a href="../chapters/ch16-testable-architecture.md#sec_16_4_3">16.4.3</a> |
| <span id="gl-threat-model">Threat model</span> | A structured analysis of what can go wrong with a design from a security perspective and what is done about it. | <a href="../chapters/ch18-secure-software-design.md#sec-threat-modeling">18.1</a> |
| <span id="gl-timeout">Timeout</span> | The maximum time a caller waits for a response before treating the call as failed or unknown. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_1">15.4.1</a> |
| <span id="gl-trade-off">Trade-off</span> | Accepting less of one quality to gain more of another. | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_4_1">1.4.1</a> |
| <span id="gl-transactional-outbox">Transactional outbox</span> | See outbox. | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_2">15.3.2</a> |
| <span id="gl-transaction-script">Transaction script</span> | A domain logic pattern that organizes logic as one procedure per request. | <a href="../chapters/ch07-design-patterns.md#sec_7_3_1">7.3.1</a> |
| <span id="gl-trunk-based-development">Trunk-based development</span> | A branching practice in which developers integrate small changes into the main branch at least daily. | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_1">21.4.1</a> |
| **U** |  |  |
| <span id="gl-ubiquitous-language">Ubiquitous language</span> | The shared language of domain experts and developers used consistently in conversation, code and tests within a bounded context. | <a href="../chapters/ch08-strategic-ddd.md#sec-ubiquitous-language">8.2</a> |
| <span id="gl-unit-of-work">Unit of work</span> | A pattern that tracks changes during a business transaction and commits them together. | <a href="../chapters/ch07-design-patterns.md#sec_7_4_3">7.4.3</a> |
| <span id="gl-unit-test">Unit test</span> | A fast, isolated test of a unit of behaviour. | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_1">16.2.1</a> |
| <span id="gl-use-case">Use case</span> | An application operation that coordinates the domain to fulfil one user goal. | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_3_3">5.3.3</a> |
| **V** |  |  |
| <span id="gl-value-object">Value object</span> | An immutable domain object defined only by its attributes. | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_2_2">9.2.2</a> |
| <span id="gl-versioning">Versioning</span> | The policy for introducing breaking changes to a contract under a new identifier. | <a href="../chapters/ch12-api-design.md#sec_12_4_2">12.4.2</a>, <a href="../chapters/ch14-messaging-events.md#sec_14_5_2">14.5.2</a> |
| <span id="gl-vertical-slice-architecture">Vertical slice architecture</span> | Organizing code by feature, each slice containing everything needed for one request. | <a href="../chapters/ch05-domain-centric-architectures.md#sec-vertical-slice-architecture">5.4</a> |
| <span id="gl-vibe-coding">Vibe coding</span> | Iterating with an AI tool from conversational requests without a specification, suited to prototypes and throwaway code. | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_3">25.4.3</a> |
| <span id="gl-vulnerability-disclosure">Vulnerability disclosure</span> | Informing affected customers or the public of a confirmed vulnerability, its severity, affected versions and fix. | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_5">18.7.5</a> |
| **W** |  |  |
| <span id="gl-walking-skeleton">Walking skeleton</span> | A minimal end-to-end implementation that exercises the main architectural elements. | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_5_3">1.5.3</a> |
| <span id="gl-wcag">WCAG</span> | Web Content Accessibility Guidelines: the W3C standard for accessible web content. | <a href="../chapters/ch13-front-end-architecture.md#sec_13_7_2">13.7.2</a> |
| **Y** |  |  |
| <span id="gl-yagni">YAGNI</span> | You aren’t gonna need it: capability should not be built before it is needed. | <a href="../chapters/ch02-design-principles.md#sec_2_1_4">2.1.4</a> |



<!-- /library -->

---

← [Appendix H — Software Architecture Artifact Catalog](appendix-h-artifact-catalog.md) · [Contents](../../README.md) · [Appendix J — Answers to the Review Questions](appendix-j-answers-to-the-review-questions.md) →
