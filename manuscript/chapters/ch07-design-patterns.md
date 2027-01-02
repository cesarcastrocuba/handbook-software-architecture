← [6. Modularity](ch06-modularity.md) · [Contents](../../README.md) · [8. Strategic Domain-Driven Design](ch08-strategic-ddd.md) →

<a id="sec-design-patterns"></a>

# 7. Design Patterns in Architectural Context

A design pattern is a named solution to a recurring problem in a context, with known consequences. Patterns are the vocabulary in which architecture becomes code: a style says “domain-centric”, and patterns such as repository, unit of work, remote facade and reactor say how. This chapter does not repeat the pattern catalogues; it selects the patterns that carry architectural weight, groups them by the decision they serve, and explains when each one helps and when it harms. It covers object design, domain logic, data source, distribution, and concurrency and event-handling patterns.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A team is choosing how to organize business logic or data access in a new component.
> - A code review finds patterns applied by habit, and the team wants to check whether they fit.
> - A component must handle many concurrent connections or long-running work, and the team is choosing a concurrency structure.
> - A local design is being exposed remotely and the team needs to decide what crosses the boundary.

> [!TIP]
>
> ### Key Takeaway
>
> Use a pattern when its problem is present and its consequences are acceptable, and name it in the code so that others recognize it. The most consequential choices are how domain logic is organized and how it reaches data; make those per module, from the complexity of the rules, and keep the rest of the patterns as tools rather than goals.

<a id="sec-pattern-concepts"></a>

## 7.1 Patterns, Pattern Languages and Anti-Patterns

Patterns are useful because they compress experience into a name, a problem, a solution and a set of consequences. <a href="#fig-7-1">Figure 7.1</a> shows the levels at which patterns apply, from code to system.



<a id="fig-7-1"></a>

![Pattern levels from idioms to architectural styles](../../assets/diagrams/rendered/ch07-pattern-levels.png)

*Figure 7.1: Pattern levels from idioms to architectural styles*



<a id="sec_7_1_1"></a>

### 7.1.1 What a Pattern Is

**Definition.** A pattern describes a problem that recurs in a given context, the core of a solution to it, and the consequences of applying that solution, including its costs. The form originates in Christopher Alexander’s work on building architecture and was adopted in software by the Gang of Four catalogue (Gamma, Helm, Johnson and Vlissides) and the *Pattern-Oriented Software Architecture* series.

**Purpose.** Patterns let designers reuse solutions without reusing code, and let them discuss a design in a shared vocabulary. Saying “this is a repository with a unit of work” communicates a structure and its trade-offs in a few words.

**What it includes.** A name; the context in which the problem arises; the forces, competing concerns that the solution must balance; the solution, as a structure of roles rather than a fixed implementation; the consequences, positive and negative; and related patterns. Patterns exist at several levels: idioms within one language, design patterns among a few classes, architectural patterns that structure a subsystem, and styles that shape a whole system (<a href="ch04-architectural-styles.md#sec-architectural-styles">Chapter 4</a>).

**Why it is needed.** Without a shared vocabulary, every design discussion starts from first principles, and designers re-invent known solutions with their known flaws. Patterns make the experience of others available at the moment of decision.

<a id="sec_7_1_2"></a>

### 7.1.2 Pattern Languages

**Definition.** A pattern language is a set of patterns that work together, in which applying one pattern creates the context in which others become relevant.

**Purpose.** It guides a designer through a sequence of decisions rather than offering isolated solutions, and it shows which patterns compose well.

**What it includes.** Patterns connected by the problems each one leaves behind. For example, choosing a domain model for business logic (<a href="#sec-domain-logic-patterns">Section 7.3</a>) creates the problem of mapping objects to a database, which the data mapper and repository patterns address (<a href="#sec-data-source-patterns">Section 7.4</a>), which in turn creates the problem of tracking changes, which the unit of work addresses. Domain-driven design’s tactical patterns (<a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a>) and the enterprise application patterns of Fowler are pattern languages in this sense, as is the fourth volume of *Pattern-Oriented Software Architecture* for distributed systems.

**Why it is needed.** Isolated patterns are often combined badly, for example an active record with a rich domain model, which leaves persistence concerns in every domain object. A pattern language shows which combinations are coherent.

<a id="sec_7_1_3"></a>

### 7.1.3 Anti-Patterns and Pattern Misuse

**Definition.** An anti-pattern is a commonly used response to a recurring problem that is usually ineffective and has a better-known alternative. Pattern misuse is the application of a valid pattern where its problem is absent or its consequences are unacceptable.

**Purpose.** Naming anti-patterns makes harmful habits recognizable and discussable, and recognizing misuse prevents patterns from adding complexity without benefit.

**What it includes.** Architectural anti-patterns such as the big ball of mud, the distributed monolith and the anemic domain model when rich rules exist; code-level anti-patterns such as the god object and the service locator; and misuse such as a strategy with one implementation, a factory that only calls a constructor, or a generic repository that exposes every query. A practical test for misuse is to ask which force the pattern is balancing in this code; if no one can name the force, the pattern is decoration.

**Why it is needed.** Patterns are often applied to demonstrate skill or to follow a template, and the resulting indirection makes simple code hard to read. Treating patterns as answers to named problems keeps them useful.

<a id="sec_7_1_4"></a>

### 7.1.4 Making Patterns Visible in Code

**Definition.** Making patterns visible means naming, placing and documenting pattern roles so that readers recognize the pattern without reconstructing it from the code.

**Purpose.** A pattern communicates only if it is recognized. Visible patterns let a reader predict how a part of the code behaves, where related code lives and which changes are safe.

