← [Appendix G — Standards, Guidelines and Good Practices](appendix-g-standards-guidelines.md) · [Contents](../../README.md) · [Appendix I — Glossary of Terms and Acronyms](appendix-i-glossary.md) →

<a id="sec_app_h"></a>

# Appendix H — Software Architecture Artifact Catalog

Software architecture work leaves artifacts: documents, models, specifications, rules and records that carry decisions from the people who make them to the code, the tests and the people who change the system later. The chapters introduce each artifact where it is used. This appendix brings them together. It lists every artifact the handbook recommends, shows how they link to each other, and says how much of each a system needs. It also maps them to the solution-level artifacts of the *Solutions Architecture Handbook*.

**What counts as an artifact here.** An artifact is anything kept in the repository or the delivery system that records an architectural decision or makes one checkable. Many of them are executable: a dependency rule, a contract test, a fitness function or a pipeline definition records a decision as firmly as a document, and it cannot drift from the code. Prefer the executable form wherever one exists, and write prose only for what code cannot say, such as purpose, rationale and trade-offs (<a href="../chapters/ch22-architecture-as-code.md#sec-docs-close-to-code">22.1</a>).

**Reading the catalog.** *Form* says whether the artifact is a document, a model or diagram, a specification, or executable. *Owner* is the role accountable for keeping it current (see The Software Architect Role). *Where covered* links to the section that explains the artifact, and *Template (<a href="appendix-f-templates.md#sec_app_f">Appendix F</a>)* to its outline in <a href="appendix-f-templates.md#sec_app_f">Appendix F</a> where one exists.

<a id="sec_h_1"></a>

## H.1 Catalog by Stage of Work

The stages follow the table of stages in the Conclusions. An artifact usually starts in one stage and is updated in later ones.

<a id="tbl-h-1"></a>



Table H.1: Artifacts for framing and deciding

| Artifact | Purpose | Form | Owner | Where covered | Template (Appendix F) |
|:---|:---|:---|:---|:---|:---|
| Characteristic list with measures | Name the three to seven driving characteristics and how each is measured | Document | Software architect | <a href="../chapters/ch01-software-architecture-foundations.md#sec-architecture-characteristics">1.3</a> | <a href="appendix-f-templates.md#sec_f_1">F.1</a> |
| Quality attribute scenarios | State each characteristic as a testable stimulus and response | Document | Software architect with product owner | <a href="../chapters/ch03-quality-attribute-tactics.md#sec-scenarios-to-tactics">3.1</a> | <a href="appendix-f-templates.md#sec_f_5">F.5</a> |
| Trade-off and evaluation notes | Record a lightweight evaluation and the risks it found | Document | Software architect | <a href="../chapters/ch01-software-architecture-foundations.md#sec-trade-off-analysis">1.4</a>, <a href="../chapters/ch01-software-architecture-foundations.md#sec-just-enough-design">1.5</a> | — |
| Architecture decision records | Record each significant decision with alternatives, consequences and a revisit trigger | Document | Decision owner | <a href="../chapters/ch22-architecture-as-code.md#sec-decision-records">22.3</a> | <a href="appendix-f-templates.md#sec_f_4">F.4</a> |
| Component design | Describe one component’s purpose, structure, data, contracts and qualities | Document | Tech lead | <a href="../chapters/ch22-architecture-as-code.md#sec-arc42">22.5</a> | <a href="appendix-f-templates.md#sec_f_1">F.1</a> |
| Architecture diagrams (C4 levels) | Show context, containers, components and key dynamics | Model, generated or checked | Software architect | <a href="../chapters/ch22-architecture-as-code.md#sec-diagrams-c4">22.2</a> | — |



<a id="tbl-h-2"></a>



Table H.2: Artifacts for structure, domain and data

