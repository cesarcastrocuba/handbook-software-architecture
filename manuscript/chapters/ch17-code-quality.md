← [16. Testable Architecture](ch16-testable-architecture.md) · [Contents](../../README.md) · [18. Secure Software Design](ch18-secure-software-design.md) →

<a id="sec-code-quality"></a>

# 17. Code Quality and Craftsmanship

Architecture is realized in code, and it decays in code. Every boundary, port and pattern described in earlier chapters survives only if the code that implements it stays readable, is improved continuously and is reviewed by people who understand the design. Code quality is therefore not a matter of taste or of individual pride: it determines how fast a team can change the system and how often those changes break it. This chapter covers readable code in large codebases, refactoring, code review as an architectural practice, static analysis and quality gates, code and design metrics, and the professional practices that keep quality sustainable. <a href="ch02-design-principles.md#sec-design-principles">Chapter 2</a> covered the design principles that code quality expresses; <a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a> covers technical debt at the scale of the whole architecture.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - Changes that should be small take days, because the code is hard to understand.
> - Architectural boundaries erode quietly, and nobody notices until a large refactoring is needed.
> - Code reviews are slow, focus on formatting, or approve changes that violate the design.
> - The team wants automated quality gates that help rather than obstruct.

> [!TIP]
>
> ### Key Takeaway
>
> Write code for the next reader: name things in the domain’s language, keep units small and deep, and make the design visible in the structure. Refactor continuously in small, behaviour-preserving steps under tests; review changes for design as well as correctness; let tools enforce what can be checked mechanically; and treat quality as a shared professional standard rather than an optional extra.

<a id="sec-readable-code"></a>

## 17.1 Readable Code at Scale

Code is read far more often than it is written, and in a large codebase most readers did not write the code they are reading. Readability is the property that lets them understand it quickly and change it safely. Readability is not a matter of short lines or clever idioms; it is the degree to which code communicates its purpose, its design and its constraints to someone without the author’s context. In a codebase worked on by many teams over many years, that someone is almost every reader. <a href="#fig-17-1">Figure 17.1</a> shows the levels at which readability is decided, from individual names to the structure of the repository.



<a id="fig-17-1"></a>

![Levels of readability from names to the structure of the codebase](../../assets/diagrams/rendered/ch17-readability.png)

*Figure 17.1: Levels of readability from names to the structure of the codebase*



<a id="sec_17_1_1"></a>

### 17.1.1 Naming and the Domain Language

**Definition.** Naming is the choice of identifiers for modules, types, functions and variables so that they reveal intent and use the vocabulary of the domain.

**Purpose.** Good names let readers understand what code does without reading how it does it, and keep the code aligned with the conversations of the business.

**What it includes.** Names from the ubiquitous language of the bounded context (<a href="ch08-strategic-ddd.md#sec-ubiquitous-language">Section 8.2</a>), such as `confirm` and `reserve` rather than `process` and `handle`; names that state intent and units, such as `timeoutMillis`; consistent names for the same concept across a context; avoidance of encodings, abbreviations and noise words such as `Manager`, `Data` and `Info` (Martin, *Clean Code*); names whose length matches their scope; and renaming as a routine refactoring when understanding improves.

**Why it is needed.** Misleading or vague names are the most common cause of misunderstanding in code. When code uses different words from the domain experts, every conversation needs a translation, and translations introduce defects.

<a id="sec_17_1_2"></a>

### 17.1.2 Functions, Classes and Deep Modules

**Definition.** The size and shape of code units is the way behaviour is divided into functions, classes and modules, and how much each unit hides behind its interface.

**Purpose.** Well-shaped units let a reader understand one piece at a time and trust its interface without reading its implementation.

**What it includes.** Functions that do one thing at one level of abstraction, with few parameters and no hidden side effects (Martin, *Clean Code*); classes with a single responsibility (<a href="ch02-design-principles.md#sec-solid">Section 2.4</a>); deep modules, whose simple interfaces hide substantial implementation, in preference to shallow ones that add interfaces without hiding much (Ousterhout, <a href="ch02-design-principles.md#sec-information-hiding">Section 2.3</a>); command–query separation, so that a function either changes state or answers a question; and error handling that keeps the main path readable, such as exceptions or result types used consistently.

**Why it is needed.** Long functions that mix levels of abstraction force readers to hold too much in mind. The opposite extreme, hundreds of tiny shallow classes, scatters behaviour so that understanding one feature means opening twenty files. Depth balances both.

<a id="sec_17_1_3"></a>

### 17.1.3 Comments, Documentation and Self-Explaining Code

**Definition.** Self-explaining code expresses intent through names and structure. Comments and documentation explain what the code cannot: why a decision was made, what an interface promises and what a reader must know before changing it.

**Purpose.** They give future readers the context that is lost when the author moves on.

**What it includes.** Interface comments that describe behaviour, preconditions and units, written before or with the implementation (Ousterhout); comments that explain why, such as a regulatory constraint or a workaround for a defect in a dependency, with a reference; avoidance of comments that restate the code or that compensate for bad names (Martin, *Clean Code*); architecture decision records for decisions that span components (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>); and module-level documentation that explains a module’s responsibility and its place in the design.

**Why it is needed.** Code can say what and how; it rarely says why. Without the why, later developers “simplify” code that was deliberately complex, and reintroduce the defects it was written to prevent.

<a id="sec_17_1_4"></a>

### 17.1.4 Consistency and Conventions Across a Codebase

**Definition.** Codebase consistency is the use of the same conventions for structure, naming, error handling, logging, testing and formatting across all the code a team or organization owns.

**Purpose.** Consistency lets developers move between parts of a codebase without relearning local dialects, and makes deviations stand out as deliberate.

**What it includes.** A written style guide, preferably adopting a community standard for the language; automatic formatting so that layout is never discussed; templates or reference implementations for common component types; shared conventions for errors, logging and configuration (<a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a> and <a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); and the principle that a change follows local conventions unless it is changing them everywhere (Winters, Manshreck and Wright).

**Why it is needed.** In a large codebase, inconsistency is a tax on every reader and every tool. When each module handles errors differently, defects hide in the differences.

**Example.** In the Order service, application services are named after use cases (`PlaceOrder`, `CancelOrder`) and domain methods after business actions (`order.confirm()`, `order.addLine()`). The `Order` aggregate exposes eight public methods and hides about six hundred lines of rules. A comment on the rounding policy explains why line totals are rounded before tax, citing the tax authority’s rule; nothing else in the class needs a comment. A formatter and a shared logging and error library remove style discussions from reviews.

<a id="sec_17_1_5"></a>

### 17.1.5 Error Handling as a Design Decision

**Definition.** An error-handling strategy is the codebase-wide set of decisions about how failures are represented, propagated, translated and reported: which failures are expected outcomes of the domain, which are technical faults, and where each is turned into a response, a retry, a log entry or an alert.

