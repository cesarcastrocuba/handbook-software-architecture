← [The Software Architect Role](../front-matter/software-architect-role.md) · [Contents](../../README.md) · [2. Design Principles](ch02-design-principles.md) →

<a id="sec-software-architecture-foundations"></a>

# 1. Software Architecture Foundations

Software architecture is the set of decisions about a system’s structure that are expensive to change and that determine whether the system can meet its quality goals. This chapter defines what those decisions are, how to recognize the ones that matter, how to express the qualities they serve, how to compare alternatives and how much of this work belongs before the first line of code.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A team needs a shared vocabulary for “architecture”, “design” and “code” before discussing a system.
> - Stakeholders ask for a system that is “fast, scalable and secure” without saying what that means.
> - A design discussion keeps comparing options on taste instead of on explicit criteria.
> - A team must decide how much design to do before starting delivery.

> [!TIP]
>
> ### Key Takeaway
>
> Architecture is the subset of design that is costly to reverse and that decides the system’s qualities. Identify those decisions early, state the qualities they serve as measurable characteristics, compare options by explicit trade-offs, and defer everything else until it is cheap to decide.

<a id="sec-structures-and-views"></a>

## 1.1 Architecture, Design and Code: Structures and Views

Architecture, design and code are points on one continuum of decisions. What separates them is not the level of detail but the cost of changing a decision and its effect on system-wide qualities. <a href="#fig-1-1">Figure 1.1</a> shows the three families of structure and the questions each one answers.



<a id="fig-1-1"></a>

![The three families of structure and the questions each answers](../../assets/diagrams/rendered/ch01-structures.png)

*Figure 1.1: The three families of structure and the questions each answers*



