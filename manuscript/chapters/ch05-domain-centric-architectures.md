← [4. Architectural Styles](ch04-architectural-styles.md) · [Contents](../../README.md) · [6. Modularity](ch06-modularity.md) →

<a id="sec-domain-centric-architectures"></a>

# 5. Domain-Centric Architectures

Domain-centric architectures put the business rules at the center of the system and make every technology depend on them, never the reverse. The chapter starts from the dependency rule, presents the main styles that apply it (hexagonal, onion and clean, vertical slices, functional core) and ends with how to make the chosen style visible and enforced in the code base.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - Business rules are hard to test because every test needs a database, a broker or a web server.
> - A framework or provider upgrade forces changes inside business logic.
> - The same use case is reached from several entry points and its rules drift between them.
> - A team is choosing the internal structure of a new service or module.

> [!TIP]
>
> ### Key Takeaway
>
> Decide the direction of dependencies before the folder structure. When every technology depends on the application and the application depends on nothing technical, business rules can be tested in isolation and technologies can be replaced at the edge.

<a id="sec-dependency-rule"></a>

## 5.1 The Dependency Rule

The dependency rule says that source-code dependencies point toward the business rules and never away from them. Every architecture in this chapter is a different way of applying that one rule. <a href="#fig-5-1">Figure 5.1</a> shows policy and detail with every dependency pointing toward policy.



<a id="fig-5-1"></a>

![Policy and detail, with dependencies pointing toward policy](../../assets/diagrams/rendered/ch05-dependency-rule.png)

*Figure 5.1: Policy and detail, with dependencies pointing toward policy*



<a id="sec_5_1_1"></a>

### 5.1.1 Dependency Direction

**Definition.** The dependency rule states that code containing business policy must not depend on code containing technical detail. Detail, such as a web framework, a database driver or a message client, may depend on policy; policy may depend only on other policy and on the language runtime.

**Purpose.** The rule protects the part of the system that is most valuable and changes for business reasons from the parts that change for technical reasons. It lets the team upgrade, replace or test around a technology without touching the rules that the business relies on.

**What it includes.** A classification of every module as policy or detail; a direction for every dependency between them; and the technique that reverses a dependency when policy needs to call detail. That technique is dependency inversion: the policy module declares an interface in its own terms, and the detail module implements it. At run time control still flows from policy to detail, but at compile time the arrow points from detail to policy. Levels of policy matter too: a use case is closer to the edge than an invariant of an order, so a use case may depend on the domain model but not the other way round.

**Why it is needed.** Dependencies are transitive. A business rule that imports a framework class inherits every reason that framework has to change, including security patches, major versions and deprecations. Without a declared direction, each convenient import is locally reasonable, and after a few years the business rules can no longer be compiled, tested or reasoned about without the whole technical stack.

<a id="sec_5_1_2"></a>

### 5.1.2 Stable Abstractions and Volatile Details

**Definition.** Stability is how hard a module is to change because other modules depend on it. Volatility is how often a module is likely to change. The dependency rule is safe when dependencies point from volatile modules toward stable and abstract ones.

**Purpose.** This view explains why the business core should be abstract and depended upon, and why adapters should be concrete and free to change. It gives reviewers a measurable reason to accept or reject a new dependency instead of an appeal to style.

**What it includes.** For each module, the number of incoming dependencies, the number of outgoing dependencies and the share of abstract types it exposes. A module with many incoming dependencies should expose stable, abstract contracts; a module with many outgoing dependencies should be cheap to change. A concrete module that many others depend on is the dangerous combination, because every change to it ripples outward. A dependency check in the build can report these figures and fail on a new edge that points from the core to a detail.

**Why it is needed.** Architectures erode through dependencies that each look harmless. Measuring direction and stability turns that erosion into a visible trend that the team can act on before a refactoring becomes a rewrite.

<a id="sec_5_1_3"></a>

### 5.1.3 Where the Rule Breaks Down

**Definition.** The dependency rule has legitimate exceptions: dependencies on the language’s standard library, on stable foundational libraries that the core treats as part of its language, and on cross-cutting mechanisms that cannot be inverted without disproportionate cost.

**Purpose.** Stating the exceptions explicitly keeps the rule credible. A rule that forbids every external import is soon ignored; a rule with named, reviewed exceptions is followed.

**What it includes.** A short allow-list for the core, such as the standard library, a library for immutable collections or money types, and a validation or serialization annotation only if the team has accepted the coupling; a decision record for each entry explaining why inversion is not worth it; and a review trigger for any new entry. Frameworks that insist on annotations in domain classes are a common pressure point: the trade-off is between a little framework knowledge in the core and a separate mapping layer. Both are defensible if chosen deliberately. Time, randomness and identifiers are not exceptions: they are inputs, and the core should receive them rather than fetch them (<a href="#sec-functional-core-imperative-shell">Section 5.5</a>).

**Why it is needed.** Without named exceptions, every violation can be argued as “just a utility”, and the core gradually acquires the same dependencies the rule was meant to keep out. An allow-list makes the boundary small, explicit and checkable by the build.

**Example.** In the reference checkout, the Order service’s order state machine depends on nothing outside the language runtime. The `PlaceOrder` use case depends on the state machine and on the `PaymentAuthorization` interface it declares. The payment adapter depends on that interface and on the provider’s SDK. When the SDK publishes a breaking major version, the change compiles against the adapter only, and the build’s dependency report shows no new edge from the core to the SDK.