**Purpose.** Error handling touches almost every function, so inconsistency in it spreads quickly and makes code hard to read and failures hard to diagnose. A shared strategy makes errors predictable for callers, keeps business outcomes distinct from faults and ensures each failure is handled exactly once at the right level.

**What it includes.** A distinction between domain outcomes — an order that cannot be cancelled, a payment declined — represented as explicit results or domain-specific errors that callers are expected to handle, and technical faults — a timeout, a broken connection — that propagate to a boundary. Translation at each architectural boundary: adapters convert technology exceptions into the port’s terms (<a href="ch05-domain-centric-architectures.md#sec_5_2_3">Section 5.2.3</a>), and the outermost adapter converts outcomes into the protocol’s representation, such as problem details (<a href="ch12-api-design.md#sec_12_3_1">Section 12.3.1</a>). A rule that each failure is logged once, where it is handled, with context and a correlation identifier, rather than logged and re-thrown at every layer (<a href="ch20-observability-operability.md#sec_20_1_1">Section 20.1.1</a>). No swallowed errors: a catch block either handles the failure, translates it or lets it propagate. And a documented pattern, with examples in the codebase, so that reviewers can point to it.

**Why it is needed.** Without a strategy, each developer chooses a style: exceptions in one module, error codes in another, null returns in a third. Domain decisions become hidden in exception handlers, the same failure is logged five times or not at all, and clients receive internal messages. Inconsistent error handling is one of the most common findings in code reviews and incident reviews alike.

**Example.** The Order service returns a result type from use cases, with named domain outcomes such as `OrderAlreadyShipped` and `PaymentDeclined`; the HTTP adapter maps each to a stable problem type. Technical faults are exceptions translated by adapters into `DependencyUnavailable` or `DependencyTimeout`, handled by the resilience policy and logged once by the adapter that catches them.

> [!WARNING]
>
> ### Common Pitfall
>
> Technical names everywhere. Classes are called `OrderManager`, `OrderHelper` and `OrderProcessor`, and methods `handle` and `process`. Nobody can tell where a business rule lives without reading all of them. Name units after the domain concepts and use cases they implement.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to keep a large codebase readable.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Adopted community style guide with automatic formatting | Most teams and languages | Little debate; may not fit every local need |
> | Custom organization conventions | Specific domain or platform needs | Tailored; must be written, taught and maintained |
> | Team-by-team conventions | Small, independent codebases | Local autonomy; friction when people or code move |

<a id="sec-refactoring"></a>

## 17.2 Refactoring

Refactoring is how a design stays fit as requirements change. Instead of designing everything in advance or rewriting periodically, teams improve the structure of code continuously, in small steps that preserve behaviour. The discipline lies in the word “behaviour-preserving”: a refactoring that changes what the software does is not a refactoring but a change, and should be reviewed and tested as one. <a href="#fig-17-2">Figure 17.2</a> shows refactoring within the development flow.



<a id="fig-17-2"></a>

![Refactoring in small, tested steps within everyday development](../../assets/diagrams/rendered/ch17-refactoring.png)

*Figure 17.2: Refactoring in small, tested steps within everyday development*



<a id="sec_17_2_1"></a>

### 17.2.1 What Refactoring Is

**Definition.** Refactoring is a change to the internal structure of software that makes it easier to understand and cheaper to modify without changing its observable behaviour (Fowler).

**Purpose.** It keeps the design aligned with current understanding, so that each new feature can be added in the place where it belongs.

**What it includes.** Small, named transformations, such as extract function, rename, move function and replace conditional with polymorphism, each behaviour-preserving; a suite of tests that verifies behaviour after each step (<a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a>); separation of refactoring from feature changes, often described as wearing one hat at a time (Fowler); frequent commits, so that any step can be undone; and automated refactorings in development tools, which are safer than manual edits.

**Why it is needed.** Software that is never restructured accumulates the shape of past requirements. Each change is then harder than the last, until the team proposes a rewrite. Continuous refactoring avoids reaching that point.

<a id="sec_17_2_2"></a>

### 17.2.2 Code Smells as Triggers

**Definition.** A code smell is a surface indication that usually corresponds to a deeper problem in the design (Fowler and Beck, in Fowler).

**Purpose.** Smells give developers a shared vocabulary for noticing where refactoring is needed, without requiring a full design review.

**What it includes.** Common smells such as duplicated code, long functions, large classes, long parameter lists, divergent change, where one module changes for many reasons, and shotgun surgery, where one change touches many modules; feature envy, where a function uses another object’s data more than its own; primitive obsession, where domain concepts are represented by strings and numbers instead of value objects (<a href="ch09-tactical-domain-modeling.md#sec-entities-value-objects">Section 9.2</a>); and comments used as deodorant for unclear code. Each smell maps to refactorings that address it, as <a href="#tbl-17-1">Table 17.1</a> illustrates for the smells most often met in domain code.

<a id="tbl-17-1"></a>



Table 17.1: Common code smells and the refactorings that address them

| Smell | Typical refactorings |
|:---|:---|
| Duplicated code | Extract function; pull up method; form a shared policy object |
| Long function | Extract function; replace temporary variable with query; decompose conditional |
| Large class | Extract class; extract module along responsibilities |
| Feature envy | Move function to the data it uses |
| Primitive obsession | Replace primitive with value object; introduce parameter object |
| Divergent change | Extract class per reason to change |
| Shotgun surgery | Move function and fields into one module; inline class |



**Why it is needed.** Design problems rarely announce themselves. Smells let teams notice them during ordinary work and fix them while they are still small.

<a id="sec_17_2_3"></a>

### 17.2.3 When to Refactor

**Definition.** The rhythm of refactoring is the set of moments in everyday work at which a developer restructures code, rather than scheduling restructuring as separate work.

**Purpose.** It makes refactoring a habit tied to the changes that need it, so that improvement happens where and when it pays off.

**What it includes.** Refactoring before adding a feature, to make the change easy and then make the easy change; refactoring while fixing a defect, when the code was too unclear to show the defect; refactoring during review, when a reviewer sees a clearer structure; the rule of three, which tolerates duplication once and removes it the third time (Fowler); refactoring to understand, renaming and extracting while reading unfamiliar code; and leaving the code a little cleaner than it was found (Martin, *Clean Code*). It also includes knowing when not to refactor: code that is about to be deleted, code nobody needs to change, and code so broken that replacing it is cheaper (Fowler).

**Why it is needed.** Teams that refactor only when given permission rarely refactor at all, because the benefit of any single improvement is too small to justify a project. Tying refactoring to the work that needs it removes the need for permission and directs effort to the code that changes most.

<a id="sec_17_2_4"></a>

### 17.2.4 Tools, Tests and Safe Steps

**Definition.** Safe refactoring is the combination of automated tools, tests and small steps that lets a developer restructure code with confidence that behaviour has not changed.

**Purpose.** It lowers the risk and cost of each refactoring, so that developers undertake improvements they would otherwise avoid.