**What it includes.** Names that state the role, such as `PaymentGatewayAdapter`, `OrderRepository` or `TaxPolicyStrategy`, used consistently rather than everywhere; a predictable location for each role, for example adapters in the infrastructure package of each module; a short pattern map in the module documentation listing patterns, their locations and the forces they balance (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>); and, where the language supports it, annotations or marker types that architecture tests can check, such as “classes marked as domain may not depend on classes marked as adapter”. Names should describe the role in the domain first and the pattern second when both matter.

**Why it is needed.** Patterns hidden behind arbitrary names are rediscovered by every reader, and are often broken by a developer who did not see them. Visible roles make the design teachable and let tools enforce it.

**Example.** A code review in the checkout found a `PaymentStrategyFactory` that created the only payment strategy, a generic `IRepository<T>` exposing arbitrary queries on every entity, and a domain `Order` class with no behavior. The team removed the factory, replaced the generic repository with an `OrderRepository` whose methods named the queries the use cases needed, and moved state-transition rules into `Order`. Each change was justified by naming the force involved, or its absence.

> [!WARNING]
>
> ### Common Pitfall
>
> Pattern-first design. A team starts from a list of patterns to use and looks for places to apply them. The code fills with abstractions that balance no actual force. Start from the problem, and introduce a pattern when the code shows the force it addresses.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide when to introduce a pattern.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Up front | The force is known and costly to retrofit, such as a port to an external provider | Structure ready when needed; risk of speculative indirection |
> | When the force appears | The force is uncertain or the code is young | No speculative complexity; refactoring needed later |
> | Never | Simple code meets the need and no force is present | Least indirection; revisit if forces appear |

<a id="sec-object-patterns"></a>

## 7.2 Object Design Patterns

The Gang of Four patterns operate among a few classes, but several of them recur at architectural boundaries, where they decide how parts of the system are connected, varied and decoupled. <a href="#fig-7-2">Figure 7.2</a> groups those patterns by the architectural role they play.



<a id="fig-7-2"></a>

![Object design patterns grouped by architectural role](../../assets/diagrams/rendered/ch07-object-patterns.png)

*Figure 7.2: Object design patterns grouped by architectural role*



<a id="sec_7_2_1"></a>

### 7.2.1 Patterns at Boundaries: Adapter, Facade and Proxy

**Definition.** Adapter converts one interface into another that clients expect; facade provides a simplified interface to a set of components; proxy stands in for another object and controls access to it.

**Purpose.** They are the main tools for connecting parts of a system without coupling them. Ports and adapters (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>) are built from adapters; module interfaces (<a href="ch06-modularity.md#sec-modularity">Chapter 6</a>) are usually facades; remote stubs, caches and access controls are proxies.

**What it includes.** An adapter translating a payment provider’s client library into the `PaymentAuthorization` port; a facade exposing a module’s use cases while hiding its internals; a proxy adding caching, lazy loading, logging or authorization in front of an object with the same interface. The key design rule is the direction of ownership: the interface belongs to the side that must stay stable, usually the domain or the consumer, and the adapter or proxy depends on it.

**Why it is needed.** Every boundary needs something that translates, simplifies or controls. Using these well-known structures, and naming them, makes boundaries recognizable and keeps translation code out of business logic.

<a id="sec_7_2_2"></a>

### 7.2.2 Patterns for Variation: Strategy, Template Method and Decorator

**Definition.** Strategy encapsulates interchangeable algorithms behind one interface; template method defines the skeleton of an algorithm and lets subclasses fill in steps; decorator adds behavior to an object by wrapping it with an object of the same interface.

**Purpose.** They let behavior vary without changing the code that uses it, which is the open–closed principle (<a href="ch02-design-principles.md#sec-solid">Section 2.4</a>) applied at the points where variation is known to occur.

**What it includes.** Strategy for policies that vary by market, customer or configuration, such as tax calculation or discount rules; template method for fixed workflows with variable steps, used sparingly because inheritance couples the steps to the skeleton; decorator for cross-cutting additions such as retries, metrics or caching around a port, composed in the composition root (<a href="ch02-design-principles.md#sec-dependency-management">Section 2.6</a>). In languages with first-class functions, strategy and decorator are often plain functions and higher-order functions rather than classes.

The same patterns organize model-backed code. A strategy chooses the model for a request, such as the smallest model that meets the evaluation thresholds and a larger one only for the cases that need it, and decorators around the model port add redaction before the call, caching, deadlines and the cost and version telemetry of each call, so that the adapter itself only translates between the task and one provider (Sections <a href="ch25-ai-in-software-architecture.md#sec_25_1_1">25.1.1</a> and <a href="ch25-ai-in-software-architecture.md#sec_25_2_2">25.2.2</a>).

**Why it is needed.** Without a structure for variation, each new variant adds a conditional branch to existing code, and the code that knows about all variants becomes the most frequently changed and most fragile part of the system.

<a id="sec_7_2_3"></a>

### 7.2.3 Patterns for Decoupling: Observer, Command and Mediator

**Definition.** Observer lets objects subscribe to notifications from a subject without the subject knowing them; command turns a request into an object that can be queued, logged or undone; mediator centralizes interaction between objects so that they do not refer to each other directly.

**Purpose.** They reduce direct dependencies between collaborators. At architectural scale they become domain events (observer), command handlers and message-based use cases (command), and in-process dispatchers or orchestrators (mediator).

**What it includes.** Observer for reactions such as “order confirmed” without the order knowing who reacts; command objects for use-case requests that pass through validation, authorization and logging pipelines; mediator for coordinating several components in a workflow. Each trades direct, traceable calls for indirection, so the flow is harder to follow in code and needs tracing and naming conventions to stay understandable.