> [!WARNING]
>
> ### Common Pitfall
>
> Inverting dependencies mechanically: an interface is created for every class, including stable value types and pure functions inside the core. The code gains indirection but no protection, and reviewers stop noticing which interfaces matter. Invert only the dependencies that cross from policy to a volatile detail.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how strictly the dependency rule is enforced.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Automated check in the build | The system is expected to live for years or has several teams | Erosion is caught at review time; rules must be maintained as modules change |
> | Convention and code review only | A small team with a short-lived system | Cheap to start; violations accumulate silently under delivery pressure |
> | Physical separation into build modules | The core must be reusable or verified independently | Strongest guarantee; more build configuration and slower restructuring |

<a id="sec-hexagonal-architecture"></a>

## 5.2 Hexagonal Architecture (Ports and Adapters)

Hexagonal architecture separates an application from the technologies around it through explicit ports, so that the application can be driven and tested without any of them. The *Solutions Architecture Handbook* introduces the dependency rule at solution level (its [Section 11.2.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_2_1)); this section shows how to apply it inside one service. <a href="#fig-5-2">Figure 5.2</a> shows the ports and adapters of the reference Order service.



<a id="fig-5-2"></a>

![Ports and adapters in the reference Order service](../../assets/diagrams/rendered/ch05-hexagonal.png)

*Figure 5.2: Ports and adapters in the reference Order service*



<a id="sec_5_2_1"></a>

### 5.2.1 Ports and Adapters

**Definition.** Hexagonal architecture, also called ports and adapters, structures an application so that all interaction with the outside world passes through ports owned by the application. A port is an interface defined in the application’s own vocabulary; an adapter is the code that connects one port to one technology, such as an HTTP framework, a database driver or a message client.

**Purpose.** The pattern lets the application run unchanged whether it is driven by a user interface, an automated test or another system, and whether it stores data in a relational database, a document store or memory. It turns “replace the technology” and “test the business rule” from rewrites into adapter work.

**What it includes.** An application core with the use cases and domain rules; a set of ports at its boundary, each named for what the application needs or offers rather than for a technology; one or more adapters per port; and a configurator that chooses which adapters to plug in for a given run. The hexagon shape has no meaning of its own: it only signals that an application has several equivalent sides, not a top and a bottom. A port is a conversation with a purpose, such as “place orders” or “authorize payments”, and it may have several adapters at once: a REST adapter and a message consumer can drive the same port in production while a test harness drives it in the build.

**Why it is needed.** Without explicit ports, technology calls spread through business code. Each one is convenient on the day it is written, but together they make the rules untestable without infrastructure and make every upgrade a change to business logic. Explicit ports keep that coupling in a small, replaceable layer whose size is visible in review.

<a id="sec_5_2_2"></a>

### 5.2.2 Driving and Driven Ports

**Definition.** A driving port, also called a primary port, is an interface through which an external actor asks the application to do something. A driven port, also called a secondary port, is an interface through which the application asks something external to do work for it, such as storing data, sending a message or calling a provider.

**Purpose.** Distinguishing the two sides tells the team who owns each interface and which way the dependency runs. The application implements its driving ports and is called through them; it declares its driven ports and calls them, while an adapter outside the core implements them.

**What it includes.** Driving ports usually map to use cases: one interface per cohesive group of operations, with input and output types that belong to the application, never to a web framework. Driven ports express needs in domain terms: `OrderRepository.save(order)`, not `executeSql(statement)`; `PaymentAuthorization.authorize(attempt)`, not `postJson(url, body)`. Both kinds use the application’s types, so no framework, driver or SDK type crosses a port. Error handling follows the same rule: an adapter translates a timeout, a status code or a driver exception into an outcome the application understands, such as “unknown result”, and the application decides what that outcome means for the business.

**Why it is needed.** When the direction is implicit, driven interfaces tend to mirror the technology they wrap and end up shaped by the provider instead of by the domain. Naming the side and the owner of every port keeps the application in charge of its own vocabulary and prevents a provider change from rippling into use cases.

<a id="sec_5_2_3"></a>

### 5.2.3 Adapters, Configuration and Test Doubles

**Definition.** An adapter converts between a port and a specific technology. A configurator, often called the composition root, is the one place that creates the application and connects each port to an adapter for a particular environment.

**Purpose.** Keeping all technology knowledge in adapters and all wiring in one configurator makes the set of technologies a system uses explicit, and lets the same application run with production adapters, lightweight local adapters or test doubles.

**What it includes.** Driving adapters translate requests from a protocol into calls on a driving port: an HTTP controller, a message consumer, a command-line entry point or a test. Driven adapters implement a driven port with a technology: a repository on a database, a payment client on a provider API, a publisher on a broker. Each driven port should also have an in-memory or fake adapter that honors the same contract, verified by one shared contract test suite that runs against both the fake and the real adapter. The configurator reads configuration, constructs the adapters and passes them to the application; nothing else in the code base imports both the core and an adapter.

A language model is a driven dependency like any other provider. Placed behind a port named after the task, such as `AnswerOrderQuestion`, with one adapter per provider and a fake adapter that returns scripted answers, it keeps prompts and provider client libraries out of the core and lets the use cases be tested without calling a model. The shared contract tests then check the structure of the output and the behaviour on invalid answers, not the exact wording (<a href="ch25-ai-in-software-architecture.md#sec_25_1_1">Section 25.1.1</a>).

