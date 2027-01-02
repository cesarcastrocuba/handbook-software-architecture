← [7. Design Patterns in Architectural Context](ch07-design-patterns.md) · [Contents](../../README.md) · [9. Tactical Domain Modeling](ch09-tactical-domain-modeling.md) →

<a id="sec-strategic-ddd"></a>

# 8. Strategic Domain-Driven Design

Domain-driven design is an approach to software in which the structure and language of the code follow the business domain it serves. Its strategic part decides where the boundaries of models and teams fall: which parts of the business deserve the most design effort, which language each part speaks, and how the parts relate. These decisions come before any choice of style or pattern, because they decide what the modules of <a href="ch06-modularity.md#sec-modularity">Chapter 6</a> and the services of <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a> should be. This chapter covers the problem space of subdomains, the ubiquitous language, bounded contexts, context mapping, collaborative modeling and the translation of these concepts into architecture. <a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a> covers the tactical patterns used inside a bounded context.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A new system is being designed and the team needs to decide its top-level modules or services.
> - The same business term means different things to different teams, and defects arise from the confusion.
> - A large model has become hard to change because every part depends on every other.
> - Integration with other systems or teams keeps leaking their concepts into the team’s own code.

> [!TIP]
>
> ### Key Takeaway
>
> Invest design effort where the business competes, and buy or simplify the rest. Draw bounded contexts around consistent language, not around data or technology, and make the relationships between contexts explicit. The boundaries that result are the best starting point for modules, services and team ownership.

<a id="sec-subdomains"></a>

## 8.1 Problem Space: Subdomains and the Core Domain

The problem space is the business itself, before any software is designed. Dividing it into subdomains and classifying them tells the team where design effort pays off. <a href="#fig-8-1">Figure 8.1</a> shows the three kinds of subdomain in the checkout’s business.



<a id="fig-8-1"></a>

![Core, supporting and generic subdomains of the online retail business](../../assets/diagrams/rendered/ch08-subdomains.png)

*Figure 8.1: Core, supporting and generic subdomains of the online retail business*



