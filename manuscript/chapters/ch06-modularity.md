← [5. Domain-Centric Architectures](ch05-domain-centric-architectures.md) · [Contents](../../README.md) · [7. Design Patterns in Architectural Context](ch07-design-patterns.md) →

<a id="sec-modularity"></a>

# 6. Modularity

A module is a part of a system with a boundary: something inside that others cannot reach, and something on the surface that they can. Modularity is the discipline of choosing those boundaries, designing what crosses them and keeping them intact as the code grows. It is the property that lets a large codebase be understood and changed one part at a time, whether the parts are deployed together or apart. This chapter covers how to draw module boundaries, design their interfaces, enforce them, connect modules through calls, events and data, and decide when to split or merge them. <a href="ch02-design-principles.md#sec-design-principles">Chapter 2</a> provides the underlying principles; <a href="ch04-architectural-styles.md#sec-architectural-styles">Chapter 4</a> placed the modular monolith among the styles; this chapter is about building one well, and about the module structure inside any service.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A codebase is growing and changes increasingly touch code owned by several people or teams.
> - A team has chosen a modular monolith, or wants to structure a service internally, and needs concrete rules for modules.
> - Module boundaries exist on paper or in folder names but are routinely bypassed.
> - The team is considering extracting part of a system into a service and wants to prepare the boundary first.

> [!TIP]
>
> ### Key Takeaway
>
> A module is defined by what it hides. Draw boundaries around business capabilities that change together, give each module a small, deliberate interface and its own data, and enforce the boundary in the build. A boundary that is not checked automatically will not survive, and a well-enforced module boundary is the cheapest preparation for any later distribution.

<a id="sec-modules-boundaries"></a>

## 6.1 Modules and Boundaries

A module boundary separates what other parts of the system may depend on from what they may not. Choosing where it falls determines which changes stay local. <a href="#fig-6-1">Figure 6.1</a> shows the parts of a module and the dependencies allowed across its boundary.



<a id="fig-6-1"></a>

![Anatomy of a module: public interface, private internals and owned data](../../assets/diagrams/rendered/ch06-module-anatomy.png)

*Figure 6.1: Anatomy of a module: public interface, private internals and owned data*