**Why it is needed.** Without a single configurator, wiring is scattered through the code and the application quietly constructs its own infrastructure, which defeats the substitution the pattern exists for. Without contract tests, fakes drift from the real adapters and tests pass against behavior that production does not have.

<a id="sec_5_2_4"></a>

### 5.2.4 Sizing and Enforcing the Boundary

**Definition.** Sizing decides how many ports an application needs and how much code each adapter may hold. Enforcement is the set of automated checks that keep dependencies pointing from adapters toward the core.

**Purpose.** A boundary that is too fine adds an interface for every helper and buries the design in indirection; a boundary that is not enforced erodes with the first convenient import. Sizing and enforcement together keep the pattern worth its cost.

**What it includes.** Add a port where it isolates a real source of change, a business boundary or a test seam: an external system, a store, a clock, a message channel. Do not add one for a pure function or a stable library inside the core. Keep adapters thin: mapping, protocol handling and error translation only, with no business decision. Enforce the rule with a dependency check in the build that fails when a core module imports an adapter or a framework package, and place adapters in separate modules or packages so that the check is simple to write. Review the list of ports when a use case changes, because an unused port is cost without benefit.

**Why it is needed.** Teams adopt the pattern with good intentions and lose it gradually. The evidence that the boundary still holds is a passing dependency check, core tests that run without infrastructure, and a provider change whose diff touches only an adapter and the configurator.

**Example.** In the reference checkout, the Order service exposes one driving port, `PlaceOrder`, used by three adapters: a REST controller for the web storefront, a consumer for orders that arrive from a partner channel as messages, and the acceptance-test harness. It declares four driven ports: `OrderRepository`, `InventoryReservation`, `PaymentAuthorization` and `OrderEvents`. In production they are implemented by a relational repository, HTTP clients for the Inventory and Payments services and a broker publisher; in the build, by in-memory fakes that pass the same contract tests. When the payment provider changes its API, the team rewrites one adapter and its contract test fixtures; `PlaceOrder`, the order state machine and the idempotency rule for `payment_attempt_id` are untouched, and the dependency check confirms that no core module imported the new SDK.

> [!WARNING]
>
> ### Common Pitfall
>
> Treating ports and adapters as a folder layout rather than a dependency rule. A team creates `ports/` and `adapters/` directories, but the use cases still receive framework request objects and return database entities, and an adapter maps a provider timeout to “payment declined”. The structure looks hexagonal while the business rules remain coupled to technology. Check the types that cross each port and the outcomes adapters are allowed to decide, not the directory names.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Choose how strictly to separate the application from its technologies.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Full ports and adapters | Business rules are significant, several entry points or providers exist, or providers are likely to change | Testable core and replaceable technology; more interfaces, mapping code and wiring |
> | Ports only for external systems | Rules are moderate and the store is unlikely to change | Most of the testing benefit at lower cost; persistence stays coupled to one technology |
> | Framework-centric layering | A thin data-entry service with little business logic and a short expected life | Fastest to build; rules become hard to test and to move if the service grows |

<a id="sec-onion-clean-architecture"></a>

## 5.3 Onion and Clean Architecture

Onion and Clean Architecture apply the dependency rule as concentric rings, making explicit which kind of policy sits closer to the center. They refine the hexagon rather than replace it. <a href="#fig-5-3">Figure 5.3</a> shows the rings with dependencies pointing inward.



<a id="fig-5-3"></a>

![Concentric rings with dependencies pointing inward](../../assets/diagrams/rendered/ch05-rings.png)

*Figure 5.3: Concentric rings with dependencies pointing inward*



<a id="sec_5_3_1"></a>

### 5.3.1 Concentric Rings

**Definition.** Onion Architecture and Clean Architecture organize an application as concentric rings. The innermost ring holds the domain model; the next holds application services or use cases; the outer rings hold interface adapters and frameworks. Every dependency points inward.

**Purpose.** The rings separate two kinds of policy that the hexagon treats as one: enterprise-wide business rules, which hold whatever the application does, and application-specific rules, which orchestrate one use case. Keeping them apart lets the domain model be reused or tested without the use cases that happen to call it today.

**What it includes.** An entities or domain ring with value objects, aggregates and invariants; a use-case or application ring with one handler per use case, its input and output models and the interfaces it needs; an interface-adapter ring with controllers, presenters, gateways and repository implementations; and an outer ring of frameworks and drivers. Data crosses a ring only in a form defined by the inner ring, so a database row or an HTTP request never reaches a use case. Onion Architecture names the same ideas differently and places repository interfaces in the domain ring; Clean Architecture places them with the use cases. Either choice works if it is applied consistently.

**Why it is needed.** In a large application, “the core” of a hexagon grows until it mixes rules that every use case shares with workflow logic that only one needs. The rings give that core an internal structure, so a change to one use case cannot alter an invariant that others rely on.

<a id="sec_5_3_2"></a>

### 5.3.2 Crossing Boundaries

**Definition.** A boundary crossing is any call or data transfer between rings. Clean Architecture requires that crossings use data structures owned by the inner ring and that control flowing outward passes through an interface declared by the inner ring.

**Purpose.** Explicit crossings keep each ring independently testable and stop outer-ring types from leaking inward. They are where mapping, validation and error translation happen, so they are also where review attention pays most.