**Why it is needed.** Components that call each other directly form dense graphs that are hard to change. These patterns introduce controlled indirection where decoupling is worth its cost to readability.

<a id="sec_7_2_4"></a>

### 7.2.4 Creational Patterns and the Composition Root

**Definition.** Creational patterns, such as factory method, abstract factory and builder, control how objects are created; the composition root is the single place where an application’s object graph is assembled (<a href="ch02-design-principles.md#sec-dependency-management">Section 2.6</a>).

**Purpose.** They keep knowledge of concrete classes out of the code that uses them, so that implementations can be chosen by configuration, environment or test without changing that code.

**What it includes.** A composition root per deployable unit that constructs adapters, repositories and services and wires them together, by hand or through a dependency injection container; factories only where objects must be created during execution with run-time information, such as a payment adapter chosen per order by provider; builders for objects with many optional parts, especially in tests; and domain factories for aggregates whose creation enforces rules (<a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a>). Singletons as a global access pattern are avoided; a single instance is a lifetime decision made in the composition root, not a property of the class.

**Why it is needed.** When construction is scattered, every class knows the concrete classes it depends on, and replacing one implementation means editing many files. Centralizing construction makes the dependency graph explicit and substitution cheap.

**Example.** The Order service uses an adapter for each payment provider behind the `PaymentAuthorization` port; a decorator adds a circuit breaker and metrics around that port; a strategy selects the tax calculator by market. Use cases are command objects handled by one handler each, and a pipeline adds validation and audit logging to all of them. The order publishes domain events through an in-process dispatcher, an observer at module scale.

<a id="sec_7_2_5"></a>

### 7.2.5 Patterns in Modern Languages

**Definition.** Many classic object design patterns describe structures that modern languages and frameworks now provide directly: first-class functions, closures, modules, generics, pattern matching, dependency injection containers and middleware pipelines. Recognizing a pattern in its modern form means seeing the force it balances even when no class carries its name.

**Purpose.** It keeps code simple. A strategy can be a function passed as an argument, a command can be a record handled by a function, an observer can be a callback registration, and a decorator can be a middleware step. Using the language feature removes boilerplate classes while keeping the design intent.

**What it includes.** Mapping common patterns to their lighter forms: strategy and template method to higher-order functions; command to immutable message records with handlers; observer to event emitters or reactive streams; decorator and chain of responsibility to middleware or pipeline behaviours; factory to constructor functions and the composition root; singleton to a single instance registered in the container rather than a global. Recognizing when the classic form is still better: when the variation carries state and several operations, when it must be discoverable through a named type, or when the team’s language lacks the feature. And naming the pattern in code or documentation even in its light form, so that readers recognize the intent (<a href="#sec_7_1_4">Section 7.1.4</a>).

**Why it is needed.** Applying the textbook class structure in a language that does not need it produces ceremony — interfaces with one method, classes with one function, factories that only call a constructor — which developers then copy as “the way patterns are done”. Conversely, developers who know only the light forms may miss that two callbacks are in fact a strategy that deserves a name and a test.

**Example.** The Order service’s use-case pipeline applies validation, authorization, transaction and audit as middleware steps around each command handler — the decorator and chain-of-responsibility patterns in the form the framework offers. Market-specific rounding rules, by contrast, remain a named `RoundingPolicy` strategy with several operations and its own tests, because each rule has state and three methods.

> [!WARNING]
>
> ### Common Pitfall
>
> An in-process mediator for everything. Every call between classes goes through a generic dispatcher, so that no code refers to any other directly. The flow can only be followed at run time, navigation in the editor stops working, and errors surface far from their cause. Use a mediator where decoupling is needed, and direct calls elsewhere.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how behavior varies at a known variation point.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Strategy (composition) | Several variants selected by data or configuration | Variants independent and testable; one more interface |
> | Template method (inheritance) | Fixed skeleton, few variable steps, one owner | Little code; subclasses coupled to the skeleton |
> | Conditional logic | Two stable variants unlikely to grow | Simplest; grows badly when variants multiply |

<a id="sec-domain-logic-patterns"></a>

## 7.3 Domain Logic Patterns

The most consequential pattern decision in a business component is how its domain logic is organized. Fowler’s *Patterns of Enterprise Application Architecture* names the main options; <a href="#fig-7-3">Figure 7.3</a> relates them to the complexity of the rules.



<a id="fig-7-3"></a>

![Domain logic patterns by complexity of business rules](../../assets/diagrams/rendered/ch07-domain-logic.png)

*Figure 7.3: Domain logic patterns by complexity of business rules*



<a id="sec_7_3_1"></a>

### 7.3.1 Transaction Script

**Definition.** A transaction script organizes business logic as procedures, one per request or use case, each of which reads data, applies the rules and writes the results.

**Purpose.** It is the simplest way to express logic that is mostly a sequence of steps with few interacting rules, and it is easy for any developer to read.

**What it includes.** One procedure per use case, often in an application service; direct use of a data gateway or queries; shared helper functions for common steps; and a transaction around each script. It suits create-read-update-delete components, integrations, reports and back-office functions with simple rules.

**Why it is needed.** Many components do not have rich business rules, and modeling them with objects adds indirection without benefit. A transaction script is honest about the shape of such logic. Its limit is duplication: when the same rules apply in many scripts, they are copied, and copies drift apart.

<a id="sec_7_3_2"></a>

### 7.3.2 Domain Model

**Definition.** A domain model organizes business logic as objects that combine data and behavior, each responsible for the rules that concern it, collaborating to carry out use cases.