**What it includes.** Automated refactorings in development environments, such as rename, extract and move, which are correct by construction for statically analysable code; a fast test suite that runs after each step, with tests that assert behaviour rather than structure (<a href="ch16-testable-architecture.md#sec-unit-testing-principles">Section 16.2</a>); commits after each green step, so that a failed experiment can be abandoned cheaply; parallel change, in which a new interface is added, callers are migrated and the old interface removed in separate steps; and, for code without tests, characterization tests and seams introduced first. Working with legacy code and refactoring at the scale of many teams are covered in <a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a>.

**Why it is needed.** Refactoring without safety turns into rewriting with hope. Developers who have been burned by a “small cleanup” that broke production stop refactoring. Tools, tests and small steps make refactoring routine enough to be continuous.

Most refactoring happens in the flow of everyday work; only a small part needs planning.

<a id="tbl-17-2"></a>



Table 17.2: Moments of refactoring

| Moment | Trigger | Size | Planned? |
|:---|:---|:---|:---|
| Preparatory | A change is hard to make in the current structure | Small | No, part of the change |
| Comprehension | The code is hard to understand while reading it | Small | No |
| Litter-pickup | A smell noticed while passing through | Small | No |
| Planned | Debt that everyday refactoring has not removed | Medium | Yes, in the backlog |
| Long-term | Structural change across many modules | Large, in many steps | Yes, with a direction agreed by the team |



**Example.** When Ordering added gift orders, the team found that order-status logic was duplicated across three application services, a smell of divergent change. They first extracted a status policy into the `Order` aggregate in four commits, each passing all tests, and only then added the gift-order rules in one place. Later, replacing the money library across the codebase was run as a large-scale refactoring planned with the techniques of <a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a>: a wrapper around the old library, an automated rewrite that migrated 340 call sites in batches, and a final change that removed the old library.

> [!WARNING]
>
> ### Common Pitfall
>
> Refactoring as a separate project. The team asks for “a refactoring sprint” every few months, which is rarely granted, and the code decays in between. Refactor as part of every change, before the feature and after it, so that improvement is continuous and needs no permission.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to improve the structure of an area of code.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Continuous refactoring within feature work | Most improvements; area under test | Steady improvement; needs discipline and tests |
> | Planned large-scale refactoring | Structural change across many modules | Big improvement; needs coordination and completion |
> | Rewrite of a component | Structure cannot be evolved or technology is obsolete | Clean result; high risk and long period of parallel systems (<a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a>) |

<a id="sec-code-review"></a>

## 17.3 Code Review as Architecture Practice

Code review is the most frequent point at which design is discussed in most teams. Used well, it spreads knowledge, protects the architecture and improves code; used badly, it delays delivery and argues about formatting. For an architect, review is also the main source of evidence about whether the intended design is the one actually being built, and the earliest point at which a misunderstanding of that design can be corrected. <a href="#fig-17-3">Figure 17.3</a> shows what a review covers and who takes part.



<a id="fig-17-3"></a>

![Code review: what reviewers check, from design to details](../../assets/diagrams/rendered/ch17-review.png)

*Figure 17.3: Code review: what reviewers check, from design to details*



<a id="sec_17_3_1"></a>

### 17.3.1 Purposes of Code Review

**Definition.** Code review is the examination of a change by one or more people other than its author before it is merged.

**Purpose.** It finds defects, keeps code consistent with the design and conventions, and spreads knowledge of the codebase across the team (Winters, Manshreck and Wright).

**What it includes.** Correctness, including edge cases and error handling; design, including fit with the architecture, module boundaries and patterns; readability and naming; tests that cover the change; security and performance concerns (<a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a> and <a href="ch19-performance-concurrency.md#sec-performance-concurrency">Chapter 19</a>); knowledge sharing, so that more than one person understands each part of the code; and the shared ownership that follows from it.

**Why it is needed.** Every author has blind spots. A second reader catches defects and unclear code that the author cannot see, and over time a review culture creates a codebase that the whole team, not one person, can maintain.

<a id="sec_17_3_2"></a>

### 17.3.2 Reviewing for Design and Boundaries

**Definition.** Design review within code review is the explicit check that a change respects the architecture: its layers, ports, module boundaries, dependencies and recorded decisions.

**Purpose.** It catches architectural erosion at the moment it is introduced, when it is cheapest to fix.

**What it includes.** Questions such as: does this dependency point in the allowed direction (<a href="ch05-domain-centric-architectures.md#sec-dependency-rule">Section 5.1</a>)? Does this change reach into another module’s internals (<a href="ch06-modularity.md#sec-enforcing-boundaries">Section 6.3</a>)? Does it put business rules in an adapter or a controller? Does it introduce a new pattern where an existing one applies? Does it contradict an architecture decision record? It also includes designated reviewers, such as code owners, for architecturally significant areas; and escalation to a design discussion when a change reveals that the architecture itself needs to change.

**Why it is needed.** Architecture erodes through many small, individually reasonable shortcuts. Review is the one place where each of those shortcuts is seen by someone who might know why it matters.

<a id="sec_17_3_3"></a>

### 17.3.3 Effective Review Practice

**Definition.** Effective review practice is the set of habits that make reviews fast, useful and respectful for authors and reviewers.

**Purpose.** It keeps review from becoming a bottleneck or a source of conflict.

**What it includes.** Small changes, which are reviewed faster and more thoroughly than large ones; descriptions that explain intent and how the change was tested; fast turnaround, measured in hours rather than days; comments classified by severity, so authors know what blocks the merge and what is a suggestion; questions instead of commands; automation of style and mechanical checks so that people review what tools cannot; and a single approval from a qualified reviewer for most changes, with more for risky areas (Winters, Manshreck and Wright).

A simple, shared labelling scheme for review comments is shown in <a href="#tbl-17-3">Table 17.3</a>.

<a id="tbl-17-3"></a>



Table 17.3: Labels for code review comments

| Label | Meaning | Effect on merge |
|:---|:---|:---|
| Blocking | Defect, security issue or violation of an agreed rule or decision | Must be resolved |
| Should fix | Clear improvement to design or readability | Resolved or recorded as follow-up |
| Suggestion | Alternative the author may consider | Author decides |
| Question | Reviewer needs to understand before judging | Answered before approval |



Changes produced with coding agents follow the same practice, with two emphases. The person who submits a generated change is its author and answers for it like any other change; and generated changes are kept as small as hand-written ones, because a reviewer facing a large generated change tends to approve its form without checking its design. <a href="ch25-ai-in-software-architecture.md#sec_25_3_3">Section 25.3.3</a> covers accountability for generated code, and <a href="ch25-ai-in-software-architecture.md#sec_25_4_5">Section 25.4.5</a> the use of AI reviewers, whose findings people confirm before they block a merge.

**Why it is needed.** Slow reviews encourage large changes, and large changes get superficial reviews. Teams caught in this cycle get both slow delivery and weak review. Small changes and fast turnaround break it.

<a id="sec_17_3_4"></a>

### 17.3.4 Pairing, Ensemble Programming and Review