The structures of one system sit inside two wider views: the solution that combines several systems, and the enterprise that owns the portfolio of all of them. A software architect who knows where the system sits in that portfolio can tell which decisions are local and which are constrained from above. The *Enterprise Architecture Handbook* compares the three disciplines from the enterprise side in [Section 1.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch01-enterprise-architecture-foundations.md#sec-ea-sa-swa).

<a id="sec_1_1_1"></a>

### 1.1.1 What Software Architecture Is

**Definition.** The software architecture of a system is the set of structures needed to reason about the system: its software elements, the relations among them and the properties of both. In practice it is also the set of significant design decisions that shaped those structures and the reasons for them.

**Purpose.** Architecture gives a team a model of the system that is small enough to reason about and precise enough to predict behavior. With it, the team can tell whether a change is local or system-wide, whether a quality goal is achievable, and where a new feature belongs.

**What it includes.** Elements, such as modules, services, components, data stores and the connectors between them; relations, such as “uses”, “calls”, “is deployed on” or “owns”; properties of both, such as responsibilities, interfaces, throughput limits or failure behavior; and the rationale that explains why the structure is as it is. Design covers the same kinds of decisions at a finer grain, such as the internal shape of one module, and code is the executable result. The boundary moves with context: in a small service, the choice of persistence library may be architectural; in a large platform, it may be a local design decision.

**Why it is needed.** Every system has an architecture, whether it was designed or not. An unexamined architecture is the accidental sum of local choices, and its properties, such as latency, testability or ease of change, are discovered in production rather than chosen in advance.

<a id="sec_1_1_2"></a>

### 1.1.2 Structures and Views

**Definition.** A structure is a set of elements and relations that exists in the system itself. A view is a representation of one structure, written for a particular audience and concern.

**Purpose.** No single diagram can show everything about a system. Separating structures, and documenting each through the views that its readers need, lets each question be answered with the smallest accurate picture.

**What it includes.** Three families of structure cover most needs. Module structures show how the code is divided into units of implementation and how those units depend on each other; they answer questions about change, reuse and team ownership. Component-and-connector structures show the runtime elements and how they interact; they answer questions about performance, availability and data flow. Allocation structures map software onto its environment, such as hardware, deployment units, teams or files; they answer questions about deployment, cost and organization. A view selects elements from one structure, names its notation and audience, and states what it omits. <a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a> covers how to keep views close to the code.

**Why it is needed.** Mixing structures in one diagram creates boxes that are simultaneously a package, a process and a team, and arrows that mean “imports” in one place and “sends a message” in another. Such diagrams look complete but cannot support a decision.

<a id="sec_1_1_3"></a>

### 1.1.3 Stakeholders, Concerns and Viewpoints

**Definition.** A stakeholder is a person or role with an interest in the system, such as a developer, an operator, a security reviewer or a product owner. A concern is a question that a stakeholder needs the architecture to answer. A viewpoint is a reusable convention for building views that address a given set of concerns.

**Purpose.** Starting from stakeholders and concerns decides which views are worth producing and how detailed each must be. It replaces “document the architecture” with “answer these questions for these people”, which is a task that can be finished and checked.

**What it includes.** A short list of stakeholders and the concerns each brings: developers need to know where a change belongs and what it may depend on; operators need deployment units, failure modes and runbooks; security reviewers need trust boundaries and data flows; product owners need to know what is expensive to change. For each concern, a viewpoint names the structure, the notation and the level of detail that answers it, so that two views built with the same viewpoint can be compared. The <span data-source="iso-iec-ieee-42010">ISO/IEC/IEEE 42010</span> standard formalizes these terms; most teams need only the idea, not the full apparatus. A concern that no view answers is a gap; a view that answers no concern is a candidate for deletion.

**Why it is needed.** Architecture descriptions written without named readers tend to be either too abstract for developers or too detailed for everyone else, and they go stale because nobody depends on them. Tying each view to a concern gives it an owner and a reason to stay current.

<a id="sec_1_1_4"></a>

### 1.1.4 Styles, Patterns and Tactics

**Definition.** An architectural style is a named family of systems that share a structural organization, such as layered, event-driven or microservices. A pattern is a proven solution to a recurring problem in a context, at any scale. A tactic is a single design decision that influences one quality attribute, such as caching, retrying or replicating.

**Purpose.** Distinguishing the three keeps design discussions at the right level. A style shapes the whole system and is chosen rarely; patterns solve specific problems within it; tactics tune one characteristic. Confusing them leads to adopting a style to solve a local problem, or to tuning tactics when the style itself is the obstacle.

**What it includes.** Styles, covered in <a href="ch04-architectural-styles.md#sec-architectural-styles">Chapter 4</a>, which set the partitioning, the deployment topology and the main communication mechanisms; patterns, covered in Chapters <a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">5</a>, <a href="ch07-design-patterns.md#sec-design-patterns">7</a> and Part IV, which combine elements to solve problems such as persistence, integration or consistency; and tactics, covered in <a href="ch03-quality-attribute-tactics.md#sec-quality-attribute-tactics">Chapter 3</a>, which are the smallest unit of architectural reasoning about qualities. Patterns are built from tactics, and styles are combinations of patterns that have proved stable together. Each comes with known costs: a style that promotes deployability usually adds operational complexity, and a pattern that improves availability usually adds latency or coupling somewhere else.

**Why it is needed.** Without this vocabulary, “we use microservices” is offered as an answer to a latency problem, and “add a cache” is offered as an answer to a modularity problem. Naming the level of a proposal makes it possible to judge whether it addresses the actual concern.

**Example.** In the reference checkout, the Order service has a module structure of `domain`, `application`, `adapters` and `bootstrap`; a component-and-connector structure in which an HTTP endpoint and a message consumer call the order handler, which calls the Inventory and Payments services and a database; and an allocation structure in which the service runs as three containers in two zones and is owned by one team. A question about the cost of changing the payment provider is answered by the module view; a question about latency under load, by the runtime view.

> [!WARNING]
>
> ### Common Pitfall
>
> Drawing one “architecture diagram” that mixes code modules, running processes and infrastructure. It looks informative in a slide but cannot answer a question about change or about runtime behavior. State which structure each diagram shows and keep the meaning of boxes and arrows consistent within it.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide which structures to document first.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Module view first | Main risks are change, testability or team ownership | Guides code organization; says little about runtime qualities |
> | Runtime view first | Main risks are latency, availability or data flow | Guides deployment and resilience; hides code coupling |
> | Allocation view first | Main risks are cost, deployment or organizational boundaries | Clarifies ownership and environments; needs the other views to explain behavior |

<a id="sec-architectural-significance"></a>

## 1.2 Architectural Significance and the Cost of Change

Not every design decision deserves architectural attention. This section gives a test for the ones that do and explains why reversibility, not size, is the deciding factor. <a href="#fig-1-2">Figure 1.2</a> summarizes the test as three questions.



<a id="fig-1-2"></a>

![A test for architectural significance](../../assets/diagrams/rendered/ch01-significance.png)

*Figure 1.2: A test for architectural significance*



<a id="sec_1_2_1"></a>

### 1.2.1 Architecturally Significant Decisions

**Definition.** A decision is architecturally significant when it has a broad effect on structure, on a quality the system must achieve, on its interfaces or dependencies, or on how the system is built and operated, and when reversing it later would be expensive.

**Purpose.** A significance test focuses scarce attention on the few decisions that shape the system and leaves the rest to the people closest to the code. It also tells the team which decisions need a written record and a review.

**What it includes.** Signals of significance include: the decision affects a quality attribute named in the system’s goals; it crosses module or team boundaries; it introduces or removes an external dependency, such as a store, a protocol or a provider; it constrains future options, such as a data model shared by several components; or it is visible to clients through an interface. A decision that is local, easy to test and cheap to undo is design, even if it is technically difficult. Significant decisions are recorded in decision records in the repository (<a href="ch22-architecture-as-code.md#sec-decision-records">Section 22.3</a>). The *Solutions Architecture Handbook* applies the same test at solution level in its [Section 3.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch03-architecture-decisions.md#sec_3_1).

**Why it is needed.** Without a significance test, teams either debate every choice, which slows delivery, or debate none, which lets expensive commitments slip in as implementation details. Both failures are common, and the second is more costly.

<a id="sec_1_2_2"></a>

### 1.2.2 Cost of Change and Reversibility

**Definition.** The cost of change of a decision is the effort and risk needed to reverse it once the system depends on it. Reversibility describes how quickly that cost grows over time.

**Purpose.** Thinking in reversibility lets the team move fast on decisions that are cheap to undo and slow down only where reversal becomes expensive. It turns “should we design more?” into “what will this cost to change in six months?”.

**What it includes.** An estimate of what depends on the decision now and what will depend on it later, such as stored data, published contracts, client code or team skills; options to keep a decision reversible, such as an interface around a dependency, a feature flag or a migration path; and an explicit note when a decision is deliberately irreversible, such as a public identifier format. Data and published interfaces are the usual sources of irreversibility: code can be rewritten, but data written in one shape and clients built against one contract persist.

**Why it is needed.** Costs of change grow quietly. A storage format chosen in week one may be read by ten consumers in year two. Making reversibility explicit is the cheapest way to avoid locking the system into choices that were never really made.

<a id="sec_1_2_3"></a>

### 1.2.3 Kinds of Architectural Decisions

**Definition.** Architectural decisions fall into recurring kinds: structural decisions about elements and boundaries, technology decisions about platforms and libraries, data decisions about models and ownership, interface decisions about contracts between parts, and process decisions about how the system is built, tested and released.

**Purpose.** Naming the kind of a decision tells the team what evidence it needs and who should be involved. A data decision needs the consumers of that data; an interface decision needs the clients; a technology decision needs the operators who will run it.

**What it includes.** For each kind, typical examples and its usual reversibility. Structural decisions, such as splitting a module or choosing a style, are moderately reversible while the code is small and grow harder with every dependency. Technology decisions are reversible when wrapped by adapters and hard when they leak into the domain. Data decisions, such as identifiers, schemas and ownership, are the least reversible because data outlives code. Interface decisions are hard to reverse once external clients exist, and easy while all clients are internal and deploy together. Process decisions, such as branching strategy or test levels, are usually reversible but shape every other kind indirectly. Keeping a light classification in the decision log also shows whether the team is over-investing in one kind, typically technology, while neglecting another, typically data.

**Why it is needed.** Teams tend to spend most debate on technology because it is visible and familiar, while data and interface decisions are taken implicitly in the first sprint. A classification brings the quiet, expensive decisions into the same light as the loud, cheap ones.

**Example.** For the Order service, the choice of web framework is a design decision: it is wrapped by adapters and can be changed in weeks. The format of the order identifier is architecturally significant: it appears in customer emails, partner APIs and analytics, so it is recorded in a decision record and reviewed before the first release.

<a id="sec_1_2_4"></a>

### 1.2.4 Recognizing Significance in Everyday Changes

**Definition.** Most architecturally significant decisions are not taken in design meetings; they arrive as ordinary changes — a pull request that adds a dependency, a new table, a public endpoint or a call between modules. Recognizing significance in everyday changes means having explicit signals that route such a change to architectural attention before it is merged.

**Purpose.** The signals let developers, not only architects, notice when a local change carries a long-lived consequence. They turn the significance test of <a href="#sec_1_2_1">Section 1.2.1</a> into something that can be applied in a code review in a minute, and in part by a machine.

**What it includes.** A short list of change signals agreed by the team: a new runtime dependency or framework; a new data store, table or schema owned by the component; a new or changed public contract, such as an API operation, event or message schema; a new call or dependency across a module or service boundary; a change to identifiers, money or time representations; a new trust boundary or a new kind of sensitive data; and a change to deployment topology or runtime configuration. For each signal the team states the response: a decision record, a reviewer from a named role, or simply a note in the pull request. Several signals can be detected automatically — new dependencies, schema migrations, specification diffs and dependency-rule violations — and flagged by the build so that the reviewer does not need to remember them (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>).

**Why it is needed.** Architecture erodes through many small changes, each reasonable on its own. When no one sees that a change crosses a boundary or creates a contract, the cost appears months later, as a coupling nobody chose. Signals in the everyday flow of work catch these decisions while they are still a few lines of code.

**Example.** In the Order service, a pull request added a direct query from the support screen to the payment tables “for one report”. The build flagged a cross-schema access and a new dependency on Payment’s internals. The reviewer asked for a decision record; the team chose a support read model instead, and the record now explains to newcomers why the shortcut is not allowed.

> [!WARNING]
>
> ### Common Pitfall
>
> Treating the biggest or newest technology choice as the most significant decision. A team spends weeks choosing a framework and minutes on the event schema that five other services will consume. Rank decisions by what depends on them, not by how interesting they are.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how much process each class of decision receives.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Decision record and review | Hard to reverse, cross-team or quality-critical | Shared understanding and traceability; slower decision |
> | Decision record only | Significant but local to one team | Rationale preserved at low cost; no external check |
> | No record | Local, cheap to reverse | Fast; rationale lives only in code and history |

<a id="sec-architecture-characteristics"></a>

## 1.3 Architecture Characteristics: Identify, Define, Measure

Architecture characteristics, also called quality attributes, are the “-ilities” a system must exhibit. They drive structural choices far more than functional requirements do. <a href="#fig-1-3">Figure 1.3</a> shows the path from sources to verified characteristics.



<a id="fig-1-3"></a>

![From sources to ranked, measured and verified characteristics](../../assets/diagrams/rendered/ch01-characteristics.png)

*Figure 1.3: From sources to ranked, measured and verified characteristics*



<a id="sec_1_3_1"></a>

### 1.3.1 Identifying Characteristics

**Definition.** An architecture characteristic is a property of the system, other than its functional behavior, that influences its structure and that must be achieved for the system to succeed, such as performance, availability, modifiability, security or deployability.

**Purpose.** Identifying the few characteristics that matter most gives the architecture a target. Styles, tactics and patterns are chosen because they promote some characteristics at the expense of others, so without a target the choice is arbitrary.

**What it includes.** Candidates from three sources: explicit statements in requirements or service objectives; domain concerns translated into characteristics, for example “a payment must never be duplicated” becomes integrity and idempotency, and “campaign traffic” becomes elasticity; and implicit expectations such as security and maintainability that nobody states but everyone assumes. Keep the driving list short, typically three to seven, and rank it: a characteristic that is not ranked will lose silently to one that is. Characteristics come in operational, structural and cross-cutting kinds; all three can be architectural. A standard quality model, such as <span data-source="iso-iec-25010">ISO/IEC 25010</span>, serves as a checklist of candidates, so that implicit characteristics are considered before they are discarded (<a href="../appendices/appendix-g-standards-guidelines.md#sec_app_g">Appendix G</a>).

**Why it is needed.** Every characteristic has a cost, and supporting all of them yields a complex system that is mediocre at each. A short, ranked list lets the team say no to complexity that does not serve a goal.

<a id="sec_1_3_2"></a>

### 1.3.2 Defining and Measuring Characteristics

**Definition.** Defining a characteristic means turning a word such as “scalable” into a testable statement with a stimulus, a context, a response and a measure. Measuring it means choosing an operational metric, a structural metric or a process metric that shows whether it is achieved.

**Purpose.** A measurable characteristic can be verified, monitored and protected by automated checks. It also makes trade-offs concrete: “p99 under 2 seconds at 500 orders per second” can be weighed against cost, while “fast” cannot.

**What it includes.** Operational measures, such as latency percentiles, error rates, throughput and recovery time; structural measures, such as dependency rules, module coupling or cyclomatic complexity; and process measures, such as deployment lead time or the time to add a provider. Each definition names its source, its threshold and how it is checked, whether by a test, a production metric or a review. The *Solutions Architecture Handbook* covers elicitation and quality-attribute scenarios in its [Chapter 1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch01-architecture-requirements.md); this book uses them as inputs and focuses on achieving them in the design (<a href="ch03-quality-attribute-tactics.md#sec-quality-attribute-tactics">Chapter 3</a>).

**Why it is needed.** Unmeasured characteristics cannot be traded against each other or defended when deadlines press. They erode one convenient change at a time, and the erosion is noticed only when it fails in production.

<a id="sec_1_3_3"></a>

### 1.3.3 Scope of Characteristics: System, Component and Quantum

**Definition.** The scope of a characteristic is the part of the system to which it applies. An architecture quantum is an independently deployable part of the system with high functional cohesion and its own set of characteristics.

**Purpose.** Not every part of a system needs the same characteristics. Scoping them prevents the strictest requirement of one part, such as 99.9% availability for checkout, from being imposed on everything, such as the monthly sales report.

**What it includes.** A map from each driving characteristic to the parts that need it: the checkout path needs availability and integrity; the reporting module needs throughput and consistency with the ledger, but tolerates hours of delay. Parts with clearly different characteristics are candidates for separate quanta, which can be deployed, scaled and protected independently; parts that share characteristics and change together usually belong in one. The analysis also reveals where a synchronous dependency forces two parts to share a characteristic: if checkout calls reporting synchronously, reporting inherits checkout’s availability target whether or not it needs it. Chapters <a href="ch04-architectural-styles.md#sec-architectural-styles">4</a> and <a href="ch11-decomposition.md#sec-decomposition">11</a> use this analysis to choose styles and service boundaries.

**Why it is needed.** A single system-wide list of characteristics hides the most important structural question: where to draw boundaries so that different needs can be met at different costs. Scoping makes that question explicit and connects characteristics directly to decomposition.

<a id="sec_1_3_4"></a>

### 1.3.4 Characteristics over the System’s Life

**Definition.** The priorities among characteristics change as a system moves through its life: exploration, growth, maturity and decline. Revisiting them is part of architecture work, not a sign that the first analysis was wrong.

**Purpose.** A system optimized for the priorities of its first year is often wrong for its fifth. Making the expected evolution explicit lets the team choose structures that are cheap now and adaptable later, and tells it when to revisit the ranking.

**What it includes.** An initial ranking that usually favors time to market, modifiability and simplicity while the product is unproven; triggers for re-ranking, such as a tenfold growth in load, a new regulatory obligation, a second team on the code base or a contractual service level; and a note in the architecture description of which current decisions assume today’s ranking, so they can be revisited when it changes. In decline, priorities often shift to operating cost and ease of retirement, which are rarely planned for. Re-ranking is cheap; acting on it can be expensive, which is why the decisions that assume a ranking are worth knowing in advance.

**Why it is needed.** Teams either over-engineer for scale they may never reach or are surprised when growth arrives. Explicit triggers let the architecture evolve in steps that are planned rather than forced by incidents.

The scope of a characteristic and the way it is measured go together, as the table shows for four common characteristics.

<a id="tbl-1-1"></a>



Table 1.1: Scope and measures of four common architecture characteristics

| Characteristic | Kind | Example measure | Typical scope |
|:---|:---|:---|:---|
| Performance | Operational | 95th-percentile response time under a stated load | One flow or component |
| Availability | Operational | Share of successful requests over a month | Architecture quantum |
| Modifiability | Structural | Number of modules touched by a typical change | Whole codebase |
| Security | Cross-cutting | Verification requirements met at the chosen level | System and each component |



**Example.** The Order service’s ranked characteristics are: integrity (no duplicate charge per `payment_attempt_id`, checked by an idempotency test suite), availability (99.9% of valid requests acknowledged within 2 seconds over 28 days, checked in production), modifiability (a payment provider change touches only one adapter, checked by an architecture test), and performance (p99 acknowledgment under 2 seconds at 500 orders per second, checked by a load test before release).

> [!WARNING]
>
> ### Common Pitfall
>
> Copying a generic list of twenty quality attributes into every design document. Everything is “important”, nothing is ranked, and the list never influences a decision. Derive the list from the domain, rank it, and delete what no decision depends on.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how characteristics are verified.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Automated fitness function | The characteristic can be measured in build or test | Continuous protection; effort to write and maintain the check |
> | Production metric and objective | The characteristic depends on real load or environment | Real evidence; violations are found after release |
> | Periodic review | The characteristic is hard to measure automatically | Low setup cost; slow feedback and dependent on reviewers |

<a id="sec-trade-off-analysis"></a>

## 1.4 Trade-off Analysis

Every architectural choice improves some characteristics and degrades others. Trade-off analysis makes that exchange explicit so the team can choose the least bad option for its context. <a href="#fig-1-4">Figure 1.4</a> shows a typical trade-off point from the reference checkout.



<a id="fig-1-4"></a>

![The payment-call timeout as a trade-off point](../../assets/diagrams/rendered/ch01-tradeoff-point.png)

*Figure 1.4: The payment-call timeout as a trade-off point*



<a id="sec_1_4_1"></a>

### 1.4.1 Everything Is a Trade-off

**Definition.** A trade-off is the relationship between options in which gaining one characteristic costs another. In architecture, there are no universally best solutions, only options that fit a context better or worse.

**Purpose.** Recognizing trade-offs replaces the search for a “best practice” with the question “best for which characteristics, at what cost?”. It also protects the team from adopting a pattern because it worked elsewhere, under different priorities.

**What it includes.** Common tensions: performance against modifiability, because indirection costs time; availability against consistency, because replicas disagree during partitions; security against usability; simplicity against flexibility; and delivery speed against long-term maintainability. Each tension appears at several levels, from a single caching decision to the choice of an architectural style (<a href="ch04-architectural-styles.md#sec-architectural-styles">Chapter 4</a>). A useful habit is to state, for any recommendation, which characteristic it sacrifices.

**Why it is needed.** A choice whose cost is unstated is defended by enthusiasm. When the cost appears later, as latency, operational burden or coupling, the team cannot tell whether it was accepted deliberately or overlooked.

<a id="sec_1_4_2"></a>

### 1.4.2 Structured Comparison of Options

**Definition.** Structured comparison evaluates a small set of real options against the ranked characteristics, using the same criteria and evidence for each, and records the reasoning.

**Purpose.** Structure makes the comparison reviewable and repeatable. It exposes when an option is favored on unstated criteria and when the evidence is too weak to decide.

**What it includes.** Two to four options, including the status quo or the simplest viable choice; criteria taken from the ranked characteristics, plus cost and risk; evidence for each cell, such as a prototype measurement, a reference, or an explicit assumption; sensitivity points, the decisions to which a characteristic is most sensitive; and the conditions under which the decision should be revisited. Weighted scores can help, but the narrative of what each option gives up is usually more useful than the total.

**Why it is needed.** Unstructured debates are won by the most confident speaker. A structured comparison lets the decision survive the departure of the people who made it.

<a id="sec_1_4_3"></a>

### 1.4.3 Sensitivity Points, Trade-off Points and Risks

**Definition.** A sensitivity point is a design decision to which a characteristic is especially sensitive. A trade-off point is a decision that is a sensitivity point for more than one characteristic, so that improving one worsens another. A risk is a decision whose consequences for a characteristic are uncertain or potentially unacceptable.

**Purpose.** These terms, from scenario-based evaluation methods, focus analysis on the few decisions where small changes have large effects. They make it possible to say not only which option was chosen but which parameters of that option must be watched.

**What it includes.** For each significant decision, the characteristics it affects and the direction of each effect; the parameters within the decision that are most sensitive, such as a timeout value, a cache lifetime or a pool size; the decisions where two characteristics pull in opposite directions, which become trade-off points; and the risks and non-risks that the analysis exposed, each with an owner and a mitigation or an explicit acceptance. A timeout on a payment call is a classic trade-off point: shortening it protects availability of the checkout path and increases the share of unknown payment outcomes that integrity logic must resolve. The *Solutions Architecture Handbook* describes full evaluation methods in its [Chapter 6](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch06-architecture-evaluation.md); here the vocabulary is used inside everyday design.

**Why it is needed.** Without these distinctions, all decisions look equally important and review time is spread evenly. Naming sensitivity and trade-off points tells reviewers where to look and tells operators which settings must not be changed casually.

<a id="sec_1_4_4"></a>

### 1.4.4 Constraints as Fixed Trade-offs

**Definition.** A constraint is a decision that has already been made for the team, by the organization, a regulation, a contract or an existing system, and that the architecture must respect rather than evaluate.

**Purpose.** Separating constraints from trade-offs keeps analysis honest. A constraint removes options from the comparison; treating it as negotiable wastes effort, and treating a preference as a constraint removes options that should have been considered.

**What it includes.** A list of constraints with their source and owner, such as “the payment provider is fixed by contract until 2028”, “personal data stays in the region” or “the order history must be kept for ten years”; for each, the characteristics it affects and the options it removes; and a check that each claimed constraint is real, because many are inherited assumptions that nobody has challenged. A useful question is who could lift the constraint and at what cost: a constraint that can be lifted cheaply is really a trade-off in disguise. The *Solutions Architecture Handbook* treats constraints at solution level in its [Section 1.4](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch01-architecture-requirements.md#sec_1_4).

**Why it is needed.** Unstated constraints appear late, as objections in a review after the design is finished. Stated early, they narrow the design space and make the remaining trade-offs smaller and easier to decide.

**Example.** For live tracking of dispatched orders in the storefront, where updates arrive over hours, the team compared client polling, server-sent events and a push channel through a broker. Polling scored best on simplicity and availability but cost load at peak; server-sent events cut load but required sticky connections; the broker channel scaled best but added an operational dependency. The team chose server-sent events, with polling as a fallback, and recorded that the decision should be revisited if mobile clients exceed half of traffic. The order confirmation screen, where payment resolves in seconds, keeps plain polling (<a href="ch13-front-end-architecture.md#sec_13_2_4">Section 13.2.4</a>).

> [!WARNING]
>
> ### Common Pitfall
>
> Comparing a favored option against straw men. The alternatives are chosen to lose, so the analysis only decorates a decision already made. Include the simplest credible option and the strongest competitor, and state what would make each one the right choice.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how rigorous a trade-off analysis must be.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Prototype and measure | High-impact decision with uncertain technical behavior | Real evidence; time spent on throwaway work |
> | Structured table with assumptions | Significant decision with known options | Reviewable reasoning at moderate cost |
> | Short rationale in a decision record | Low-risk, reversible decision | Fast; weaker protection against bias |

<a id="sec-just-enough-design"></a>

## 1.5 Architecture in Iterative Delivery: Just Enough Up-Front Design

Iterative delivery does not remove the need for architecture; it changes when architecture work happens. The goal is to do enough design up front to address the main risks, and no more. <a href="#fig-1-5">Figure 1.5</a> shows the loop that sizes design effort by risk.



<a id="fig-1-5"></a>

![The risk-driven design loop](../../assets/diagrams/rendered/ch01-risk-driven.png)

*Figure 1.5: The risk-driven design loop*



<a id="sec_1_5_1"></a>

### 1.5.1 Risk-Driven Design

**Definition.** Risk-driven design sizes architecture effort by the risks a project faces: the team identifies what could make the system fail, designs to reduce those risks, and stops when the remaining risk is acceptable.

**Purpose.** It avoids both extremes: a big design phase that predicts what cannot be known, and no design at all, which leaves foreseeable risks to be discovered in production. The amount of design becomes a decision with a reason.

**What it includes.** A list of risks stated in terms of characteristics and consequences, such as “under campaign load, payment calls may exceed the provider’s rate limit and orders may fail”; for each risk, a technique proportionate to it, such as a model, a spike, a prototype, a load test or a decision record; and a check that each top risk has been addressed or explicitly accepted. Risks change as delivery progresses, so the list is revisited at regular intervals, not only at the start.

**Why it is needed.** Effort spent on low risks is waste, and effort not spent on high risks is a gamble. Without an explicit link between risks and design work, teams default to habit: either too much design or too little.

<a id="sec_1_5_2"></a>

### 1.5.2 The Last Responsible Moment and the Architectural Runway

**Definition.** The last responsible moment is the latest point at which a decision can be made before not deciding removes an important option. The architectural runway is the minimum architecture already in place that lets upcoming features be built without major rework.

**Purpose.** Deferring a decision until more is known improves it, but deferring too long lets the code decide by default. Maintaining a short runway ahead of delivery keeps the system ready for the next features without speculating about distant ones.

**What it includes.** For each pending significant decision, the trigger or date by which it must be made and what keeps it open until then, such as an interface or an abstraction; a runway of foundations for the next few increments, such as module boundaries, a deployment pipeline and the data model for the next features; and a habit of recording deferred decisions so that they are made deliberately rather than forgotten. Deferral is not neglect: it is an active choice with a deadline.

**Why it is needed.** Without deliberate deferral, a team either commits early on weak information or lets decisions slip until the code has made them. Both lead to rework that could have been avoided.

<a id="sec_1_5_3"></a>

### 1.5.3 Walking Skeletons and Architecture Spikes

**Definition.** A walking skeleton is a minimal end-to-end implementation of the system that exercises its main architectural elements, from entry point to storage and deployment, with almost no functionality. An architecture spike is a short, time-boxed experiment that answers one architectural question and is then discarded or absorbed.

**Purpose.** Both techniques turn architecture assumptions into evidence early, while changing them is still cheap. The skeleton proves that the pieces fit and can be built, tested and deployed together; the spike reduces one specific uncertainty, such as whether a provider can meet a latency budget.

**What it includes.** A skeleton built in the first increment that passes one request through every layer and every deployment step, with automated tests and a release pipeline from day one; spikes planned from the risk list, each with a question, a time box, a success criterion and a decision it will inform; and a rule that spike code does not enter the main code base without review. The skeleton then becomes the runway that later features extend (<a href="#sec_1_5_2">Section 1.5.2</a>). Spikes that answer their question with “it depends” are not failures: they show which parameter the decision is sensitive to.

**Why it is needed.** Integration problems found late are the most expensive kind, because they appear when many features already depend on the assumptions that failed. A skeleton and targeted spikes move that discovery to the start of the project, where its cost is lowest.

**Example.** At the start of the Order service, the team designed the module structure, the order state machine and the idempotency rule up front, because they addressed the top risks of integrity and modifiability. It deferred the choice between a relational and a document store behind a repository port until load tests on the first increment were available, and recorded the deadline: before the first partner integration.

<a id="sec_1_5_4"></a>

### 1.5.4 Lightweight Architecture Evaluation

**Definition.** An architecture evaluation checks whether a design is likely to meet its priority characteristics, by walking quality scenarios through the structure and recording the risks, sensitivity points and trade-off points found. Lightweight evaluation applies the same reasoning at the scale of one team and one component, in hours rather than weeks.

**Purpose.** Evaluation exposes the gap between what the design is supposed to achieve and what its structure can actually deliver, before the gap becomes an incident or an expensive rewrite. At team scale, its aim is not certification but a short list of risks with owners.

**What it includes.** A two- to three-hour session with the developers, a product representative and, where possible, someone from operations or security; the ranked characteristics and three to six scenarios with measures (<a href="#sec_1_3_2">Section 1.3.2</a>); a walkthrough of each scenario against the current views, asking which elements respond, what could prevent the response and what evidence exists; the risks, non-risks, sensitivity points and trade-off points found (<a href="#sec_1_4_3">Section 1.4.3</a>), each written in one sentence; and a follow-up list that turns each risk into a test, a spike, a fitness function or a decision record. Heavier methods, such as scenario-based evaluations with many stakeholders, remain appropriate for systems that span teams and are covered in the Solutions Architecture Handbook. Lightweight variants, including risk-storming sessions in which participants mark risks directly on the diagrams, fit the cadence of iterative delivery and can be repeated whenever the design changes materially.

**Why it is needed.** Designs are rarely evaluated at all between the first sketch and production, and the people who know where the design is weak are often the developers who were never asked. A short, structured session brings that knowledge out while the design can still change at low cost.

**Example.** Before the first release, the Order service team walked its four scenarios through the runtime view. The duplicate-payment scenario was covered by the idempotency rule; the campaign-peak scenario revealed an unbounded thread pool in the payment adapter, recorded as a risk with a load test as follow-up; and the partner-channel scenario showed that the order identifier format was a trade-off point between readability and enumeration resistance.

> [!WARNING]
>
> ### Common Pitfall
>
> Using “we are agile” to justify no design and “we will refactor later” to defer decisions about data and contracts. Code can be refactored cheaply; stored data and published interfaces cannot. Decide early what is expensive to reverse and defer only what is cheap.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how much design precedes the first increment.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Risk-driven up-front design | New system with known high-impact risks | Main risks addressed early; some effort on assumptions that may change |
> | Minimal runway, decide continuously | Familiar domain and technology, reversible choices | Fast start; relies on discipline to revisit decisions |
> | Extensive up-front design | Regulated or safety-critical context with fixed requirements | Predictability and evidence; slow feedback and risk of designing the wrong thing |

<a id="sec-foundations-worked-example"></a>

## 1.6 Worked Example — Framing the Architecture of the Order Service

*In practice:* A new team takes ownership of the Order service of the reference checkout four weeks before its first release. It inherits a working prototype, a backlog that includes a partner order channel, and an architecture description consisting of one slide.

**Structures and concerns.** The team lists its stakeholders and their concerns: developers ask where the partner channel belongs; the operations team asks how the service fails when Payments is slow; security asks where card-related data flows. It produces three views to answer them: a module view of `domain`, `application`, `adapters` and `bootstrap`; a runtime view of the checkout path from the storefront to Payments; and an allocation view of containers, zones and the owning team. The old slide is retired because it answered none of these questions.

**Significant decisions.** Applying the significance test to the backlog yields five decisions that need records, shown below; framework, logging library and test runner choices are left to the developers.

<a id="tbl-1-2"></a>



Table 1.2: Significant decisions identified for the Order service

| Decision | Kind | Why significant | Treatment |
|:---|:---|:---|:---|
| Order identifier format | Data | Appears in emails, partner APIs and analytics | Record and review before release |
| Idempotency per `payment_attempt_id` | Interface and data | Protects integrity; shared with Payments | Record; contract tests with Payments |
| `OrderConfirmed` event schema | Interface | Consumed by Notification and analytics | Record; schema compatibility check |
| Storefront status updates | Structural | Affects load and availability at peak | Record with trade-off table (<a href="#sec_1_4_2">Section 1.4.2</a>) |
| Order store technology | Technology and data | Hard to reverse once data exists | Deferred behind a port until load tests; deadline set |



**Characteristics.** The team ranks four characteristics with measures, as in <a href="#sec_1_3_2">Section 1.3.2</a>, and scopes them: integrity and availability apply to the order path; the order history query tolerates seconds of staleness. That difference later justifies a separate read model (<a href="ch10-data-design.md#sec-data-design">Chapter 10</a>).

**Trade-offs and risks.** The payment-call timeout is recorded as a trade-off point between availability and integrity, with its current value, the reason for it and the owner who must approve changes. The top risks are the provider’s rate limit at campaign peaks and the unknown capacity of the inventory reservation call.

**Up-front design and deferral.** The team builds a walking skeleton through the partner channel in the first week, runs a two-day spike against the provider sandbox to measure latency under load, and schedules a load test before release. The store decision stays open until that test, with a deadline before the first partner goes live.

**Evaluation.** Two weeks before release, the team ran a three-hour lightweight evaluation (<a href="#sec_1_5_4">Section 1.5.4</a>) with an operations engineer and the product owner. Walking the four characteristics’ scenarios through the runtime view produced seven findings: three non-risks confirmed by existing tests, two risks — the unbounded payment-adapter pool and the absence of a timeout on the inventory call — and two trade-off points, the payment-call timeout and the order identifier format. Each risk received an owner and a follow-up: a load test for the pool and a fault-injection test for the inventory call. Both were fixed before release, and the evaluation notes were filed next to the decision records so that the next review could start from them.

**Everyday significance.** The team also agreed the change signals of <a href="#sec_1_2_4">Section 1.2.4</a> and configured the build to flag new dependencies, schema migrations and changes to the API specification. In the first two months, the flags routed nine pull requests to a second reviewer; three of them produced a decision record, and one — the support-screen query — was redesigned before merge.

**Starting figures.** The team wrote down the figures it was given before drawing anything, so that every later view and decision could be checked against them. The reference scenario fixed the peak at 500 order submissions per second, about five times the 100 per second of an ordinary day’s busiest minute, with p99 acknowledgment within 2 seconds and no duplicate charge per `payment_attempt_id`. The business added three facts: two campaigns a year produce most of the margin, the three logistics partners would start sending orders through the new channel within six months, and the payment provider allows 600 authorization calls per second per merchant. The team that inherited the prototype had six developers, one product owner and an operations engineer shared with another service. Figures the team could not confirm, such as the inventory call’s capacity, were listed as assumptions with an owner and a date by which each would be measured, rather than written into the description as facts.

**What the description contains.** The four pages are organized so that each reader finds an answer without reading everything. A one-paragraph purpose and scope comes first, followed by a context diagram naming the storefront, the partners, Inventory, Payment, Notification and the provider. The four ranked characteristics follow, each with its scenario and measure. The three views come next, each with its audience stated in the caption. A table lists the five significant decisions and links to their records, and a short list of risks, trade-off points and assumptions closes the description, each with an owner. The team reviewed the draft with each stakeholder in turn and recorded one change from every review: operations asked for the failure path in the runtime view, security asked for the token flow, and the product owner asked for the partner channel’s launch date to appear next to the store decision’s deadline.

**Alternatives for the description itself.** The team considered two other forms. A full architecture document following every section of a standard template was rejected because most sections would have been empty or speculative four weeks before release. Keeping only the decision records was rejected because no record answered the operations team’s question about failure behaviour. The four-page description, with records and views linked from it, was the smallest form that answered every stakeholder’s question.

The resulting description fits on four pages, is linked from the repository’s architecture note, and each part of it answers a question that a named stakeholder asked.

> [!NOTE]
>
> ### Review Checklist — Software Architecture Foundations
>
> - Each architecture diagram states which structure it shows and for which audience.
> - Significant decisions are identified by an explicit test and recorded with their rationale.
> - Decisions about stored data and published interfaces are treated as hard to reverse.
> - Architecture characteristics are few, ranked and stated with measures.
> - Each characteristic has a stated means of verification.
> - Trade-off comparisons include the simplest credible option and state what each option sacrifices.
> - Up-front design effort is linked to named risks, and deferred decisions have deadlines.
> - Everyday changes that add dependencies, data stores, contracts or cross-boundary calls are flagged for review.
> - The design is evaluated against its priority scenarios before release, and each risk found has an owner.

<a id="sec_1_7"></a>

## 1.7 Chapter Review

<a id="sec_1_7_1"></a>

### 1.7.1 Key Takeaways

- Architecture, design and code sit on one continuum; a decision is architectural when it is costly to reverse and shapes system-wide qualities, not because it is large or abstract.
- Reversibility is the test of significance: give costly, hard-to-reverse decisions a record and a review, and leave cheap ones to the developers.
- Architecture characteristics drive structure more than functional requirements do; identify a few, define each with a measure and scope it to the system, a component or a quantum.
- Every option improves some characteristics and degrades others; compare options in a structured way and record sensitivity points, trade-off points and risks.
- In iterative delivery, design up front only what addresses the main risks, then use walking skeletons, spikes and lightweight evaluations to decide the rest at the last responsible moment.

<a id="sec_1_7_2"></a>

### 1.7.2 Review Questions

1.  Why does reversibility, rather than size or level of detail, decide whether a decision is architecturally significant (<a href="#sec-architectural-significance">Section 1.2</a>)?
2.  How would you turn a vague goal such as “the system must be fast” into a characteristic that a build or a production metric can verify (<a href="#sec-architecture-characteristics">Section 1.3</a>)?
3.  What is a trade-off point, and why did the Order service team record the payment-call timeout as one, with an owner (<a href="#sec-trade-off-analysis">Section 1.4</a> and <a href="#sec-foundations-worked-example">Section 1.6</a>)?
4.  Which risks would justify more design before the first increment, and which tools let a team defer the remaining decisions safely (<a href="#sec-just-enough-design">Section 1.5</a>)?

<a id="sec_1_8"></a>

## 1.8 Further Reading

<!-- library:further-reading ch01 -->

- Bass, L., Clements, P. and Kazman, R. *Software Architecture in Practice*, 4th ed. Addison-Wesley,
  2021. Structures, views, quality attributes and architecturally significant requirements.
- Gandhi, R., Richards, M. and Ford, N. *Head First Software Architecture*. O’Reilly, 2024. An accessible introduction to characteristics, decisions and trade-offs.
- Brown, S. *Software Architecture for Developers, Volume 2: Visualise, Document and Explore Your Software Architecture*. Leanpub, 2019. Just enough up-front design and lightweight architecture practice in delivery teams.
- Hohpe, G. *The Software Architect Elevator*. O’Reilly Media, 2020. Architecture as decisions and options, and the cost of change.
- Richards, M. and Ford, N. *Fundamentals of Software Architecture*, 2nd ed. O’Reilly Media, 2025. The updated edition of the characteristics, trade-off and style catalogue used in this chapter.
- Ciceri, C., Farley, D., Ford, N., Harmel-Law, A., Keeling, M., Lilienthal, C., Rosa, J., von Zitzewitz, A., Weiss, R. and Woods, E. *Software Architecture Metrics*. O’Reilly, 2022. Case studies of measuring architecture characteristics and their drift.

<!-- /library -->

- *Solutions Architecture Handbook*, Chapters [1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch01-architecture-requirements.md) and [3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch03-architecture-decisions.md): requirements, quality-attribute scenarios and architecture decisions at solution level.

---

← [The Software Architect Role](../front-matter/software-architect-role.md) · [Contents](../../README.md) · [2. Design Principles](ch02-design-principles.md) →