**Purpose.** It handles complex, interacting rules by placing each rule with the data it governs, so that invariants are enforced in one place and new rules can be added without rewriting procedures.

**What it includes.** Entities and value objects with behavior; aggregates that protect invariants (<a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a>); domain services for rules that belong to no single object; a persistence approach that keeps the model free of database concerns, usually a data mapper with repositories (<a href="#sec-data-source-patterns">Section 7.4</a>); and a thin application layer that orchestrates use cases. A domain model requires more skill and more code than a transaction script, and repays it only when the rules are rich.

**Why it is needed.** In a component with many interacting rules, transaction scripts duplicate logic and lose track of invariants. A domain model concentrates the rules and makes them testable without a database.

<a id="sec_7_3_3"></a>

### 7.3.3 Table Module and Service Layer

**Definition.** A table module organizes logic as one class per database table that operates on sets of records; a service layer defines an application’s boundary as a set of operations that coordinate domain logic, transactions and responses.

**Purpose.** Table module suits environments built around record sets, where logic is moderately complex; service layer gives every domain-logic pattern a consistent entry point for clients.

**What it includes.** For table module, a class per table taking a record set and applying rules across it, a middle ground between script and domain model that is natural on platforms with strong record-set support. For service layer, an application service per use case or group of use cases that starts transactions, checks authorization, calls the domain logic and maps results. The service layer is the “application” ring of the domain-centric structures in <a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>, and it should stay thin when a domain model holds the rules.

**Why it is needed.** Without a service layer, presentation code coordinates domain logic directly, and transaction and authorization handling are repeated in every controller. Without a deliberate choice between script, table module and domain model, components drift into a mix of all three.

<a id="sec_7_3_4"></a>

### 7.3.4 Mixing and Migrating Domain Logic Patterns

**Definition.** Mixing domain logic patterns means using different patterns in different modules of one system; migrating means moving a module from one pattern to another as its rules change.

**Purpose.** It lets each module use the pattern its rules need, rather than imposing the most elaborate pattern everywhere or the simplest pattern where it no longer fits.

**What it includes.** A per-module decision, recorded in the module’s documentation, based on the number and interaction of its rules. Signals for migrating from transaction scripts to a domain model: the same rule appearing in several scripts, invariants checked inconsistently, and defects caused by one script forgetting a rule. The migration path: identify the entity whose rules are duplicated, move those rules into it one at a time behind the existing scripts, introduce a repository for it, and let the scripts become thin application services. Signals in the opposite direction, such as a domain model whose objects have no behavior, suggest simplifying to scripts.

**Why it is needed.** Systems contain both simple and complex modules, and their complexity changes over time. Treating the domain logic pattern as a per-module, revisable decision keeps each module’s structure in proportion to its rules.

**Example.** In the checkout, the Order module uses a domain model: order state transitions, payment attempts and cancellation rules interact, and the `Order` aggregate enforces them. The customer notification preferences component uses transaction scripts: each use case reads a record, changes a flag and saves it. Both expose a service layer of application services, so that adapters call them the same way.

> [!WARNING]
>
> ### Common Pitfall
>
> An anemic domain model with transaction-script logic. The team builds entity classes with only getters and setters and puts every rule in services. It pays the cost of a domain model, with mapping and repositories, and gets the structure of transaction scripts. Either move the rules into the objects, or choose transaction scripts openly.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a module’s domain logic is organized.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Transaction script | Simple rules, mostly sequential steps | Fast and readable; duplication as rules grow |
> | Table module | Moderate rules on a record-set-oriented platform | Natural fit for record sets; limited for complex invariants |
> | Domain model | Rich, interacting rules and long life | Rules in one place and testable; more design skill and mapping code |

<a id="sec-data-source-patterns"></a>

## 7.4 Data Source Patterns

Once the domain logic pattern is chosen, the next question is how that logic reaches the database. Data source patterns decide how much the domain knows about persistence. <a href="#fig-7-4">Figure 7.4</a> shows them ordered by how far they separate the two.



<a id="fig-7-4"></a>

![Data source patterns from tight to loose coupling with the database](../../assets/diagrams/rendered/ch07-data-source.png)

*Figure 7.4: Data source patterns from tight to loose coupling with the database*



<a id="sec_7_4_1"></a>

### 7.4.1 Gateways and Active Record

**Definition.** A table data gateway is an object that handles all access to one table; a row data gateway is an object per row that handles its own access; an active record is a domain object that carries both data and behavior and also saves and loads itself.

**Purpose.** These patterns give simple logic straightforward access to data. Gateways suit transaction scripts and table modules; active record suits domain objects whose structure closely matches the tables.

**What it includes.** For gateways, methods that execute queries and return records or simple objects, with SQL in one place per table. For active record, domain classes mapped one to one to tables, with `save`, `find` and `delete` methods, often generated or provided by a framework. Both keep persistence and logic close, which is fast to build and becomes awkward when the object model diverges from the table structure or when logic must be tested without a database.

**Why it is needed.** For components with simple rules, a full mapping layer is unnecessary overhead. These patterns provide just enough structure to keep SQL out of presentation code.

<a id="sec_7_4_2"></a>

### 7.4.2 Data Mapper and Repository

**Definition.** A data mapper moves data between objects and the database while keeping them independent of each other; a repository mediates between the domain and the data mappers through a collection-like interface for accessing aggregates.

**Purpose.** They allow a domain model to be designed for the business, not for the schema, and to be tested without a database. The repository gives the domain a vocabulary of retrieval that speaks its language, such as `findPendingPaymentsOlderThan`.