| Artifact | Purpose | Form | Owner | Where covered | Template (Appendix F) |
|:---|:---|:---|:---|:---|:---|
| Module map and dependency rules | Define modules and the allowed dependencies between them | Executable rules with a diagram | Software architect | <a href="../chapters/ch06-modularity.md#sec-modules-boundaries">6.1</a>, <a href="../chapters/ch06-modularity.md#sec-enforcing-boundaries">6.3</a> | — |
| Module contracts | State what each module offers and promises | Document and contract tests | Module owner | <a href="../chapters/ch06-modularity.md#sec-module-interfaces">6.2</a> | <a href="appendix-f-templates.md#sec_f_2">F.2</a> |
| Context map and glossary | Show bounded contexts, their relationships and the language of each | Model and document | Software architect with domain experts | <a href="../chapters/ch08-strategic-ddd.md#sec-ubiquitous-language">8.2</a>, <a href="../chapters/ch08-strategic-ddd.md#sec-context-mapping">8.4</a> | — |
| Aggregate designs | Record aggregates, invariants and domain events | Model and unit tests | Developers | <a href="../chapters/ch09-tactical-domain-modeling.md#sec-aggregates">9.3</a>, <a href="../chapters/ch09-tactical-domain-modeling.md#sec-domain-events">9.5</a> | — |
| Data design and ownership | Record stores, owners, read models, caches and migration plans | Document | Tech lead | <a href="../chapters/ch10-data-design.md#sec-data-models">10.1</a>, <a href="../chapters/ch10-data-design.md#sec-schema-evolution">10.7</a> | — |



<a id="tbl-h-3"></a>



Table H.3: Artifacts for distributed and client design

| Artifact | Purpose | Form | Owner | Where covered | Template (Appendix F) |
|:---|:---|:---|:---|:---|:---|
| Decomposition decision | Record whether and where to split the system, and the migration path | Document | Software architect | <a href="../chapters/ch11-decomposition.md#sec-when-to-distribute">11.1</a>, <a href="../chapters/ch11-decomposition.md#sec-migration-patterns">11.5</a> | <a href="appendix-f-templates.md#sec_f_4">F.4</a> |
| API specifications | Describe each network interface from the consumer’s side | Specification | Producing team | <a href="../chapters/ch12-api-design.md#sec-api-specifications">12.5</a> | <a href="appendix-f-templates.md#sec_f_3">F.3</a> |
| Event and message schemas | Describe published events with compatibility rules | Specification | Producing team | <a href="../chapters/ch14-messaging-events.md#sec-event-schemas">14.5</a> | — |
| Workflow and failure design | Describe sagas, compensations, timeouts and degraded modes | Document and model | Tech lead | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-sagas">15.2</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-timeouts-retries-breakers">15.4</a> | — |
| Front-end architecture decisions and budgets | Record rendering, state and composition choices and performance and accessibility budgets | Document and executable budgets | Front-end lead | <a href="../chapters/ch13-front-end-architecture.md#sec-rendering-models">13.1</a>, <a href="../chapters/ch13-front-end-architecture.md#sec-front-end-performance">13.7</a> | <a href="appendix-f-templates.md#sec_f_4">F.4</a> |



<a id="tbl-h-4"></a>



Table H.4: Artifacts for building quality in

| Artifact | Purpose | Form | Owner | Where covered | Template (Appendix F) |
|:---|:---|:---|:---|:---|:---|
| Test strategy | Plan how behaviour and qualities are verified, at which seams and stages | Document | Tech lead | <a href="../chapters/ch16-testable-architecture.md#sec-test-portfolio">16.8</a> | <a href="appendix-f-templates.md#sec_f_7">F.7</a> |
| Contract tests | Verify that providers keep the contracts consumers rely on | Executable | Producing and consuming teams | <a href="../chapters/ch16-testable-architecture.md#sec-contract-testing">16.5</a> | — |
| Quality gates and static-analysis rules | Block changes that break thresholds or rules | Executable | Tech lead | <a href="../chapters/ch17-code-quality.md#sec-static-analysis">17.4</a> | — |
| Component threat model | Record threats, mitigations and their verification | Document and model | Tech lead with security | <a href="../chapters/ch18-secure-software-design.md#sec-threat-modeling">18.1</a> | <a href="appendix-f-templates.md#sec_f_6">F.6</a> |
| Security requirements and verification level | Select and trace verification requirements to tests | Document and tests | Tech lead with security | <a href="../chapters/ch18-secure-software-design.md#sec-verification-standards">18.7</a> | — |
| Software bill of materials | Inventory components for vulnerability response | Generated | Pipeline | <a href="../chapters/ch18-secure-software-design.md#sec_18_6_3">18.6.3</a> | — |
| Performance objectives and budgets | State latency and throughput objectives and their per-step budgets | Document and tests | Tech lead | <a href="../chapters/ch19-performance-concurrency.md#sec-latency-throughput">19.1</a> | <a href="appendix-f-templates.md#sec_f_5">F.5</a> |
| Service-level objectives and alerts | Define indicators, objectives, error budgets and burn-rate alerts | Executable configuration | Owning team | <a href="../chapters/ch20-observability-operability.md#sec-component-slos">20.3</a> | — |
| Runbooks | Describe how to diagnose and respond to each alert | Document | Owning team | <a href="../chapters/ch20-observability-operability.md#sec_20_2_3">20.2.3</a> | — |
| Delivery pipeline definition | Encode build, test, promotion and release steps | Executable | Tech lead | <a href="../chapters/ch21-designing-for-deployment.md#sec-trunk-based-cd">21.4</a> | — |
| Environment and configuration catalogue | State each environment’s purpose, configuration and tests | Document and configuration | Tech lead | <a href="../chapters/ch21-designing-for-deployment.md#sec-configuration">21.2</a> | — |