**What it includes.** Request and response models for each use case, separate from transport and persistence models; an output port or presenter interface when the use case must push results outward rather than return them; mappers at each adapter that translate between the outer representation and the inner one; and a rule that domain exceptions become transport errors only in an adapter. Keep the number of models proportional to risk: when a transport model and a use-case model would be identical and change together, one shared immutable type is acceptable inside the application ring.

**Why it is needed.** Without explicit crossings, the persistence model becomes the domain model and the domain model becomes the API contract. A column rename then breaks clients, and a client request for a new field becomes a schema migration.

<a id="sec_5_3_3"></a>

### 5.3.3 Use Cases as the Unit of Application Logic

**Definition.** A use case, also called an interactor or application service, is a class or function that implements one application operation end to end inside the application ring: it validates intent, loads the needed domain objects, invokes their behavior, coordinates ports and returns a result.

**Purpose.** Organizing the application ring by use case makes its behavior discoverable from the code: the list of use cases is the list of things the system can do. It also gives transactions, authorization checks and auditing a natural, single place to live.

**What it includes.** One handler per use case, named for the business intent, such as `PlaceOrder` or `CancelOrder`, rather than for a technical operation such as `OrderService.update`; a transaction boundary per handler where the store supports it; authorization decisions at the start of the handler, based on the caller identity passed in by the adapter; and no business invariants in the handler itself, which belong to the domain model. Handlers that grow conditionals for many cases are a sign that a domain concept is missing. Large “service” classes that group many unrelated operations should be split into handlers, which also reduces merge conflicts between teams.

**Why it is needed.** When application logic lives in generic service classes, each class accumulates unrelated operations and dependencies, and it becomes hard to see what the system does or where a rule is enforced. Use cases give the application ring a structure that mirrors the product.

The domain-centric structures share one dependency rule and differ in where they draw the boundaries.

<a id="tbl-5-1"></a>



Table 5.1: Domain-centric structures compared

| Structure | Main unit | Boundary emphasis | Fits best when |
|:---|:---|:---|:---|
| Hexagonal | Ports and adapters around the application | Inside versus outside | Many delivery channels and external systems |
| Onion and clean | Concentric rings | Domain at the centre, use cases around it | Rich domain rules and a long life |
| Vertical slices | One feature end to end | Between features | Many independent features, simple shared rules |
| Functional core, imperative shell | Pure functions inside, effects outside | Between decisions and side effects | Decision-heavy logic that must be easy to test |



**Example.** In the Order service, the `PlaceOrder` handler receives a `PlaceOrderCommand` with a customer identifier, lines and an idempotency key, and returns a `PlaceOrderResult` with the order identifier and state. The REST adapter maps its JSON request into the command and the result into a response, translating an `IllegalTransition` domain error into an HTTP conflict. The `Order` aggregate never sees the JSON or the table rows.

<a id="sec_5_3_4"></a>

### 5.3.4 Choosing Among Domain-Centric Structures

**Definition.** Hexagonal, onion and clean architecture, vertical slices and functional core with imperative shell are variations on one idea — keep business decisions independent of delivery and infrastructure — that differ in their primary axis of organization. Choosing among them means deciding which axis the code is organized by and how much ceremony each boundary carries.

**Purpose.** Teams often debate the names rather than the differences. Making the differences explicit lets a team pick the structure that fits its rule complexity, its rate of change by feature and its team’s experience, and combine structures deliberately where different parts of the system need different treatment.

**What it includes.** The primary axis of each: ports and adapters organize around the boundary between the application and its technologies (<a href="#sec-hexagonal-architecture">Section 5.2</a>); onion and clean architecture add rings inside the application, separating entities from use cases (<a href="#sec_5_3_1">Section 5.3.1</a>); vertical slices organize around features or requests (<a href="#sec-vertical-slice-architecture">Section 5.4</a>); functional core, imperative shell organizes around the separation of decisions from effects (<a href="#sec-functional-core-imperative-shell">Section 5.5</a>). The questions that discriminate between them: how rich and shared are the business rules (rich, shared rules favour a domain core with rings); how independent are the features (independent features favour slices); how many external technologies must be replaceable or tested in isolation (many favour explicit ports); and how comfortable is the team with pure functions and immutable data (comfort favours a functional core). Most real systems combine them: slices for the application layer, a shared domain core for the rules that cross features, ports at the edge and pure functions for the most complex decisions.

**Why it is needed.** Adopting a structure by name leads to ceremony without benefit: rings and interfaces around simple CRUD, or slices that duplicate rules that belong in one place. A deliberate choice, recorded with its reasons, gives the team a shared rule for where new code goes.

**Example.** The checkout team uses different structures for different modules. Ordering, with rich invariants, has a domain core with rings and ports. Customer profile management, mostly forms and lookups, uses vertical slices with a thin shared model. The pricing calculation, the most complex decision in the system, is a pure function inside the Ordering core, called from an imperative use case that loads prices and saves the quote.

> [!WARNING]
>
> ### Common Pitfall
>
> Copying the ring diagram into four projects named after the rings and treating the job as done. The use cases still return persistence entities, and a framework annotation sits on every domain class. The diagram is satisfied while the dependency rule is not. Review what crosses each boundary, not how many projects exist.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how many separate models to keep across rings.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Separate models per ring | Public APIs, rich domain rules or several clients | Independent evolution; more mapping code to write and test |
> | Shared model between application and transport | Internal service with one client and simple rules | Less code; a change to one side forces a change to the other |
> | Persistence model as domain model | Simple data-centric service with an ORM that supports it cleanly | Fastest; domain rules are shaped by storage concerns |