**What it includes.** A mapping layer, written by hand or provided by an object-relational mapper, that knows both the objects and the schema; repository interfaces defined by the domain, one per aggregate, with methods named for use-case needs; repository implementations in the infrastructure layer, as driven adapters (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>); and a clear policy on what repositories return, usually whole aggregates, with separate query services for read-only views. <a href="ch10-data-design.md#sec-data-design">Chapter 10</a> covers object-relational mapping in depth.

**Why it is needed.** Without a mapper, persistence concerns leak into domain objects, and the schema dictates the model. Without repositories, query logic spreads through the application and the domain depends on the data access technology.

<a id="sec_7_4_3"></a>

### 7.4.3 Unit of Work, Identity Map and Lazy Load

**Definition.** A unit of work tracks the objects changed during a business transaction and writes the changes together; an identity map ensures that each database record is loaded into only one object per transaction; lazy load defers loading related data until it is used.

**Purpose.** They make a data mapper practical: changes are committed consistently, duplicate objects for the same record are avoided, and large object graphs are not loaded unnecessarily.

**What it includes.** A unit of work scoped to one use case, started by the service layer and committed at its end; an identity map inside the unit of work; lazy loading for associations that are not always needed, with explicit eager loading for those that are, to avoid one query per item in a loop. Most object-relational mappers provide all three; the design decision is to scope them correctly and to know when they cause hidden queries.

**Why it is needed.** Without a unit of work, partial updates are written when a use case fails midway. Without awareness of lazy loading, a page that lists fifty orders issues fifty-one queries, which is a common cause of performance problems in otherwise well-structured systems.

The data source patterns differ in how much they separate domain objects from the database.

<a id="tbl-7-1"></a>



Table 7.1: Data source patterns compared

| Pattern | Domain and database | Fits | Main cost |
|:---|:---|:---|:---|
| Table data gateway | Separate; logic works on record sets | Transaction scripts over simple tables | Logic spread over scripts |
| Row data gateway | One object per row, without domain logic | Simple CRUD with some structure | Little room for rich behaviour |
| Active record | Domain object carries its own persistence | Domain logic close to the table structure | Domain tied to the schema |
| Data mapper with repository | Fully separate; mapper moves data | Rich domain models | More code and mapping effort |



**Example.** The Order module uses repositories over a data mapper, with `OrderRepository` defined in the domain and implemented in the persistence adapter. Each application service runs in one unit of work. The order-history page originally loaded orders and then each order’s lines lazily, producing one query per order; the team added a query service that returns `OrderSummary` views with a single query, leaving the aggregate repository for use cases that change orders.

<a id="sec_7_4_4"></a>

### 7.4.4 Query Objects and Specifications

**Definition.** A query object represents a database query as an object built from domain criteria rather than from SQL strings. A specification encapsulates a business rule that decides whether an object satisfies a condition, and can be combined with other specifications and, in some implementations, translated into a query.

**Purpose.** Both patterns keep query logic expressed in domain terms and in one place. They prevent repositories from growing a method for every combination of filters, and they let the same business condition be used both to check an object in memory and to select matching objects from storage.

**What it includes.** Query objects for read paths with many optional filters, such as searches and reports, often combined with a read model (<a href="ch10-data-design.md#sec-cqrs">Section 10.4</a>) rather than with the aggregate repository. Specifications for conditions that the business names — “eligible for free shipping”, “overdue for payment” — composed with *and*, *or* and *not*. A translation layer only where it pays for itself: translating specifications into queries automatically is powerful but couples the domain to the query technology, so many teams keep in-memory specifications in the domain and write equivalent queries in the adapter, with a test that checks both agree. And a limit on scope: repositories for aggregates keep a few intention-revealing methods; flexible querying belongs to read-side components.

**Why it is needed.** Repositories with dozens of `findBy…` methods and string-built queries are a common source of both duplication and injection risk. Business conditions copied into several queries drift apart, so that a customer sees “eligible” on one page and not on another.

**Example.** The Order service defines `CancellableOrder` as a specification — confirmed, not shipped and within the cancellation window — used by the `Order` aggregate to accept or reject a cancellation. The customer history read model uses an equivalent SQL predicate to show the *Cancel* button, and a test runs both against the same fixtures so that the button never appears for an order the aggregate would refuse.

> [!WARNING]
>
> ### Common Pitfall
>
> Using the aggregate repository for every read. List and report screens load full aggregates with all their associations, triggering many queries and loading data the screen ignores. Use repositories for changes and separate, purpose-built queries or read models for views (<a href="ch10-data-design.md#sec-cqrs">Section 10.4</a>).

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a module accesses its data.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Gateway or active record | Simple logic; objects match tables | Little code; domain tied to schema and database in tests |
> | Data mapper with repositories | Domain model with rich rules | Model and schema evolve separately; mapping layer to maintain |
> | Direct queries for reads, repositories for writes | Read and write needs differ (<a href="ch10-data-design.md#sec-cqrs">Section 10.4</a>) | Efficient views; two access paths to keep consistent |

<a id="sec-distribution-patterns"></a>

## 7.5 Distribution Patterns

When a component is called across a process or network boundary, the fine-grained interfaces that work well in process become slow and fragile. Distribution patterns shape what crosses the boundary. <a href="#fig-7-5">Figure 7.5</a> shows how they fit around a remote boundary.



<a id="fig-7-5"></a>

![Distribution patterns around a remote boundary](../../assets/diagrams/rendered/ch07-distribution.png)

*Figure 7.5: Distribution patterns around a remote boundary*



<a id="sec_7_5_1"></a>

### 7.5.1 Remote Facade and Data Transfer Object

**Definition.** A remote facade provides a coarse-grained interface over fine-grained objects, so that a client can do useful work in one remote call; a data transfer object carries data between processes in a form designed for transfer, separate from domain objects.

