← [1. Software Architecture Foundations](ch01-software-architecture-foundations.md) · [Contents](../../README.md) · [3. Quality Attribute Tactics](ch03-quality-attribute-tactics.md) →

<a id="sec-design-principles"></a>

# 2. Design Principles

Design principles are the reasoning tools that make a structure easy or hard to change. This chapter covers the principles that matter most for software architecture: managing complexity, cohesion and coupling, information hiding, the class-level SOLID principles, the principles that govern components, and the management of dependencies. The *Solutions Architecture Handbook* states principles at solution level in its [Chapter 2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch02-architecture-principles.md); this chapter applies them inside the code base.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - Small changes require edits in many files or modules.
> - A code review needs objective grounds to accept or reject a structural change.
> - A team is defining coding and design conventions for a new system.
> - A module boundary or component split is being discussed and needs criteria.

> [!TIP]
>
> ### Key Takeaway
>
> Good design reduces the amount a developer must understand to make a change safely. Keep related things together, hide decisions behind stable interfaces, and point dependencies toward what changes least. Every principle in this chapter is a way of applying that idea at a different scale.

<a id="sec-managing-complexity"></a>

## 2.1 Managing Complexity: Essential and Accidental

Complexity is anything in the structure of a system that makes it hard to understand and modify. The architect’s first job is to keep the complexity of the solution close to the complexity of the problem. <a href="#fig-2-1">Figure 2.1</a> shows where the two kinds of complexity come from and how they are handled.



<a id="fig-2-1"></a>

![Essential and accidental complexity and how each is handled](../../assets/diagrams/rendered/ch02-complexity.png)

*Figure 2.1: Essential and accidental complexity and how each is handled*



<a id="sec_2_1_1"></a>

### 2.1.1 Essential and Accidental Complexity

**Definition.** Essential complexity is the complexity inherent in the problem, such as the rules of pricing, payments and fulfilment. Accidental complexity is complexity introduced by the solution, such as tooling, layering, frameworks and workarounds, that is not required by the problem.

**Purpose.** The distinction tells the team which complexity to accept and which to remove. Essential complexity must be modeled faithfully and contained; accidental complexity should be minimized, because every unit of it is paid for on every future change.

**What it includes.** An inventory of the hard parts of the domain, which deserve the best design effort; an inventory of the sources of accidental complexity, such as unnecessary abstraction layers, duplicated configuration, frameworks used beyond their purpose and inconsistent conventions; and a habit of asking, for each new structure, which kind of complexity it adds. Some accidental complexity is a deliberate investment, such as a messaging layer that buys availability, and should be recorded as such. The rest is debt.

**Why it is needed.** Teams that do not separate the two either oversimplify the domain, producing models that cannot express real rules, or overbuild the solution, producing abstractions that nobody needs. Both make change slower without making the system better.

<a id="sec_2_1_2"></a>

### 2.1.2 Symptoms of Complexity

**Definition.** The symptoms of complexity are observable effects that indicate a structure is harder to work with than it should be. Three are common: change amplification, cognitive load and unknown unknowns.

**Purpose.** Symptoms let a team detect complexity before it can name its cause. They also give code review a shared language: “this change amplifies” is more actionable than “this feels wrong”.

**What it includes.** Change amplification, where a simple change requires edits in many places, for example adding a field to an order touches eight files in four layers; cognitive load, where a developer must hold many details in mind to make a change, for example knowing which of three similar methods is safe to call; and unknown unknowns, where it is not obvious what must change or what a change will break, which is the most dangerous because it causes defects rather than delay. Each symptom can be measured roughly: by files touched per change, by onboarding time for a module, or by defects caused by “unexpected” interactions.

**Why it is needed.** Complexity accumulates in small increments that each seem harmless. Watching for symptoms makes the accumulation visible while it is still cheap to reverse.

<a id="sec_2_1_3"></a>

### 2.1.3 Deep Modules and Simple Interfaces

**Definition.** A deep module provides significant functionality behind a simple interface. A shallow module has an interface that is nearly as complex as its implementation, so it hides little.

**Purpose.** Depth is the most effective way to contain complexity: callers deal with the simple interface and are protected from the complex implementation. Shallow modules add an interface to learn without removing anything to understand.

**What it includes.** Interfaces designed around what callers need rather than around how the implementation works; defaults that make the common case simple; implementations that absorb complexity, such as retries, validation or format conversion, instead of pushing it to every caller; and resistance to splitting a module into many small classes when each exposes most of its internals. Depth is not size: a deep module can be small if its interface is much simpler than the work it does. A rough test is to compare the size of the interface documentation with the size of the implementation it hides.

**Why it is needed.** Decomposition into many small, shallow pieces is often mistaken for good design. It spreads knowledge across interfaces, so every change requires understanding several of them. Deep modules reduce the total amount a developer must know.

**Example.** In the Order service, the first version exposed `PriceCalculator`, `DiscountApplier`, `TaxRounder` and `CurrencyConverter` to every use case, each with its own configuration. Callers had to invoke them in the right order. The team replaced them with one `Pricing.quote(order)` operation that returns a priced order and hides the sequence. The four classes still exist inside the module, but no caller knows about them, and a change to rounding now touches one module.

<a id="sec_2_1_4"></a>

### 2.1.4 Duplication, Generality and the Rule of Three