<a id="sec-vertical-slice-architecture"></a>

## 5.4 Vertical Slice Architecture

Vertical slice architecture organizes code by feature rather than by technical layer. It keeps the dependency rule at the edges of each slice while letting each slice choose how much structure it needs. <a href="#fig-5-4">Figure 5.4</a> shows slices sharing a domain core and a read model.



<a id="fig-5-4"></a>

![Vertical slices around a shared domain core and read model](../../assets/diagrams/rendered/ch05-slices.png)

*Figure 5.4: Vertical slices around a shared domain core and read model*



<a id="sec_5_4_1"></a>

### 5.4.1 Organizing by Feature

**Definition.** A vertical slice is all the code needed to serve one request or use case, from the entry point to the data access, kept together. Vertical slice architecture makes these slices the primary unit of organization, instead of horizontal layers shared by every feature.

**Purpose.** Most changes are requested per feature. Grouping code by feature puts everything that changes together in one place, so a change touches one folder and the reviewer sees its whole effect, instead of a thin edit spread across controller, service, repository and mapper layers.

**What it includes.** One folder or module per use case or small group of use cases, each with its request and response types, its handler, its validation and its data access; a small shared kernel for genuinely common domain types and cross-cutting concerns such as authentication, logging and transactions, usually applied through a request pipeline; and a rule that slices do not call each other directly but communicate through the shared domain model or through events. Each slice may be as simple or as rich as its logic demands: a read slice can query the store directly, while a slice with real invariants delegates them to the domain model.

**Why it is needed.** Layered structures optimize for technical consistency but impose the same ceremony on every feature, including trivial ones, and make feature boundaries invisible. As the application grows, every layer becomes a shared module that all features touch, and conflicts and regressions concentrate there.

<a id="sec_5_4_2"></a>

### 5.4.2 Combining Slices with a Domain Core

**Definition.** A hybrid structure keeps vertical slices for application logic and a domain core for invariants that several slices share, so that the slices stay independent without duplicating business rules.

**Purpose.** Pure slices tend to duplicate rules when two features enforce the same invariant. A domain core gives those rules one home while slices keep their own workflow, queries and presentation.

**What it includes.** Aggregates and value objects in a domain module that slices depend on; slices that load an aggregate, call its behavior and persist it through a port or a shared repository; and a review rule that any business rule found in two slices moves into the domain core. Read-only slices may bypass the domain model entirely and query a read model, which is the natural bridge to CQRS (<a href="ch10-data-design.md#sec-data-design">Chapter 10</a>).

**Why it is needed.** Without a domain core, a team gains feature locality and loses rule consistency; without slices, it gains consistency and loses locality. The hybrid gives each concern the structure it needs and makes the trade-off explicit.

<a id="sec_5_4_3"></a>

### 5.4.3 Testing and Evolving Slices

**Definition.** Slice-level testing exercises a whole feature through its public entry point, with real or near-real infrastructure, rather than testing each layer separately with mocks.

**Purpose.** Because a slice owns its full path, the most valuable test is one that runs that path. Such tests verify behavior that users see, survive refactoring inside the slice and keep the number of mocks low.

**What it includes.** One or more tests per slice that send a request to the handler and check the response and the resulting state, using an in-memory or containerized store; unit tests only for complex domain logic in the shared core; and conventions that let a new slice copy the structure of an existing one, such as a template or a code generator. As a slice grows complex, refactor inside it first, for example by extracting a domain object or a query, and promote logic to the shared core only when a second slice needs it. Deleting a feature should mean deleting a folder and its tests.

**Why it is needed.** Layered test suites with a mock per dependency tend to test the wiring rather than the behavior and break on every internal change. Slice tests keep the feedback meaningful and make the cost of a feature visible, including the cost of removing it.

**Example.** The Order service holds slices for `PlaceOrder`, `CancelOrder`, `GetOrderStatus` and `ListCustomerOrders`. The two command slices load the `Order` aggregate from the domain core, which owns the state machine; the two query slices read a denormalized order view directly. Adding a “reorder” feature creates a new slice that reuses the aggregate, without editing the other four.

> [!WARNING]
>
> ### Common Pitfall
>
> Letting slices call each other’s handlers to reuse logic. Within months the slices form a dependency web that is harder to follow than the layers they replaced. Move shared rules into the domain core and shared plumbing into the request pipeline instead.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Choose the primary axis of organization.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Vertical slices with a domain core | Many independent features and some shared invariants | Local changes and consistent rules; needs discipline on what enters the core |
> | Pure vertical slices | Mostly CRUD or query features with few shared rules | Minimal ceremony; duplicated rules if the domain grows |
> | Layers or rings only | Few features with rich, shared domain logic | Consistent structure; feature changes spread across layers |

<a id="sec-functional-core-imperative-shell"></a>

## 5.5 Functional Core, Imperative Shell

Functional core, imperative shell applies the dependency rule to effects rather than to types: the decisions are pure, and everything that touches the outside world sits in a thin shell around them. <a href="#fig-5-5">Figure 5.5</a> shows the shell feeding values to the core and executing its decisions.



<a id="fig-5-5"></a>

![A functional core inside an imperative shell](../../assets/diagrams/rendered/ch05-functional-core.png)

*Figure 5.5: A functional core inside an imperative shell*



<a id="sec_5_5_1"></a>

### 5.5.1 Pure Decisions and Effects at the Edge