**Purpose.** They reduce the number of remote calls, which dominate latency and failure rates, and they keep the internal model free to change without breaking remote clients.

**What it includes.** Operations shaped around client tasks, such as “get order with lines and status”, not around internal objects; data transfer objects that are serializable, versioned and contain no behavior; mapping between domain objects and transfer objects in the adapter layer; assemblers that build transfer objects from several sources; and documentation of each operation’s error and idempotency behavior. <a href="ch12-api-design.md#sec-api-design">Chapter 12</a> develops API design further.

**Why it is needed.** Exposing domain objects remotely couples every client to the internal model and forces many small calls. A remote facade with transfer objects makes the boundary explicit and efficient.

<a id="sec_7_5_2"></a>

### 7.5.2 Gateway, Service Stub and Proxy

**Definition.** A gateway encapsulates access to an external system behind an interface that speaks the caller’s language; a service stub replaces an external service with a local implementation for testing; a remote proxy makes a remote object appear local to its callers.

**Purpose.** They contain the effects of a remote dependency, such as its protocol, data format, latency and failures, in one place, so that the rest of the component does not depend on them.

**What it includes.** A gateway per external system, implementing a port defined by the caller; resilience logic, such as timeouts, retries for idempotent operations and circuit breakers, implemented in or around the gateway (<a href="ch03-quality-attribute-tactics.md#sec-availability-tactics">Section 3.4</a> and <a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>); service stubs or fakes used in tests and local development; and care with remote proxies, because hiding remoteness encourages callers to treat slow, fallible calls as if they were local.

**Why it is needed.** Remote calls fail in ways that local calls do not. Concentrating that knowledge in a gateway, and making it visible rather than hiding it, keeps the rest of the code simple and honest about the risks.

<a id="sec_7_5_3"></a>

### 7.5.3 Broker and Messaging Endpoints

**Definition.** The broker pattern decouples clients and servers through an intermediary that routes requests and results (Buschmann and others); messaging endpoints are the components that connect application code to a messaging system, such as message gateways, channel adapters and service activators (Hohpe and Woolf).

**Purpose.** They let components communicate without knowing each other’s location or availability, and keep messaging technology out of the business logic.

**What it includes.** A broker or message bus as infrastructure; a messaging gateway that exposes send and publish operations as a domain-friendly interface; service activators that receive messages and invoke application services; message translators between external and internal formats; and idempotent receivers. These patterns are the in-code side of the event-driven style of <a href="ch04-architectural-styles.md#sec-event-driven-space-based">Section 4.5</a> and are developed in <a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a>.

**Why it is needed.** Code that calls a messaging client library directly from business logic is tied to that technology and hard to test. Endpoint patterns keep that dependency at the edge.

**Example.** The checkout’s web storefront calls the Order service through a remote facade: `GET /orders/{id}` returns an `OrderView` transfer object with lines and status in one call. Inside, the Order service reaches Payments through a gateway that implements `PaymentAuthorization`, applies a two-second timeout and a circuit breaker, and has a stub used in local development. A service activator receives `PaymentAuthorized` messages and calls the `ConfirmOrder` application service.

> [!WARNING]
>
> ### Common Pitfall
>
> Transparent remoting. A framework makes remote objects look exactly like local ones, and developers call them in loops, chain them and ignore failures. Latency and partial failure then appear as unexplained slowness and errors. Make remote boundaries visible in the code through gateways and coarse-grained facades.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide what crosses a remote boundary.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Transfer objects designed for clients | Several or external clients; internal model evolves | Stable contract and fewer calls; mapping code |
> | Domain objects serialized directly | Internal tool, one client owned by the same team | Little code; every model change is a contract change |
> | Generic data structures (maps, documents) | Highly variable payloads such as forms or plug-ins | Flexible; weak typing and validation shifted to runtime |

<a id="sec-concurrency-patterns"></a>

## 7.6 Concurrency and Event-Handling Patterns

Components that serve many clients at once or handle long-running work need a concurrency structure. The *Pattern-Oriented Software Architecture* series, especially its second volume, names the standard structures; <a href="#fig-7-6">Figure 7.6</a> shows the main ones.



<a id="fig-7-6"></a>

![Concurrency and event-handling patterns](../../assets/diagrams/rendered/ch07-concurrency.png)

*Figure 7.6: Concurrency and event-handling patterns*



<a id="sec_7_6_1"></a>

### 7.6.1 Reactor and Proactor

**Definition.** The reactor pattern demultiplexes events from many sources and dispatches them synchronously to handlers on a small number of threads; the proactor pattern initiates asynchronous operations and dispatches handlers when they complete (Schmidt and others, POSA volume 2).

**Purpose.** They let a component serve many concurrent connections without a thread per connection, which saves memory and context switching under high concurrency.

**What it includes.** An event loop that waits on many input sources; handlers that must not block, because a blocking handler stops all others on the same loop; asynchronous input and output for database and network calls; and offloading of CPU-heavy or blocking work to a separate pool. Event-loop servers, non-blocking web frameworks and asynchronous programming models in many languages are implementations of these patterns.

**Why it is needed.** A thread-per-request model reaches its limits when thousands of connections are mostly waiting on input and output. Reactor and proactor handle that load efficiently, at the cost of a programming model in which blocking anywhere is a defect.

<a id="sec_7_6_2"></a>

### 7.6.2 Half-Sync/Half-Async and Active Object

**Definition.** Half-sync/half-async separates asynchronous, event-driven input handling from synchronous processing in worker threads, connected by a queue; active object decouples method invocation from execution by placing requests on a queue processed by the object’s own thread.