**Definition.** Three widely quoted heuristics govern how much generality code should have. *Don’t repeat yourself* (DRY) states that each piece of knowledge should have one authoritative representation. *You aren’t gonna need it* (YAGNI) states that capability should not be built before it is needed. *Keep it simple* (KISS) states that the simplest design that meets the requirements is preferred. The rule of three reconciles them: tolerate a second copy, and abstract on the third, when the shape of the variation is known.

**Purpose.** The heuristics guard against the two opposite sources of accidental complexity: knowledge scattered across copies that drift apart, and abstractions built for cases that never arrive. Applied together, they keep generality proportional to evidence.

**What it includes.** A distinction between duplicated *knowledge* and duplicated *code*: two functions that look alike but encode different business rules are not duplication, and merging them couples rules that change for different reasons. A preference for removing duplicated knowledge early when it represents one rule — a tax rate, a validation, an identifier format — because divergent copies cause defects. A habit of waiting for concrete cases before introducing extension points, plug-in mechanisms, configuration options or generic frameworks, and of deleting speculative generality that has not been used. And a recognition that simplicity is judged by the reader and the maintainer, not by the number of lines: an explicit, slightly longer solution is often simpler than a clever, general one.

**Why it is needed.** Both failure modes are common and both are expensive. Copies of the same rule produce defects when only some of them are updated; premature abstractions produce code that is hard to understand and still does not fit the case that eventually arrives, because its shape was guessed. The rule of three is a cheap way to let evidence, not anticipation, decide.

**Example.** The Order service had two functions that rounded amounts: one for prices shown to customers and one for amounts sent to the payment provider. They looked identical, and an early refactoring merged them. When a market required rounding of displayed prices to the nearest five cents, the merged function also changed the charged amounts. The team split them again and documented that they encode different rules; the genuinely duplicated knowledge — the currency precision table — was given one home in the `Money` type.

> [!WARNING]
>
> ### Common Pitfall
>
> Treating “small classes” and “many layers” as signs of good design. A request passes through a controller, a facade, a service, a manager and a helper, each forwarding the call with minor changes. Every layer adds an interface to read and none hides a decision. Merge layers that do not hide anything.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to split a growing module.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Keep one deep module | The parts change together and callers need one operation | Simple interface; larger implementation to navigate |
> | Split behind one facade | The parts are separable internally but callers need one operation | Internal clarity; the facade must not leak the parts |
> | Split into independent modules | Callers genuinely use the parts separately | Flexible reuse; more interfaces to learn and keep stable |

<a id="sec-cohesion-coupling"></a>

## 2.2 Cohesion, Coupling and Connascence

Cohesion and coupling are the two oldest measures of structural quality. Connascence refines them by describing the kind and strength of a coupling. <a href="#fig-2-2">Figure 2.2</a> orders the main forms of connascence from weakest to strongest.



<a id="fig-2-2"></a>

![Forms of connascence from weakest to strongest](../../assets/diagrams/rendered/ch02-connascence.png)

*Figure 2.2: Forms of connascence from weakest to strongest*



<a id="sec_2_2_1"></a>

### 2.2.1 Cohesion

**Definition.** Cohesion is the degree to which the elements inside a module belong together because they serve one purpose and change for the same reasons.

**Purpose.** High cohesion localizes change: when a requirement changes, the edit falls inside one module. It also makes modules easier to name, understand and test.

**What it includes.** Several kinds of cohesion, from weakest to strongest: coincidental, where elements share a module by accident, such as a `Utils` class; logical, where they do similar kinds of things, such as all validators; temporal, where they run at the same time, such as startup code; communicational, where they operate on the same data; sequential, where the output of one feeds the next; and functional, where all elements contribute to one well-defined task. In architecture work, functional cohesion around a business capability, such as “pricing” or “order lifecycle”, is the usual target. A module whose name needs “and” or “manager” is a candidate for low cohesion.

**Why it is needed.** Low cohesion spreads one change over many modules and puts unrelated changes in one module. The first slows delivery; the second causes merge conflicts and regressions between features that should be independent.

<a id="sec_2_2_2"></a>

### 2.2.2 Coupling

**Definition.** Coupling is the degree to which one module depends on another, so that a change in one may require a change in the other. Afferent coupling counts incoming dependencies; efferent coupling counts outgoing ones.

**Purpose.** Measuring coupling shows how far a change can travel. Low coupling between modules, combined with high cohesion within them, lets modules be changed, tested and deployed with limited coordination.

**What it includes.** Static coupling, visible in the code, such as imports, inheritance and shared types; dynamic coupling, visible only at run time, such as synchronous calls, shared databases and message contracts; and the direction of each dependency. Afferent coupling indicates responsibility, since many modules rely on it; efferent coupling indicates exposure, since the module relies on many others. Some coupling is necessary, because modules that never interact deliver nothing together. The aim is to keep coupling explicit, narrow and pointed at stable elements (<a href="#sec-component-principles">Section 2.5</a>).

**Why it is needed.** Coupling is the main reason changes take longer than expected. It is also invisible in diagrams that show only boxes, so it must be measured or reasoned about explicitly.

<a id="sec_2_2_3"></a>

### 2.2.3 Connascence

**Definition.** Connascence is a form of coupling in which two elements must change together to keep the system correct. It is classified by form, strength, locality and degree.

**Purpose.** Connascence gives a precise vocabulary to judge coupling: not only whether two elements are coupled, but how strongly, and what refactoring would weaken it.