**Definition.** A functional core is code that computes decisions from inputs without side effects: no I/O, no clock, no randomness and no mutation of shared state. An imperative shell is the code around it that gathers inputs, calls the core and carries out the effects the core decided on.

**Purpose.** Pure decisions are the easiest code to test, reason about and reuse: the same inputs always give the same outputs. Pushing effects to the shell concentrates the hard-to-test code in a small area with little logic, where integration tests are enough.

**What it includes.** Core functions that take the current state and a command and return a new state plus a list of intended effects, such as “reserve stock”, “request authorization” or “emit OrderConfirmed”; a shell that loads state, supplies the current time and identifiers as inputs, calls the core and executes the returned effects through ports; and tests that exercise the core with plain values and the shell with a few integration cases. The pattern fits inside a hexagon: the shell is the application service and its adapters, and the core is the domain.

**Why it is needed.** Business logic that reads the clock, generates identifiers or calls a repository halfway through a decision cannot be tested without fakes for each of those, and its behavior under retries is hard to predict. Separating decision from effect removes both problems.

<a id="sec_5_5_2"></a>

### 5.5.2 Decisions as Data

**Definition.** Representing decisions as data means the core returns a description of what should happen, such as events or commands, instead of performing it. The shell, or a separate executor, interprets that description.

**Purpose.** A decision that is data can be logged, inspected, tested, retried and recorded before any effect happens. It connects naturally to domain events, the transactional outbox and event sourcing, where the stored record is the decision itself.

**What it includes.** A closed set of decision types per use case; deterministic core functions that return them; an executor that applies each decision idempotently through ports; and, where reliability matters, persistence of decisions together with the state change in one transaction, so that effects can be replayed after a crash (<a href="ch15-distributed-workflows-resilience.md#sec-outbox-inbox">Section 15.3</a>).

**Why it is needed.** When effects happen inside the decision, a failure in the middle leaves the system in a state that no test anticipated. Decisions as data make partial failure visible and recoverable.

<a id="sec_5_5_3"></a>

### 5.5.3 Applying the Pattern in Mainstream Languages

**Definition.** Applying functional core, imperative shell does not require a functional language. It requires that decision code is written as functions of their inputs and that effectful code is kept in a separate, thin layer.

**Purpose.** The pattern brings most of the benefits of functional programming, such as testability and predictability, to object-oriented and procedural code bases without a change of language or paradigm.

**What it includes.** Immutable value types for inputs and outputs of decisions; domain methods that return new values or decision lists instead of mutating shared state or calling services; a shell, usually the use-case handler, that performs reads before calling the core and writes after it; and conventions that make purity visible, such as a module that may not import any port or a naming rule for decision functions. Where full immutability is impractical, keep mutation local to one aggregate within one call, and never let the core reach out to the world. The pattern combines well with aggregates (<a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a>): an aggregate method can be the pure decision, and the repository call around it is the shell.

**Why it is needed.** Teams often assume the pattern is only for functional languages and keep interleaving decisions with I/O. The cost is test suites full of mocks and logic that behaves differently under retries. The pattern is a discipline, not a language feature.

**Example.** The Order service’s `decide` function takes an order in state `PAYMENT_PENDING` and an authorization outcome. For `AUTHORIZED` it returns the new state `CONFIRMED` and the decision `EmitOrderConfirmed`; for `UNKNOWN` it keeps the state and returns `ScheduleAuthorizationQuery` for the same `payment_attempt_id`. The shell stores the state and decisions in one transaction and an outbox relay executes them. Unit tests cover every state and outcome pair without a database.

> [!WARNING]
>
> ### Common Pitfall
>
> Hiding effects inside “pure” functions through injected services, such as a clock or repository passed as a parameter. The signature looks functional while the behavior is not deterministic. Pass values, such as the current time, not the services that produce them.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how far to separate decisions from effects.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Decisions returned as data | Complex state transitions, retries or audit needs | Deterministic, replayable logic; more types and an executor to maintain |
> | Pure core with direct shell calls | Moderate logic, simple effects | Most testability benefit at low cost |
> | Effects inside domain methods | Simple logic with one effect per use case | Least code; tests need fakes and retries are harder to reason about |

<a id="sec-architecture-code-mapping"></a>

## 5.6 Mapping the Architecture to the Code Structure

An architecture that exists only in diagrams decays. This section shows how to make the chosen structure visible in the code base and how to keep the two from drifting apart. <a href="#fig-5-6">Figure 5.6</a> shows the modules and the dependencies the architecture tests allow.



<a id="fig-5-6"></a>

![Module structure and allowed dependencies checked by architecture tests](../../assets/diagrams/rendered/ch05-architecture-tests.png)

*Figure 5.6: Module structure and allowed dependencies checked by architecture tests*



<a id="sec_5_6_1"></a>

### 5.6.1 Making the Architecture Visible in Code

**Definition.** An architecturally evident coding style is one in which the main architectural elements, such as modules, ports, adapters, slices and rings, can be recognized directly in the names and structure of the code, without consulting a separate document.

**Purpose.** Developers read code far more often than diagrams. When the code shows the architecture, each change reinforces it; when the code hides it, each change is a small guess, and the guesses diverge.

**What it includes.** A top-level structure that follows the primary axis chosen in this chapter, by feature, by ring or by port, and not by framework conventions alone; consistent naming for elements of the same kind, such as `…Port`, `…Adapter` or one folder per use case; build modules or packages whose visibility rules match the architectural boundaries, so that what should be private is private to the compiler; and a short architecture note at the repository root that names the style and links to its decision record (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>).