**Definition.** Pair programming is two developers working on the same change at the same time. Ensemble programming, also called mob programming, extends this to the whole team working on one change together.

**Purpose.** Both provide continuous review during development, rather than review after it.

**What it includes.** Real-time feedback on design and correctness; knowledge transfer, especially for new team members and unfamiliar areas; driver and navigator roles that rotate; their use for complex or risky changes, onboarding and design spikes; and policies on whether a paired change needs a further review before merge. Some teams treat a paired change as already reviewed; others keep a short review for traceability.

**Why it is needed.** Review after the fact cannot easily change a design that has already been implemented. Pairing moves the discussion to the moment the design is chosen.

**Example.** Ordering’s changes average about 150 changed lines and are reviewed within four working hours. A code-owners file requires review from the domain lead for changes to the `Order` aggregate and from the platform team for changes to the outbox relay. Review comments are labelled as blocking or suggestions. A review caught a new controller calling the payment provider’s client directly, bypassing the payment port; the author moved the call behind the port, and the team added an automated dependency rule so the issue cannot recur (<a href="#sec-static-analysis">Section 17.4</a>).

> [!WARNING]
>
> ### Common Pitfall
>
> Reviewing only what is in the diff. Reviewers comment on variable names while missing that the change duplicates logic that already exists elsewhere or puts a business rule in the wrong component. Ask first where the change belongs and whether it fits the design, then look at the details.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how changes are reviewed.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Asynchronous review of small changes | Default for most teams | Scales and leaves a record; risk of delays |
> | Pairing or ensemble with light review | Complex, risky or learning-heavy work | Early design feedback; more people per change |
> | Code owners for significant areas | Architecturally critical modules | Protects key design; owners can become bottlenecks |

<a id="sec-static-analysis"></a>

## 17.4 Static Analysis and Quality Gates

Many quality rules can be checked by tools on every change, freeing people to review what tools cannot. Quality gates turn selected checks into conditions for merging or releasing. The aim is to move every check that can be mechanized out of human review and into the editor and the pipeline, where it runs in seconds, never tires and never takes a comment personally. <a href="#fig-17-4">Figure 17.4</a> shows the checks in a typical pipeline.



<a id="fig-17-4"></a>

![Automated quality checks and gates in the delivery pipeline](../../assets/diagrams/rendered/ch17-gates.png)

*Figure 17.4: Automated quality checks and gates in the delivery pipeline*



<a id="sec_17_4_1"></a>

### 17.4.1 Linters, Formatters and Type Checkers

**Definition.** Linters detect suspicious patterns and convention violations in source code, formatters rewrite code into a standard layout, and type checkers verify that values are used consistently with their declared types.

**Purpose.** They catch whole classes of defects and inconsistencies automatically, in the editor and in the pipeline, before a person reads the code.

**What it includes.** A formatter run automatically, so that layout is never a review topic; linters with a curated rule set, starting from community defaults; strict type checking where the language supports it, including gradual typing in dynamic languages; the same configuration in editors and pipelines; and suppressions that require a reason and are reviewed. Tools are labelled examples; the principle is that each rule must prevent a real class of defect or confusion (Winters, Manshreck and Wright).

**Why it is needed.** People are inconsistent at checking mechanical rules and resent being asked to. Tools are consistent, fast and impersonal, which removes a source of friction from reviews.

<a id="sec_17_4_2"></a>

### 17.4.2 Architecture Rules as Code

**Definition.** Architecture rules as code are automated checks that verify structural constraints, such as allowed dependencies between layers and modules, naming of components and absence of cycles.

**Purpose.** They make architectural decisions enforceable, so that erosion is detected by the build rather than discovered months later.

**What it includes.** Dependency rules between layers and modules (<a href="ch06-modularity.md#sec-enforcing-boundaries">Section 6.3</a>), such as “domain must not depend on infrastructure”; cycle detection between packages (<a href="ch02-design-principles.md#sec-component-principles">Section 2.5</a>); rules on which modules may use which external libraries; checks that public interfaces of modules are the only entry points; and fitness functions that measure architectural characteristics over time (<a href="ch03-quality-attribute-tactics.md#sec-fitness-functions">Section 3.7</a> and <a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>). Rules are introduced with a baseline of existing violations, which are then reduced rather than ignored.

**Why it is needed.** Architecture diagrams describe intent; code describes reality. Automated rules keep the two aligned at the moment a change is made, which no amount of documentation can do.

<a id="sec_17_4_3"></a>

### 17.4.3 Metrics and Their Misuse

**Definition.** Code quality metrics are measurements of code properties, such as complexity, size, duplication, coupling, test coverage and change frequency.

**Purpose.** Used well, they point attention to areas that deserve it and show trends over time.

**What it includes.** Cyclomatic and cognitive complexity per function; duplication; coupling and instability between components (<a href="ch02-design-principles.md#sec-component-principles">Section 2.5</a>); test coverage as a signal of untested code rather than a target; hotspots, the combination of high complexity and frequent change, which identify where improvement pays most (<a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a>); trends rather than absolute values; and awareness that any metric used as a target will be gamed. <a href="#sec-code-design-metrics">Section 17.5</a> describes the metrics in detail.

<a href="#tbl-17-4">Table 17.4</a> summarizes how common metrics are best used.

<a id="tbl-17-4"></a>



Table 17.4: Code quality metrics: useful and misused applications

| Metric | Useful as | Misused as |
|:---|:---|:---|
| Complexity per function | Prompt to simplify the worst functions | Hard ceiling that forces artificial splitting |
| Duplication | Pointer to missing abstractions | Reason to merge code that changes for different reasons |
| Coupling and instability | Trend of dependency structure | Score compared across unlike components |
| Test coverage | Map of untested code | Target that rewards assertion-free tests |
| Hotspots | Priority list for refactoring | Judgment of the people who work there |



**Why it is needed.** Without metrics, quality discussions rely on impressions; with metrics used as targets, teams write tests that assert nothing to reach coverage thresholds. Metrics serve best as prompts for conversation, combined with judgment.

<a id="sec_17_4_4"></a>

### 17.4.4 Designing Quality Gates

**Definition.** A quality gate is a condition that a change or a build must meet to proceed, such as merging to the main branch or releasing to production.

**Purpose.** Gates make agreed standards non-negotiable for the issues that matter most, while leaving the rest to judgment.

**What it includes.** Gates on new code rather than on the whole codebase, so that legacy problems do not block every change; a small set of blocking conditions, such as failing tests, type errors, broken architecture rules, known vulnerable dependencies (<a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a>) and secrets in code; non-blocking reports for metrics and minor warnings; fast execution, so that gates do not slow feedback (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); and a process to change gates when they block legitimate work.

**Why it is needed.** Too few gates and standards erode; too many and teams learn to bypass them. Gates focused on new code and on high-value checks raise quality steadily without a confrontation with the past.