The core domain of one system is usually a differentiating capability of the enterprise. When the enterprise assesses capabilities by strategic importance, that assessment is direct evidence for where to invest in modelling. The *Enterprise Architecture Handbook* covers capability assessment and heat maps in [Section 8.3](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch08-business-capability-modelling.md#sec-capability-assessment).

<a id="sec_8_1_1"></a>

### 8.1.1 Subdomains

**Definition.** A subdomain is a coherent area of business activity within the overall domain, such as catalogue management, pricing, ordering, payment or fulfilment in online retail.

**Purpose.** Dividing the domain into subdomains breaks a large business into parts that can be understood, discussed and prioritized separately, each with its own experts, rules and rate of change.

**What it includes.** A list of the business’s activities, derived from conversations with domain experts, process descriptions and the organization’s structure; for each subdomain, its purpose, its key concepts and rules, the people who know it and how often its rules change; and the relationships between subdomains, such as which ones depend on information produced by others. Subdomains are discovered, not designed: they exist in the business whether or not software reflects them.

**Why it is needed.** Without a map of the business, software boundaries are drawn by the structure of an existing system or by technology, and they cut across business activities. Each change then requires understanding several unrelated parts of the business at once.

<a id="sec_8_1_2"></a>

### 8.1.2 Core, Supporting and Generic Subdomains

**Definition.** A core subdomain is one in which the organization competes and differentiates; a supporting subdomain is specific to the organization but does not differentiate it; a generic subdomain is a problem that many organizations solve in the same way.

**Purpose.** The classification directs investment. Core subdomains deserve the best people, the richest models and in-house development; supporting subdomains deserve simple, adequate solutions; generic subdomains are usually bought or adopted as services.

**What it includes.** For each subdomain, a classification with a short justification; the expected complexity of its rules; the build, buy or adopt decision that follows; and a review date, because classifications change. A pricing engine that implements unique promotion strategies may be core for one retailer and generic for another. Signals of a core subdomain include rules that business people argue about, frequent change driven by competition, and work that the business would not outsource.

**Why it is needed.** Teams often spend their best design effort on generic problems, such as building an authentication system, while the differentiating rules are written as quick scripts. The classification makes that mismatch visible and correctable.

<a id="sec_8_1_3"></a>

### 8.1.3 Domain Complexity and Investment

**Definition.** Domain complexity is the number, interaction and volatility of the business rules in a subdomain; investment is the amount of modeling, design and engineering effort applied to it.

**Purpose.** Matching investment to complexity and strategic value prevents both over-engineering of simple areas and under-design of complex, important ones.

**What it includes.** A rough assessment per subdomain of rule complexity, from simple data entry to interacting rules with many exceptions; the corresponding implementation approach, from adopting a product, through transaction scripts, to a rich domain model (<a href="ch07-design-patterns.md#sec-domain-logic-patterns">Section 7.3</a>); the experience level of the team assigned; and the testing and modeling effort planned. A simple heuristic: core subdomains with complex rules get domain models and continuous collaboration with experts; supporting subdomains get the simplest structure that works; generic subdomains get integration with a product or service.

**Why it is needed.** Uniform investment wastes effort. A single architecture template applied to every part of a system makes simple parts heavy and leaves no capacity to model the parts that matter.

<a id="sec_8_1_4"></a>

### 8.1.4 Reviewing the Classification

**Definition.** Reviewing the classification is the periodic re-examination of which subdomains are core, supporting and generic, in light of changes in strategy, market and available products.

**Purpose.** It keeps investment aligned with where the business competes today, rather than where it competed when the system was designed.

**What it includes.** A review at least yearly and whenever strategy changes, with business and technical leaders; evidence such as which areas generate competitive requests, which areas the market now serves well with products, and where the most defects and delays occur; and the consequences of each reclassification. A core subdomain that becomes generic, for example because a product now covers it, is a candidate for replacement. A supporting subdomain that becomes core, for example because the business starts to compete on delivery speed, needs a stronger model, a stronger team and possibly a new context. Each change is recorded with its rationale.

**Why it is needed.** Classifications age. A system that keeps investing in yesterday’s core while treating today’s differentiator as a simple module will lose ground without any single decision having been wrong at the time it was made.

**Example.** The checkout’s business identified eight subdomains. Pricing and promotions was classified as core, because the retailer competes on personalized promotions; ordering was core because of its rules for split payments and partial fulfilment; catalogue and customer accounts were supporting; payment processing, tax calculation, email delivery and identity were generic. The team assigned its most experienced developers to pricing and ordering, integrated a payment provider and an identity service, and kept catalogue management as a simple module with transaction scripts.

> [!WARNING]
>
> ### Common Pitfall
>
> Treating everything as core. Every stakeholder argues that their area is strategic, and the team builds rich models everywhere. Effort is spread thin, and the truly differentiating rules get no more attention than the rest. Ask what the business would refuse to outsource, and classify honestly.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how each subdomain is implemented.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Build in-house with a rich model | Core subdomain with complex, changing rules | Competitive advantage and control; highest investment |
> | Build simply | Supporting subdomain with modest rules | Adequate at low cost; may need redesign if it becomes core |
> | Buy or adopt a service | Generic subdomain solved well by the market | Fast and cheap to run; integration and dependency on a vendor |

<a id="sec-ubiquitous-language"></a>

## 8.2 Ubiquitous Language

A ubiquitous language is the shared vocabulary of a team and its domain experts, used in conversation, documents and code. <a href="#fig-8-2">Figure 8.2</a> shows how one language flows between those places.



<a id="fig-8-2"></a>

![One word, three meanings in the checkout, and one term per context](../../assets/diagrams/rendered/ch08-language.png)

*Figure 8.2: One word, three meanings in the checkout, and one term per context*



<a id="sec_8_2_1"></a>

### 8.2.1 Building the Language

**Definition.** Building the ubiquitous language is the continuous work of agreeing on precise terms for the concepts, rules and events of a domain, with domain experts and developers together.

**Purpose.** It removes translation between business and technical vocabularies, which is a constant source of misunderstanding, and it makes the model a shared asset rather than a developer artifact.

**What it includes.** Terms for entities, values, processes, events and rules, each with a short definition and examples; resolution of synonyms (“order” versus “purchase”) and homonyms (“account” meaning a customer profile in one place and a ledger in another); recording of the language in a glossary near the code; and continuous refinement as understanding deepens, including renaming code when the language changes. The language belongs to one bounded context (<a href="#sec-bounded-contexts">Section 8.3</a>); different contexts may use the same word differently.

**Why it is needed.** When developers and experts use different words, every requirement is translated twice, and each translation loses detail. Defects then arise from misunderstanding rather than from coding errors, and they are expensive to find.

<a id="sec_8_2_2"></a>

### 8.2.2 Language in Code and Tests

**Definition.** Language in code means that class, method, event and module names, and the scenarios in tests, use the terms of the ubiquitous language exactly.

**Purpose.** It lets domain experts read the important parts of the code and tests, or at least their names, and recognize their business. It also lets developers locate the code for a business concept by its business name.

**What it includes.** Domain classes and methods named for business concepts and actions, such as `Order.confirm()` rather than `Order.setStatus(2)`; domain events named in the past tense of business facts, such as `OrderConfirmed`; module and package names drawn from the language; tests that state business scenarios, sometimes in a structured given–when–then form readable by experts; and code review that treats a name that diverges from the language as a defect.

**Why it is needed.** Code written in technical vocabulary hides the business rules it implements. When the rules change, nobody can find them, and when experts describe a problem, nobody can map it to the code.

<a id="sec_8_2_3"></a>

### 8.2.3 Language Boundaries and Drift

**Definition.** A language boundary is the edge beyond which a term’s meaning changes; drift is the gradual divergence of the language used in code from the language used by experts.

**Purpose.** Recognizing boundaries prevents a team from forcing one meaning on a word that legitimately means different things in different parts of the business. Detecting drift keeps the code understandable as the business evolves.

**What it includes.** Noting where experts from different areas use the same word differently, which is the strongest signal of a context boundary; listening for qualifiers such as “the sales product” and “the warehouse product”, which reveal hidden concepts; reviewing the glossary periodically with experts; and treating new terms in conversation that have no counterpart in code as a modeling backlog item.

**Why it is needed.** A single enterprise-wide vocabulary is unattainable in a business of any size. Pretending otherwise produces compromise models that fit no one. Tracking language boundaries turns the variety of meanings into a design input.

**Example.** In the checkout, “order” meant the customer’s purchase to the sales team, a set of parcels to the warehouse, and an invoiceable transaction to finance. Developers had one `Order` class with fields for all three. After a modeling session, the team kept `Order` in the ordering context, named the warehouse concept `Shipment` and the finance concept `Invoice`, and recorded each with its definition in the glossary of its context. Defects caused by fields set for one purpose and read for another stopped appearing.

> [!WARNING]
>
> ### Common Pitfall
>
> Developer-invented vocabulary. Developers name concepts after implementation details, such as `OrderRecord`, `ProcessingFlag2` or `StatusManager`, and experts cannot discuss the code with them. Use the experts’ words, and when a concept has no word, agree on one with them.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a term with several meanings is handled.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Separate concepts in separate contexts | Meanings differ in rules and lifecycle | Clear models; translation between contexts |
> | Distinct names within one context | Meanings are related and used by one team | One model with precise terms; experts must adopt the names |
> | One shared concept | Meanings truly coincide | Simple; risk of a compromise model if meanings later diverge |

<a id="sec-bounded-contexts"></a>

## 8.3 Bounded Contexts

A bounded context is the explicit boundary within which a model and its language are consistent. It is the central strategic pattern of domain-driven design. <a href="#fig-8-3">Figure 8.3</a> shows how one word lives in several contexts with different models.



<a id="fig-8-3"></a>

![The same term modeled differently in three bounded contexts](../../assets/diagrams/rendered/ch08-bounded-contexts.png)

*Figure 8.3: The same term modeled differently in three bounded contexts*



<a id="sec_8_3_1"></a>

### 8.3.1 What a Bounded Context Is

**Definition.** A bounded context is a boundary within which a particular model applies and every term of the ubiquitous language has one meaning (Evans).

**Purpose.** It lets each part of the system have a model that is precise for its purpose, instead of a single large model that is vague for all purposes, and it gives teams a unit of ownership with clear edges.

**What it includes.** A name; the model it contains, including its entities, rules and events; its language and glossary; the team that owns it; its interfaces to other contexts; and, in the implementation, a corresponding module, service or set of services with its own code and data. A bounded context is a solution-space concept, while a subdomain is a problem-space concept: ideally they align one to one, but a subdomain may be served by several contexts, and a legacy context may span several subdomains.

**Why it is needed.** Large, unified models collapse under their own weight. Every change must be reconciled with every use, and the model becomes a compromise. Bounded contexts make it legitimate to have several models, each consistent within its boundary.

<a id="sec_8_3_2"></a>

### 8.3.2 Finding Context Boundaries

**Definition.** Finding context boundaries is the activity of deciding where one model ends and another begins, guided by language, business capability and team structure.

**Purpose.** It produces boundaries that change rarely and that keep most business changes inside one context, which makes them suitable as module and service boundaries.

**What it includes.** Linguistic heuristics: a change in the meaning of a key term marks a boundary. Business heuristics: different experts, different processes or different rates of change suggest different contexts. Lifecycle heuristics: a concept that passes through distinct phases owned by different groups, such as an order being sold, fulfilled and invoiced, often crosses contexts at each hand-off. Team heuristics: one context should be owned by one team. Event storming (<a href="#sec-collaborative-modeling">Section 8.5</a>) makes these boundaries visible by showing where events, actors and terms change. Boundaries are validated against expected changes and refined as understanding grows.

**Why it is needed.** Boundaries drawn by data entities or by technical layers place related rules in different contexts and unrelated rules in the same one. Language and capability are more stable guides, because they change only when the business itself changes.

<a id="sec_8_3_3"></a>

### 8.3.3 Context Size

**Definition.** Context size is the scope of the model a bounded context contains, from a single small capability to a whole subdomain.

**Purpose.** Choosing the right size balances the benefits of a coherent model against the costs of coordination between contexts.

**What it includes.** Larger contexts reduce integration and translation but contain more concepts and risk becoming unfocused; smaller contexts are more focused but require more relationships and translation. A context should be large enough to contain the rules and data needed for its main use cases without constant calls to other contexts, and small enough for one team to understand and own. Contexts are not the same as microservices: a context may be implemented by one service, by several, or by a module in a monolith (<a href="#sec-contexts-to-architecture">Section 8.6</a>).

**Why it is needed.** Teams that equate a context with a microservice often create contexts that are too small, splitting one coherent model into several services that must constantly coordinate. Sizing contexts by model coherence first, and deciding deployment separately, avoids that trap.

**Example.** The checkout team drew five bounded contexts in its core: Catalogue, Pricing, Ordering, Payment and Fulfilment. In Catalogue, a `Product` has descriptions, images and attributes. In Pricing, the same product is a `PricedItem` with a list price, applicable promotions and a currency. In Fulfilment, it is a `StockKeepingUnit` with dimensions, weight and warehouse locations. Each context stores only what its rules need, keyed by a shared product identifier.

<a id="sec_8_3_4"></a>

### 8.3.4 Finding Contexts in an Existing System

**Definition.** Finding contexts in an existing system means recovering the implicit bounded contexts hidden in a codebase that was built without them, by reading the language, the data and the change history rather than by designing from a blank page.

**Purpose.** Most strategic design happens on systems that already exist. The boundaries that matter are usually present in some form — in how different departments use the same table, in clusters of code that change together, in translation logic scattered through the code — and recovering them is cheaper and more reliable than imposing new ones.

**What it includes.** Language analysis: listing the terms used in code, screens and reports, and finding words with several meanings or several words for one meaning, which mark context boundaries. Data analysis: mapping which parts of the system read and write each table and column, and looking for columns that only one group uses or status codes whose values belong to different processes. Change analysis: mining version history for files and modules that change together, which reveals the actual units of change (<a href="ch06-modularity.md#sec_6_1_2">Section 6.1.2</a>). Conversations with the people who use each part of the system, because the boundaries of their work are often the boundaries of the model. And a hypothesis map of candidate contexts with the evidence for each, validated in an event-storming session (<a href="#sec_8_5_1">Section 8.5.1</a>) before any code is moved.

**Why it is needed.** Teams that draw contexts from an idealized domain model, ignoring the existing system, often produce boundaries that cut across the real units of change. The migration then fights the code at every step. Starting from evidence produces boundaries that the code, the data and the users already partly respect.

**Example.** Before the checkout rebuild, the team analyzed the legacy `Order` table: of its sixty-two columns, nineteen were written only by warehouse processes and eleven only by finance jobs, and the status column mixed sales, shipment and payment states. Change history showed that pricing code changed together with promotion screens but almost never with fulfilment code. These findings became the first hypothesis for the Ordering, Fulfilment and finance contexts.

> [!WARNING]
>
> ### Common Pitfall
>
> The enterprise canonical model. An architecture group defines one `Product`, one `Customer` and one `Order` for all systems. Every system must carry fields it does not need, every change requires a committee, and the model fits nobody well. Let each context model what it needs, and integrate through explicit translations.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the size of a bounded context.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | One context per subdomain | Subdomain is coherent and owned by one team | Simple map; context may grow large over time |
> | Several contexts within a subdomain | Distinct models and teams inside one business area | Focused models; more relationships to manage |
> | One context spanning several subdomains | Small system or one small team | Little integration; boundaries to introduce as the system grows |

<a id="sec-context-mapping"></a>

## 8.4 Context Mapping

A context map shows the bounded contexts of a system and the relationships between them, including the power and dependency between the teams that own them. <a href="#fig-8-4">Figure 8.4</a> shows the checkout’s context map.



<a id="fig-8-4"></a>

![Context map of the checkout with relationship patterns](../../assets/diagrams/rendered/ch08-context-map.png)

*Figure 8.4: Context map of the checkout with relationship patterns*



<a id="sec_8_4_1"></a>

### 8.4.1 Cooperative Relationships

**Definition.** Cooperative relationships are those in which two contexts’ teams coordinate their changes because they succeed or fail together: partnership and shared kernel.

**Purpose.** They allow close collaboration between contexts that are strongly interdependent, while keeping the models separate.

**What it includes.** Partnership: two teams plan and integrate their changes together, with frequent communication and joint testing, used when two contexts must evolve in step. Shared kernel: a small, explicitly bounded part of the model, such as identifiers and money types, shared by two contexts and changed only by agreement (<a href="ch06-modularity.md#sec-module-interfaces">Section 6.2</a>). Both require teams that can communicate easily, usually close in the organization, and both become expensive if the number of partners grows.

**Why it is needed.** Some contexts are so interdependent that integrating them through formal contracts would slow both down. Cooperative patterns acknowledge that interdependence and give it a structure.

<a id="sec_8_4_2"></a>

### 8.4.2 Customer–Supplier and Conformist

**Definition.** In a customer–supplier relationship, an upstream context provides a model or service that a downstream context consumes, and the upstream team takes the downstream team’s needs into account. In a conformist relationship, the downstream context adopts the upstream model as it is, because the upstream team does not accommodate it.

**Purpose.** These patterns make the direction of dependency and the balance of influence explicit, so that planning and integration reflect who must adapt to whom.

**What it includes.** For customer–supplier: an upstream interface designed with downstream needs, downstream acceptance tests or contract tests run in the upstream build, and joint planning of changes. For conformist: downstream code that uses the upstream model directly, accepting its concepts and changes, which is reasonable when the upstream model is good and stable or when translation would cost more than it saves.

**Why it is needed.** Integration problems are often relationship problems. A downstream team that assumes it is a customer when the upstream team treats it as a conformist will be surprised by every upstream change. Naming the relationship sets expectations on both sides.

<a id="sec_8_4_3"></a>

### 8.4.3 Protective and Open Relationships

**Definition.** Protective and open relationships manage how much of one model enters another: anti-corruption layer, open-host service, published language and separate ways.

**Purpose.** They protect a valuable model from being distorted by an external one, or make a context’s services easy to consume for many others, or remove integration when it costs more than it is worth.

**What it includes.** Anti-corruption layer: a translation layer in the downstream context that converts the upstream model into the downstream language, used whenever the upstream model is legacy, external or poorly suited (<a href="ch09-tactical-domain-modeling.md#sec-anti-corruption">Section 9.6</a>). Open-host service: an upstream interface designed for many consumers, with a stable protocol. Published language: a documented, versioned exchange format, such as an event schema or an industry standard, used by an open-host service. Separate ways: no integration, with each context solving its need independently, when integration would cost more than duplication.

**Why it is needed.** Core domain models are the most valuable code in the system and the most vulnerable to contamination by external concepts. These patterns let a team decide, per relationship, how much of the outside world it lets in.

<a id="sec_8_4_4"></a>

### 8.4.4 Maintaining the Context Map

**Definition.** Maintaining the context map means keeping the recorded contexts and relationships in line with the actual integrations and team arrangements as both change.

**Purpose.** A current map lets teams plan changes that cross contexts, lets newcomers understand the landscape quickly and reveals relationships that have drifted from their intended pattern.

**What it includes.** The map kept as a diagram in version control, drawn as code where possible (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>), with each relationship labelled by pattern and direction; a short description per relationship of the interface, contract tests and contact people; a review when a team, an integration or an external system changes; and checks against reality, such as comparing the map with actual dependencies found in code, build files and message subscriptions. The map should also show relationships that are problems, such as an unintended conformist dependency or a shared database, so that they can be addressed rather than hidden.

**Why it is needed.** Context maps drawn once at the start of a project become fiction within months. An outdated map is worse than none, because teams plan against relationships that no longer exist.

The context-mapping patterns can be compared by how much the teams coordinate and how much of one model enters the other.

<a id="tbl-8-1"></a>



Table 8.1: Context-mapping patterns by coordination and model influence

| Pattern | Team coordination | Model influence | Use when |
|:---|:---|:---|:---|
| Partnership | High, joint planning | Mutual | Two contexts succeed or fail together |
| Shared kernel | High, shared code | A small shared subset | Overlap is small, stable and jointly owned |
| Customer–supplier | Planned, upstream serves downstream | Upstream model, shaped by downstream needs | Downstream needs carry weight upstream |
| Conformist | Low | Downstream adopts upstream model | Upstream will not adapt and its model is good enough |
| Anti-corruption layer | Low | Translated at the boundary | Upstream model is poor or legacy |
| Open-host service and published language | Low, through a stable protocol | A documented shared language | Many consumers of one upstream |
| Separate ways | None | None | Integration costs more than it brings |



**Example.** In the checkout’s context map, Ordering and Payment are partners, planning changes together. Pricing is a supplier to Ordering, which runs contract tests in Pricing’s build. Ordering is a conformist to the identity service’s user model, which is generic and stable. Ordering protects its model from the external payment provider and from the legacy warehouse system with anti-corruption layers. Ordering offers an open-host service with a published language of order events, consumed by Fulfilment, Notification and Analytics.

> [!WARNING]
>
> ### Common Pitfall
>
> An implicit conformist. A team consumes an external system’s data model directly “for now”, and its concepts spread through the core model. Years later, replacing the external system means rewriting the core. Decide consciously whether to conform, and use an anti-corruption layer for core contexts.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a downstream context integrates with an upstream model.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Anti-corruption layer | Downstream context is core; upstream model is foreign, legacy or unstable | Core model protected; translation code to maintain |
> | Conformist | Upstream model is good, stable and generic | No translation; downstream follows upstream changes |
> | Customer–supplier with contracts | Teams can coordinate and upstream accepts downstream needs | Balanced influence; planning and contract tests needed |

<a id="sec-collaborative-modeling"></a>

## 8.5 Collaborative Modeling

Models are discovered in conversation between domain experts and developers. Collaborative modeling techniques structure those conversations so that knowledge is shared quickly and boundaries emerge from the business. <a href="#fig-8-5">Figure 8.5</a> shows the levels of event storming, the most widely used technique.



<a id="fig-8-5"></a>

![Event storming from big picture to design level](../../assets/diagrams/rendered/ch08-event-storming.png)

*Figure 8.5: Event storming from big picture to design level*



<a id="sec_8_5_1"></a>

### 8.5.1 Event Storming

**Definition.** Event storming is a workshop technique in which participants place domain events, business facts in the past tense, on a long timeline, then add the commands, actors, policies, external systems and read models around them (Brandolini).

**Purpose.** It builds a shared understanding of a business process quickly, exposes disagreements and unknowns, and reveals the boundaries where language, actors and responsibilities change.

**What it includes.** Big-picture event storming across a whole business flow, with all relevant experts, to find subdomains, pain points and context boundaries. Process-level event storming for one process, adding commands, policies (“whenever X, then Y”) and read models. Design-level event storming for one context, identifying aggregates and their invariants (<a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a>). Hot spots mark questions, conflicts and risks to resolve. The outputs are a photographed or digital board, a list of candidate contexts and aggregates, and a list of open questions.

**Why it is needed.** Requirements documents describe a process from one perspective and omit what the author takes for granted. Event storming puts all perspectives in one room on one timeline, where gaps and contradictions become visible in hours rather than in production.

<a id="sec_8_5_2"></a>

### 8.5.2 Other Modeling Techniques

**Definition.** Other collaborative techniques include domain storytelling, example mapping and context-mapping workshops, each suited to a different modeling question.

**Purpose.** They complement event storming where its focus on events does not fit the question, such as describing a single user’s work or clarifying the rules of one feature.

**What it includes.** Domain storytelling: experts tell concrete stories of their work, recorded as pictographic sequences of actors, work objects and activities, which surface language and hand-offs. Example mapping: for one feature, rules are listed with concrete examples and open questions, which clarifies acceptance criteria and reveals missing rules. Context-mapping workshops: teams draw their contexts and relationships together, which surfaces mismatched expectations between upstream and downstream teams. All techniques share three properties: concrete examples rather than abstractions, experts and developers together, and visible artifacts that everyone can change.

**Why it is needed.** Different questions need different lenses. A team that uses only one technique models every problem the same way and misses what that technique hides.

<a id="sec_8_5_3"></a>

### 8.5.3 From Workshop to Model

**Definition.** Moving from workshop to model is the process of turning the outputs of collaborative sessions into a documented context map, a glossary and code.

**Purpose.** It ensures that what was learned in the room survives the workshop and shapes the software, rather than remaining a photograph that no one revisits.

**What it includes.** Writing down candidate contexts, their language and their relationships within days; recording open questions with owners; creating or updating the glossary per context; validating the model with small spikes of code or tests that express the key rules; recording significant boundary decisions as architecture decision records (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>); and repeating sessions when significant new knowledge or confusion appears, rather than treating modeling as a one-time phase.

**Why it is needed.** Workshops create enthusiasm and insight that fade quickly. Without a deliberate path into documentation and code, the model in the code diverges from the model the experts agreed on.

**Example.** The checkout team ran a one-day big-picture event storming session with sales, finance, warehouse and customer-service experts. The timeline showed a hot spot at “payment failed after stock reserved”, where three groups had different expectations. The session produced five candidate contexts and a policy, “whenever payment is rejected, release the reservation within fifteen minutes”, that had never been written down. A design-level session the following week identified the `Order` and `PaymentAttempt` aggregates.

<a id="sec_8_5_4"></a>

### 8.5.4 Modeling with Distributed Teams

**Definition.** Modeling with distributed teams means running collaborative modeling — event storming, domain storytelling and example mapping — when participants work in different places or time zones, using shared digital boards and adapted facilitation.

**Purpose.** The value of collaborative modeling comes from putting domain experts and developers in the same conversation. When teams are distributed, the same value is achievable, but only if the format compensates for weaker non-verbal communication, shorter attention spans online and fewer chances for side conversations.

**What it includes.** Shorter sessions — two to three hours rather than full days — spread over several days, with a clear goal for each; a prepared digital board with the timeline, legend and colour conventions set up in advance; a facilitator and a separate scribe who moves and clusters notes; silent individual writing before group discussion, so that every participant contributes before the loudest voices shape the model; breakout rooms for parallel exploration of sub-processes, followed by a joint walkthrough of the whole timeline; explicit time-zone rotation so that the same people are not always meeting at night; and an artifact that survives the session — a cleaned-up board, photographs of key areas and a list of hot spots with owners. The output must feed the glossary and the backlog within days, or the energy is lost.

**Why it is needed.** Distributed teams often skip collaborative modeling altogether, replacing it with documents that domain experts do not read and developers interpret alone. The result is a model built on assumptions. A deliberately adapted format keeps the conversation that strategic design depends on.

**Example.** The checkout’s post-purchase event storming involved warehouse staff in one country, finance in another and the development teams in a third. It ran as three ninety-minute sessions over a week on a shared board. Silent writing in the first session produced the 180 events of <a href="#sec-strategic-ddd-worked-example">Section 8.7</a>; the second session clustered them and found the three meanings of “order”; the third assigned hot spots to owners.

> [!WARNING]
>
> ### Common Pitfall
>
> Modeling without the experts. Developers run an event-storming session among themselves, filling the wall with their assumptions about the business. The result looks like a model and encodes the same misunderstandings as before. Invite the people who do the work, and let them correct the board.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide which modeling technique to use first.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Big-picture event storming | New system or unclear boundaries across a business flow | Fast shared view and candidate contexts; needs many experts for a day |
> | Domain storytelling | Understanding how specific people do their work | Rich language and hand-offs; narrower scope |
> | Example mapping | Clarifying the rules of one feature | Precise rules and tests; no view of boundaries |

<a id="sec-contexts-to-architecture"></a>

## 8.6 From Bounded Contexts to Architecture

Bounded contexts are model boundaries. Turning them into software requires decisions about modules, deployment, data and teams. <a href="#fig-8-6">Figure 8.6</a> shows the mapping from contexts to these architectural elements.



<a id="fig-8-6"></a>

![Mapping bounded contexts to modules, services, data and teams](../../assets/diagrams/rendered/ch08-contexts-to-architecture.png)

*Figure 8.6: Mapping bounded contexts to modules, services, data and teams*



<a id="sec_8_6_1"></a>

### 8.6.1 Contexts as Modules and Services

**Definition.** Mapping contexts to deployable units means deciding, for each bounded context, whether it is implemented as a module in a larger deployable unit, as one service, or as several services.

**Purpose.** It uses the context map as the primary input for the decomposition of <a href="ch04-architectural-styles.md#sec-architectural-styles">Chapter 4</a> and <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a>, so that deployable units follow model boundaries rather than cutting across them.

**What it includes.** A default of one context to one module or one service; grouping several contexts in one deployable unit, as modules, when their characteristics are similar and the same team owns them; splitting one context into several services only when parts of it have very different characteristics, keeping them within one team’s ownership; and never splitting one aggregate across services. Context relationships inform communication: partnerships and customer–supplier pairs often use synchronous calls or shared events, while open-host services publish events in a published language.

**Why it is needed.** Service boundaries that ignore context boundaries produce services that share a model, and therefore change together, and must be deployed together. That is the distributed monolith of <a href="ch04-architectural-styles.md#sec-microservices-serverless">Section 4.6</a>.

<a id="sec_8_6_2"></a>

### 8.6.2 Contexts, Data and Integration

**Definition.** Context data ownership means that each bounded context owns the data of its model, and that other contexts obtain information only through its interfaces, events or published language.

**Purpose.** It keeps each context’s model free to evolve, and it makes the integration paths between contexts explicit and governable.

**What it includes.** A store or schema per context; identifiers shared across contexts, but not entities; events that carry what downstream contexts need, designed in the publisher’s published language; translations in anti-corruption layers at the consumer; and reference data, such as countries or currencies, either owned by a generic context or replicated. The context-mapping relationships of <a href="#sec-context-mapping">Section 8.4</a> decide where translations live and who adapts to changes.

**Why it is needed.** A shared database between contexts re-creates the single model that bounded contexts were meant to avoid. Data ownership is what makes the context boundary real in a running system.

<a id="sec_8_6_3"></a>

### 8.6.3 Contexts and Teams

**Definition.** Context ownership aligns bounded contexts with teams, so that each context is owned by one team and each team owns a small number of related contexts.

**Purpose.** It makes Conway’s law work for the architecture rather than against it: communication between teams then matches the relationships between contexts.

**What it includes.** One owning team per context; teams sized so that their contexts fit within their cognitive capacity; context relationships reflected in team interactions, such as partnerships between teams that plan together and customer–supplier agreements between teams with a clear upstream and downstream; and reorganization of contexts or teams when the mapping breaks down. <a href="ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a> develops team design in depth.

**Why it is needed.** A context owned by several teams loses its consistent model, because each team pulls it toward its own needs. A team that owns many unrelated contexts cannot model any of them well.

<a id="sec_8_6_4"></a>

### 8.6.4 Evolving Context Boundaries

**Definition.** Evolving context boundaries means changing which concepts and rules belong to which bounded context, by splitting, merging or moving responsibilities, as the business and the team’s understanding change.

**Purpose.** Initial boundaries are hypotheses. Evolving them keeps the model aligned with the business and prevents contexts from either sprawling or fragmenting.

**What it includes.** Signals for change: a context whose language has split into dialects used by different groups; frequent changes that must cross two contexts together; a new business capability that fits no existing context; and a team that can no longer hold its contexts in mind. The mechanics follow <a href="ch06-modularity.md#sec-module-granularity">Section 6.5</a> for modules and <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a> for services: introduce the new boundary in the model and language first, then in the code, then in the data. Context-map and glossary updates, and the decision record, are part of the change.

**Why it is needed.** Businesses reorganize, launch products and change strategy. A context map that is treated as fixed eventually describes a business that no longer exists, and the code bears the cost of the mismatch.

**Example.** The checkout’s five core contexts map to two teams. The ordering team owns Ordering and Payment, implemented as modules in one deployable unit because they are partners and share characteristics. The catalogue team owns Catalogue and Pricing; Catalogue is a separate service for read scaling, while Pricing is a module in the core unit, consumed by Ordering through a supplier interface. Fulfilment is a separate context owned by the fulfilment team and integrated through order events and an anti-corruption layer over the warehouse system.

> [!WARNING]
>
> ### Common Pitfall
>
> One microservice per entity, labelled as bounded contexts. A team calls each of its many small services a bounded context, although they share one model and one language. Every change crosses several of them. A bounded context is defined by its model and language, not by its deployment.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a bounded context is deployed.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Module in a shared deployable unit | Similar characteristics to neighbors; same owning team | Simple operation; deploys with its neighbors |
> | One service | Distinct characteristics or a separate owning team | Independent deployment and scaling; integration costs |
> | Several services within the context | Parts with very different characteristics, same team | Fine-grained scaling; one model spread across services to keep consistent |

<a id="sec-strategic-ddd-worked-example"></a>

## 8.7 Worked Example — Mapping the Checkout’s Domain

*In practice:* The checkout’s original system had grown around one `Order` table used by sales, warehouse and finance. Changes in one area routinely broke another, and new promotion types took months. The organization asked the architecture team to propose new boundaries before a rebuild.

**Discovery.** Two big-picture event-storming sessions, one for the purchase flow and one for post-purchase processes, produced 180 events, 25 hot spots and three meanings of “order”. Domain storytelling with warehouse staff clarified that their unit of work was the shipment, not the order.

**Evidence before boundaries.** The team did not start from a blank page. A two-week analysis of the legacy system (<a href="#sec_8_3_4">Section 8.3.4</a>) produced the first hypothesis: column usage by department, a change-coupling map from five years of history and a list of twenty-three terms used with more than one meaning. The event-storming sessions then tested the hypothesis rather than inventing boundaries from scratch, and moved only one boundary: returns, first assumed to belong to Fulfilment, turned out to be driven by customer-service rules and became part of a separate Customer Care context.

**Classification.** <a href="#tbl-8-2">Table 8.2</a> records the resulting subdomains, their classification and the implementation decision.

<a id="tbl-8-2"></a>



Table 8.2: Subdomains, bounded contexts and implementation decisions for the checkout

| Subdomain | Type | Bounded context(s) | Decision |
|:---|:---|:---|:---|
| Pricing and promotions | Core | Pricing | Build with rich domain model; best team |
| Ordering | Core | Ordering, Payment | Build with rich domain model |
| Catalogue | Supporting | Catalogue | Build simply; read-optimized service |
| Fulfilment | Supporting | Fulfilment | Build; anti-corruption layer over warehouse system |
| Payment processing | Generic | (external provider) | Adopt; gateway in Payment context |
| Tax calculation | Generic | (external service) | Adopt; plug-ins per market in Pricing |
| Identity | Generic | (identity service) | Adopt; conformist |
| Email delivery | Generic | Notification | Adopt service; thin context |



**Context map.** The team drew the relationships described in <a href="#sec-context-mapping">Section 8.4</a>, with Ordering offering an open-host service and a published language of order events. Each context received a glossary page in its module documentation. The three meanings of “order” became `Order` in Ordering, `Shipment` in Fulfilment and `Invoice` in a finance context owned by the finance systems team.

**Architecture.** The contexts were mapped to the hybrid style of <a href="ch04-architectural-styles.md#sec-styles-worked-example">Section 4.8</a>: Ordering, Payment and Pricing as modules in the core deployable unit; Catalogue as a service; Fulfilment as a separate system integrated through events.

**Migration.** The rebuild did not replace the old system at once. The team placed an anti-corruption layer in front of the old `Order` table, so that the new Ordering context could read legacy orders in its own language, and moved one capability at a time, starting with Pricing, the core subdomain with the highest rate of change. Each moved capability published events that the old system consumed through a translator until it was retired.

**Relationships in detail.** The context map recorded each relationship with its pattern and the direction of adaptation. Ordering and Payment are partners: they plan changes to the payment commands together, and their shared kernel is limited to identifiers and the `Money` type. Pricing is an upstream supplier to Ordering, which states its needs as a consumer contract; the quote is the only interface between them. Ordering is an open-host service for Fulfilment, Notification, Loyalty and analytics, through the published language of order events. Fulfilment protects itself from the warehouse system with an anti-corruption layer that translates the warehouse’s pick lists and status codes into shipments. Identity is consumed as a conformist: the contexts accept its token claims as they are. The external tax service and payment provider are reached through adapters that translate their codes into domain outcomes.

**Alternatives considered.** Two other ways of drawing the boundaries were discussed and recorded. A single Sales context containing Pricing, Ordering and Payment matched the old system’s structure and would have avoided the integration work between them, but it kept the three meanings of “order” together and gave the fastest-changing rules, promotions, the same release rhythm as payment handling, which changes slowly and under audit. A context per entity, with separate Cart, Order, Order Line, Invoice and Shipment contexts, was rejected because the invariants of <a href="ch09-tactical-domain-modeling.md#sec-tactical-worked-example">Section 9.7</a> span the order and its lines; splitting them would have required distributed coordination for rules that are local by nature. The chosen map separates contexts where language and rate of change differ and keeps together what one invariant binds.

**Documents produced.** The exercise left four artefacts in the architecture repository, each with an owner: the event-storming boards, photographed and transcribed into a list of events and hot spots; the subdomain classification of <a href="#tbl-8-2">Table 8.2</a> with the investment decision for each; the context map as a diagram generated from a text model; and a glossary per context, with the terms that differ between contexts marked. These artefacts are the input to the later design of each context, and the team linked each context’s glossary from its module documentation so that names in code could be checked against it.

**Result after the first year.** New promotion types, the most frequent core change, were delivered in one to two weeks inside Pricing. Changes to warehouse processes no longer touched ordering code, because the anti-corruption layer absorbed them. The glossary had been revised eleven times, each revision followed by renaming in code.

> [!NOTE]
>
> ### Review Checklist — Strategic Domain-Driven Design
>
> - Subdomains are listed and classified as core, supporting or generic, with investment to match.
> - Each bounded context has a name, an owning team, a glossary and an explicit boundary.
> - Terms with several meanings are resolved into separate concepts or separate contexts.
> - The context map names each relationship pattern, including who adapts to whom.
> - Core contexts are protected from foreign models by anti-corruption layers.
> - Each context owns its data, and integration uses interfaces, events or a published language.
> - Deployable units and team ownership follow context boundaries.
> - Context boundaries in existing systems are derived from evidence in language, data and change history.

<a id="sec_8_8"></a>

## 8.8 Chapter Review

<a id="sec_8_8_1"></a>

### 8.8.1 Key Takeaways

- Divide the problem space into subdomains and classify them; invest in a rich in-house model only for the core domain, build supporting subdomains simply and buy generic ones.
- A ubiquitous language, shared by experts and developers and used in code and tests, keeps the model honest; a term with several meanings usually signals several contexts.
- A bounded context is the boundary within which one model and its language are consistent; it is the central strategic pattern of domain-driven design.
- A context map records how contexts relate and who adapts to whom; an anti-corruption layer protects a downstream model from an upstream one it cannot influence.
- Boundaries come from collaborative modeling such as event storming and from evidence in the existing system; turning them into modules, services, data and teams is a separate decision.

<a id="sec_8_8_2"></a>

### 8.8.2 Review Questions

1.  Why should design effort differ between core, supporting and generic subdomains, and what should trigger a review of that classification (<a href="#sec-subdomains">Section 8.1</a>)?
2.  How would you handle a word such as “order” that means different things to sales, warehouse and finance (<a href="#sec-ubiquitous-language">Section 8.2</a> and <a href="#sec-bounded-contexts">Section 8.3</a>)?
3.  When should a downstream context build an anti-corruption layer rather than conform to the upstream model (<a href="#sec-context-mapping">Section 8.4</a>)?
4.  In <a href="#sec-strategic-ddd-worked-example">Section 8.7</a>, which evidence from the legacy system shaped the first hypothesis of the boundaries, and why was a single Sales context rejected?

<a id="sec_8_9"></a>

## 8.9 Further Reading

<!-- library:further-reading ch08 -->

- Evans, E. *Domain-Driven Design: Tackling Complexity in the Heart of Software*. Addison-Wesley,
  2003. The original description of ubiquitous language, bounded contexts, context mapping and core domain.
- Khononov, V. *Learning Domain-Driven Design*. O’Reilly, 2022. Subdomain types, bounded contexts, integration patterns and the mapping from strategic design to architecture.
- Vernon, V. *Implementing Domain-Driven Design*. Addison-Wesley, 2013. Context mapping and integration of bounded contexts in practice.
- Brandolini, A. *Introducing EventStorming*. Leanpub. The event-storming technique and its levels.
- Vernon, V. *Domain-Driven Design Distilled*. Addison-Wesley, 2016. A short introduction to subdomains, bounded contexts, context mapping and event storming.
- van Kelle, E., Verschatse, G. and Baas-Schwegler, K. *Collaborative Software Design: How to Facilitate Domain Modeling Decisions*. Manning, 2024. Facilitating modelling sessions and the decisions that come out of them.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 11](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md): decomposition and domain modeling at solution level.

---

← [7. Design Patterns in Architectural Context](ch07-design-patterns.md) · [Contents](../../README.md) · [9. Tactical Domain Modeling](ch09-tactical-domain-modeling.md) →