**Purpose.** They combine the efficiency of asynchronous input handling with the simplicity of synchronous business logic, and they give a component a place to apply backpressure.

**What it includes.** An asynchronous layer that accepts requests; a bounded queue; a pool of worker threads that run ordinary synchronous code; a policy for a full queue, such as rejecting new work (<a href="ch03-quality-attribute-tactics.md#sec-performance-scalability">Section 3.3</a>); and, for active objects, a scheduler that serializes access to the object’s state without locks. Many application servers implement half-sync/half-async internally; message consumers that hand messages to a worker pool are the same structure.

**Why it is needed.** Writing all business logic in a non-blocking style is hard and error-prone. These patterns confine asynchrony to the edge, where it pays off, and keep the domain code synchronous and testable.

<a id="sec_7_6_3"></a>

### 7.6.3 Concurrency Control for Shared Data

**Definition.** Concurrency control patterns prevent conflicting changes to shared data. Optimistic offline lock detects a conflict at commit by checking a version; pessimistic offline lock prevents a conflict by locking data for the duration of a business transaction (Fowler).

**Purpose.** They protect correctness when several users or processes change the same data, across requests that each run in their own database transaction.

**What it includes.** A version number or timestamp on each aggregate, checked on update, with a conflict reported to the caller or retried; pessimistic locks with timeouts for rare cases where conflicts are frequent and costly, such as editing a shared document; idempotency keys for operations that may be repeated (<a href="ch03-quality-attribute-tactics.md#sec-availability-tactics">Section 3.4</a>); and avoiding shared mutable state in memory, preferring immutable values and message passing. <a href="ch19-performance-concurrency.md#sec-performance-concurrency">Chapter 19</a> covers concurrency models and their performance in more depth.

**Why it is needed.** Lost updates, where one user’s change silently overwrites another’s, are among the most common and least visible defects in business systems. These patterns make conflicts detectable and handled.

**Example.** The checkout’s web layer runs on an event-loop server (reactor) and hands each request to application services through a bounded worker pool (half-sync/half-async), rejecting work with a “retry later” response when the queue is full. Each `Order` aggregate carries a version; two concurrent cancellation and confirmation attempts produce one success and one conflict, which the service resolves by reloading and re-evaluating the rules.

> [!WARNING]
>
> ### Common Pitfall
>
> Blocking calls on an event loop. A handler on a reactor makes a synchronous database or file call. Under load, every request on that loop waits, and latency rises for all users. Use non-blocking clients on the loop, or offload blocking work to a worker pool.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a component handles concurrent requests.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Thread per request (pool) | Moderate concurrency; blocking libraries | Simple programming model; memory and switching costs at high concurrency |
> | Event loop (reactor or proactor) | Many concurrent, input-output-bound connections | High efficiency; blocking anywhere is a defect |
> | Event loop at the edge, worker pool behind | High concurrency with synchronous business logic | Balanced; a queue and a backpressure policy to manage |

<a id="sec-patterns-worked-example"></a>

## 7.7 Worked Example — Patterns in the Order Service

*In practice:* A new developer joined the Order service team and asked for a map of the patterns in the code. The team used the request to review whether each pattern still balanced a real force.

**Inventory.** The team listed the patterns in use, the force each balanced and whether that force was still present. <a href="#tbl-7-2">Table 7.2</a> shows the result.

<a id="tbl-7-2"></a>



Table 7.2: Pattern inventory for the Order service

| Pattern | Where | Force balanced | Verdict |
|:---|:---|:---|:---|
| Domain model with aggregates | `Order`, `PaymentAttempt` | Interacting state and payment rules | Keep |
| Repository with data mapper | `OrderRepository` | Model independent of schema; testing without database | Keep |
| Adapter and gateway | Payment providers | Provider protocols and failures isolated | Keep |
| Decorator | Circuit breaker and metrics on ports | Cross-cutting resilience without touching adapters | Keep |
| Strategy | Tax calculation by market | Market variation | Keep; registry added (<a href="ch04-architectural-styles.md#sec-pipeline-microkernel">Section 4.3</a>) |
| Command handlers with pipeline | All use cases | Uniform validation, audit and transactions | Keep |
| Abstract factory for repositories | Persistence setup | Switching databases at run time | Remove: never used |
| Generic repository | Customer notes | None beyond the specific repository | Remove |



**Changes.** The team removed the abstract factory and the generic repository, about 600 lines of code, and replaced them with direct construction in the composition root and a specific `CustomerNoteRepository`. It added a short “patterns” page to the module documentation that lists each pattern, its location and its force, generated partly from naming conventions.

**Language features.** The review also asked whether each pattern used the simplest form the language allowed (<a href="#sec_7_2_5">Section 7.2.5</a>). Twelve single-method strategy interfaces for formatting and sorting were replaced by functions, removing about 300 lines. Two strategies were kept as named types because they held configuration and several operations. The repository’s eleven `findBy…` methods for the support screen were moved to a query object on the support read model, leaving `OrderRepository` with three methods that load and save whole aggregates (<a href="#sec_7_4_4">Section 7.4.4</a>).

**Concurrency review.** The inventory also covered the run-time structure. The web layer’s event loop was found to call the tax plug-in registry synchronously on first use, which read a file from disk; under a cold start this blocked the loop for several hundred milliseconds. The registry was loaded at start-up instead, and an architecture test now forbids blocking file and database clients in code that runs on the event loop.