**Example.** Ordering’s pipeline runs the formatter, linter and strict type checker in under a minute, then tests, then architecture rules that forbid the domain from depending on adapters and forbid other modules from using Ordering’s persistence package. The gate blocks on failing checks, new architecture violations, vulnerable dependencies and detected secrets; complexity and coverage on changed code are reported in the pull request but do not block. The architecture rules started with a baseline of seventeen violations, now reduced to two.

<a id="sec_17_4_5"></a>

### 17.4.5 Ratcheting Quality on an Existing Codebase

**Definition.** A quality ratchet is a gate that records the current level of a measure — violations, warnings, complexity hotspots, coverage of critical code — and fails the build if a change makes it worse, while allowing it to improve. The recorded baseline is lowered whenever improvement is made, so that the level can only move in one direction.

**Purpose.** Strict gates cannot be switched on for a large existing codebase without blocking all work, and gates that only apply to “new code” leave the most changed and most problematic files untouched. A ratchet stops further decline immediately and turns improvement into a steady by-product of normal work.

**What it includes.** A baseline per measure and, where useful, per module, stored in the repository and updated by the build when a change improves it. Measures chosen for their link to change cost and risk: architecture violations (<a href="#sec_17_4_2">Section 17.4.2</a>), new warnings from linters and type checkers, complexity of the most frequently changed files and missing tests for critical paths. Reporting of the trend, so that the team sees progress. A “boy-scout” convention that changes to a file leave it slightly better, focused on the hotspots that the team will touch again (<a href="ch23-evolving-architecture.md#sec_23_2_2">Section 23.2.2</a>). And a time-boxed exception procedure for urgent fixes that must temporarily worsen a measure, with a follow-up task.

**Why it is needed.** Teams faced with thousands of warnings either ignore them all or schedule a clean-up that never happens. A ratchet makes the clean-up continuous and proportional to activity: the parts of the code that change most improve fastest, which is where improvement pays.

**Example.** When the Order service enabled stricter type checking, the first run reported 2,140 errors. The team stored the count per module as a baseline; the build fails if a module’s count rises and lowers the baseline when it falls. The count reached zero in the domain and application packages in four months and in the adapters in seven.

> [!WARNING]
>
> ### Common Pitfall
>
> Coverage targets as quality. Management sets an 80 % coverage gate, and the team writes tests that call code without asserting anything. Coverage rises, protection does not. Use coverage to find untested code, and judge tests by what they would catch (<a href="ch16-testable-architecture.md#sec-unit-testing-principles">Section 16.2</a>).

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how automated checks influence merging.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Blocking gates on new code | High-value checks with low false-positive rates | Steady improvement; needs a process for exceptions |
> | Reports without blocking | Metrics that need judgment | Informs reviews; easy to ignore |
> | Gates on the whole codebase | Small or new codebases | Uniform standard; blocks change in legacy code |

<a id="sec-code-design-metrics"></a>

## 17.5 Code and Design Metrics

<a href="#sec_17_4_3">Section 17.4.3</a> introduced metrics as prompts for attention and warned against using them as targets. This section describes the metrics most useful to a software architect in more detail: what each measures, how it is computed, what it says about the design and where it misleads. Metrics fall into four families: complexity of units of code, structure of dependencies between modules, evolution of the code over time, and effectiveness of the tests. <a href="#fig-17-5">Figure 17.5</a> shows the families and the decisions each one informs.



<a id="fig-17-5"></a>

![Families of code and design metrics and the decisions they inform](../../assets/diagrams/rendered/ch17-metrics.png)

*Figure 17.5: Families of code and design metrics and the decisions they inform*



<a id="sec_17_5_1"></a>

### 17.5.1 Complexity Metrics: Cyclomatic, Cognitive and CRAP

**Definition.** Cyclomatic complexity counts the independent paths through a function: one plus the number of decision points such as conditions, loops and case branches (McCabe). Cognitive complexity, defined by SonarSource, scores how hard a function is for a person to follow, adding weight for nesting and for breaks in linear flow rather than counting paths. The CRAP score (Change Risk Anti-Patterns) combines cyclomatic complexity with test coverage: for a method with complexity *c* and coverage *p* percent, CRAP equals *c*² × (1 − *p*/100)³ + *c* (Savoia and Evans).

**Purpose.** Complexity metrics locate the functions that are hardest to understand, test and change. CRAP adds the question that matters most for change risk: is the complex code protected by tests?

**What it includes.** Cyclomatic complexity as a lower bound on the number of test cases needed to cover each path, useful for test planning; cognitive complexity as the better guide to readability, because a flat `switch` with ten cases is simple to read but scores ten cyclomatically; CRAP as a ranking of risky methods, where a fully tested method scores only its complexity and an untested method with complexity 10 scores 110, with 30 a commonly used threshold above which a method is considered risky to change; thresholds applied to new and changed functions rather than to the whole codebase; and results reviewed per function together with how often it changes (<a href="#sec_17_5_3">Section 17.5.3</a>).

**Why it is needed.** Complex, untested code is where defects concentrate and where changes take longest. Without a measure, teams argue about which code is “bad”; with one, they can rank it and start with the code that is both complex and changed often.

<a id="sec_17_5_2"></a>

### 17.5.2 Dependency and Cohesion Metrics

**Definition.** Dependency metrics measure how modules depend on each other. Afferent coupling (Ca) counts the modules that depend on a module; efferent coupling (Ce) counts the modules it depends on. Instability is I = Ce / (Ca + Ce), from 0 (stable, depended on) to 1 (unstable, dependent). Abstractness A is the share of abstract types in the module, and distance from the main sequence is D = \|A + I − 1\| (Martin). Cohesion metrics, such as lack of cohesion in methods (LCOM) from the object-oriented metric suite of Chidamber and Kemerer, measure how far the methods of a class use the same data.

**Purpose.** These metrics test whether the dependency structure follows the component principles of <a href="ch02-design-principles.md#sec-component-principles">Section 2.5</a>: dependencies point toward stability, stable modules are abstract, and classes and modules hold together around one responsibility.

**What it includes.** Instability and abstractness computed per module or package in the build and plotted, so that modules in the “zone of pain” (stable and concrete, hard to change because many depend on them) or the “zone of uselessness” (abstract and depended on by nobody) are visible; cycles between modules reported as violations rather than as a metric (<a href="ch06-modularity.md#sec-enforcing-boundaries">Section 6.3</a>); the number of modules a typical change touches, which measures coupling as it is felt; LCOM and the size of classes as prompts to split classes that serve several purposes; connascence (<a href="ch02-design-principles.md#sec-cohesion-coupling">Section 2.2</a>) as the vocabulary for discussing what kind of coupling a metric has found; and the other measures of the Chidamber and Kemerer suite, such as coupling between objects and depth of inheritance, used where object-oriented design dominates.

**Why it is needed.** Dependency structure degrades one import at a time, and no single change looks harmful. Measured per module and tracked over time, these metrics show the drift before it becomes a tangle that blocks extraction or independent deployment (<a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a>).

