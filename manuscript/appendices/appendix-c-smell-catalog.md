← [Appendix B — Design and Architecture Pattern Catalog](appendix-b-pattern-catalog.md) · [Contents](../../README.md) · [Appendix D — Quality Attribute Tactics Catalog](appendix-d-tactics-catalog.md) →

<a id="sec_app_c"></a>

# Appendix C — Code and Architecture Smell Catalog

A smell is a surface symptom that usually indicates a deeper design problem. It is not proof of a defect: it is a reason to look closer. This catalog collects the smells and anti-patterns described in the chapters, from individual functions up to the relationship between teams and the system. Each entry states how the smell shows itself, the usual remedy and the section that discusses it. <a href="../chapters/ch17-code-quality.md#sec-refactoring">Section 17.2</a> explains how smells trigger refactoring, and <a href="../chapters/ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a> explains how to prioritize the debt they reveal.

**Using the catalog.** Treat each entry as a question for review, not as a rule to enforce blindly. A smell in code that never changes may cost nothing; the same smell in a hotspot that changes every week is worth fixing first (<a href="../chapters/ch23-evolving-architecture.md#sec-technical-debt">23.2</a>). Where a smell can be detected by a tool — a cycle, a forbidden dependency, a duplicated block — prefer a fitness function or quality gate over a manual check (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">3.7</a>, <a href="../chapters/ch17-code-quality.md#sec-static-analysis">17.4</a>).

<a id="sec_c_1"></a>

## C.1 Code-Level Smells

<a id="tbl-c-1"></a>



Table C.1: Code-level smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| Long function | A function does several things at different levels of abstraction | Extract functions named for intent | <a href="../chapters/ch17-code-quality.md#sec_17_1_2">17.1.2</a> |
| Large class | A class holds unrelated responsibilities and many fields | Split by responsibility; extract classes or value objects | <a href="../chapters/ch02-design-principles.md#sec_2_4_1">2.4.1</a>, <a href="../chapters/ch17-code-quality.md#sec_17_2_2">17.2.2</a> |
| Primitive obsession | Money, identifiers and quantities passed as strings and numbers | Introduce value objects with their own validity | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_2_2">9.2.2</a> |
| Feature envy | A method uses another object’s data more than its own | Move the behaviour to the data it uses | <a href="../chapters/ch17-code-quality.md#sec_17_2_2">17.2.2</a> |
| Shotgun surgery | One change requires edits in many classes | Gather the scattered responsibility into one place | <a href="../chapters/ch02-design-principles.md#sec_2_2_1">2.2.1</a>, <a href="../chapters/ch17-code-quality.md#sec_17_2_2">17.2.2</a> |
| Divergent change | One class changes for many unrelated reasons | Separate the reasons into different classes | <a href="../chapters/ch02-design-principles.md#sec_2_4_1">2.4.1</a> |
| Duplicated knowledge | The same rule appears in several places with variations | Give the rule one home; reference it everywhere else | <a href="../chapters/ch17-code-quality.md#sec_17_2_2">17.2.2</a> |
| Comments explaining confusing code | Comments compensate for unclear names or structure | Rename and restructure; keep comments for intent and why | <a href="../chapters/ch17-code-quality.md#sec_17_1_3">17.1.3</a> |
| Message chains | Code navigates through several objects to reach data | Tell, don’t ask; respect the Law of Demeter | <a href="../chapters/ch02-design-principles.md#sec_2_3_4">2.3.4</a> |
| Speculative generality | Abstractions and parameters for needs that never came | Remove until a real second case appears | <a href="../chapters/ch02-design-principles.md#sec_2_1_2">2.1.2</a> |



<a id="sec_c_2"></a>

## C.2 Design and Module Smells

<a id="tbl-c-2"></a>



Table C.2: Design and module smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| Shallow module | The interface is almost as complex as the implementation | Deepen the module; hide more decisions behind a smaller interface | <a href="../chapters/ch02-design-principles.md#sec_2_1_3">2.1.3</a>, <a href="../chapters/ch06-modularity.md#sec_6_2_1">6.2.1</a> |
| Information leakage | A design decision is visible in several modules | Hide the decision in one module | <a href="../chapters/ch02-design-principles.md#sec_2_3_1">2.3.1</a> |
| Dependency cycle | Modules or packages depend on each other directly or indirectly | Invert a dependency or extract the shared concept | <a href="../chapters/ch02-design-principles.md#sec_2_5_2">2.5.2</a>, <a href="../chapters/ch06-modularity.md#sec_6_3_2">6.3.2</a> |
| Unstable dependency | A stable component depends on a volatile one | Depend on abstractions; apply the stable dependencies principle | <a href="../chapters/ch02-design-principles.md#sec_2_5_2">2.5.2</a>, <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_1_2">5.1.2</a> |
| God module or “common” package | One shared module that everything depends on and that changes often | Split by purpose; move code to its owners | <a href="../chapters/ch06-modularity.md#sec_6_2_3">6.2.3</a>, <a href="../chapters/ch11-decomposition.md#sec_11_6_3">11.6.3</a> |
| Framework in the core | Domain code imports web, persistence or SDK types | Introduce ports owned by the core; move framework code to adapters | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_1_3">5.1.3</a>, <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_2_1">5.2.1</a> |
| Boundary by convention | Module rules are documented but not checked | Architecture tests and dependency rules in the build | <a href="../chapters/ch06-modularity.md#sec_6_3_2">6.3.2</a> |
| Pattern misuse | A pattern applied without the problem it solves | Remove the indirection; document why when a pattern is kept | <a href="../chapters/ch07-design-patterns.md#sec_7_1_3">7.1.3</a> |
| Anaemic domain model | Domain objects hold data while services hold all the rules | Move behaviour into entities and value objects | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_1_2">9.1.2</a>, <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_4_1">9.4.1</a> |



<a id="sec_c_3"></a>

## C.3 Architecture and Style Smells

<a id="tbl-c-3"></a>



Table C.3: Architecture and style smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| Architecture by fashion | A style chosen because it is current, not for a characteristic | Identify characteristics first; compare styles against them | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_3_1">1.3.1</a>, <a href="../chapters/ch04-architectural-styles.md#sec_4_7_1">4.7.1</a> |
| Sinkhole layers | Most requests pass through layers that add nothing | Open layers selectively or organize by feature | <a href="../chapters/ch04-architectural-styles.md#sec_4_2_3">4.2.3</a> |
| Big ball of mud | No recognizable structure; any code calls any code | Introduce modules and boundaries incrementally | <a href="../chapters/ch06-modularity.md#sec_6_3_4">6.3.4</a> |
| Characteristics nobody measures | “Scalable” and “maintainable” without numbers | Define each characteristic with a measure and a test | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_3_2">1.3.2</a> |
| Architecture drift | The code no longer matches the documented structure | Check the mapping continuously; generate views from code | <a href="../chapters/ch05-domain-centric-architectures.md#sec_5_6_2">5.6.2</a>, <a href="../chapters/ch22-architecture-as-code.md#sec_22_2_4">22.2.4</a> |
| Undocumented decisions | Nobody knows why the structure is as it is | Record significant decisions with alternatives and triggers | <a href="../chapters/ch22-architecture-as-code.md#sec_22_3_1">22.3.1</a> |
| Big up-front design | Months of design before any feedback from working code | Risk-driven, just-enough design; walking skeletons | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_5_1">1.5.1</a> |
| No up-front design | Significant decisions made implicitly in the first sprint | Identify the decisions that are expensive to reverse | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_2_2">1.2.2</a> |



<a id="sec_c_4"></a>

## C.4 Domain and Data Smells

<a id="tbl-c-4"></a>



Table C.4: Domain and data smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| One model for everything | A single `Customer` or `Product` class serves every context | Separate bounded contexts with their own models | <a href="../chapters/ch08-strategic-ddd.md#sec_8_3_1">8.3.1</a> |
| Language drift | Code names differ from the words the business uses | Align names with the ubiquitous language; review them with experts | <a href="../chapters/ch08-strategic-ddd.md#sec_8_2_3">8.2.3</a> |
| Large aggregate | Frequent concurrency conflicts; loading an aggregate is slow | Redraw the aggregate around true invariants | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_3_2">9.3.2</a> |
| Multi-aggregate transaction | One transaction changes several aggregates | Reference by identity; use domain events for eventual rules | <a href="../chapters/ch09-tactical-domain-modeling.md#sec_9_3_3">9.3.3</a> |
| Shared database between contexts | Two modules or services read and write the same tables | Assign each table one owner; integrate through interfaces | <a href="../chapters/ch06-modularity.md#sec_6_4_3">6.4.3</a>, <a href="../chapters/ch11-decomposition.md#sec_11_4_1">11.4.1</a> |
| Long transactions with remote calls | A database transaction stays open across a network call | Keep transactions local and short; use the outbox | <a href="../chapters/ch10-data-design.md#sec_10_3_1">10.3.1</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_1">15.3.1</a> |
| N+1 queries | One query per item in a list | Fetch in batches or with a query designed for the read | <a href="../chapters/ch10-data-design.md#sec_10_2_2">10.2.2</a> |
| Cache without an invalidation rule | Users see stale or inconsistent data | State staleness per cache; design invalidation explicitly | <a href="../chapters/ch10-data-design.md#sec_10_6_2">10.6.2</a> |
| Breaking schema change in one step | A deployment fails or old instances break after a migration | Expand and contract across several deployments | <a href="../chapters/ch10-data-design.md#sec_10_7_1">10.7.1</a> |



<a id="sec_c_5"></a>

## C.5 Distributed-System Smells

<a id="tbl-c-5"></a>



Table C.5: Distributed-system smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| Distributed monolith | Services must be deployed together; a change spans many | Redraw boundaries; merge services that always change together | <a href="../chapters/ch11-decomposition.md#sec_11_6_1">11.6.1</a> |
| Chatty services | One user request causes dozens of remote calls | Coarser interfaces, composition or data replication | <a href="../chapters/ch11-decomposition.md#sec_11_6_2">11.6.2</a> |
| Nanoservices | Services too small to justify their operational cost | Merge into coherent services or modules | <a href="../chapters/ch11-decomposition.md#sec_11_6_2">11.6.2</a> |
| Shared library coupling | Upgrading a shared library forces coordinated releases | Limit shared code to stable, technical concerns | <a href="../chapters/ch11-decomposition.md#sec_11_6_3">11.6.3</a> |
| Dual write | Code writes to the database and then to a broker | Transactional outbox or change data capture | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_3_1">15.3.1</a> |
| Distributed transaction across services | Two-phase commit or locks across service boundaries | Saga with compensations | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_2_1">15.2.1</a> |
| Missing timeout | Threads or connections wait indefinitely on a slow dependency | Timeouts from measured latency; propagated deadlines | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_1">15.4.1</a> |
| Retry storm | Retries at several layers multiply load during an outage | Retry at one layer with backoff, jitter and a budget | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_4_2">15.4.2</a> |
| Ambiguity ignored | A timeout is treated as failure and the operation repeated | Model unknown outcomes; idempotency keys and status queries | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec_15_1_2">15.1.2</a> |



<a id="sec_c_6"></a>

## C.6 Contract Smells: APIs and Messages

<a id="tbl-c-6"></a>



Table C.6: API and message contract smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| Database-shaped API | Resources mirror tables; consumers assemble business concepts | Design from consumer goals | <a href="../chapters/ch12-api-design.md#sec_12_2_1">12.2.1</a> |
| Unstable error contract | Errors differ by endpoint; internal codes leak | Problem details with stable types | <a href="../chapters/ch12-api-design.md#sec_12_3_1">12.3.1</a> |
| Unsafe retries | Repeating a `POST` creates duplicate resources | Idempotency keys on creating operations | <a href="../chapters/ch12-api-design.md#sec_12_3_3">12.3.3</a> |
| Version per change | A new API version for every small change | Compatible change by default; versions only for breaking change | <a href="../chapters/ch12-api-design.md#sec_12_4_1">12.4.1</a> |
| Event as remote procedure call | An “event” that expects a specific consumer to act | Use a command on a point-to-point channel | <a href="../chapters/ch14-messaging-events.md#sec_14_1_2">14.1.2</a> |
| Internal model in events | Events expose internal fields and change with the code | Separate integration events from domain events | <a href="../chapters/ch14-messaging-events.md#sec_14_3_4">14.3.4</a> |
| Unregistered schemas | Consumers break when a producer changes a message | Schema registry and compatibility checks in the producer build | <a href="../chapters/ch14-messaging-events.md#sec_14_5_2">14.5.2</a> |
| Non-idempotent consumer | Duplicated messages cause duplicated effects | Inbox or naturally idempotent processing | <a href="../chapters/ch14-messaging-events.md#sec_14_6_3">14.6.3</a> |



<a id="sec_c_7"></a>

## C.7 Client and Front-End Smells

<a id="tbl-c-7"></a>



Table C.7: Client and front-end smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| Global store for server data | Stale or inconsistent data across pages | Treat server data as a cache owned by the server | <a href="../chapters/ch13-front-end-architecture.md#sec_13_2_1">13.2.1</a> |
| One rendering model for every route | Slow first visits or poor interactivity where it matters | Choose the rendering model per route | <a href="../chapters/ch13-front-end-architecture.md#sec_13_1_3">13.1.3</a> |
| Domain rules in the backend for frontend | Business logic duplicated across client backends | Keep the backend for frontend to composition and adaptation | <a href="../chapters/ch13-front-end-architecture.md#sec_13_3_3">13.3.3</a> |
| Premature micro-frontends | Many independently deployed fragments for a small team | Modular front end with enforced feature boundaries | <a href="../chapters/ch13-front-end-architecture.md#sec_13_5_3">13.5.3</a> |
| Tokens in the browser | Long-lived credentials exposed to scripts | Keep tokens server-side in the backend for frontend | <a href="../chapters/ch13-front-end-architecture.md#sec_13_3_4">13.3.4</a> |
| Unbudgeted performance | Script size and load time grow release by release | Performance budgets checked in the build and in real-user data | <a href="../chapters/ch13-front-end-architecture.md#sec_13_7_1">13.7.1</a> |



<a id="sec_c_8"></a>

## C.8 Test Smells

<a id="tbl-c-8"></a>



Table C.8: Test smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| Ice-cream cone | Most tests are slow end-to-end tests; few unit tests | Push tests down to the lowest level that can detect the defect | <a href="../chapters/ch16-testable-architecture.md#sec_16_4_3">16.4.3</a> |
| Fragile tests | Tests break on refactoring without a behaviour change | Test observable behaviour, not implementation | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_2">16.2.2</a> |
| Over-mocking | Tests assert calls between internal classes | Mock only at architectural boundaries; prefer fakes | <a href="../chapters/ch16-testable-architecture.md#sec_16_2_4">16.2.4</a> |
| Hidden time and randomness | Tests fail intermittently with time or ordering | Inject clocks and random sources; control concurrency | <a href="../chapters/ch16-testable-architecture.md#sec_16_1_3">16.1.3</a> |
| Untested adapter | Fakes pass but production fails at the boundary | Integration tests for adapters; contract tests for fakes | <a href="../chapters/ch16-testable-architecture.md#sec_16_4_1">16.4.1</a> |
| Stale specifications | Executable specifications no longer describe the behaviour | Keep specifications in the build and review them with the domain | <a href="../chapters/ch16-testable-architecture.md#sec_16_6_4">16.6.4</a> |



<a id="sec_c_9"></a>

## C.9 Delivery and Organizational Smells

<a id="tbl-c-9"></a>



Table C.9: Delivery and organizational smells

| Smell | Symptom | Usual remedy | Section |
|:---|:---|:---|:---|
| Long-lived branches | Painful merges; integration happens late | Trunk-based development with flags | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_1">21.4.1</a> |
| Configuration in code | A rebuild is needed to change an environment setting | Externalize configuration; keep one artifact | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_1">21.2.1</a> |
| Flag debt | Flags that nobody removes accumulate | Owner and expiry for each flag | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_5_4">21.5.4</a> |
| Architecture against the organization | System boundaries cut across team boundaries | Align teams and boundaries; inverse Conway maneuver | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_1_2">24.1.2</a> |
| Unowned components | Nobody is accountable for a component or its debt | Explicit ownership recorded with the code | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_3_2">24.3.2</a> |
| Cognitive overload | A team owns more domains and technologies than it can hold | Reduce scope; platform and enabling support | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_2_3">24.2.3</a> |
| Decision by seniority | Decisions follow the loudest or most senior voice | Advice process and decision records | <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_5_2">24.5.2</a> |
| Metrics as targets | Coverage or velocity gamed to meet a number | Use metrics as signals; review them with context | <a href="../chapters/ch17-code-quality.md#sec_17_4_3">17.4.3</a> |

---

← [Appendix B — Design and Architecture Pattern Catalog](appendix-b-pattern-catalog.md) · [Contents](../../README.md) · [Appendix D — Quality Attribute Tactics Catalog](appendix-d-tactics-catalog.md) →