**What it includes.** Static forms: name, where elements agree on a name; type, on a type; meaning, on the meaning of a value such as a magic status code; position, on the order of parameters; and algorithm, on a shared algorithm such as a hash or encoding. Dynamic forms: execution order, timing, value and identity. Strength increases from name toward identity. Two rules guide refactoring: convert strong forms into weaker ones, for example replacing a positional parameter list with a named parameter object, and keep strong forms local, inside one module, rather than across module or service boundaries. Degree, the number of elements involved, multiplies the cost.

**Why it is needed.** “Low coupling” is too vague to act on in review. Connascence tells a reviewer that two services sharing the meaning of status code `3` is far worse than two classes sharing a method name, and why.

<a id="sec_2_2_4"></a>

### 2.2.4 Measuring Modularity

**Definition.** Modularity metrics are quantitative indicators of cohesion and coupling computed from the code or its history, such as dependency counts, cohesion metrics and change coupling.

**Purpose.** Metrics turn impressions into trends. They show where modularity is degrading, which modules deserve refactoring first, and whether a refactoring actually helped.

**What it includes.** Structural metrics, such as afferent and efferent coupling, instability, abstractness and lack-of-cohesion measures for classes; dependency graphs with cycles highlighted; and change coupling from version history, which shows files that are repeatedly modified in the same commits even when no import links them. Change coupling often reveals the most important problems, because it captures dynamic and semantic dependencies that static analysis misses, such as two services that always change together because they share an implicit contract. Thresholds should be relative to the code base and tracked over time rather than treated as absolute targets.

**Why it is needed.** Without measurement, modularity debates are settled by opinion and erosion is noticed only when change becomes painful. A few tracked metrics give early warning and focus effort where it pays most.

The three ideas look at the same problem from different angles, and each suggests a different response.

<a id="tbl-2-1"></a>



Table 2.1: Three views of the same design problem

| Concept | Question it answers | Warning sign | Typical response |
|:---|:---|:---|:---|
| Cohesion | Do the elements of this module serve one purpose? | A module changes for many unrelated reasons | Split by reason for change |
| Coupling | How much does this module depend on others? | A change ripples into several modules | Narrow interfaces, invert dependencies |
| Connascence | What exactly must change together, and how far apart? | Strong connascence across module boundaries | Weaken it, or bring the elements closer |



**Example.** The Order service and the Notification service both interpreted an integer `status` field: `3` meant confirmed. This was connascence of meaning across a service boundary. The team replaced the integer with an enumerated value in the event schema, `"CONFIRMED"`, which reduced it to connascence of name, and added a schema compatibility check so that both sides fail visibly if the name changes.

> [!WARNING]
>
> ### Common Pitfall
>
> Removing duplication by introducing a shared library between services. The duplication disappears, but every service is now coupled to the library’s release cycle and to each other’s needs. Prefer a little duplication across boundaries to strong coupling across them; remove duplication inside a module first.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to share logic between modules or services.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Duplicate across the boundary | The logic is small or may diverge | Independence; two copies to keep aligned if needed |
> | Shared library | Stable, generic logic with clear versioning | No duplication; coupling to the library’s releases |
> | Dedicated module or service | The logic is a business capability in its own right | Single owner; runtime or build dependency on it |

<a id="sec-information-hiding"></a>

## 2.3 Abstraction, Encapsulation and Information Hiding

Information hiding is the principle that each module should hide a design decision that is likely to change. It is the foundation of modular design and explains why some module boundaries work and others do not. <a href="#fig-2-3">Figure 2.3</a> contrasts decomposition by processing steps with decomposition by hidden decisions.



<a id="fig-2-3"></a>

![Decomposition by processing steps compared with decomposition by hidden decisions](../../assets/diagrams/rendered/ch02-information-hiding.png)

*Figure 2.3: Decomposition by processing steps compared with decomposition by hidden decisions*



<a id="sec_2_3_1"></a>

### 2.3.1 Information Hiding

**Definition.** Information hiding is the practice of designing each module around a decision that is likely to change, and of exposing an interface that reveals as little as possible about that decision.

**Purpose.** When a hidden decision changes, only the module that hides it changes. Information hiding turns predicted change into local change, which is the main reason to decompose a system at all.

**What it includes.** A list of decisions likely to change, such as data formats, storage technology, external providers, algorithms and business policies that vary by market; one module per decision, or per small group of related decisions; interfaces that express what the module does, not how; and a check that no other module depends on the hidden decision, for example by parsing a format the module owns. Decomposing by the steps of a process, such as “read input, validate, compute, write output”, is the classic alternative; it tends to spread each decision, such as the input format, across several modules.

**Why it is needed.** Modules defined by processing steps look natural and are easy to draw, but each step depends on the data formats used by the others. A change to one format then ripples through every step. Information hiding prevents that ripple by construction.

<a id="sec_2_3_2"></a>

### 2.3.2 Encapsulation

**Definition.** Encapsulation is the language-level mechanism that bundles data with the operations that maintain its consistency, and restricts direct access to that data from outside.

**Purpose.** Encapsulation lets a module guarantee its own invariants: if only its operations can change its state, no caller can put it into an invalid state. It is how information hiding is enforced in code.