**Proposals declined.** The review also looked at patterns that had been proposed and not adopted, because their absence is a decision too. Event sourcing for the `Order` aggregate had been suggested to obtain an audit trail; it was declined because the order’s history is short, its states are few and the outbox events already give consumers what they need, while the Payment ledger, whose history is the record, uses it (<a href="ch10-data-design.md#sec-event-sourcing">Section 10.5</a>). A mediator library to dispatch every command was declined because the command-handler pipeline already gave uniform validation and transactions with less indirection. A generic “unit of work” spanning several aggregates was declined because it would have encouraged transactions across aggregates, which the domain model forbids (<a href="ch09-tactical-domain-modeling.md#sec-aggregates">Section 9.3</a>). Each declined proposal is listed on the patterns page with one sentence on why, so that the next suggestion starts from the earlier reasoning.

**Measures.** The team recorded what the review changed in numbers it could check again a year later. The pattern map listed eleven patterns before the review and nine after it. About 900 lines were removed in total, with no change in behaviour: the full test suite and the contract suites passed unchanged before and after each removal. The interfaces with a single implementation fell from twenty-three to nine, and each of the remaining nine is either a port with a fake used in tests or an extension point with a second implementation planned. The cold-start pause on the event loop, measured at about 400 milliseconds before the fix, fell below 5 milliseconds.

**How the map is kept current.** Two mechanisms keep the patterns page from going stale. Part of it is generated: classes that follow the naming conventions of decorators, strategies, repositories and handlers are listed automatically with their locations, so a new decorator appears on the page in the build that adds it. The hand-written part, the force each pattern balances, is reviewed once a year in the review described above and whenever a pattern is added or removed. A change that introduces a new kind of pattern needs a decision record, which keeps the inventory and the reasoning together.

**Result.** The new developer made a first change, a new cancellation rule, in the `Order` aggregate within two days, guided by the map. The team made the inventory a yearly review item, with the question “which force does this pattern still balance?”

> [!NOTE]
>
> ### Review Checklist — Design Patterns
>
> - Each pattern in a module can be named with the force it balances.
> - The domain logic pattern is chosen per module from the complexity of its rules.
> - Data access matches the domain logic pattern, and reads that do not change data use purpose-built queries.
> - Remote boundaries use coarse-grained facades, transfer objects and visible gateways.
> - Variation points use strategy or plug-ins only where variation actually occurs.
> - The concurrency structure is explicit, and no blocking work runs on an event loop.
> - Concurrent updates to shared data are detected through versions or prevented through locks.
> - Patterns use the lightest form the language offers, and their intent is still named.
> - Named business conditions are expressed once, as specifications, and reused by queries.

<a id="sec_7_8"></a>

## 7.8 Chapter Review

<a id="sec_7_8_1"></a>

### 7.8.1 Key Takeaways

- A pattern compresses experience into a name, a problem, a solution and consequences; introduce it when its force appears, not up front.
- Object patterns such as Adapter, Facade, Strategy and Mediator decide how parts are connected, varied and decoupled at architectural boundaries; modern language features often give them simpler forms.
- The most consequential pattern decision in a business component is how its domain logic is organized: transaction script, table module or domain model, chosen by the complexity of the rules.
- Data source patterns decide how much the domain knows about persistence, and distribution patterns shape what crosses a remote boundary, usually transfer objects designed for clients.
- Concurrency patterns such as reactor and half-sync/half-async structure how a component serves many clients; one blocking call on an event loop can stall them all.
- Review patterns regularly and remove those whose force has gone; an unused abstraction is a cost, not a safeguard.

<a id="sec_7_8_2"></a>

### 7.8.2 Review Questions

1.  What is the difference between a pattern, a pattern language and an anti-pattern, and how can a correct pattern become misuse (<a href="#sec-pattern-concepts">Section 7.1</a>)?
2.  Which complexity of business rules justifies a domain model instead of a transaction script (<a href="#sec-domain-logic-patterns">Section 7.3</a>)?
3.  Why should domain objects usually not be serialized directly across a remote boundary (<a href="#sec-distribution-patterns">Section 7.5</a>)?
4.  In the pattern review of <a href="#sec-patterns-worked-example">Section 7.7</a>, which patterns were removed or simplified, and which question did the team adopt for its yearly review?

<a id="sec_7_9"></a>

## 7.9 Further Reading

<!-- library:further-reading ch07 -->

- Gamma, E., Helm, R., Johnson, R. and Vlissides, J. *Design Patterns: Elements of Reusable Object-Oriented Software*. Addison-Wesley, 1994. The original catalogue of object design patterns.
- Fowler, M. *Patterns of Enterprise Application Architecture*. Addison-Wesley, 2002. Domain logic, data source, distribution and offline concurrency patterns.
- Buschmann, F., Meunier, R., Rohnert, H., Sommerlad, P. and Stal, M. *Pattern-Oriented Software Architecture, Volume 1: A System of Patterns*. Wiley, 1996. Architectural patterns, including broker, layers and pipes and filters.
- Schmidt, D. C., Stal, M., Rohnert, H. and Buschmann, F. *Pattern-Oriented Software Architecture, Volume 2: Patterns for Concurrent and Networked Objects*. Wiley, 2000. Reactor, proactor, half-sync/half-async, active object and other concurrency and networking patterns.
- Buschmann, F., Henney, K. and Schmidt, D. C. *Pattern-Oriented Software Architecture, Volume 4: A Pattern Language for Distributed Computing*. Wiley, 2007. A pattern language for distributed computing.
- Hohpe, G. and Woolf, B. *Enterprise Integration Patterns*. Addison-Wesley, 2003. Messaging endpoints and channels.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 11](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md): application architecture at solution level.

---

← [6. Modularity](ch06-modularity.md) · [Contents](../../README.md) · [8. Strategic Domain-Driven Design](ch08-strategic-ddd.md) →