**Why it is needed.** Framework scaffolding imposes its own structure, usually “controllers, models, services”. Left alone, that structure becomes the de facto architecture, whatever the design documents say. Choosing the structure deliberately is the cheapest moment to enforce a style.

<a id="sec_5_6_2"></a>

### 5.6.2 Verifying the Mapping Continuously

**Definition.** Continuous verification of the mapping means automated tests that check the code’s structure against the intended architecture on every build. These tests are a kind of architecture fitness function (<a href="ch03-quality-attribute-tactics.md#sec-fitness-functions">Section 3.7</a>).

**Purpose.** Automated checks catch a violating dependency in the pull request that introduces it, when it is cheapest to fix, instead of in a quarterly review when hundreds of violations already exist.

**What it includes.** Rules expressed as tests: the domain imports no framework packages; adapters do not import each other; slices do not reference other slices; only the configurator imports both the core and adapters. Tooling exists for most ecosystems, for example architecture-test libraries and dependency analyzers, and can be as simple as a script over import statements. For an existing code base, record current violations as a baseline that may shrink but not grow, so the check can be turned on immediately.

**Why it is needed.** Review alone does not scale: reviewers focus on behavior, and a single import line rarely draws attention. A failing test is impersonal and consistent.

**Example.** The Order service repository has top-level modules `domain`, `application`, `adapters/http`, `adapters/messaging`, `adapters/persistence`, `adapters/payments` and `bootstrap`. Four architecture tests run in the fast check: `domain` imports only the standard library; `application` imports only `domain`; no adapter imports another adapter; only `bootstrap` imports from both `application` and `adapters`. When a developer imported the HTTP request type into a use case, the build failed with the rule’s name and the offending line.

<a id="sec_5_6_3"></a>

### 5.6.3 Choosing a Package Structure

**Definition.** A package structure is the arrangement of source folders, namespaces and build modules of a code base. The main options are packaging by layer, by feature, by component — feature with its internal layers hidden behind one public interface — and by ports and adapters.

**Purpose.** The package structure is the first thing a developer sees and the main determinant of where new code is put. Choosing it to match the architecture makes the right place for new code the obvious place, and lets the compiler or build enforce some boundaries without extra tests.

**What it includes.** Packaging by layer — `controllers`, `services`, `repositories` — which is familiar but scatters each feature across the tree and makes every class public to its neighbours. Packaging by feature — `ordering`, `cart`, `customer` — which keeps a change in one place and allows package-private implementation. Packaging by component, in which each feature exposes one public interface and hides its layers, combining locality with encapsulation. Packaging by ports and adapters — `domain`, `application`, `adapters/...` — which makes the dependency rule visible but spreads a feature across several top-level folders, and is often combined with features inside the core. Whatever the choice, the rule is that the top level of the tree expresses the primary architectural axis, the language’s visibility mechanisms are used to hide what should be internal, and the structure is described in the architecture note at the repository root.

**Why it is needed.** Many code bases inherit a package-by-layer structure from framework templates even when the architecture is organized by feature or by domain. The mismatch makes every class public, invites shortcuts between features and hides the architecture from the people who maintain it.

**Example.** The checkout core packages first by module — `cart`, `ordering`, `payment`, `customer` — and inside Ordering by ports and adapters. Each module exposes only an `api` package; its `domain`, `application` and `adapters` packages are internal and invisible to other modules, which the build enforces in addition to the architecture tests of <a href="#sec_5_6_2">Section 5.6.2</a>.

> [!WARNING]
>
> ### Common Pitfall
>
> Introducing architecture tests with no baseline on a legacy code base. The first run reports hundreds of violations, the check is disabled “temporarily”, and it never returns. Start with a frozen baseline and require only that the count goes down.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Choose how boundaries are enforced in the code base.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Separate build modules with visibility rules | Long-lived system, several teams | Compiler enforces boundaries; slower restructuring and more build setup |
> | One module with architecture tests | Most single-team services | Fast feedback at low cost; rules live in tests that must be maintained |
> | Naming conventions only | Prototypes and very small services | No overhead; boundaries erode without notice |

<a id="sec-domain-centric-worked-example"></a>

## 5.7 Worked Example — Introducing Ports into an Existing Order Service

*In practice:* The Order service of the reference checkout started as framework-centric code: its HTTP controllers queried the database directly and called the payment provider’s SDK. Tests needed a running database and a provider sandbox, and a planned provider change was estimated as a rewrite of the order flow.

The team introduced the boundary incrementally instead of rewriting. First, it extracted the `PlaceOrder` use case behind a driving port and moved the order state machine into it, leaving the controller as a thin adapter. Second, it declared `PaymentAuthorization` as a driven port in domain terms and wrapped the existing SDK in an adapter that translates timeouts into an “unknown outcome” result. Third, it wrote one contract test suite for that port and ran it against both an in-memory fake and the provider sandbox. Fourth, it added a dependency check to the build so that no new code in the core could import the SDK or the web framework. The repository and inventory client followed the same steps over the next iterations.

The provider change then touched one adapter, its contract fixtures and the configurator. The core test suite ran without infrastructure and the change shipped without modifying the order rules.