**What it includes.** Private state with public operations that express intent, such as `order.confirm(authorization)` instead of `order.setStatus(CONFIRMED)`; validation inside those operations; immutable value types where possible; and no getters that expose internal mutable collections. The “tell, don’t ask” heuristic captures the idea: instead of reading an object’s state and deciding on its behalf, tell it what you need and let it decide. Encapsulation also applies at module and service level, where internal tables and classes are not reachable from outside.

**Why it is needed.** Without encapsulation, rules are enforced by every caller, or by none. A single caller that sets a field directly can bypass an invariant that all others respect, and the resulting defects are hard to trace.

<a id="sec_2_3_3"></a>

### 2.3.3 Abstraction

**Definition.** An abstraction is a simplified view of an entity that omits unimportant details. A good abstraction omits exactly the details its users do not need and keeps those they do.

**Purpose.** Abstractions let developers reason about a part of the system without understanding its internals. They are what makes deep modules (<a href="#sec_2_1_3">Section 2.1.3</a>) usable.

**What it includes.** Names and operations drawn from the domain rather than from the implementation; a level of detail consistent across the interface; and explicit handling of the details that leak anyway, such as performance characteristics, failure modes and ordering guarantees, which must be documented when callers depend on them. A false abstraction omits a detail that matters, for example a remote call presented as a local method without timeouts or failure semantics; it is worse than no abstraction, because callers are misled.

**Why it is needed.** Every system relies on abstractions; the question is whether they are honest. Abstractions that hide the wrong details create the unknown unknowns described in <a href="#sec_2_1_2">Section 2.1.2</a>.

<a id="sec_2_3_4"></a>

### 2.3.4 Limiting Knowledge: the Law of Demeter

**Definition.** The law of Demeter, or principle of least knowledge, states that a unit should talk only to its immediate collaborators: itself, its parameters, objects it creates and its direct components, and not to the collaborators of those collaborators.

**Purpose.** It limits how much of the object graph each unit knows about. Code that navigates long chains, such as `order.customer().account().address().country()`, couples itself to every link in the chain, so a change to any of them breaks it.

**What it includes.** Operations that ask the nearest object for what is needed, such as `order.shippingCountry()`; refactoring long navigation chains into intention-revealing methods on the first object; and judgement about where the law applies. It targets behavior-rich objects; it does not forbid navigating plain data structures, such as a response document or a read model, where exposing structure is the point. At architecture level the same idea discourages a service from reaching through another service to a third one’s data.

**Why it is needed.** Long navigation chains are a common source of connascence spread across many modules. Each chain is a small, hidden dependency on the internal structure of other objects, and together they make structural change expensive.

**Example.** The Order service originally exposed a `PaymentGatewayClient` with methods mirroring the provider’s API, including provider-specific status codes. Every use case had to interpret those codes. The team replaced it with a `PaymentAuthorization` interface that returns `AUTHORIZED`, `DECLINED` or `UNKNOWN`, documents a timeout and an idempotency key, and hides the provider entirely. Switching provider later changed one module.

> [!WARNING]
>
> ### Common Pitfall
>
> Hiding a remote call behind an interface that looks local. Callers loop over it, ignore failures and assume consistency, and the system is slow and fragile under load. Make remoteness, latency and partial failure part of the abstraction when callers must account for them.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how much an interface reveals.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Hide the implementation fully | The decision is likely to change and callers do not need details | Change stays local; less control for advanced callers |
> | Expose tuning options | Callers have real, different performance needs | Flexibility; more surface to keep stable |
> | Expose the underlying technology | Prototype or a thin adapter with one caller | Fast; callers couple to the technology |

<a id="sec-solid"></a>

## 2.4 Class-Level Principles (SOLID)

The SOLID principles describe how to arrange functions and data into classes or modules so that the code tolerates change. They are best read as five applications of cohesion, coupling and information hiding at the smallest scale. <a href="#tbl-2-2">Table 2.2</a> summarizes the question each principle asks.

<a id="tbl-2-2"></a>



Table 2.2: The SOLID principles at a glance

| Principle | Question it asks | Typical violation |
|:---|:---|:---|
| Single Responsibility | Does this module answer to one actor or reason to change? | A class used by finance and by operations, changed by both |
| Open–Closed | Can behavior be extended without editing tested code? | A growing `switch` on a type code in many places |
| Liskov Substitution | Can every subtype stand in for its supertype? | A subtype that throws on an inherited operation |
| Interface Segregation | Does each client depend only on what it uses? | A wide interface whose clients each call two methods |
| Dependency Inversion | Do policies depend on abstractions rather than details? | A domain class constructing a database client |



<a id="sec_2_4_1"></a>

### 2.4.1 Single Responsibility and Open–Closed

**Definition.** The single responsibility principle states that a module should be responsible to one actor, so it has one reason to change. The open–closed principle states that a module should be open for extension but closed for modification: new behavior is added by adding code, not by editing existing code.

**Purpose.** Together they protect stable, tested code from changes driven by unrelated concerns or by new variants. They reduce regression risk and merge conflicts between teams.

**What it includes.** For single responsibility, separating code that serves different stakeholders, such as order pricing for sales and order reporting for finance, even if both read the same data. For open–closed, identifying axes of likely variation, such as payment methods or shipping options, and providing an extension point along each, for example an interface with one implementation per variant registered in a configurator. Extension points should be added where variation is real or clearly coming, not speculatively: an unused extension point is accidental complexity.