<a id="tbl-h-5"></a>



Table H.5: Artifacts for evolution, teams and AI-assisted work

| Artifact | Purpose | Form | Owner | Where covered | Template (Appendix F) |
|:---|:---|:---|:---|:---|:---|
| Fitness functions | Protect characteristics and rules automatically over time | Executable | Software architect | <a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">3.7</a>, <a href="../chapters/ch23-evolving-architecture.md#sec-evolutionary-architecture">23.1</a> | — |
| Technical debt register | Record debt with its interest, principal and priority | Document | Owning team | <a href="../chapters/ch23-evolving-architecture.md#sec-technical-debt">23.2</a> | <a href="appendix-f-templates.md#sec_f_8">F.8</a> |
| Deprecation and migration plans | Retire interfaces and move consumers safely | Document | Producing team | <a href="../chapters/ch23-evolving-architecture.md#sec-large-scale-change">23.5</a> | — |
| Team and ownership map | Assign every component an owning team | Document and code-owner files | Engineering manager with architect | <a href="../chapters/ch24-socio-technical-architecture.md#sec-code-ownership">24.3</a> | — |
| Decision process and records of consultation | Show how decisions are made and who was consulted | Document | Software architect | <a href="../chapters/ch24-socio-technical-architecture.md#sec-facilitating-decisions">24.5</a> | — |
| Agent instruction files | Give coding assistants the architecture, rules and commands | Document | Software architect | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_3_2">25.3.2</a> | — |
| Feature specifications, plans and task lists | Agree intent before code and guide coding agents | Document | Feature owner | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_1">25.4.1</a> | <a href="appendix-f-templates.md#sec_f_9">F.9</a> |
| Evaluation sets and release manifests for model-backed features | Measure model quality and pin versions | Data and configuration | Owning team | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_2_1">25.2.1</a>, <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_2_4">25.2.4</a> | — |



<a id="sec_h_2"></a>

## H.2 Traceability Between Artifacts

Artifacts are useful when they link. A characteristic with no scenario cannot be tested; a decision with no fitness function can be undone by the next change; a test with no scenario may test the wrong thing. <a href="#tbl-h-6">Table H.6</a> lists the links that matter most and what goes wrong when one is missing.

<a id="tbl-h-6"></a>



Table H.6: Traceability links between artifacts

| From | To | What the link carries | Fails when missing |
|:---|:---|:---|:---|
| Characteristic | Quality attribute scenario | A measurable target | The characteristic is argued about but never tested |
| Scenario | Decision record | The driver that justifies the choice | Decisions answer unstated needs |
| Decision record | Fitness function or rule | The decision made checkable | Later changes undo the decision silently |
| Scenario | Test, objective or alert | Evidence that the target is met | The scenario is met in design and missed in production |
| Context map | Module map and contracts | Boundaries that follow the domain | Modules follow technical layers instead of the business |
| API and event specifications | Contract tests | Compatibility for consumers | Breaking changes reach production |
| Threat model | Security tests and abuse cases | Mitigations that are proved | Mitigations exist on paper only |
| Feature specification | Plan, tasks and tests | Intent carried into code | Agents and developers fill gaps with assumptions |
| Debt register entry | Decision record and fitness function | Why the debt exists and how recurrence is prevented | The same debt is created again |