Module boundaries are easier to defend when they line up with business capabilities, because each module then has a clear owner and a reason to change. The *Enterprise Architecture Handbook* relates capabilities, domains and bounded contexts in [Section 8.5](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch08-business-capability-modelling.md#sec-capabilities-domains).

<a id="sec_6_1_1"></a>

### 6.1.1 What a Module Is

**Definition.** A module is a named unit of code with an explicit boundary, a public interface that other modules may use, private internals that they may not, and, in a business system, data that it alone owns.

**Purpose.** It reduces the amount of code a developer must understand to make a change, and it limits how far a change can spread. Inside the boundary, the team can refactor freely; across it, change is deliberate.

**What it includes.** A name drawn from the domain, such as Order or Pricing; a public interface of commands, queries, events and types; internal code organized however the module needs, often in one of the domain-centric structures of <a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>; owned data, such as a schema or a set of tables; the tests for the module; and, ideally, an owning team. A module is a logical unit. It may be implemented as a package or namespace, a separate build project, a library or a deployable service; the boundary matters more than the mechanism.

**Why it is needed.** Without modules, every part of the code may depend on every other part. The number of possible dependencies grows with the square of the size of the codebase, and so does the effort of understanding the effect of any change.

<a id="sec_6_1_2"></a>

### 6.1.2 Finding Boundaries

**Definition.** Finding boundaries is the activity of deciding which responsibilities belong together in one module and which belong apart.

**Purpose.** It aims for high cohesion inside modules and low coupling between them, so that most changes affect one module and most modules can be understood on their own.

**What it includes.** Starting from business capabilities and bounded contexts (<a href="ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a>), because business change is the most common driver; checking candidate boundaries against likely changes, asking which modules each change would touch; looking for data that is always used together, which suggests one module, and data with separate lifecycles, which suggests two; using the existing code’s change history, where files that change together in commits reveal hidden cohesion; and checking the boundary against team ownership, so that one team can own each module. Technical concerns, such as logging or persistence, are not modules in this sense; they are shared libraries or ports used by modules.

**Why it is needed.** Boundaries drawn by technical layer or by data entity look tidy but make every business change cross several modules. Boundaries drawn around capabilities follow the way the system actually changes.

<a id="sec_6_1_3"></a>

### 6.1.3 Boundary Quality Signals

**Definition.** Boundary quality signals are observable indicators that a module boundary is in the right place, or that it is not.

**Purpose.** They allow a team to evaluate and improve its boundaries with evidence instead of opinion, and to detect deterioration early.

**What it includes.** Change locality: the share of changes that touch only one module, measured from version-control history. Interface stability: how often a module’s public interface changes compared with its internals. Chattiness: how many calls between modules a single use case makes; many calls suggest a misplaced boundary. Shared types: types that many modules depend on and that change often, which indicate a missing module or a leaky one. Ownership clarity: whether one team can say “this module is ours”. Cyclic dependencies between modules are a strong negative signal, because a cycle means the modules cannot be understood or released separately.

**Why it is needed.** Boundaries that were right at the start become wrong as the domain and the team evolve. Without measured signals, the decay is noticed only when changes become slow and unpredictable.

<a id="sec_6_1_4"></a>

### 6.1.4 Modules and Team Ownership

**Definition.** Module ownership assigns each module to one team that is responsible for its interface, internals, data, tests and behavior in production.

**Purpose.** It aligns the code’s boundaries with the organization’s communication paths, so that the people who must coordinate a change are the people who already work together. Conway’s law predicts that a system’s structure will mirror its organization’s communication structure; ownership makes that mirroring deliberate rather than accidental.

**What it includes.** A named owner for every module, recorded in the repository, for example in a code-owners file that routes reviews; review rules under which changes to a module’s interface need its owner’s approval while changes inside it follow the owning team’s own practice; a limit on how many modules one team owns, so that ownership remains real; and a route for other teams to request changes, such as an issue or a pull request reviewed by the owner. Modules that no team owns, or that several teams share equally, are flagged for a decision. <a href="ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a> covers the wider relationship between team design and architecture.

**Why it is needed.** A module without an owner decays, because nobody is accountable for its interface or its design. A module owned by several teams becomes a coordination point, and its boundary is negotiated in every change instead of defended once.

**Example.** The checkout team analyzed six months of commits in its monolith. Seventy percent of changes touching the order code also touched the promotion code, while the customer-profile code rarely changed with either. The team drew an Ordering module that included promotions applied to an order, and a separate Customer module. After the change, the share of single-module commits rose from under half to about eighty percent.

> [!WARNING]
>
> ### Common Pitfall
>
> One module per database table. Customer, Address, Order, OrderLine and Product each become a module with create, read, update and delete operations. Every use case then coordinates five modules, and the business rules live in whichever module the developer happened to open. Draw modules around capabilities, and let them own several related tables.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the primary criterion for module boundaries.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Business capability or bounded context | Business change dominates; teams are stream-aligned | Changes stay local; shared concepts need translation between modules |
> | Volatility (what changes often) | A few areas change much faster than the rest | Isolates churn; modules may not match business language |
> | Technical role | Small codebase or infrastructure-heavy component | Familiar; business changes cross several modules |

<a id="sec-module-interfaces"></a>

## 6.2 Designing Module Interfaces

A module’s interface is everything other modules can depend on. A good interface is small, stable and expressed in the module’s own business terms. <a href="#fig-6-2">Figure 6.2</a> shows the interface styles a module can offer.



<a id="fig-6-2"></a>

![Module interface styles: facade calls, published events and query views](../../assets/diagrams/rendered/ch06-interfaces.png)

*Figure 6.2: Module interface styles: facade calls, published events and query views*



<a id="sec_6_2_1"></a>

### 6.2.1 Narrow, Deep Interfaces

**Definition.** A narrow, deep interface exposes a few operations that each do substantial work, hiding the complexity behind them (<a href="ch02-design-principles.md#sec-managing-complexity">Section 2.1</a>).

**Purpose.** It minimizes what callers must know and what the module must keep stable. The fewer the operations and types on the surface, the more freedom the module has to change inside.

**What it includes.** Operations named for business intent, such as `placeOrder` or `quotePrice`, rather than for internal steps; parameter and result types defined by the module and designed for its callers, not internal entities passed through; error results that callers can act on; and documentation of the guarantees, such as idempotency, ordering or consistency, that each operation offers. Internal entities, repositories and helpers stay private. A common implementation is a facade or application-service class per module, or a set of command and query handlers.

**Why it is needed.** Interfaces that expose internals, such as a repository or a mutable entity, make every caller depend on the module’s internal design. The module can then no longer change without changing its callers, and its boundary exists in name only.

<a id="sec_6_2_2"></a>

### 6.2.2 Interface Contracts and Stability

**Definition.** An interface contract is the set of promises a module makes to its callers: the operations and types, their behavior, and the rules for changing them.

**Purpose.** It lets modules evolve at different speeds. Callers rely on the contract, not on the implementation, and the module knows exactly what it must not break.

**What it includes.** Explicit marking of what is public, through language visibility, a separate API package or an exported list; versioning rules, such as additive changes allowed and removals only after deprecation; contract tests owned by consumers that run in the provider’s build; stability expectations proportionate to the number of callers; and published-language types that are shared on purpose rather than by accident. Inside one deployable unit, a breaking change can be made atomically across all callers, but only if the callers are known and the change is deliberate.

**Why it is needed.** In a monolith, it is easy to change an interface and fix every caller in one commit. That ease hides the cost until there are many callers owned by several teams. Treating module interfaces as contracts from the start keeps change predictable as the code grows.

<a id="sec_6_2_3"></a>

### 6.2.3 Shared Kernels and Common Code

**Definition.** A shared kernel is a small set of code and types that several modules deliberately share and change together; common code is any code used by more than one module.

**Purpose.** Sharing avoids duplicating things that must be identical, such as a money type or an identifier format, while keeping the shared part small enough that changing it remains manageable.

**What it includes.** Criteria for sharing: stable, general concepts such as money, time, identifiers and error types are good candidates; business rules belonging to one capability are not. Ownership of the shared kernel by a named team, with changes reviewed by the modules that use it. Keeping the kernel free of dependencies on any module. Accepting some duplication, such as two modules with their own `Address` type, when the concepts differ subtly or change for different reasons.

**Why it is needed.** A shared “common” library tends to grow until it contains half the domain, and every module then depends on everything. Sharing deliberately, and duplicating when meanings differ, keeps the modules independent.

<a id="sec_6_2_4"></a>

### 6.2.4 Testing Modules Through Their Interfaces

**Definition.** Module-level testing exercises a module through its public interface, with its own data store and with other modules replaced by test doubles or contracts.

**Purpose.** It verifies the module’s behavior as its callers see it, while leaving the module free to restructure its internals without rewriting tests. It also checks that the interface is usable, because the tests are its first callers.

**What it includes.** Tests that call the module’s facade, commands or queries and assert on results and published events, rather than on internal classes; a real or realistic instance of the module’s own store, since data access is part of the module’s behavior; fakes or stubs for the interfaces of other modules it depends on; consumer contract tests, written by modules that call this one and run in its build; and a small number of cross-module tests for the most important end-to-end flows. Unit tests of internal classes remain useful for complex logic but are owned and changed freely by the module team. <a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a> places these tests in a full test strategy.

**Why it is needed.** Tests that reach into internals cement the internal design and make refactoring expensive, which undermines the reason for having a boundary. Tests through the interface protect the contract and allow everything behind it to change.

**Example.** The Ordering module in the checkout exposes a facade with four operations, `placeOrder`, `cancelOrder`, `getOrderSummary` and `listOrdersForCustomer`, and publishes three events. Callers receive an `OrderSummary` view, never the `Order` aggregate. Money, currency and identifier types live in a shared kernel owned by the core team; addresses are defined separately by Ordering and Customer because a delivery address and a billing profile change for different reasons.

<a id="sec_6_2_5"></a>

### 6.2.5 Documenting a Module’s Contract

**Definition.** A module contract is a short, written statement of what a module offers to the rest of the codebase — operations, events and views — what it owns, which modules it may depend on and how its interface may change. <a href="../appendices/appendix-f-templates.md#sec_f_2">Appendix F.2</a> gives a template.

**Purpose.** Code shows what a module’s public types are, but not which of them are stable, which are experimental, what consistency each operation guarantees or how changes are announced. The contract records those promises, so that callers can rely on them and the owning team can change everything else freely.

**What it includes.** The module’s purpose in one sentence, named as a business capability; the public operations with their inputs, outputs and errors; the published events and their meaning; read-only views offered to other modules; the data the module owns exclusively; the modules it may depend on; a stability marker for each public element, such as stable, experimental or deprecated; the consistency of each operation, transactional or eventual; and the contract tests and fakes that consumers can use (<a href="#sec_6_2_4">Section 6.2.4</a>). The contract lives in the module’s folder, next to the code, and is reviewed together with any change to the public interface. Generated reference documentation can supply the signatures; the contract adds the promises that the signatures cannot express.

**Why it is needed.** Without a written contract, every public type is treated as part of the interface, and the owning team cannot refactor without breaking someone. Conversely, consumers make assumptions — about ordering, consistency or error behaviour — that the owner never intended to guarantee. Both problems surface later as coupling that nobody chose.

**Example.** The Payment module’s contract marks `authorize`, `capture` and `refund` as stable, states that each is idempotent per `payment_attempt_id`, lists `PaymentAuthorized` and `PaymentFailed` as published events and marks a new `listAttempts` view as experimental. When Ordering’s developers asked to use `listAttempts` in production, the contract made the conversation explicit: Payment stabilized the view first, with a contract test, before Ordering depended on it.

> [!WARNING]
>
> ### Common Pitfall
>
> Exposing the repository. The Ordering module makes `OrderRepository` public “for convenience”, and other modules load and modify orders directly. The aggregate’s invariants (<a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a>) are bypassed, and every schema change breaks other modules. Expose operations and views, never persistence.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a concept used by several modules is represented.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Shared kernel type | Concept is general, stable and must be identical | No duplication; changes need agreement of all users |
> | Separate type per module | Meanings or reasons for change differ | Independent evolution; translation at boundaries |
> | Owned by one module, read by others through its interface | One module is the authority for the concept | Clear authority; dependency on the owner’s interface |

<a id="sec-enforcing-boundaries"></a>

## 6.3 Enforcing Boundaries

Module boundaries erode one convenient shortcut at a time. Enforcement turns the boundary from an intention into a property the build checks. <a href="#fig-6-3">Figure 6.3</a> shows the enforcement mechanisms from weakest to strongest.



<a id="fig-6-3"></a>

![Boundary enforcement mechanisms from convention to separate deployment](../../assets/diagrams/rendered/ch06-enforcement.png)

*Figure 6.3: Boundary enforcement mechanisms from convention to separate deployment*



<a id="sec_6_3_1"></a>

### 6.3.1 Language and Build Mechanisms

**Definition.** Language and build mechanisms enforce module boundaries through the compiler, the module system or the build tool, so that a forbidden dependency does not compile or link.

**Purpose.** They make violations impossible rather than merely detectable, and they give developers immediate feedback in the editor.

**What it includes.** Visibility modifiers, such as package-private or internal, so that only the public interface is accessible outside the module. Language module systems that export only declared packages. Separate build projects or libraries per module, with dependencies declared explicitly and cycles rejected by the build tool. Separate public API projects or packages, so that a module’s consumers depend on its contract only. The available mechanisms vary by language and ecosystem; <a href="#tbl-6-1">Table 6.1</a> compares the general categories.

<a id="tbl-6-1"></a>



Table 6.1: Mechanisms for enforcing module boundaries

| Mechanism | Prevents | Strength | Cost |
|:---|:---|:---|:---|
| Naming and folder conventions | Nothing automatically | Weak | None |
| Visibility modifiers | Access to internal types | Medium | Low; some languages lack fine-grained visibility |
| Language module system | Access to non-exported packages | Strong | Moderate setup; ecosystem support varies |
| Separate build units | Undeclared and cyclic dependencies | Strong | More build configuration; slower builds if overused |
| Architecture tests | Any rule that can be expressed on the dependency graph | Strong for stated rules | Rules to write and maintain |
| Separate deployment | All in-process access | Strongest | Costs of distribution |



**Why it is needed.** Conventions are broken under deadline pressure, usually by someone who did not know the convention existed. Mechanisms enforced by tools hold regardless of who is changing the code.

<a id="sec_6_3_2"></a>

### 6.3.2 Architecture Tests and Dependency Rules

**Definition.** Architecture tests are automated tests that analyze the code’s dependency graph and fail when it violates stated rules, such as “no module may access another module’s internal package”.

**Purpose.** They enforce rules that the language cannot, and they document the architecture as executable specifications that run in every build (<a href="ch05-domain-centric-architectures.md#sec-architecture-code-mapping">Section 5.6</a>).

**What it includes.** Rules for module isolation, allowing dependencies only on other modules’ public interfaces; rules for allowed module-to-module dependencies, such as a dependency matrix; rules forbidding cycles; rules for layering inside each module; and rules for data access, such as no module reading another’s tables. Tools exist for most ecosystems that express such rules as unit tests or as configuration for a dependency checker. Existing violations can be recorded in an allow-list that may only shrink, so that the rules can be introduced in a legacy codebase without a big-bang cleanup.

**Why it is needed.** Many important boundaries, such as which modules may talk to which, cannot be expressed through visibility alone. Architecture tests close that gap and make the module map in the documentation impossible to contradict silently.

<a id="sec_6_3_3"></a>

### 6.3.3 Measuring Modularity

**Definition.** Modularity metrics quantify coupling, cohesion and dependency structure, so that the health of module boundaries can be tracked over time.

**Purpose.** They show trends, highlight the modules that most need attention and give objective evidence when proposing a restructuring.

**What it includes.** Afferent and efferent coupling per module, instability and abstractness, and distance from the main sequence (Sections <a href="ch02-design-principles.md#sec_2_2_4">2.2.4</a> and <a href="ch02-design-principles.md#sec-component-principles">2.5</a>); the number of cross-module dependencies and of cycles; change coupling from version control, which shows modules that change together even without code dependencies; the size of public interfaces; and the number of allow-listed violations. Metrics are indicators, not goals: a module may legitimately sit away from the main sequence, and targets on metrics invite gaming.

**Why it is needed.** Modularity degrades slowly, one dependency at a time. Without measurement, the team sees the cumulative effect only when changes have become slow, at which point the repair is large.

<a id="sec_6_3_4"></a>

### 6.3.4 Introducing Boundaries into an Existing Codebase

**Definition.** Introducing boundaries is the incremental process of turning an unstructured codebase into enforced modules without stopping feature work.

**Purpose.** Most teams do not start with a clean modular design. This process lets them reach one step by step, with each step delivering value and reducing risk.

**What it includes.** Drawing the target module map first, from capabilities and change history. Moving code into module folders or packages without changing behavior, using automated refactoring. Measuring the current violations against the target map and recording them on an allow-list. Adding architecture tests that fail on any new violation. Then reducing the list, starting with the violations that cause the most change coupling, by introducing interfaces, moving code to its owning module or replacing direct table access with queries through the owner. Data is usually separated last, first by assigning table ownership on paper, then by moving tables into per-module schemas and removing cross-module joins.

**Why it is needed.** Big-bang restructurings of large codebases are risky, take longer than planned and compete with feature work until they are cancelled. An incremental path with enforcement at each step makes progress visible and prevents the codebase from sliding back.

**Example.** The checkout’s modular monolith uses separate build projects for each module’s API and implementation, so that the Customer implementation cannot reference Ordering internals. Architecture tests check an allowed-dependency matrix and forbid cross-schema queries. When the rules were introduced, forty-two existing violations were placed on an allow-list; the build fails if the list grows, and the list reached zero within three months.

> [!WARNING]
>
> ### Common Pitfall
>
> Turning off the check to meet a deadline. A violation is added “temporarily”, the rule is disabled, and nobody re-enables it. Within months, the boundary has dozens of exceptions. Use an allow-list that may only shrink, and treat any growth as a design discussion rather than a build fix.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the primary enforcement mechanism for module boundaries.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Separate build units per module | Ecosystem supports it well; modules are stable | Compile-time enforcement; more build configuration |
> | Architecture tests in one build unit | Fine-grained or evolving rules; legacy codebase | Flexible and incremental; violations found at test time, not in the editor |
> | Both: build units for module isolation, tests for finer rules | Medium to large codebase with several teams | Strongest protection; two mechanisms to maintain |

<a id="sec-module-communication"></a>

## 6.4 Communication and Data Between Modules

Modules must collaborate, and how they do so decides how coupled they remain. The two questions are how one module asks another to act or to answer, and how data that one module owns becomes available to another. <a href="#fig-6-4">Figure 6.4</a> shows the options.



<a id="fig-6-4"></a>

![Communication and data access between modules](../../assets/diagrams/rendered/ch06-communication.png)

*Figure 6.4: Communication and data access between modules*



<a id="sec_6_4_1"></a>

### 6.4.1 Synchronous Calls Between Modules

**Definition.** A synchronous call is a direct, in-process invocation of another module’s public interface, in which the caller waits for the result.

**Purpose.** It is the simplest form of collaboration and the right one when the caller needs an answer to continue, such as a price before an order can be placed.

**What it includes.** Calls only to the other module’s public interface; dependency direction chosen so that more stable modules do not depend on less stable ones (<a href="ch02-design-principles.md#sec-component-principles">Section 2.5</a>); avoiding cycles, sometimes by introducing an interface owned by the caller and implemented by the callee (dependency inversion between modules); treating the call as if it might one day be remote, by avoiding chatty sequences and passing coarse-grained requests; and transactions that span modules only when the modules are deliberately kept together in one deployable unit.

**Why it is needed.** Synchronous calls are easy to write and easy to overuse. Designing them deliberately keeps dependencies acyclic and keeps the option open to extract a module later without redesigning every interaction.

<a id="sec_6_4_2"></a>

### 6.4.2 Events Between Modules

**Definition.** An in-process event is a notification published by one module that something has happened, delivered to any modules that have subscribed, without the publisher knowing them.

**Purpose.** Events invert the dependency: the publisher does not depend on its subscribers. They suit reactions that the publisher does not need to wait for, such as sending a confirmation when an order is confirmed.

**What it includes.** Event types in the publisher’s public interface; an in-process dispatcher or mediator; a decision on whether subscribers run in the same transaction as the publisher, which gives consistency and couples failure, or after commit, which isolates failure and needs an outbox (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>) if delivery must be guaranteed; idempotent subscribers; and the same event schemas that would be used if the subscriber later became a separate service.

**Why it is needed.** Without events, the publishing module accumulates calls to every interested module, and each new reaction requires changing the publisher. Events let reactions be added without touching the source of the change.

<a id="sec_6_4_3"></a>

### 6.4.3 Data Ownership and Access

**Definition.** Data ownership assigns each table, schema or store to exactly one module, which is the only module that may write it and, in the strict form, the only one that may read it.

**Purpose.** It makes each module’s data an internal detail that can change without coordination, which is what allows modules to evolve and to be extracted.

**What it includes.** A schema or table prefix per module, with database permissions that reject access from other modules where possible; access by other modules through the owner’s query interface; read models or replicated data, kept up to date by events, when another module needs data for its own queries at high volume; no foreign keys across module boundaries, using identifiers instead; and reporting needs served through a dedicated read store or exports rather than direct joins across modules. <a href="ch10-data-design.md#sec-data-design">Chapter 10</a> covers data design inside a module and read models in depth.

**Why it is needed.** Shared tables are the most common way that module boundaries fail. Two modules that query each other’s tables are coupled through the schema regardless of how clean their code interfaces look, and neither can change its data model or move to another store alone.

<a id="sec_6_4_4"></a>

### 6.4.4 Consistency Across Modules

**Definition.** Cross-module consistency is the guarantee, or the lack of one, that related changes in two modules’ data are applied together.

**Purpose.** It makes explicit which business operations need atomic updates across modules and which can tolerate a delay, because that choice decides both the coupling between modules and the cost of any later extraction.

**What it includes.** Identifying operations that change data in more than one module, and asking whether the business needs them atomic or whether a short delay is acceptable. When the modules share a database, a single local transaction is possible and simple, but it couples the modules’ fate and must be undone before either is extracted. The alternative is one transaction per module, with consistency reached through events and, where a step can fail after an earlier one succeeded, a compensating action. In both cases, the aggregate rule of <a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a> applies inside each module: one transaction changes one aggregate, and invariants that span modules are business processes, not database constraints.

**Why it is needed.** Cross-module transactions are convenient in a monolith and invisible in code review. They accumulate until no module can be separated from its neighbors, and they hide business decisions about what happens when one step fails.

Modules can communicate in several ways, each with a different strength of coupling.

<a id="tbl-6-2"></a>



Table 6.2: Communication mechanisms between modules

| Mechanism | Coupling | Consistency | Typical use |
|:---|:---|:---|:---|
| In-process call through a public interface | Interface and call time | Immediate, same transaction possible | Most queries and commands between modules |
| In-process events | Event contract only | Immediate or after commit | Reactions that the sender should not know about |
| Shared read-only view | Schema of the view | As fresh as the view | Reporting and lookups across modules |
| Shared tables | Full schema | Immediate | Avoid: it dissolves the boundary |



**Example.** In the checkout, Ordering calls Pricing synchronously through `quotePrice` because it needs the price to place an order. Ordering publishes `OrderConfirmed`, to which Notification and Loyalty subscribe after commit through the outbox. Customer service screens need order history with customer names; instead of joining Ordering and Customer tables, a read model owned by the support module is updated from both modules’ events.

<a id="sec_6_4_5"></a>

### 6.4.5 Queries Across Modules

**Definition.** A cross-module query is a read that needs data owned by more than one module, such as an order list showing customer names and payment status. Answering it without breaking data ownership means composing the data through module interfaces or from a read model that each owner feeds.

**Purpose.** Reads that span modules are the most common reason for reintroducing joins across schemas. Having explicit options for them keeps ownership intact without making the screen or report impossible to build.

**What it includes.** Three main options. *Composition at the caller*: the query calls each module’s view and combines the results in memory, which is simple and always current but costs several calls and works poorly for large result sets, sorting or filtering across modules. *A read model fed by events*: a dedicated component subscribes to the owners’ events and maintains a denormalized table for the query, which is fast and scalable but eventually consistent and one more thing to rebuild when it breaks (<a href="ch10-data-design.md#sec-cqrs">Section 10.4</a>). *A reporting store*: owners publish or replicate their data to a separate store for analytics, where cross-module joins are allowed because nothing writes back. The choice depends on volume, freshness and whether the query filters or sorts on data from several modules. In every case the owning module defines what it exposes; the consumer never reads the owner’s tables directly.

**Why it is needed.** Without a recognized pattern for cross-module reads, the first report or support screen that needs them is built with a direct join “just for reads”. The join couples schemas as strongly as a write would, and it is usually discovered only when the owner renames a column or moves a table.

**Example.** The checkout’s support screen needed orders with customer names and payment status, filtered by any of the three. Composition was too slow for the filters, so the team built a support read model that subscribes to `OrderAccepted`, `OrderConfirmed`, `PaymentFailed` and `CustomerChanged`. It is up to two seconds behind the source modules, which the support team accepted and the screen states.

> [!WARNING]
>
> ### Common Pitfall
>
> The reporting join. A dashboard query joins five modules’ tables, and from then on none of those tables can change without breaking it. Serve reporting from a read model or a separate analytical store fed by events or exports, so that the modules keep ownership of their schemas.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a module obtains data owned by another module.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Query the owner’s interface | Low volume; fresh data required | Simple and consistent; runtime dependency on the owner |
> | Local read model updated by events | High volume or different query shape; staleness acceptable | Independent and fast; eventual consistency and extra data |
> | Direct table access | Never across module boundaries, except as a recorded, temporary exception | Fast to build; couples schemas and blocks extraction |

<a id="sec-module-granularity"></a>

## 6.5 Granularity: Splitting and Merging Modules

Modules, like services, can be too large or too small. <a href="ch04-architectural-styles.md#sec-microservices-serverless">Section 4.6</a> introduced granularity disintegrators and integrators for services; the same forces apply to modules inside one deployable unit, with lower stakes because no network is involved. <a href="#fig-6-5">Figure 6.5</a> shows how the forces lead to splitting, merging or extracting a module.



<a id="fig-6-5"></a>

![Module granularity decisions: split, merge or extract](../../assets/diagrams/rendered/ch06-granularity.png)

*Figure 6.5: Module granularity decisions: split, merge or extract*



<a id="sec_6_5_1"></a>

### 6.5.1 When to Split a Module

**Definition.** Splitting a module divides it into two or more modules with separate interfaces and data, because parts of it change, are owned or must behave differently.

**Purpose.** It restores cohesion when a module has grown to hold several capabilities, and it allows different teams or different rules to apply to each part.

**What it includes.** Disintegrator signals: parts of the module that change for different reasons or at different rates; parts owned in practice by different people; a size beyond what one team can hold in mind; internal clusters with few dependencies between them, visible in the code’s dependency graph; and different quality needs, such as one part with strict security rules. The split itself follows a sequence: identify the cluster, define its interface, move code behind the interface, separate its data into its own schema, and only then enforce the new boundary.

**Why it is needed.** Large modules become the monoliths of the modular monolith. Splitting them along their natural seams keeps the benefits of modularity as the system grows.

<a id="sec_6_5_2"></a>

### 6.5.2 When to Merge Modules

**Definition.** Merging modules combines two or more modules into one, because the boundary between them costs more than it protects.

**Purpose.** It removes boundaries that force frequent coordinated changes, chatty interactions or cross-module transactions, which are signs that the parts belong together.

**What it includes.** Integrator signals: most changes touch both modules; a use case needs many calls between them or a transaction that spans them; they share a large amount of data with strong relationships; or their interfaces mainly forward to each other. Merging also applies when a split was made too early, before the domain was understood. The merged module keeps the stronger of the two interfaces and absorbs the other’s data.

**Why it is needed.** Teams that split eagerly end up with modules that cannot change independently and must always be released together. Merging is not a failure; it corrects a boundary to match the domain.

<a id="sec_6_5_3"></a>

### 6.5.3 Preparing a Module for Extraction

**Definition.** Preparing for extraction means making a module’s boundary strong enough that the module could be moved into a separate deployable service with changes only at its edges.

**Purpose.** It keeps distribution an option that can be exercised cheaply when a characteristic, such as independent scaling, requires it, without paying the cost of distribution in advance.

**What it includes.** An interface with coarse-grained operations and serializable types; no shared transactions with other modules, or a plan for replacing them with sagas or eventual consistency; events defined with schemas that could cross a network; data in its own schema with no cross-module joins or foreign keys; configuration and secrets that belong to the module; and observability that identifies the module’s own operations. Extraction itself, including routing traffic and migrating data, is covered in <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a>.

**Why it is needed.** Extractions fail or drag on when the module was entangled with others through shared tables, transactions and fine-grained calls. Preparing the boundary turns a risky migration into a mostly mechanical one.

<a id="sec_6_5_4"></a>

### 6.5.4 Modules Inside a Service

**Definition.** Internal modularity is the division of a single deployable service into modules with the same kind of boundaries, interfaces and enforcement used in a modular monolith.

**Purpose.** It keeps a service understandable as it grows and lets it be split later along an existing seam. A service is not automatically small or cohesive because it is deployed on its own.

**What it includes.** Modules inside the service for its sub-capabilities, such as order placement, order history and returns within an ordering service; the service’s external API composed from those modules’ interfaces; one schema per module within the service’s database where the modules have distinct data; and the same architecture tests as in a monolith, scaled to the service. A service that contains only one capability needs no internal modules beyond its domain-centric structure (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>); one that contains several does.

**Why it is needed.** Services grow. A service that started with one capability gains a second and a third, and without internal boundaries it becomes a small monolith with the coupling problems of a large one. Internal modules preserve the option to split the service when its parts diverge.

**Example.** The checkout’s Catalogue module had grown to include product data, search and recommendations. Its search and recommendation code changed weekly, product data monthly, and the three had different owners. The team split it into Product, Search and Recommendations modules. Meanwhile, Cart and Pricing, which were always changed together and called each other dozens of times per request, were merged. Search was prepared for extraction because its load profile differed sharply from the rest of the system, and it was extracted a quarter later.

> [!WARNING]
>
> ### Common Pitfall
>
> Splitting by anticipated scale rather than by evidence. A team creates fifteen small modules on the first day, guessing at future boundaries. The domain is not yet understood, half the boundaries are wrong, and correcting them is harder than drawing them later. Start with fewer, larger modules and split along seams that the change history reveals.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide what to do with a module that no longer fits.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Split into modules | Disintegrators dominate within one deployable unit | Better cohesion and ownership; more interfaces to maintain |
> | Merge with a neighbor | Integrators dominate; changes and transactions span both | Simpler collaboration; a larger module to keep cohesive |
> | Prepare and extract as a service | Different scaling, deployment or fault-isolation needs | Independent operation; costs of distribution (<a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a>) |

<a id="sec-modularity-worked-example"></a>

## 6.6 Worked Example — Building the Checkout’s Modular Core

*In practice:* After the style decision of <a href="ch04-architectural-styles.md#sec-styles-worked-example">Section 4.8</a>, the checkout team had to turn “a modular monolith for Cart, Order and Payment” into concrete modules, interfaces and rules.

**Boundaries.** The team ran an event-storming session (<a href="ch08-strategic-ddd.md#sec-collaborative-modeling">Section 8.5</a>) and analyzed a year of change history. It chose four modules for the core: Cart and Pricing, merged because they always changed together; Ordering; Payment; and Customer. Notification and Loyalty were separate quanta reached by events.

**Interfaces and data.** <a href="#tbl-6-3">Table 6.3</a> records the interface and data decisions for each module.

<a id="tbl-6-3"></a>



Table 6.3: Module interfaces, events and data in the checkout core

| Module | Public interface | Publishes | Owns |
|:---|:---|:---|:---|
| Cart and Pricing | `addItem`, `quotePrice`, `checkoutCart` | `CartCheckedOut` | `cart` schema, price lists |
| Ordering | `placeOrder`, `cancelOrder`, `getOrderSummary` | `OrderAccepted`, `OrderConfirmed`, `OrderRejected` | `ordering` schema |
| Payment | `authorize`, `capture`, `refund` | `PaymentAuthorized`, `PaymentFailed` | `payment` schema, attempt records |
| Customer | `getCustomerProfile` | `CustomerChanged` | `customer` schema |



**Collaboration.** Ordering calls Pricing synchronously for a final quote and drives Payment through an orchestrator inside Ordering, which sends `AuthorizePayment` and `CapturePayment` as commands on the broker’s queues even though both modules run in one unit, because the payment steps must be ordered, visible and able to survive a restart (<a href="ch04-architectural-styles.md#sec-event-driven-space-based">Section 4.5</a>). The orchestrator stores `payment_attempt_id` with the order so that retries are idempotent. Payment and Ordering run in separate transactions even though they share a database, so that Payment could be extracted without redesigning the flow.

**Enforcement.** Each module has an API project and an implementation project. Architecture tests enforce the dependency matrix (Ordering may depend on Pricing and Payment APIs; nothing depends on Ordering’s implementation), forbid cycles and forbid cross-schema queries. Each module has its own database user with rights only on its schema.

**Contracts and queries.** Each module’s folder contains a contract in the form of <a href="../appendices/appendix-f-templates.md#sec_f_2">Appendix F.2</a>, reviewed with every change to its `api` project. Two cross-module reads needed attention during the migration. The order confirmation page needed customer and payment details; it used composition through the three modules’ views, because it reads one order at a time. The finance export needed all orders with their payments for a month; it moved to the reporting store, where joins are allowed, and the last cross-schema query in the core disappeared with it (<a href="#sec_6_4_5">Section 6.4.5</a>).

**Testing.** Each module has a test suite that drives it only through its API project, against a containerized instance of its own schema. Ordering’s suite uses fakes for Pricing and Payment that are checked against those modules’ contract tests, so that a change to Payment’s interface fails Payment’s build before it can break Ordering. Three end-to-end tests cover the full checkout flow.

**Migration.** The core did not start clean. The team moved code into module folders in one refactoring week, recorded 117 violations on an allow-list and then spent roughly ten percent of each iteration reducing it. Shared tables were assigned owners on paper in the first month; the `orders` and `payments` tables were moved into separate schemas in the third month, after the last cross-module join had been replaced by a query through Ordering’s interface.

**Alternatives considered.** The decision record for the core’s structure kept two rejected options. Organizing the core by technical layers, with one controller, service and repository package each, was the existing structure and was rejected because change history showed that features cut across all three layers and most packages. Making each of the four modules a separate service from the start was rejected for the reasons of <a href="ch04-architectural-styles.md#sec-styles-worked-example">Section 4.8</a> and because the change-history analysis showed that Cart and Pricing were not yet stable enough as separate boundaries. A shared schema with database views per module was tried for two weeks as a shortcut; it was abandoned because the views hid joins that the architecture tests could not see, and the team moved to separate schemas with their own database users instead.

**Figures behind the boundaries.** The change-history analysis that shaped the modules used twelve months of commits. Cart and Pricing changed together in seventy-one percent of commits that touched either, which is why they were merged. Ordering and Payment changed together in eighteen percent, low enough to separate them, with the orchestrator as the planned point of contact. Customer was touched by only four percent of commits and was kept small. The team recorded these figures in the module map, so that the next review of the boundaries could compare new history with the original evidence rather than with memory.

**Ownership.** The two teams of <a href="ch04-architectural-styles.md#sec-styles-worked-example">Section 4.8</a> divided the modules by context: the ordering team owns Ordering, Payment and Customer, and the catalogue team owns Cart and Pricing together with the Catalogue service. Each module’s contract names its owning team, and the code-owner file routes changes to a module’s `api` project to that team for review. Changes inside a module’s implementation need only the owning team’s review, which kept most reviews within one team and made a cross-team review a signal that a boundary might be in the wrong place.

**Result after six months.** The share of commits touching a single module was eighty-three percent. Two new payment methods were added inside Payment without changes elsewhere. One violation was attempted, a support screen querying the `ordering` schema directly; the database permission rejected it in the test environment, and the team built a support read model instead. The team’s main lesson was that data separation took longer than code separation and should be planned from the start, not left for the end.

> [!NOTE]
>
> ### Review Checklist — Modularity
>
> - Each module is named for a business capability and has one owning team.
> - Each module exposes a small interface of operations, views and events, and never its persistence.
> - Each table or schema belongs to exactly one module, with no cross-module joins or foreign keys.
> - Module boundaries are enforced in the build, with any exceptions on an allow-list that only shrinks.
> - The module dependency graph is acyclic and matches the documented map.
> - Change locality and coupling are measured and reviewed periodically.
> - Each module has a written contract that marks what is stable and states its consistency guarantees.
> - Reads that span modules use composition, a read model or a reporting store, never another module’s tables.
> - Modules likely to be extracted avoid shared transactions and fine-grained calls.

<a id="sec_6_7"></a>

## 6.7 Chapter Review

<a id="sec_6_7_1"></a>

### 6.7.1 Key Takeaways

- A module boundary decides which changes stay local; draw it around business capabilities or bounded contexts and check it against change history.
- A good module interface is narrow, deep, stable and expressed in the module’s own business terms; shared kernels and common code are exceptions to keep small.
- Boundaries erode one shortcut at a time unless the build enforces them, through separate build units, architecture tests or both.
- Modules collaborate through calls, events and owned data; another module’s data is read through its owner’s interface or a local read model, never by direct table access.
- Split a module when its parts change for different reasons, merge modules that always change together, and prepare a module for extraction before it becomes a service.

<a id="sec_6_7_2"></a>

### 6.7.2 Review Questions

1.  Which signals tell you that a module boundary is in the wrong place (<a href="#sec-modules-boundaries">Section 6.1</a>)?
2.  When is a shared kernel type the right way to represent a concept used by several modules, and when should one module own it (<a href="#sec-module-interfaces">Section 6.2</a>)?
3.  How would you introduce enforced boundaries into an existing code base that already has many violations (<a href="#sec-enforcing-boundaries">Section 6.3</a>)?
4.  In <a href="#sec-modularity-worked-example">Section 6.6</a>, why were Cart and Pricing merged into one module, and why did Ordering drive Payment through commands on queues even though both run in one deployable?

<a id="sec_6_8"></a>

## 6.8 Further Reading

<!-- library:further-reading ch06 -->

- Ford, N., Richards, M., Sadalage, P. and Dehghani, Z. *Software Architecture: The Hard Parts*. O’Reilly Media, 2021. Granularity disintegrators and integrators, data ownership and decomposition.
- Richards, M. and Ford, N. *Fundamentals of Software Architecture*. O’Reilly, 2020. Modularity, cohesion, coupling and connascence measures, and the modular monolith.
- Martin, R. C. *Clean Architecture*. Prentice Hall, 2017. Component cohesion and coupling principles and the stable dependencies principle.
- Parnas, D. L. “On the Criteria To Be Used in Decomposing Systems into Modules”. *Communications of the ACM*, 1972. The origin of information hiding as the criterion for module boundaries.

<!-- /library -->

- *Solutions Architecture Handbook*, [Section 11.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_1): decomposition at solution level.

---

← [5. Domain-Centric Architectures](ch05-domain-centric-architectures.md) · [Contents](../../README.md) · [7. Design Patterns in Architectural Context](ch07-design-patterns.md) →