**Why it is needed.** Code that serves several actors changes for each of them, and one actor’s change breaks another’s feature. Code that must be edited for every new variant accumulates conditionals until no one can predict its behavior.

<a id="sec_2_4_2"></a>

### 2.4.2 Liskov Substitution and Interface Segregation

**Definition.** The Liskov substitution principle states that objects of a subtype must be usable wherever the supertype is expected, without the caller noticing. The interface segregation principle states that clients should not depend on operations they do not use.

**Purpose.** Substitution makes polymorphism safe: callers can rely on the contract of the abstraction. Segregation keeps interfaces small enough that a change for one client does not force recompilation, redeployment or retesting of others.

**What it includes.** Subtypes that honor the preconditions, postconditions and invariants of their supertype, verified by running the supertype’s contract tests against every implementation, as with the port contract tests in <a href="ch05-domain-centric-architectures.md#sec_5_2_3">Section 5.2.3</a>; interfaces shaped per client role, for example a read-only `OrderQuery` and a separate `OrderCommands`, rather than one `OrderRepository` with thirty methods; and attention to substitution at architecture level too, where a replacement service or provider must honor the same contract as the original, including its error and timing behavior.

**Why it is needed.** Broken substitution produces defects that appear only with certain implementations and are often found in production. Wide interfaces couple unrelated clients and make every change look risky.

<a id="sec_2_4_3"></a>

### 2.4.3 Dependency Inversion

**Definition.** The dependency inversion principle states that high-level policy should not depend on low-level detail; both should depend on abstractions, and abstractions should be owned by the policy.

**Purpose.** It is the class-level mechanism behind the dependency rule of <a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>. It lets the most valuable code remain independent of the most volatile code.

**What it includes.** Interfaces declared by the consuming module, in its own terms; implementations in a separate module that depends on the interface; construction of concrete implementations in one composition root rather than inside business logic; and restraint, because inverting a dependency on a stable library or a value type adds indirection without protection. <a href="#sec-dependency-management">Section 2.6</a> covers how dependencies are supplied at run time.

**Why it is needed.** When policy constructs and calls its details directly, it cannot be tested without them and cannot change them without being edited itself.

**Example.** The Order service’s `ConfirmationNotifier` sent emails, SMS and push messages through one class with a `switch` on the channel, used by both checkout and customer service. The team split it by actor, then introduced a `NotificationChannel` interface with one implementation per channel, registered in the configurator. Adding a messaging-app channel became a new class and one line of wiring, and the contract tests for `NotificationChannel` ran against all four implementations.

<a id="sec_2_4_4"></a>

### 2.4.4 Composition over Inheritance

**Definition.** Composition over inheritance is the guideline to obtain reuse and variation by combining objects that collaborate through interfaces, rather than by extending classes. Inheritance shares implementation between a base class and its subclasses; composition delegates to a separate object that can be replaced.

**Purpose.** The guideline keeps variation explicit and local. A behaviour supplied by a collaborator can be changed, tested and combined with others without touching a class hierarchy, while a behaviour inherited from a base class is coupled to every other subclass of that base.

**What it includes.** Recognizing the coupling that inheritance creates: subclasses depend on the base class’s internal behaviour, often including the order in which it calls its own methods, so a change to the base can break subclasses it never mentions — the fragile base class problem. Preferring interfaces with several implementations, strategies and decorators (<a href="ch07-design-patterns.md#sec_7_2_2">Section 7.2.2</a>) for variation that will grow. Keeping inheritance for genuine “is-a” relationships whose subtypes honour the contract of the base type (<a href="#sec_2_4_2">Section 2.4.2</a>), and for frameworks that require it at an adapter boundary. Keeping hierarchies shallow: more than two levels of implementation inheritance is a signal to look for a missing collaborator. And avoiding base classes used only to share helper methods, which is reuse by accident rather than by design.

**Why it is needed.** Inheritance is the first reuse mechanism many developers learn and the easiest to reach for. Deep hierarchies make behaviour hard to locate, because a method’s effect depends on overrides spread across several files, and they make variation combinatorial: two independent variations become a subclass for every combination.

**Example.** The first version of pricing in the Order service used a base `PriceCalculator` with subclasses for each market and further subclasses for campaigns within markets. Adding a campaign that ran in two markets required two new subclasses with the same code. The team replaced the hierarchy with one calculator composed with a `MarketPolicy` and a list of campaign rules, so that a campaign became one object usable in any market.

> [!WARNING]
>
> ### Common Pitfall
>
> Applying SOLID as a checklist to every class. Each class gets an interface, a factory and an extension point, and the code becomes a maze of single-implementation abstractions. Apply the principles where they address an actual reason to change.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide when to introduce an extension point.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Extension point now | Two or more variants exist or are committed | Open–closed from the start; abstraction to maintain |
> | Refactor on the second variant | Variation is plausible but not certain | No speculative design; one refactoring when it arrives |
> | No extension point | Behavior is stable and has one variant | Simplest code; editing needed if variation appears |

<a id="sec-component-principles"></a>

## 2.5 Component Principles: Cohesion and Coupling of Packages

Components are the units of release and deployment, such as libraries, packages or build modules. Their principles decide what goes into each component and how components may depend on each other. <a href="#fig-2-4">Figure 2.4</a> places components on the plane of stability and abstractness.



<a id="fig-2-4"></a>

![Components on the stability and abstractness plane](../../assets/diagrams/rendered/ch02-main-sequence.png)