**Measured effect.** Before the change, the order flow’s test suite took eighteen minutes and failed intermittently when the provider sandbox was slow; afterwards, the core suite ran in forty seconds without infrastructure, and the sandbox contract tests ran separately on a schedule. The team tracked one further measure: the number of files changed per pull request touching the order rules fell from a median of seven to three, because rules no longer lived in controllers and repositories.

**What was left alone.** Not every part of the service was moved behind ports. The administrative screens, which were simple reads and edits of reference data, stayed as framework-centric code in a separate slice, because ports would have added interfaces without protecting any rule (<a href="#sec_5_3_4">Section 5.3.4</a>). The team recorded the decision so that the difference would be read as deliberate, not as unfinished work.

**Plan and duration.** The work was planned as four iterations of two weeks, alongside normal feature delivery. The first iteration extracted `PlaceOrder` and its driving port; the second introduced `PaymentAuthorization` with its adapter, fake and contract suite; the third did the same for the repository; and the fourth moved the inventory client and added the dependency check to the build. The team measured progress by the share of order-rule code that lived behind ports, which rose from none to about ninety percent, and by the core suite’s run time. Feature work continued throughout, because each step left the service releasable; two features that touched the order rules were written directly in the new structure during the second iteration.

**The timeout contract.** The most important line of the payment adapter’s contract suite was not a successful authorization but a timeout. The suite states that when the provider does not answer within the configured time, the adapter returns “unknown outcome” and never “declined”, and that a later status query with the same `payment_attempt_id` returns the provider’s real answer. The fake implements the same behaviour and can be told to time out. Before the change, a timeout surfaced as a generic exception that a controller translated into a failed order, which had cancelled orders whose payment had in fact succeeded. Writing the contract made that defect visible and testable before the provider change, rather than after it.

**Alternatives considered.** The team weighed two other paths. A rewrite of the order flow in the new structure was estimated at three months with a freeze on order features, and it would have had to rediscover the behaviour of the existing code without tests to describe it. Adopting the full set of rings and layers of a clean-architecture template was rejected as heavier than the service needed: ports at the boundaries that changed, a use-case layer and a domain package met the goal, and further layers would have added mapping code without protecting a rule. The incremental path was recorded in a decision record with the provider change as its motivating driver.

> [!NOTE]
>
> ### Review Checklist — Domain-Centric Architectures
>
> - Every port is named in domain terms and owned by the application, not by a technology.
> - No framework, driver or SDK type crosses a port in either direction.
> - Adapters translate protocols and errors but make no business decision.
> - One configurator wires adapters to ports for each environment.
> - Each driven port has a fake that passes the same contract tests as the real adapter.
> - A build check fails when the core imports an adapter or framework package.
> - Core tests run without a database, broker, network or provider sandbox.
> - The choice of domain-centric structure and package layout is recorded per module, with the reason.

<a id="sec_5_8"></a>

## 5.8 Chapter Review

<a id="sec_5_8_1"></a>

### 5.8.1 Key Takeaways

- Every domain-centric architecture applies one rule: source-code dependencies point toward the business rules, never away from them.
- Hexagonal architecture puts explicit ports between the application and its technologies, so the core can be driven and tested without a database, a broker or a provider.
- Onion and Clean Architecture refine the hexagon into rings; keep only as many separate models across rings as there are rules to protect.
- Vertical slices organize code by feature and can sit on a shared domain core; functional core, imperative shell applies the same rule to effects by returning decisions as data.
- An architecture that lives only in diagrams decays; make it visible in the package structure and verify the mapping in every build.

<a id="sec_5_8_2"></a>

### 5.8.2 Review Questions

1.  What does the dependency rule protect, and where does applying it strictly stop paying for itself (<a href="#sec-dependency-rule">Section 5.1</a>)?
2.  How do driving and driven ports differ, and why should each driven port have a fake that passes the same contract tests as the real adapter (<a href="#sec-hexagonal-architecture">Section 5.2</a>)?
3.  When would you choose vertical slices with a domain core over rings or layers alone (<a href="#sec-vertical-slice-architecture">Section 5.4</a>)?
4.  Why was the timeout case, not a successful authorization, the most important line of the payment adapter’s contract in <a href="#sec-domain-centric-worked-example">Section 5.7</a>, and why were the administrative screens left framework-centric?

<a id="sec_5_9"></a>

## 5.9 Further Reading

<!-- library:further-reading ch05 -->

- Cockburn, A. and Garrido de Paz, J. M. *Hexagonal Architecture Explained*. Self-published, 2025. The pattern described by its originator, including driving and driven ports and the configurator.
- Hombergs, T. *Get Your Hands Dirty on Clean Architecture*, 2nd ed. Packt, 2023. An incremental, code-level implementation of ports and adapters with enforcement of the dependency rule.
- Martin, R. C. *Clean Architecture*. Prentice Hall, 2017. The dependency rule and its relation to component principles.
- Freeman, S. and Pryce, N. *Growing Object-Oriented Software, Guided by Tests*. Addison-Wesley,
  2009. Using ports and test doubles to drive design from the outside in.
- Bogard, J. “Vertical Slice Architecture.” Blog article, jimmybogard.com. The article that named the approach.
- Bernhardt, G. “Boundaries.” Conference talk, RubyConf, 2012. The talk that popularized functional core, imperative shell.

<!-- /library -->

- *Solutions Architecture Handbook*, [Section 11.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_2): internal structure and domain modeling at solution level.

---

← [4. Architectural Styles](ch04-architectural-styles.md) · [Contents](../../README.md) · [6. Modularity](ch06-modularity.md) →