Links are kept as identifiers and hyperlinks in the repository: a decision record names the scenarios it answers, a test names the scenario it verifies, a fitness function names the decision it protects. A review that follows these links in both directions finds gaps quickly (<a href="appendix-e-design-review-checklist.md#sec_app_e">Appendix E</a>).

<a id="sec_h_3"></a>

## H.3 Right-Sizing and Life Cycle

Not every system needs every artifact. The cost of an artifact is paid every time the system changes, so each one must earn its place by a decision it records or a risk it controls. <a href="#tbl-h-7">Table H.7</a> gives a starting point by the risk and scale of the system.

<a id="tbl-h-7"></a>



Table H.7: Minimum artifact set by system profile

| System profile | Minimum set | Add when |
|:---|:---|:---|
| Small component, one team, low risk | Characteristic list, decision records, generated C4 container and component diagrams, test strategy in the README, dependency rules | A second team or an external consumer appears |
| Product system, several teams | All of the above, plus quality scenarios, component designs, module and API contracts, event schemas, threat models, SLOs and runbooks, debt register | Regulation, payment or personal data raise the stakes |
| Critical or regulated system | All of the above, plus security verification level, performance budgets with load tests, ownership map, decision process and evidence retained per release | — |



**Life cycle.** Each artifact has an owner, a review trigger and a way to retire it. Executable artifacts are kept current by the build; documents are reviewed when the code they describe changes, in the same pull request (<a href="../chapters/ch22-architecture-as-code.md#sec-docs-close-to-code">22.1</a>). Decision records are never edited after acceptance but superseded. Artifacts that no reader uses are deleted rather than left to mislead.

<a id="sec_h_4"></a>

## H.4 Correspondence with Solution-Level Artifacts

The *Solutions Architecture Handbook* defines the artifacts of a solution that spans several systems and teams. The artifacts of this appendix refine them for one system, or provide the evidence they rely on.

<a id="tbl-h-8"></a>



Table H.8: Software architecture artifacts and their solution-level counterparts

| Software architecture artifact | Solution-level counterpart | Relationship |
|:---|:---|:---|
| Characteristic list and quality scenarios | Requirements and quality attribute scenarios ([SA 7.2.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_2_1)) | Refine solution scenarios for one component |
| Component design and C4 diagrams | Solution architecture description and high-level design ([SA 7.2.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_2_2), [SA 7.3.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_3_1)) | Zoom into one container of the solution design |
| Decision records | RFC and ADR ([SA 7.3.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_3_2)) | Same format; scope limited to one system |
| API specifications and event schemas | Interface control documents and API and event specifications ([SA 7.4.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_4_1)) | Implement the interfaces agreed between systems |
| Data design and ownership | Data architecture artifacts ([SA 7.4.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_4_2)) | Data inside one system, within the solution’s data rules |
| Threat model and security requirements | Security and risk artifacts ([SA 7.4.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_4_3)) | Component-level threats and their tests |
| Deprecation and migration plans | Migration and transition plan ([SA 7.5.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_5_1)) | Steps inside one system of a solution transition |
| SLOs, runbooks and readiness evidence | Production readiness review ([SA 7.5.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_5_2)) | Evidence the review relies on |
| Fitness functions, quality gates and design review findings | Architecture review record ([SA 7.5.4](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md#sec_7_5_4)) | Continuous, automated part of conformance |



The solution-level catalog, the artifact chain and the life cycle of solution artifacts are covered in the *Solutions Architecture Handbook*, [Chapter 7](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch07-solutions-architecture-artifacts.md).

---

← [Appendix G — Standards, Guidelines and Good Practices](appendix-g-standards-guidelines.md) · [Contents](../../README.md) · [Appendix I — Glossary of Terms and Acronyms](appendix-i-glossary.md) →