*Figure 2.4: Components on the stability and abstractness plane*



<a id="sec_2_5_1"></a>

### 2.5.1 Component Cohesion

**Definition.** Component cohesion principles decide which classes belong in a component. The reuse– release equivalence principle says the unit of reuse is the unit of release. The common closure principle says classes that change together belong together. The common reuse principle says classes used together belong together, and classes not used together should be separate.

**Purpose.** These principles balance two pressures: grouping for maintainability, so a change touches one component, and splitting for reuse, so a consumer does not depend on what it does not use.

**What it includes.** Common closure, the component-level form of single responsibility, which favors fewer, larger components that each absorb a kind of change; common reuse, the component-level form of interface segregation, which favors smaller components; and reuse–release equivalence, which requires that a reusable component is versioned and released as a whole. Early in a project common closure usually dominates, because change is frequent and reuse is speculative; as components are reused by others, the balance shifts toward common reuse.

**Why it is needed.** Components grouped without a principle either change for many reasons, causing frequent releases that affect all consumers, or are split so finely that every feature requires coordinated releases of several components.

<a id="sec_2_5_2"></a>

### 2.5.2 Component Coupling

**Definition.** Component coupling principles govern dependencies between components. The acyclic dependencies principle forbids cycles. The stable dependencies principle says dependencies should point toward more stable components. The stable abstractions principle says a component should be as abstract as it is stable.

**Purpose.** They keep the component graph releasable and changeable: without cycles, components can be built and released in order; with dependencies toward stable, abstract components, change stays at the volatile edges.

**What it includes.** A dependency graph checked for cycles in the build; a stability metric for each component, the share of its dependencies that are outgoing; an abstractness metric, the share of abstract types; and the distance from the “main sequence”, the line along which stability and abstractness balance. Components far from it fall into two zones: concrete and stable, which are painful to change because many depend on them, and abstract and unstable, which are useless because nothing uses them. Cycles are broken by dependency inversion or by extracting the shared part into a new component.

**Why it is needed.** Cycles make independent release impossible and turn a small change into a release of many components. Concrete, heavily used components become bottlenecks that every team is afraid to touch.

<a id="sec_2_5_3"></a>

### 2.5.3 Components in Practice

**Definition.** Applying component principles in practice means choosing the physical units, such as build modules, packages or repositories, that implement the logical modules of the architecture, and letting the build tool enforce their dependencies.

**Purpose.** Physical boundaries make logical boundaries durable: a dependency that the build refuses cannot appear by accident.