<a id="sec_17_5_3"></a>

### 17.5.3 Evolutionary Metrics: Churn, Hotspots and Change Coupling

**Definition.** Evolutionary metrics are derived from version-control history rather than from the code alone. Churn measures how often and how much a file changes. A hotspot is code that is both complex and changed often. Change coupling, also called temporal coupling, identifies files that are repeatedly changed together in the same commits although they may not depend on each other in the code (Tornhill).

**Purpose.** They show where complexity actually costs the team, because complex code that never changes costs little, and they reveal hidden dependencies that static analysis cannot see.

**What it includes.** Hotspot analysis that ranks files by change frequency multiplied by a complexity measure, used to choose refactoring targets (<a href="ch23-evolving-architecture.md#sec-technical-debt">Section 23.2</a>); change coupling between modules owned by different teams, which signals a boundary in the wrong place (<a href="ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a>); change coupling between production code and test code, which is expected, separated from coupling between unrelated modules, which is not; the number of authors per file as an indicator of coordination cost and knowledge risk; and analysis over a window long enough to be meaningful, such as the last six to twelve months.

**Why it is needed.** Static metrics describe the code as it is; evolutionary metrics describe how the team works with it. A boundary that is clean in the dependency graph but crossed by most changes is not working, and only history shows it.

<a id="sec_17_5_4"></a>

### 17.5.4 Test Effectiveness Metrics

**Definition.** Test effectiveness metrics measure how well the tests protect the code: line and branch coverage measure which code the tests execute, and the mutation score measures the share of small injected faults that the tests detect (<a href="ch16-testable-architecture.md#sec_16_2_5">Section 16.2.5</a>).

**Purpose.** They distinguish code that is executed by tests from code that is actually checked by them, and they complete complexity metrics such as CRAP.

**What it includes.** Branch coverage of changed code reported in each pull request; coverage of the whole codebase tracked as a trend, not gated; mutation scores for domain logic and other code where defects are costly, run on changed code or nightly because mutation testing is slow; flakiness and test run time as measures of the suite’s health (<a href="ch16-testable-architecture.md#sec_16_4_5">Section 16.4.5</a>); and escaped defects traced back to the missing test.

**Why it is needed.** Coverage alone rewards tests that execute code without checking it. Combined with mutation scores and escaped defects, it shows where the tests are weak and where adding tests pays most.

<a id="sec_17_5_5"></a>

### 17.5.5 Using Metrics in Practice

**Definition.** A metrics practice is the team’s agreed set of metrics, the thresholds or trends it watches, where results are shown and how they lead to action.

**Purpose.** It turns measurements into decisions and keeps metrics from becoming either noise or targets.

**What it includes.** A small set of metrics chosen for the system’s driving characteristics, such as cognitive complexity and CRAP for maintainability, instability and cycles for modularity, and hotspots for evolvability; thresholds applied as ratchets on new and changed code (<a href="#sec_17_4_5">Section 17.4.5</a>), with whole-codebase values tracked as trends; results shown where decisions are made, in pull requests for unit-level metrics and in a monthly review for structural and evolutionary ones; fitness functions for the metrics that protect architecture decisions (<a href="ch03-quality-attribute-tactics.md#sec-fitness-functions">Section 3.7</a>); delivery measures, such as lead time and change failure rate, as the outcome the code metrics should improve (<a href="ch24-socio-technical-architecture.md#sec-delivery-performance">Section 24.4</a>); and composite indices, such as a maintainability index, treated with caution, because a single number hides which property changed. Static-analysis platforms and history-analysis tools compute most of these metrics and are labelled examples. <a href="#tbl-17-5">Table 17.5</a> summarizes the metrics, their usual thresholds and the decision each informs.

<a id="tbl-17-5"></a>



Table 17.5: Code and design metrics, thresholds and decisions

| Metric | What it measures | Usual starting threshold | Decision it informs |
|:---|:---|:---|:---|
| Cyclomatic complexity | Independent paths through a function | 10 per function | How many tests a function needs; whether to split it |
| Cognitive complexity | Effort to read a function | 15 per function | Which functions to simplify first |
| CRAP | Complexity not protected by tests | 30 per method | Where to add tests before changing code |
| Instability and abstractness | Direction and abstraction of module dependencies | Distance from main sequence below 0.3 | Where to introduce interfaces or move dependencies |
| Cycles between modules | Mutual dependencies | Zero | Which dependency to invert or remove |
| LCOM and class size | Cohesion of a class | Trend rather than threshold | Which classes to split |
| Hotspots | Complex code that changes often | Top ten files | Refactoring priorities |
| Change coupling | Files changed together across boundaries | Trend per pair of modules | Whether a boundary is in the wrong place |
| Coverage of changed code | Code executed by tests | Reported, not gated | Where tests are missing |
| Mutation score | Faults detected by tests | Trend for domain code | Where tests are weak |



The thresholds are common starting points from the tools and literature, not standards; calibrate them to the codebase and change them through a recorded decision.

**Why it is needed.** Metrics chosen without a purpose create dashboards nobody reads; metrics imposed as targets are gamed. A small set, tied to the system’s characteristics and reviewed where decisions are made, keeps attention on the code that matters.

**Example.** The ordering team measures cognitive complexity and CRAP on every pull request, blocking only new methods with a CRAP score above 30; instability, abstractness and cycles per module in the nightly build; and hotspots and change coupling in a monthly review. In the first review, the pricing rules engine was both the top hotspot and the module most often changed together with Ordering, which led to the Pricing port refactoring described in <a href="ch23-evolving-architecture.md#sec-evolution-worked-example">Section 23.6</a>. The first CRAP report listed fourteen methods above 30, all in the 1,200-line application service of <a href="#sec-code-quality-worked-example">Section 17.7</a>; they were covered by characterization tests before it was split.

> [!WARNING]
>
> ### Common Pitfall
>
> Metric as target. Management sets a goal of reducing average cyclomatic complexity by twenty percent. Developers split functions mechanically into helpers with meaningless names, the average falls, and the code becomes harder to read. Use metrics to find where to look, judge the code itself, and measure success by delivery outcomes such as lead time and change failure rate.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how metrics influence changes.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Thresholds as ratchets on new and changed code | Metrics with clear meaning, such as CRAP and cycles | Steady improvement without blocking legacy changes |
> | Trends reviewed periodically | Structural and evolutionary metrics | Informs refactoring priorities; depends on the review happening |
> | Reports only | Early adoption or contested metrics | No friction; easy to ignore |

<a id="sec-professional-practice"></a>

## 17.6 Professional Practice

Tools and techniques do not sustain quality by themselves. Quality depends on how developers work: how they take responsibility, estimate, learn and say no. Craftsmanship in this sense is not perfectionism; it is the consistent application of known good practice, with judgment about when a trade-off is justified and honesty about its cost. <a href="#fig-17-6">Figure 17.6</a> shows the practices that support sustainable quality.



<a id="fig-17-6"></a>

![Professional practices that sustain code quality over time](../../assets/diagrams/rendered/ch17-practice.png)

*Figure 17.6: Professional practices that sustain code quality over time*



<a id="sec_17_6_1"></a>

### 17.6.1 Ownership and Responsibility

**Definition.** Professional ownership is the acceptance by developers of responsibility for the quality, behaviour and operability of the code they write, beyond the moment it is merged.

**Purpose.** It aligns individual work with the long-term health of the system and with the experience of its users.

**What it includes.** Writing code that the developer is prepared to support in production; testing one’s own work rather than relying on others to find defects (Martin, *The Clean Coder*); fixing broken windows, small signs of neglect that invite more neglect (Thomas and Hunt); taking part in operations for the code one writes, in “you build it, you run it” models; and collective ownership of shared code, where anyone may improve any part under the team’s conventions.

**Why it is needed.** When quality is someone else’s job, such as a separate test team or an operations team, developers lose the feedback that would improve their work. Ownership closes that loop.

<a id="sec_17_6_2"></a>

### 17.6.2 Saying No and Negotiating Quality

**Definition.** Negotiating quality is the practice of making the cost and risk of shortcuts visible to the people who decide priorities, and refusing commitments that cannot be met without harming the system.

**Purpose.** It keeps quality decisions explicit and shared rather than made silently under pressure.

**What it includes.** Estimates given as ranges with assumptions, not as promises (Martin, *The Clean Coder*); explaining trade-offs in business terms, such as risk of incidents or slower future delivery; offering options, such as reduced scope at full quality instead of full scope at reduced quality; recording deliberate shortcuts as technical debt with an owner and a plan (<a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a>); and refusing to skip practices, such as tests or review, that are part of the definition of done.

**Why it is needed.** Pressure to deliver is constant, and shortcuts are invisible to those who request them. Without professionals who make the cost visible, quality is traded away one deadline at a time.

<a id="sec_17_6_3"></a>

### 17.6.3 Deliberate Learning

**Definition.** Deliberate learning is the continuous, intentional improvement of a developer’s skills and knowledge, as an individual and as a team.

**Purpose.** It keeps a team able to apply current practices and to understand the tools and domains it works with.

**What it includes.** Regular investment in learning, such as reading, courses and conferences (Thomas and Hunt); practice exercises on small problems to improve technique; learning the business domain, not only technology; internal knowledge sharing through talks, design reviews and written guides; blameless post-incident reviews that turn failures into lessons; and time for learning that is planned, not taken from evenings.

**Why it is needed.** Technology and domains change faster than any single training can cover. Teams that do not learn continuously apply yesterday’s practices to today’s problems and accumulate avoidable debt.

<a id="sec_17_6_4"></a>

### 17.6.4 Sustainable Pace and Team Health

**Definition.** Sustainable pace is a rate of work that a team can maintain indefinitely without degrading the quality of its work or the well-being of its members.

**Purpose.** It keeps the conditions under which careful work is possible.

**What it includes.** Avoidance of prolonged overtime, which increases defects and turnover; planning that includes refactoring, review and operational work rather than treating them as overhead; limits on work in progress, so that people finish tasks rather than juggle them; psychological safety, so that people raise problems and admit mistakes early; and attention to cognitive load, which architecture and team design influence (<a href="ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a>).

**Why it is needed.** Tired, overloaded developers make more mistakes, skip practices and leave. A codebase cannot remain healthy if the team that maintains it does not.

**Example.** Ordering’s definition of done includes tests, review, updated documentation and dashboards for new behaviour. When a sales event deadline put a loyalty feature at risk, the team offered to ship a simplified version on time with full tests, and the product owner accepted. A recorded shortcut, a hard-coded campaign rule, was entered in the debt register with a removal date and was removed three weeks later. The team reserves four hours a week for learning and holds a monthly session on a refactoring or design topic.

> [!WARNING]
>
> ### Common Pitfall
>
> Silent shortcuts. A developer skips tests to meet a deadline and tells nobody. The debt is invisible, unowned and never repaid, and the next developer inherits a trap. Make shortcuts explicit, agreed and recorded, or do not take them.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a team responds to schedule pressure.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Reduce scope, keep quality | Most deadlines | Sustainable; requires negotiation with stakeholders |
> | Deliberate, recorded shortcut | Short-term business need outweighs cost | Speed now; debt with owner and plan |
> | Move the deadline | Scope and quality are both essential | Predictable result; business cost of delay |

<a id="sec-code-quality-worked-example"></a>

## 17.7 Worked Example — Raising Code Quality in the Order Service

*In practice:* After the first year of the rebuild, change lead time in Ordering had risen from one day to four. A review found three conflicting ways of handling errors, an application service of 1,200 lines, reviews that took two days, and a domain package that had acquired eleven dependencies on adapters despite the hexagonal design (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>). None of these problems had been introduced in a single change. Each had grown through shortcuts that were reasonable at the time, under deadline pressure, and unnoticed because no tool checked the boundaries and reviewers focused on the lines in each diff. The team agreed to treat quality as a set of explicit, measured practices rather than as good intentions.

**Design.** <a href="#tbl-17-6">Table 17.6</a> records the quality measures the team adopted.

<a id="tbl-17-6"></a>



Table 17.6: Code quality measures for the Order service

| Concern | Decision |
|:---|:---|
| Readability | Use-case and domain naming; one error-handling convention; shared logging library |
| Refactoring | Refactor within each feature change; large-scale plan for the 1,200-line service |
| Review | Small changes, four-hour turnaround, code owners for aggregate and relay, labelled comments |
| Static analysis | Formatter, linter and strict types in the editor and pipeline |
| Architecture rules | Dependency rules for domain and module boundaries, with a shrinking baseline |
| Gates | Block on tests, types, new architecture violations, vulnerable dependencies and secrets |
| Metrics | Hotspot report monthly; coverage of changed code reported, not gated |
| Practice | Definition of done; debt register; weekly learning time |



**Errors and ratchets.** The three error-handling styles were replaced by one strategy, documented with examples in the repository: result types for domain outcomes, exceptions translated at adapters for technical faults, and logging once where a failure is handled (<a href="#sec_17_1_5">Section 17.1.5</a>). Stricter type checking and the architecture rules were introduced as ratchets, so that no module could get worse while the backlog of existing findings was reduced in the course of normal changes (<a href="#sec_17_4_5">Section 17.4.5</a>).

**Verification.** The team tracked change lead time, review turnaround, architecture violations and defects for two quarters. The architecture baseline fell from eleven violations to none in the domain package, and the large application service was split into five use-case services through twenty-three small refactoring changes. Each change was released on its own and none required a feature freeze. The hotspot report showed that the files changed most often were also the most complex, and the team used it to order the refactoring work, starting where every later feature would benefit.

**Alternatives considered.** The team discussed three other responses before adopting the measures. A “quality sprint” that would stop feature work for a month was rejected because the problems had grown through daily shortcuts and would grow back the same way; a one-off clean-up does not change the conditions that created the mess. Rewriting the 1,200-line application service in one change was rejected because no test described its behaviour well enough to make a rewrite safe, and because a large change would have taken longer to review than the problems it removed. A coverage gate of eighty percent on the whole codebase was proposed by management and rejected in favour of reporting coverage of changed code, because a global gate would have rewarded tests that execute code without checking it and penalized changes to the oldest, least-tested files, which most needed changing.

**The working agreement.** The measures were written into a one-page working agreement in the repository, reviewed by the whole team and revisited each quarter. It states the review turnaround target, the size of change above which a reviewer may ask for a split, the labels for review comments (blocking, suggestion, question), the error-handling convention with links to examples, and the rule that every new architecture violation needs either a fix or an entry on the allow-list with an owner and a date. The debt register uses the fields of <a href="ch23-evolving-architecture.md#sec-technical-debt">Section 23.2</a>, and the team spends the weekly learning hour on a rotating topic chosen from recent review comments.

**Figures behind the result.** The team kept the figures that showed the trend. Pull requests fell from a median of 480 changed lines to 140. Review turnaround fell from two days to under four hours at the median. Escaped defects fell from an average of eight per quarter to four. The application service’s twenty-three refactoring changes were each under 300 lines, each passed the full suite, and the slowest took one day from start to merge. The domain package’s eleven dependencies on adapters fell to none within two quarters, after which the architecture rule changed from a ratchet to an absolute check.

**Result.** Change lead time returned to about one day, review turnaround fell to under four hours, and defects found after merge fell by half. New team members made their first production change within their first week, against three weeks before.

> [!NOTE]
>
> ### Review Checklist — Code Quality and Craftsmanship
>
> - Names follow the domain language, and units are small, deep and consistent across the codebase.
> - Comments explain why and document interfaces; architecture decisions are recorded.
> - Refactoring is continuous, behaviour-preserving and protected by tests.
> - Refactoring happens before and during feature work, in small steps with automated tools.
> - Reviews check design and boundaries first, are fast, and use small changes.
> - Formatting, linting, typing and architecture rules are automated in editor and pipeline.
> - Gates block on high-value checks for new code; metrics inform rather than dictate.
> - Shortcuts are explicit and recorded, and the team works at a sustainable pace.
> - One error-handling strategy separates domain outcomes from technical faults and logs each failure once.
> - Quality gates on existing code are ratchets that block decline and lower the baseline as code improves.
> - A small set of code and design metrics, such as cognitive complexity, CRAP, instability, cycles and hotspots, is measured, reviewed where decisions are made and never used as a target.

<a id="sec_17_8"></a>

## 17.8 Chapter Review

<a id="sec_17_8_1"></a>

### 17.8.1 Key Takeaways

- Code is read far more often than written; names from the domain language, deep functions and classes, and one consistent error-handling strategy keep it readable at scale.
- Refactoring is continuous, small and behaviour-preserving; code smells are triggers, and tests and tools make each step safe.
- Code review is architecture practice: review small changes for design and boundaries, and leave formatting to tools.
- Static analysis and quality gates check what tools can check; block on new and changed code and ratchet an existing code base instead of demanding perfection at once.
- Metrics such as complexity, coupling, churn and hotspots are prompts for attention, never targets in themselves.
- Quality is sustained by professional practice: ownership, the ability to negotiate scope rather than quality, deliberate learning and a sustainable pace.

<a id="sec_17_8_2"></a>

### 17.8.2 Review Questions

1.  Why is error handling a design decision, and what single strategy did the Order service team adopt (<a href="#sec-readable-code">Section 17.1</a> and <a href="#sec-code-quality-worked-example">Section 17.7</a>)?
2.  When is a planned large-scale refactoring or a rewrite justified instead of continuous refactoring (<a href="#sec-refactoring">Section 17.2</a>)?
3.  What should a reviewer look for in a change to protect the architecture, and what should be left to tools (<a href="#sec-code-review">Section 17.3</a>)?
4.  How does a ratchet introduce a quality gate on a code base with many existing violations (<a href="#sec-static-analysis">Section 17.4</a>)?
5.  Why can a metric used as a target make code worse, and how should churn and hotspots be used instead (<a href="#sec-code-design-metrics">Section 17.5</a>)?

<a id="sec_17_9"></a>

## 17.9 Further Reading

<!-- library:further-reading ch17 -->

- Fowler, M. *Refactoring: Improving the Design of Existing Code*. Addison-Wesley, 1999. The refactoring catalogue and code smells. The second edition (2018) revises the catalogue.
- Martin, R. C. *Clean Code: A Handbook of Agile Software Craftsmanship*. Prentice Hall, 2008. Naming, functions, comments and formatting.
- Martin, R. C. *The Clean Coder: A Code of Conduct for Professional Programmers*. Prentice Hall,
  2011. Professional responsibility, estimation and saying no.
- Thomas, D. and Hunt, A. *The Pragmatic Programmer*, 20th anniversary ed. Addison-Wesley, 2019. Broken windows, ownership and continuous learning.
- Winters, T., Manshreck, T. and Wright, H. *Software Engineering at Google*. O’Reilly Media, 2020. Style guides, code review and static analysis at scale.
- McCabe, T. J. “A Complexity Measure.” *IEEE Transactions on Software Engineering* SE-2(4), 1976, pp. 308–320. The definition of cyclomatic complexity.
- Campbell, G. A. *Cognitive Complexity: A New Way of Measuring Understandability*. SonarSource white paper, 2018. A readability-oriented complexity measure.
- Savoia, A. and Evans, B. *CRAP metric and Crap4j*. 2007. Change risk from complexity and coverage.
- Chidamber, S. R. and Kemerer, C. F. “A Metrics Suite for Object Oriented Design.” *IEEE Transactions on Software Engineering* 20(6), 1994, pp. 476–493. Coupling, cohesion and inheritance metrics.
- Tornhill, A. *Your Code as a Crime Scene*, 2nd ed. Pragmatic Bookshelf, 2024. Hotspots, change coupling and other metrics from version-control history.
- Ousterhout, J. *A Philosophy of Software Design*, 2nd ed. Yaknyam Press, 2021. Deep modules, interface comments and complexity.
- Orosz, G. *The Software Engineer’s Guidebook*. Pragmatic Engineer, 2023. Code review, ownership and professional practice across career levels.
- Ciceri, C., Farley, D., Ford, N., Harmel-Law, A., Keeling, M., Lilienthal, C., Rosa, J., von Zitzewitz, A., Weiss, R. and Woods, E. *Software Architecture Metrics*. O’Reilly, 2022. Metrics for modularity, coupling and delivery used in architecture reviews.

<!-- /library -->

- Section 17.3 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 6, Secure Code Review](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch06-secure-code-review.md#sec-secure-code-review).

---

← [16. Testable Architecture](ch16-testable-architecture.md) · [Contents](../../README.md) · [18. Secure Software Design](ch18-secure-software-design.md) →