**What it includes.** A build module per architectural module where the language supports it, with dependencies declared explicitly; internal or package-private visibility for everything not part of the module’s interface; a cycle check and a stability report in continuous integration; and a policy for shared code, which should be small, stable and abstract, rather than a growing “common” module. Splitting into separate repositories adds release coordination and should follow team boundaries (<a href="ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a>), not precede them.

**Why it is needed.** Logical modules that share one build unit erode, because any class can import any other. Physical modules turn the architecture into a constraint the compiler checks.

**Example.** The checkout’s teams had a `common` library used by eight components and changed weekly for unrelated reasons. Its stability metric was high and its abstractness near zero. The team split it into `money` and `identifiers`, both small and stable, and moved the rest back into the components that used it. The weekly cross-team release of `common` disappeared.

> [!WARNING]
>
> ### Common Pitfall
>
> Creating a “shared” or “common” component early to avoid duplication. It grows into a concrete, heavily depended-upon grab bag that every change must touch. Let shared components emerge from proven reuse, and keep them small and abstract.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the physical granularity of components.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Few large components | Early project, frequent change, one team | Few releases; less enforced separation |
> | Component per architectural module | Stable boundaries, several developers | Compiler-enforced boundaries; more build configuration |
> | Separately versioned libraries | Proven reuse by independent teams | Independent release; version management and compatibility work |

<a id="sec-dependency-management"></a>

## 2.6 Dependency Management and Inversion of Control

A design is only as good as the way its dependencies are created and supplied at run time. This section covers inversion of control and dependency injection as the mechanisms that make the principles above practical. <a href="#fig-2-5">Figure 2.5</a> shows a composition root wiring the Order service.



<a id="fig-2-5"></a>

![A composition root supplies dependencies to the application](../../assets/diagrams/rendered/ch02-composition-root.png)

*Figure 2.5: A composition root supplies dependencies to the application*



<a id="sec_2_6_1"></a>

### 2.6.1 Inversion of Control

**Definition.** Inversion of control is the design in which a framework or an outer component calls application code and supplies what it needs, rather than application code controlling the flow and fetching its collaborators.

**Purpose.** It separates deciding what to do from deciding how collaborators are created and connected. Application code can then focus on behavior and be reused or tested with different collaborators.

**What it includes.** Callbacks and event handlers, where the framework calls the application; plugin models, where the application registers implementations of an extension point; and dependency injection, the most common form, where collaborators are passed in. Inversion of control also has a cost: control flow is less visible, so a reader must know where and how things are wired. Keeping the wiring in one place, and the number of framework hooks small, preserves readability.

**Why it is needed.** Code that creates its own collaborators hard-codes its environment. It cannot be tested in isolation, configured differently per environment or extended without editing.

<a id="sec_2_6_2"></a>

### 2.6.2 Dependency Injection and the Composition Root

**Definition.** Dependency injection supplies an object’s collaborators from outside, usually through its constructor. The composition root is the single place, near the program’s entry point, where the object graph is composed.

**Purpose.** Constructor injection makes dependencies explicit and mandatory: an object cannot exist without what it needs, and its signature documents it. A single composition root keeps knowledge of concrete types out of the rest of the code.

**What it includes.** Constructor injection as the default; method injection for values that vary per call, such as the current user; a composition root per executable, such as one for the API process and one for the worker process; lifetimes chosen deliberately, such as singleton, per request or per operation; and either manual composition, which is plain code, or a container, which automates registration. Avoid the service locator pattern, in which code asks a global registry for its collaborators, because it hides dependencies and moves errors to run time.

**Why it is needed.** Without a composition root, construction logic spreads through the code and concrete types leak into business logic. Without explicit injection, dependencies are discovered only when something fails.

<a id="sec_2_6_3"></a>

### 2.6.3 Managing Third-Party Dependencies

**Definition.** Third-party dependency management is the set of decisions about which external libraries and frameworks the system uses, where they may be used, how they are versioned and how they are retired.

**Purpose.** External dependencies bring capability and risk: security vulnerabilities, licence obligations, breaking upgrades and abandoned projects. Managing them explicitly keeps the benefits and bounds the risks.

**What it includes.** Criteria for adopting a dependency, such as maintenance activity, licence, transitive footprint and whether the team could replace it; rules for where it may be used, for example a web framework only in adapters; pinned versions with automated update proposals; a software bill of materials and vulnerability scanning (<a href="ch18-secure-software-design.md#sec-supply-chain">Section 18.6</a>); and a periodic review that removes unused dependencies. Wrapping a dependency behind the team’s own interface is worthwhile when the dependency is volatile or used widely, and wasteful for stable, narrowly used libraries.

**Why it is needed.** Dependencies are added in minutes and removed in months. Without rules, a framework spreads into every module and an upgrade becomes a project.

**Example.** The Order service has two composition roots: one for the API process, wiring the REST adapter, and one for the worker process, wiring the message consumer and the outbox relay. Both use manual constructor injection. The build allows the web framework only in `adapters/http` and the payment SDK only in `adapters/payments`, and a weekly job proposes version updates with test results.

> [!WARNING]
>
> ### Common Pitfall
>
> Using a dependency injection container as a service locator by injecting the container itself and resolving collaborators inside business code. Dependencies disappear from constructors, tests need a configured container, and missing registrations fail at run time. Inject the collaborators, not the container.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to compose the object graph.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Manual composition | Small to medium applications, explicit wiring valued | Wiring is plain, debuggable code; more lines to maintain |
> | Container with explicit registration | Many components, lifetimes and decorators | Less boilerplate; wiring errors appear at start-up or run time |
> | Convention-based auto-registration | Large applications with strict naming conventions | Minimal wiring code; behavior is implicit and harder to trace |

<a id="sec-design-principles-worked-example"></a>

## 2.7 Worked Example — Untangling the Order Service’s Pricing Code

*In practice:* After a year of growth, adding a market-specific discount to the Order service required edits in eleven files across four packages, and two production defects in the previous quarter came from pricing rules applied in the wrong order.

**Diagnosis.** The team measured files touched per pricing change (median nine), mapped the pricing classes’ dependencies and found a cycle between `orders` and `pricing`. It identified connascence of meaning across modules: currency codes and rounding modes passed as raw strings. Four shallow classes were exposed to every caller, and the `common` library contained pricing helpers used by three components.

**Changes.** The team created a deep `Pricing` module with one operation, `quote(order, market)`, hiding discount ordering, tax and rounding (<a href="#sec_2_1_3">Section 2.1.3</a>). It replaced raw strings with `Money` and `Currency` value types (<a href="#sec_2_2_3">Section 2.2.3</a>). It broke the cycle by inverting the dependency: `orders` declares a `PriceQuote` interface that `pricing` implements (<a href="#sec_2_4_3">Section 2.4.3</a>). Market variations became implementations of a `MarketPolicy` extension point, because three markets already existed (<a href="#sec_2_4_1">Section 2.4.1</a>). The pricing helpers moved out of `common` into `pricing` (<a href="#sec_2_5_3">Section 2.5.3</a>), and a cycle check was added to the build.

**What the team chose not to change.** Two candidates for refactoring were deliberately left alone. A second rounding function that looked like the pricing one encoded a provider rule rather than a pricing rule, so merging them would have coupled unrelated reasons for change (<a href="#sec_2_1_4">Section 2.1.4</a>). A proposed generic “rule engine” for all discounts was rejected under the rule of three: the team had three market policies but only one kind of campaign rule, and the shape of future campaign rules was unknown. The decision record states that a rule engine will be reconsidered when a fourth kind of rule appears. The campaign hierarchy was replaced by composition (<a href="#sec_2_4_4">Section 2.4.4</a>), which removed six subclasses.

**Options considered.** The team compared three ways forward before changing code. Adding tests around the existing pricing classes and leaving their structure alone was the cheapest option, but it would have kept the eleven-file changes and the hidden ordering of rules; the tests would have described the defect-prone structure rather than removed it. Extracting pricing into a separate service was proposed by one developer, on the grounds that it would force a clean interface. It was rejected because the problem was the shape of the code, not its deployment: a service with the same shallow classes behind a network call would have added latency to every order and made the cycle harder to see. A commercial rules product was rejected because the rules were stable in kind and changed in values, which configuration already handled. The deep module was chosen because it attacked the measured cause, files touched per change, with the least new machinery.

**Sequence and safety.** The changes were made over three iterations without a feature freeze. The team first wrote characterization tests that fixed the quoted totals of 2,400 recorded production orders across the three markets, so that any change in behaviour would show up as a difference in a total. It then introduced the value types, which the compiler helped to propagate, and broke the cycle by adding the `PriceQuote` interface before moving any implementation. Only after the interface was stable did it move the helpers out of `common` and replace the campaign hierarchy. Each step was released on its own, and the recorded orders were re-priced after every step; one step changed a rounding result in a single market, which turned out to be the second defect of the previous quarter and was corrected deliberately with the product owner’s agreement.

**Measures kept.** The team kept two measures after the work: files touched per pricing change, reported in the monthly review, and the number of modules importing `pricing`, which the build reports. Both are listed in the module’s documentation with the values reached, so that drift can be noticed before it becomes another eleven-file change.

**Result.** The next market-specific discount touched two files, one new `MarketPolicy` and one line in the composition root. The cycle check has since rejected two attempts to import `orders` from `pricing`. The pricing tests run against `quote` without the rest of the service.

> [!NOTE]
>
> ### Review Checklist — Design Principles
>
> - Each module hides at least one decision likely to change, and its interface is simpler than its implementation.
> - Changes of one kind fall inside one module; files touched per change are monitored.
> - Strong forms of connascence are kept within module boundaries.
> - Objects protect their invariants; no caller sets state directly.
> - Extension points exist only where variation is real or committed.
> - The component graph has no cycles, and shared components are small and abstract.
> - Dependencies are injected through constructors and composed in one place per executable.
> - Third-party dependencies have adoption criteria, usage rules and an update process.
> - Duplicated knowledge has one home; similar code encoding different rules is kept separate.
> - Extension points exist for known variations, not speculative ones, and variation uses composition rather than deep inheritance.

<a id="sec_2_8"></a>

## 2.8 Chapter Review

<a id="sec_2_8_1"></a>

### 2.8.1 Key Takeaways

- The aim of design is to keep the complexity of the solution close to the complexity of the problem, so that a developer needs to understand less to change the code safely.
- Prefer deep modules, a simple interface over substantial behaviour, and tolerate duplication until the rule of three shows a real shared concept.
- Cohesion, coupling and connascence describe structural quality; weaken strong forms of connascence and keep them inside a module, never across a boundary.
- Each module should hide a design decision that is likely to change; encapsulation and the Law of Demeter limit what callers know about it.
- SOLID and the component principles apply the same ideas at class and package scale: point dependencies toward what changes least and avoid cycles.
- A composition root that wires dependencies in one place makes inversion of control practical and keeps third-party libraries at the edge.

<a id="sec_2_8_2"></a>

### 2.8.2 Review Questions

1.  What distinguishes essential from accidental complexity, and which symptoms show that accidental complexity is growing (<a href="#sec-managing-complexity">Section 2.1</a>)?
2.  Why is connascence of meaning across modules, such as raw currency codes passed as strings, more harmful than the same connascence inside one module (<a href="#sec-cohesion-coupling">Section 2.2</a>)?
3.  When should you add an extension point now, and when should you wait for the second variant (<a href="#sec-solid">Section 2.4</a>)?
4.  In the pricing case of <a href="#sec-design-principles-worked-example">Section 2.7</a>, which changes reduced the files touched per pricing change from a median of nine to two, and why were two candidate refactorings left alone?

<a id="sec_2_9"></a>

## 2.9 Further Reading

<!-- library:further-reading ch02 -->

- Martin, R. C. *Clean Architecture*. Prentice Hall, 2017. The SOLID principles and the component cohesion and coupling principles, including the main sequence.
- Martin, R. C. *Agile Software Development: Principles, Patterns, and Practices*. Pearson, first published 2002. The original presentation of the SOLID principles with worked examples.
- Ousterhout, J. *A Philosophy of Software Design*, 2nd ed. Yaknyam Press, 2021. Deep modules, information hiding and the symptoms of complexity (Section 2.1).
- Seemann, M. *Code That Fits in Your Head: Heuristics for Software Engineering*. Addison-Wesley,
  2022. Heuristics for keeping code within human cognitive limits.
- van Deursen, S. and Seemann, M. *Dependency Injection: Principles, Practices, and Patterns*. Manning, 2019. Composition roots, lifetimes and anti-patterns such as the service locator.
- Farley, D. *Modern Software Engineering*. Addison-Wesley, 2022. Managing complexity through modularity, cohesion, separation of concerns, abstraction and coupling.
- Richards, M. and Ford, N. *Fundamentals of Software Architecture*. O’Reilly, 2020. Connascence and modularity metrics.
- Khononov, V. *Balancing Coupling in Software Design*. Addison-Wesley, 2024. Coupling described by its strength, distance and volatility, and how to balance them across modules and services.
- Beck, K. *Tidy First?* O’Reilly, 2023. Small structural changes before behaviour changes, and the economics of when to tidy.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch02-architecture-principles.md): architecture principles at solution level.

---

← [1. Software Architecture Foundations](ch01-software-architecture-foundations.md) · [Contents](../../README.md) · [3. Quality Attribute Tactics](ch03-quality-attribute-tactics.md) →
