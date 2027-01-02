← [21. Designing for Deployment](ch21-designing-for-deployment.md) · [Contents](../../README.md) · [23. Evolving Architecture and Technical Debt](ch23-evolving-architecture.md) →

<a id="sec-architecture-as-code"></a>

# 22. Architecture as Code and Living Documentation

Architecture documentation has a reputation for being expensive to write and out of date by the time it is read. Both problems come from the same cause: documentation kept apart from the code, written in separate tools, by separate people, on a separate schedule. When documentation lives in the repository, is written in plain text, is generated from the code where possible and is tested in the pipeline, it changes with the system and stays trustworthy. This chapter covers documentation close to the code, diagrams as code and the C4 model, decision records in the repository, generated and tested documentation, and lightweight templates such as arc42. The *Solutions Architecture Handbook* covers architecture views, dynamic views and documentation practice across systems in its [Chapter 5](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch05-architecture-documentation.md). This chapter covers how a team documents the internal architecture of one system so that the documentation remains accurate as the code evolves.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - New team members take weeks to understand how the system is structured and why.
> - Architecture diagrams in wikis and slide decks no longer match the code.
> - The team keeps rediscovering the reasons for past decisions, or reversing them by accident.
> - An auditor, a new team or a reviewer needs a concise, current description of the architecture.

> [!TIP]
>
> ### Key Takeaway
>
> Keep architecture knowledge where the code is, in plain text, reviewed with the code. Describe structure with a small set of diagrams generated from a model, record significant decisions as short immutable records, generate what can be derived from the code and test what must stay true, and use a lightweight template so that every system is documented in a familiar shape with the minimum needed.

<a id="sec-docs-close-to-code"></a>

## 22.1 Documentation Close to the Code

Documentation is more likely to be read, trusted and updated when it is found where developers work and changed in the same way as code. The aim is not to write more documentation but to put each piece of knowledge where the people who change the system will see it, and where the cost of keeping it accurate is lowest. Much of what teams write in separate documents is better expressed in the code itself, in a short file beside it, or in something generated from it. <a href="#fig-22-1">Figure 22.1</a> shows the kinds of knowledge a team keeps and where each is best held.



<a id="fig-22-1"></a>

![Where architecture knowledge lives, from code to the repository to shared spaces](../../assets/diagrams/rendered/ch22-knowledge.png)

*Figure 22.1: Where architecture knowledge lives, from code to the repository to shared spaces*



<a id="sec_22_1_1"></a>

### 22.1.1 Docs as Code

**Definition.** Docs as code is the practice of writing documentation in plain-text formats, storing it in version control with the code, reviewing it through the same pull requests and publishing it through the same pipeline.

**Purpose.** It gives documentation the same history, review and automation as code, and lowers the effort of keeping it current.

**What it includes.** Lightweight markup languages such as Markdown or AsciiDoc; documentation folders in each repository with a predictable structure; changes to documentation in the same pull request as the behaviour they describe; review of documentation by the code’s reviewers (<a href="ch17-code-quality.md#sec-code-review">Section 17.3</a>); automated publishing to a browsable site; and checks for broken links, spelling and formatting in the pipeline (<a href="#sec-generated-docs">Section 22.4</a>).

**Why it is needed.** Documentation kept in separate tools is changed by different people at different times, if at all. When it is part of the change, it is updated when the change is made, by the people who know what changed.

<a id="sec_22_1_2"></a>

### 22.1.2 Kinds of Knowledge and Where They Belong

**Definition.** Knowledge placement is the decision about where each kind of architectural knowledge is recorded: in the code itself, beside it in the repository, or in shared spaces outside it.

**Purpose.** Putting each kind of knowledge in the place where it is most likely to stay accurate reduces the amount of documentation that must be maintained by hand (Martraire).

**What it includes.** Knowledge expressed in code, such as module structure, names in the domain language and annotations that mark architectural roles (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a> and <a href="ch17-code-quality.md#sec-readable-code">Section 17.1</a>); knowledge beside the code, such as decision records, diagrams as code, runbooks and the architecture overview; generated knowledge, such as API references and dependency diagrams (<a href="#sec-generated-docs">Section 22.4</a>); and knowledge in shared spaces, such as cross-system landscapes and organization-wide standards, which belong to no single repository. <a href="#tbl-22-1">Table 22.1</a> summarizes the placement.

<a id="tbl-22-1"></a>



Table 22.1: Where kinds of architectural knowledge are best placed

| Knowledge | Best placed | Kept accurate by |
|:---|:---|:---|
| Structure and responsibilities | Code organization and names | Refactoring and review |
| Decisions and rationale | Decision records in the repository | Review; immutability |
| Containers and components | Diagrams as code from a model | Model changes in pull requests |
| APIs and events | Specifications and generated references | Generation in the pipeline |
| Operations | Runbooks in the repository | Post-incident updates |
| Landscape across systems | Shared architecture repository | Owning architecture function |



Coding agents add a reader with particular needs. Agent instruction files in the repository give them the conventions, commands and boundaries of the component; they work best when they point to the decision records, the architecture overview and the specifications described here instead of repeating them, so that each piece of knowledge keeps one place and one owner (<a href="ch25-ai-in-software-architecture.md#sec_25_3_2">Section 25.3.2</a>). A rule that matters is also written as a fitness function, because instructions guide an agent but enforce nothing (<a href="ch25-ai-in-software-architecture.md#sec_25_5_1">Section 25.5.1</a>).

**Why it is needed.** A single wiki that tries to hold everything goes stale everywhere at once. Placing knowledge deliberately means most of it is maintained as a side effect of normal work.

<a id="sec_22_1_3"></a>

### 22.1.3 Evergreen and Living Content

**Definition.** Evergreen content is documentation that remains true for a long time because it describes stable things, such as vision, principles and domain concepts. Living documentation evolves at the same pace as the system because it is derived from or checked against it (Martraire).

**Purpose.** Distinguishing them shows what can be written by hand and left alone, and what must be automated or tied to the code.

**What it includes.** Evergreen documents kept short and free of details that change, such as version numbers, instance counts and class names; living documents generated from the code, configuration and models, or verified by tests; a rule that any hand-written document mentioning volatile details must be updated in the same change that alters them, or must not contain them; and periodic review of evergreen documents for drift.

**Why it is needed.** Most stale documentation is evergreen prose that mentions volatile facts. Separating the two keeps hand-written documents stable and moves volatile facts into forms that update themselves.

<a id="sec_22_1_4"></a>

### 22.1.4 Writing for Readers

**Definition.** Writing for readers is the practice of shaping each document for a specific audience and question, rather than describing everything for everyone.

**Purpose.** It makes documentation useful enough to be read, which is the condition for it being kept current.

**What it includes.** A short README per repository answering what the component is, who owns it, how to build, run and test it, and where to find more; an architecture overview for developers joining the team; how-to guides for common tasks; reference material, often generated; explanations of key concepts and decisions; and a clear separation between these kinds, as suggested by documentation frameworks that distinguish tutorials, how-to guides, reference and explanation. Documentation for audiences beyond the team, such as auditors or partner teams, is covered in the *Solutions Architecture Handbook*, [Section 5.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch05-architecture-documentation.md#sec_5_3).

**Why it is needed.** Documents that mix tutorial, reference and rationale serve no reader well. A few short documents, each with a clear reader and purpose, are read and maintained; one long document is not.

**Example.** Each checkout repository has a `docs` folder with a README, an architecture overview of about three pages, decision records, diagrams as code and runbooks, all in Markdown and reviewed with the code. The overview describes Ordering’s responsibilities, its place in the checkout and its key quality scenarios, but contains no instance counts or library versions; those are generated from configuration into a reference page. A link checker and a spell checker run in the pipeline.

<a id="sec_22_1_5"></a>

### 22.1.5 Onboarding Guides and Runbooks

**Definition.** An onboarding guide is a short, task-oriented path that takes a new team member from a fresh clone to a first meaningful change. A runbook is a step-by-step procedure for an operational task or alert, written for the person on call. Both are documentation whose value is measured by whether someone can follow them under real conditions.

**Purpose.** These two documents carry the knowledge that is most often held only in people’s heads: how to get started and what to do when something breaks. Keeping them in the repository, next to the code and alerts they describe, makes them part of the system rather than an afterthought.

**What it includes.** An onboarding guide that links the architecture overview, the local environment (<a href="ch21-designing-for-deployment.md#sec_21_2_5">Section 21.2.5</a>), the main decision records and a suggested first task, with an estimate of the time each step takes. Runbooks linked directly from each alert, stating the symptom, the likely causes, the diagnostic steps with the exact queries or dashboards, the mitigation and the escalation path (<a href="ch20-observability-operability.md#sec_20_2_3">Section 20.2.3</a>). A rule that whoever follows a guide or runbook and finds it wrong fixes it in the same week, through the usual review. Periodic testing: new team members follow the onboarding guide without help and record where they got stuck; runbooks are exercised in game days or drills. And a “last verified” date on each runbook, with an owner.

**Why it is needed.** Onboarding without a guide relies on the availability of senior developers and is slow and uneven. Incidents without runbooks depend on whoever happens to be on call remembering what was done last time. Both become fragile exactly when a team changes or grows.

**Example.** The checkout’s onboarding guide is followed by every new developer, who records the time each step took; the median from clone to first merged change fell to four days. Each of the Order service’s eleven alerts links to a runbook; a quarterly drill picks two at random, and the last drill found a renamed dashboard in one of them, fixed the same day.

> [!WARNING]
>
> ### Common Pitfall
>
> The documentation sprint. Before an audit, the team spends two weeks writing a hundred-page document in a word processor. Six months later it is wrong in most places, and nobody knows which. Keep a small set of documents with the code and update them with each change.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where a component’s architecture documentation lives.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | In the repository, as plain text | Most component documentation | Reviewed and versioned with code; developers must write it |
> | In a shared wiki or portal | Cross-system and non-developer audiences | Accessible and searchable; drifts without ownership |
> | Generated portal from repositories | Many repositories need one browsable view | Consistent and current; tooling to build and run |

<a id="sec-diagrams-c4"></a>

## 22.2 Diagrams as Code and the C4 Model

Diagrams communicate structure faster than prose, but hand-drawn diagrams drift and mean different things to different people. A shared notation and diagrams generated from text or models address both problems. A small set of diagrams at clearly defined levels of detail is enough for most systems; more diagrams mean more to keep aligned, so each one should earn its place by answering a question that readers actually ask. <a href="#fig-22-2">Figure 22.2</a> shows the levels of the C4 model.



<a id="fig-22-2"></a>

![The C4 model’s levels: context, containers, components and code](../../assets/diagrams/rendered/ch22-c4.png)

*Figure 22.2: The C4 model’s levels: context, containers, components and code*



Diagrams as code in one repository can feed the enterprise repository when they use the same element names and identifiers. The *Enterprise Architecture Handbook* treats enterprise models as code in [Section 5.6](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch05-modelling-and-architecture-repository.md#sec-models-as-code).

<a id="sec_22_2_1"></a>

### 22.2.1 The C4 Model

**Definition.** The C4 model is a hierarchical way to describe software architecture through four levels of diagram: system context, containers, components and code (Brown).

**Purpose.** It gives teams a small, shared vocabulary for diagrams at different zoom levels, so that each diagram answers one question for one audience.

**What it includes.** The system context diagram, showing the system, its users and the other systems it interacts with; the container diagram, showing the separately deployable or runnable units, such as applications, services and data stores, and how they communicate; the component diagram, showing the major building blocks inside one container and their responsibilities; and the code level, usually left to tools or omitted. Supplementary diagrams include dynamic diagrams for important flows and deployment diagrams for mapping containers to infrastructure (Brown).

<a href="#tbl-22-2">Table 22.2</a> relates each level to the question it answers and its typical audience.

<a id="tbl-22-2"></a>



Table 22.2: C4 levels, their questions and audiences

| Level | Question it answers | Typical audience |
|:---|:---|:---|
| System context | What is the system and what does it interact with? | Everyone, including non-technical readers |
| Containers | What are the deployable parts and how do they communicate? | Developers, operations, security reviewers |
| Components | How is one container structured internally? | Developers of that container |
| Code | How is one component implemented? | Developers, usually through tools |



**Why it is needed.** Box-and-line diagrams without a notation leave readers guessing whether a box is a process, a library or a team. A shared, simple model removes that ambiguity without the weight of a formal modeling language.

<a id="sec_22_2_2"></a>

### 22.2.2 Notation and Diagram Discipline

**Definition.** Diagram discipline is the set of conventions that make each diagram self-explanatory: a title, a key, labelled elements and labelled relationships.

**Purpose.** It ensures that a diagram can be understood without its author present.

**What it includes.** A title that states the scope and level; a key for shapes, colours and line styles; elements labelled with name, type and a short description of responsibility; relationships labelled with intent and, where useful, technology, such as “places orders using JSON over HTTPS”; direction of arrows used consistently; and avoidance of acronyms and unexplained icons (Brown). The *Solutions Architecture Handbook* discusses views and notations for communicating architecture across systems in [Section 5.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch05-architecture-documentation.md#sec_5_1).

**Why it is needed.** A diagram that needs a narrator fails as documentation. Discipline turns diagrams into durable artifacts that new readers can trust.

<a id="sec_22_2_3"></a>

### 22.2.3 Diagrams as Code

**Definition.** Diagrams as code are diagrams described in text, either as drawings in a diagram language or as views of an architecture model, and rendered by tools.

**Purpose.** Text-based diagrams can be versioned, reviewed, compared and generated in the pipeline like any other source.

**What it includes.** Diagram languages that describe nodes and edges, used for flow and structure diagrams such as those in this book; model-based tools in which elements and relationships are defined once and several diagrams are rendered as views of the same model, keeping them consistent; rendering in the pipeline and publication with the documentation; review of diagram changes in pull requests; and layout left mostly to tools, accepting less control over appearance for much lower maintenance (Brown). Tools are labelled examples.

**Why it is needed.** Diagrams drawn in graphical editors are binary files that cannot be reviewed or merged, and each is updated separately. Diagrams from a shared model change together when the model changes.

<a id="sec_22_2_4"></a>

### 22.2.4 Keeping Diagrams Aligned with the Code

**Definition.** Alignment is the degree to which diagrams reflect the structure actually present in the code and deployment.

**Purpose.** It prevents diagrams from becoming a description of intended rather than actual architecture.

**What it includes.** Mapping between model elements and code, such as modules or packages annotated with the component they implement; generation of component or dependency diagrams from the code for comparison with the intended model; architecture rules that enforce the dependencies the model shows (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); extraction of container information from deployment descriptors (<a href="ch21-designing-for-deployment.md#sec-packaging-containers">Section 21.3</a>); and review of the model when a change adds, removes or renames a container or component.

**Why it is needed.** The gap between the diagram and the code is called the model–code gap (Brown). Left unmanaged, it widens until the diagrams mislead more than they inform.

**Example.** The checkout keeps one architecture model in a shared repository, defining people, the checkout system, its containers and the external payment provider. Each team’s repository defines the components of its own containers and their mapping to modules. The pipeline renders context, container and component views from the model, and a check compares Ordering’s component dependencies, extracted from the code, with the model’s relationships, failing on any dependency that the model does not show.

<a id="sec_22_2_5"></a>

### 22.2.5 Diagrams for Behaviour: Sequences and States

**Definition.** Behavioural diagrams show how a system acts over time rather than how it is structured. Sequence diagrams show the messages exchanged between participants in one scenario; state diagrams show the states an entity or workflow can be in and the events that move it between them.

**Purpose.** Structural views answer “what are the parts?” but not “what happens when an order is placed?” or “can a confirmed order be cancelled?”. Behavioural diagrams answer those questions for the scenarios that matter most, and they are often the fastest way to find a missing timeout, a race or an impossible state.

**What it includes.** Sequence diagrams for the few critical scenarios — the main success path, the most important failure paths and the asynchronous flows — showing synchronous calls, messages, timeouts and compensations, rather than for every request. State diagrams for entities and workflows with significant life cycles, such as an order or a saga, generated from the code’s state machine where possible so that the diagram cannot drift (<a href="#sec_22_4_1">Section 22.4.1</a>). Both kept as text alongside the structural views and linked from the decision records that shaped them. And a review habit: when a scenario changes, its sequence diagram is updated in the same pull request, and a state diagram that shows a transition the code does not allow, or vice versa, is treated as a defect.

**Why it is needed.** Behaviour is where distributed systems fail: messages arrive late, steps time out, states are reached that nobody designed for. Teams that document only structure discover these behaviours in production. A small set of behavioural diagrams, kept current, makes them visible in design and review.

**Example.** The Order aggregate’s state diagram is generated at build time from the transition table in the code and published with the reference documentation. The order-placement sequence diagram, written as text, shows the payment timeout and the `PAYMENT_PENDING` path; during a review of the saved-cart proposal, it showed immediately that the proposed flow skipped Pricing.

> [!WARNING]
>
> ### Common Pitfall
>
> One diagram for everything. A single diagram shows users, services, databases, classes, queues and cloud regions, with forty boxes and no key. Nobody can read it, so nobody updates it. Draw a few diagrams at different levels, each with a title, a key and one purpose.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how architecture diagrams are produced.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Model-based views | Several diagrams of one system that must agree | Consistent and reviewable; modeling tool to learn |
> | Diagram language per diagram | Individual flow or structure diagrams | Simple text and versioning; diagrams can disagree |
> | Graphical editor | One-off sketches and workshops | Fast and expressive; hard to maintain and review |

<a id="sec-decision-records"></a>

## 22.3 Decision Records in the Repository

Code shows what was decided; it rarely shows why, or what was rejected. Decision records capture the reasoning so that future developers can understand, respect or deliberately revise a decision. Records are cheap to write, a page or less, and their value grows with the age of the system: the decisions most in need of explanation are those made years earlier by people who have since left. <a href="#fig-22-3">Figure 22.3</a> shows the lifecycle of a decision record.



<a id="fig-22-3"></a>

![The lifecycle of an architecture decision record](../../assets/diagrams/rendered/ch22-adr.png)

*Figure 22.3: The lifecycle of an architecture decision record*



Most decision records stay inside the team, but some decisions must go to a design authority or an architecture board. Knowing those thresholds lets a team record the decision at the right level. The *Enterprise Architecture Handbook* describes those governance structures in [Section 18.1](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch18-enterprise-architecture-governance.md#sec-governance-structures).

<a id="sec_22_3_1"></a>

### 22.3.1 Architecture Decision Records

**Definition.** An architecture decision record (ADR) is a short document that captures one significant decision, its context, the options considered and its consequences.

**Purpose.** It preserves the reasoning behind decisions, so that later developers neither repeat old debates nor reverse decisions without knowing why they were made.

**What it includes.** A title naming the decision; a status, such as proposed, accepted, deprecated or superseded; the context, including the forces and constraints at the time; the decision itself, stated plainly; the options considered with their trade-offs; and the consequences, both positive and negative. The format was popularized by Michael Nygard’s 2011 article “Documenting Architecture Decisions”; templates such as MADR are labelled examples. The decision tables at the end of each section of this book follow the same idea in compact form.

<a href="#tbl-22-3">Table 22.3</a> shows a compact record structure that suits most decisions.

<a id="tbl-22-3"></a>



Table 22.3: A compact structure for architecture decision records

| Field | Content |
|:---|:---|
| Title and number | Short noun phrase naming the decision, with a sequence number |
| Status and date | Proposed, accepted, rejected, deprecated or superseded, with dates and links |
| Context | Forces, constraints and assumptions at the time |
| Options | Alternatives considered, each with its main trade-offs |
| Decision | The option chosen, stated in full sentences |
| Consequences | What becomes easier and harder, including accepted risks and follow-up work |



**Why it is needed.** Decisions made in meetings and chat are forgotten when people move on. A new developer who finds an odd design without a record either preserves it blindly or removes it unaware of the problem it solved.

<a id="sec_22_3_2"></a>

### 22.3.2 What Deserves a Record

**Definition.** Decision significance is the judgment of which decisions are worth recording, based on their impact, cost of reversal and likelihood of being questioned.

**Purpose.** It keeps the set of records small enough to be read while covering the decisions that matter.

**What it includes.** Decisions that affect structure, such as decomposition and module boundaries (<a href="ch06-modularity.md#sec-modularity">Chapter 6</a> and <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a>); decisions that affect quality attributes, such as consistency models and caching (<a href="ch10-data-design.md#sec-data-design">Chapter 10</a>); choices of frameworks, platforms and protocols; decisions that constrain other teams, such as event schemas and API styles (<a href="ch12-api-design.md#sec-api-design">Chapter 12</a> and <a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a>); decisions that were contested or surprising; and decisions that deliberately accept technical debt (<a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a>). Architecturally significant decisions were introduced in <a href="ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a>.

**Why it is needed.** Recording every choice buries the important ones; recording none loses them. A shared test of significance makes the decision to write a record itself quick.

<a id="sec_22_3_3"></a>

### 22.3.3 Writing and Reviewing Decisions

**Definition.** The decision process is the way a record moves from proposal to acceptance through discussion and review.

**Purpose.** It makes decision-making transparent and inclusive while keeping it fast.

**What it includes.** Proposals written as records with status “proposed” and opened as pull requests; discussion in the pull request, with the people affected invited as reviewers; a clear decider for each kind of decision, such as the owning team or an architecture forum; acceptance by merging; supersession rather than editing, so that accepted records are immutable and history is preserved; and links between records and the code, issues and other records they affect. Facilitation of decisions in teams is covered in <a href="ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a>.

**Why it is needed.** Decisions made privately are resented and ignored; decisions made by committee are slow. Records reviewed as pull requests combine openness with a clear point of decision.

<a id="sec_22_3_4"></a>

### 22.3.4 Using Records over Time

**Definition.** Using decision records over time means treating the collection as a navigable history that informs new decisions and onboarding.

**Purpose.** It turns records from an archive into a working tool.

**What it includes.** An index of records with status and date; review of related records when a new decision is proposed; supersession links in both directions; onboarding reading lists that include key records; periodic review of old decisions whose context has changed, such as a platform constraint that no longer applies; and records referenced in code comments where code looks surprising without its rationale (<a href="ch17-code-quality.md#sec-readable-code">Section 17.1</a>).

**Why it is needed.** A folder of a hundred records that nobody reads has little value. Linked, indexed records that are consulted at decision time and during onboarding repay the effort many times.

Several record formats are in use; they differ mainly in how much structure they impose.

<a id="tbl-22-4"></a>



Table 22.4: Decision record formats compared

| Format | Structure | Fits |
|:---|:---|:---|
| Nygard’s original record | Title, status, context, decision, consequences | Most teams starting with decision records |
| MADR | Adds considered options with their pros and cons | Decisions where the comparison matters later |
| Y-statement | One sentence: in the context of, facing, we decided, to achieve, accepting | Small decisions and summaries of larger ones |



**Example.** Ordering’s repository holds thirty-two decision records. Record 7 chose an orchestrated saga for order placement; record 19 chose change data capture for the outbox relay, superseding record 11, which had chosen polling. When a developer proposed moving order confirmation to choreography, the proposal linked record 7, explained what had changed and was discussed in a pull request with the Payment and Fulfilment teams. It was rejected, and the rejection was itself recorded.

> [!WARNING]
>
> ### Common Pitfall
>
> Editing history. A team edits an accepted record to reflect a new decision. The original reasoning is lost, and the record now claims that the team always thought this way. Supersede records instead of editing them, so that the history of reasoning survives.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where decision records are kept.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | In each component’s repository | Decisions owned by one team | Close to the code; cross-team decisions scattered |
> | In a shared architecture repository | Decisions spanning several teams | One place for shared decisions; further from the code |
> | Both, with links | Mixed local and shared decisions | Each decision where it belongs; links to maintain |

<a id="sec-generated-docs"></a>

## 22.4 Generated and Tested Documentation

The most reliable documentation is the documentation nobody has to remember to update. Generation derives it from the system; tests fail when hand-written documentation and the system disagree. Together they move the burden of accuracy from people’s memory to the pipeline, which never forgets and runs on every change. <a href="#fig-22-4">Figure 22.4</a> shows the sources and checks of a documentation pipeline.



<a id="fig-22-4"></a>

![A documentation pipeline: sources, generation, checks and publication](../../assets/diagrams/rendered/ch22-pipeline.png)

*Figure 22.4: A documentation pipeline: sources, generation, checks and publication*



<a id="sec_22_4_1"></a>

### 22.4.1 Generating Reference Documentation

**Definition.** Generated reference documentation is documentation produced automatically from authoritative sources, such as code, specifications, schemas and configuration.

**Purpose.** It keeps volatile, detailed information accurate without manual effort (Martraire).

**What it includes.** API references generated from specifications (<a href="ch12-api-design.md#sec-api-specifications">Section 12.5</a>); event catalogues generated from schema registries (<a href="ch14-messaging-events.md#sec-event-schemas">Section 14.5</a>); module and dependency views generated from the code; configuration references generated from typed configuration classes (<a href="ch21-designing-for-deployment.md#sec-configuration">Section 21.2</a>); database schema documentation from migrations; and glossaries generated from annotated domain types, so that the ubiquitous language is documented where it is implemented (<a href="ch08-strategic-ddd.md#sec-ubiquitous-language">Section 8.2</a>).

**Why it is needed.** Detailed reference material is exactly the kind of documentation that drifts fastest when written by hand. Generated, it is always as current as its source.

<a id="sec_22_4_2"></a>

### 22.4.2 Executable and Tested Documentation

**Definition.** Tested documentation is documentation whose claims are checked automatically, so that the build fails when documentation and system disagree.

**Purpose.** It makes documentation trustworthy by construction.

**What it includes.** Executable specifications that serve as documentation of business rules (<a href="ch16-testable-architecture.md#sec-executable-specifications">Section 16.6</a>); code samples in documentation compiled and run as tests; architecture rules that verify the dependencies described in diagrams (<a href="#sec-diagrams-c4">Section 22.2</a> and <a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); checks that every public endpoint and event is documented; link checkers and validators for documentation structure; and tests that fail when a documented configuration key no longer exists.

**Why it is needed.** Readers stop trusting documentation after the first example that does not work. When examples and claims are tested, readers can rely on them, and writers learn of drift at the moment it happens.

<a id="sec_22_4_3"></a>

### 22.4.3 Annotations and Knowledge Augmentation

**Definition.** Knowledge augmentation adds information to the code that cannot be inferred from it, such as architectural roles, design decisions or domain concepts, in a form that tools can read (Martraire).

**Purpose.** It lets tools generate richer documentation and checks from the code itself.

**What it includes.** Annotations or naming conventions that mark elements as aggregates, ports, adapters or domain events (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a> and <a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a>); annotations that link code to decision records; markers for deprecated or experimental parts; module descriptors that state responsibilities and allowed dependencies; and generators that use these markers to produce glossaries, component diagrams and architecture reports.

**Why it is needed.** Code alone cannot tell a tool that a class is an aggregate root or that a package is a port. A small amount of augmentation unlocks a large amount of generated documentation and enforceable rules.

<a id="sec_22_4_4"></a>

### 22.4.4 Publishing and Discoverability

**Definition.** Publishing is the automated build of documentation from repositories into browsable sites or portals. Discoverability is the ease with which readers find the right document.

**Purpose.** It makes documentation easy to find and read, which is the precondition for it being used.

**What it includes.** Documentation built and published by the pipeline on every merge; one portal or catalogue that aggregates documentation from many repositories, with ownership and links to code; consistent structure across repositories, so readers know where to look; search; versioned documentation for libraries and APIs with several supported versions; and metadata such as owner, last review date and status shown on each page. Developer portals and documentation site generators are labelled examples, and platform capabilities for them are covered in the *Solutions Architecture Handbook*, [Chapter 17](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch17-platform-architecture.md).

**Why it is needed.** Excellent documentation that cannot be found is not used. Publishing from the repositories into one discoverable place keeps the single source of truth in the code while making it accessible to everyone.

**Example.** The checkout’s documentation pipeline runs on every merge. It generates the Order API reference from its specification, an event catalogue from the schema registry, a configuration reference from typed configuration classes and a glossary from annotated domain types. Code samples in the developer guide are compiled and run against a test instance. The result is published to the organization’s developer portal, where each page shows its owner and the commit it was built from.

<a id="sec_22_4_5"></a>

### 22.4.5 Checking Documentation Quality

**Definition.** Documentation quality checks are automated and manual checks that documentation is correct, current, findable and readable: links resolve, examples run, diagrams match the code, owners exist and pages have been reviewed recently.

**Purpose.** Documentation decays silently, like code without tests. Checks make decay visible and keep the cost of maintenance low by catching problems at the change that causes them.

**What it includes.** Automated checks in the documentation build: broken internal and external links, code examples compiled or run as tests (<a href="#sec_22_4_2">Section 22.4.2</a>), diagrams regenerated and compared with the committed versions, model checks that flag dependencies present in code but absent from the architecture model (<a href="#sec_22_2_4">Section 22.2.4</a>), and spelling and style linting for consistency. Metadata on hand-written pages — owner and last-reviewed date — with a report of pages past their review interval. Periodic sampling, in which a few statements are checked against the running system and the result recorded as an accuracy measure. Feedback from readers, through a simple way to flag a page as wrong or unclear from the page itself. And search analytics where available, to find questions readers ask that the documentation does not answer.

**Why it is needed.** Readers who find one wrong statement stop trusting the whole documentation set and go back to asking colleagues. Without checks, the team has no signal that documentation has drifted until that loss of trust has happened.

**Example.** The checkout’s documentation build fails on broken links and on code samples that no longer compile. A monthly report lists pages past their review date by owner. Every six months, the team samples twenty statements and checks them against the system; the accuracy measure is recorded with the delivery metrics.

> [!WARNING]
>
> ### Common Pitfall
>
> Hand-copied reference tables. A developer copies the list of API endpoints and their parameters into a wiki page. Within a month, three endpoints have changed. Generate reference documentation from its source, and link to it rather than copying it.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a piece of documentation is kept accurate.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Generated from the source | Detailed, volatile reference information | Always current; needs generators and annotations |
> | Hand-written and tested | Examples and claims that can be checked | Trustworthy; test effort |
> | Hand-written and reviewed | Rationale and explanation | Expressive; accuracy depends on review discipline |

<a id="sec-arc42"></a>

## 22.5 Lightweight Templates (arc42)

A template gives every system’s documentation the same shape, so that readers know where to look and writers know what to cover. Lightweight templates make every section optional and keep the emphasis on the minimum that is useful. A template is a checklist of questions a reader may have, not a form to be filled in, and its value lies as much in the sections a team deliberately leaves out as in those it writes. <a href="#fig-22-5">Figure 22.5</a> shows the sections of the arc42 template.



<a id="fig-22-5"></a>

![The arc42 template’s sections grouped by purpose](../../assets/diagrams/rendered/ch22-arc42.png)

*Figure 22.5: The arc42 template’s sections grouped by purpose*



<a id="sec_22_5_1"></a>

### 22.5.1 The arc42 Template

**Definition.** arc42 is an open template for documenting software architectures, organized into twelve sections that cover goals, constraints, context, structure, behaviour, deployment, concepts, decisions, quality, risks and terminology (Starke et al.).

**Purpose.** It offers a proven, pragmatic structure that teams can adopt without designing their own.

**What it includes.** Introduction and goals; architecture constraints; context and scope; solution strategy; building block view; runtime view; deployment view; crosscutting concepts; architecture decisions; quality requirements; risks and technical debt; and glossary. Each section is optional and can be brief; the template is available in several formats and languages, and examples show it applied to real systems (Starke et al.).

**Why it is needed.** Teams that design their own documentation structure spend effort on the structure instead of the content, and each system ends up documented differently. A common template saves effort and makes systems comparable.

<a id="sec_22_5_2"></a>

### 22.5.2 Mapping the Template to Living Documentation

**Definition.** Mapping is the decision about which template sections are written by hand, which link to other artifacts and which are generated.

**Purpose.** It lets a team use a familiar structure while keeping most content living rather than duplicated.

**What it includes.** Hand-written sections for goals, constraints, solution strategy and quality requirements, kept short and evergreen (<a href="#sec-docs-close-to-code">Section 22.1</a>); context, building block and deployment views rendered from the architecture model (<a href="#sec-diagrams-c4">Section 22.2</a>); the decisions section linking to the decision records (<a href="#sec-decision-records">Section 22.3</a>); crosscutting concepts linking to guides on topics such as error handling, security and observability; risks and technical debt linking to the debt register (<a href="ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a>); and the glossary generated from domain types (<a href="#sec-generated-docs">Section 22.4</a>). <a href="#tbl-22-5">Table 22.5</a> shows a typical mapping.

<a id="tbl-22-5"></a>



Table 22.5: Mapping arc42 sections to living sources

| Template section | Source |
|:---|:---|
| Introduction, goals, constraints | Hand-written, evergreen |
| Context and scope; building blocks; deployment | Views rendered from the architecture model |
| Runtime view | Dynamic diagrams as code for key flows |
| Crosscutting concepts | Links to concept guides in the repository |
| Architecture decisions | Index of decision records |
| Quality requirements | Quality scenarios (<a href="ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a> and <a href="ch03-quality-attribute-tactics.md#sec-quality-attribute-tactics">Chapter 3</a>) |
| Risks and technical debt | Link to the debt register |
| Glossary | Generated from annotated domain types |



**Why it is needed.** A template filled in by hand becomes another stale document. Mapped to living sources, it becomes an index that is always current.

<a id="sec_22_5_3"></a>

### 22.5.3 Right-Sizing Documentation

**Definition.** Right-sizing is the choice of how much documentation a system needs, based on its size, risk, audience and expected lifetime.

**Purpose.** It avoids both the cost of excessive documentation and the risk of too little.

**What it includes.** A minimum for every component, such as a README, a context diagram, key decisions and runbooks; more for systems with many teams, long lifetimes, regulatory scrutiny or high risk; tailoring of the template by omitting sections that add nothing; documentation goals stated for each audience, such as onboarding in one week or passing an audit without a separate document; and review of documentation effort against its use. The *Solutions Architecture Handbook* works through right-sizing the checkout’s description across systems in [Section 5.4](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch05-architecture-documentation.md#sec_5_4).

**Why it is needed.** Documentation has a cost, and every page must be maintained. Documenting to an explicit goal keeps the effort proportionate.

<a id="sec_22_5_4"></a>

### 22.5.4 Other Templates and Views

**Definition.** Other templates and view models are alternative structures for documenting architecture, such as the Views and Beyond approach and formal view sets.

**Purpose.** They offer more rigour where the stakes justify it, and help teams understand what arc42 leaves open.

**What it includes.** Views and Beyond, which documents a system through module, component-and-connector and allocation views chosen for their stakeholders, with information that applies beyond views (Clements et al.); view sets that align with international architecture description standards; lighter formats, such as a single-page architecture canvas for small components; and combinations, such as C4 diagrams inside arc42 sections (Brown). The choice depends on the organization’s standards and the system’s needs.

**Why it is needed.** No single template fits every organization. Knowing the alternatives lets a team adopt one deliberately and explain the choice to reviewers and auditors.

**Example.** Each checkout component’s architecture overview follows arc42, tailored to eight sections. Its building block and deployment views are rendered from the model, the decisions section is generated from the index of decision records, and the glossary from annotated domain types. Only about four pages are hand-written. A new developer reads the overview, the C4 views and six key decision records in their first week, and an external auditor accepted the same material without a separate architecture document.

> [!WARNING]
>
> ### Common Pitfall
>
> Filling in every section. A team treats the template as a form and writes something in every heading, including sections that do not apply. The document grows long, generic and unread. Omit what adds nothing, and link to living sources instead of copying them.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how documentation is structured across systems.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Lightweight template, tailored | Most organizations and systems | Familiar shape; light effort |
> | Formal view-based documentation | Large, long-lived or regulated systems | Rigorous and complete; significant effort |
> | No template, README only | Small, short-lived components | Minimal effort; inconsistent across systems |

<a id="sec-living-docs-worked-example"></a>

## 22.6 Worked Example — Living Documentation for the Checkout

*In practice:* Before the rebuild, checkout documentation consisted of a 90-page architecture document written for a review three years earlier, a wiki with diagrams in a graphical tool and no decision history. New developers took six weeks to make their first significant change, and two decisions, on caching and on payment retries, had been reversed and re-reversed by successive teams. The old document described a single application with three layers; by the time of the rebuild, the monolith was surrounded by nine separately deployed batch jobs, adapters and scripts, and the only accurate picture of them was in the deployment scripts. Developers answered questions about the architecture by asking the two people who had been on the team longest, both of whom were planning to move on.

**Design.** <a href="#tbl-22-6">Table 22.6</a> records the documentation approach adopted for the rebuilt checkout.

<a id="tbl-22-6"></a>



Table 22.6: Documentation approach for the checkout

| Concern | Decision |
|:---|:---|
| Location | Documentation in each repository; shared model and cross-team decisions in an architecture repository |
| Format | Markdown and diagrams as code, reviewed in pull requests |
| Diagrams | C4 views rendered from one model; component dependencies checked against the code |
| Decisions | Decision records per repository and shared; supersession, never editing |
| Generation | API reference, event catalogue, configuration reference and glossary generated |
| Tests | Code samples executed; links checked; undocumented endpoints fail the build |
| Template | arc42, tailored to eight sections, mapped to living sources |
| Publication | Developer portal built on every merge, with owner and commit per page |



**Behaviour, onboarding and checks.** The structural views were complemented by a generated state diagram of the Order aggregate and three text-based sequence diagrams for order placement, payment timeout and cancellation (<a href="#sec_22_2_5">Section 22.2.5</a>). An onboarding guide and a runbook for every alert were added to the repository, each with an owner and a last-verified date (<a href="#sec_22_1_5">Section 22.1.5</a>). The documentation build checks links, compiles examples and regenerates diagrams, and a monthly report lists pages past their review date (<a href="#sec_22_4_5">Section 22.4.5</a>).

**Verification.** After six months, the team sampled twenty statements from the documentation and checked them against the system; all twenty were accurate, against seven of twenty in the old document. The model check had blocked four changes that would have introduced undocumented dependencies. Measured effort was modest: about two hours per developer per month went into writing records and maintaining hand-written pages, and the generated material required no manual work after the generators were in place.

**The eight sections.** The tailored arc42 template keeps eight sections, each mapped to a source that keeps it accurate. Introduction and goals hold the ranked characteristics and their scenarios. Constraints list the technical and organizational limits. Context and scope is the C4 context view rendered from the model. The solution strategy summarizes the style and the main decisions and links to their records. The building-block view is the C4 container and component views from the same model, checked against the code. The runtime view holds the generated state diagram and the three sequence diagrams. The deployment view is generated from the platform’s declared workloads. Decisions, risks and glossary are generated indexes over the decision records, the risk register and the context glossaries. Sections the team dropped, such as a separate cross-cutting concepts chapter, are covered by the decision records.

**Decision records in practice.** Records are numbered per repository and stored next to the code, and cross-team decisions live in the architecture repository with their own sequence. Each record uses the template of <a href="../appendices/appendix-f-templates.md#sec_app_f">Appendix F</a>, with status, context, decision, alternatives, consequences and the trigger that would reopen it. In the first year the Order service’s repository accumulated forty-two records: nine superseded, two rejected after review and the rest accepted. The caching and payment-retry decisions that had been reversed twice are now records 7 and 12, and the proposals to revisit them are linked from the records themselves.

**Alternatives considered.** The team weighed two other approaches. Keeping a wiki with stricter ownership was cheap to start but left diagrams in a graphical tool that nobody could review in a pull request, and it had already been tried. Adopting a commercial modelling tool as the single source would have given rich views, but it separated the model from the code and limited editing to licence holders. Documentation in the repository, with diagrams as code from one model, was chosen because it put every change to the documentation in the same review as the change to the code it describes.

**Result.** Time to a new developer’s first significant change fell from six weeks to under two. Proposals to revisit the caching and payment retry decisions now start from the existing records, and none has been reversed without a superseding record.

> [!NOTE]
>
> ### Review Checklist — Architecture as Code and Living Documentation
>
> - Documentation lives in the repository as plain text and changes in the same pull requests as code.
> - Each kind of knowledge is placed where it stays accurate; volatile details are generated.
> - Diagrams follow a shared model and discipline, with titles, keys and labelled relationships.
> - Diagrams are produced as code from a model and checked against the actual structure.
> - Significant decisions are recorded, reviewed as pull requests and superseded rather than edited.
> - Reference documentation is generated, and examples and claims are tested in the pipeline.
> - A lightweight template gives documents a familiar shape, mapped to living sources.
> - Documentation is published to one discoverable place, with owners and build provenance.
> - Critical scenarios and life cycles have sequence and state diagrams, generated from code where possible.
> - Onboarding guides and runbooks live in the repository, have owners and are exercised regularly.
> - The documentation build checks links, examples and diagrams, and stale pages are reported to their owners.

<a id="sec_22_7"></a>

## 22.7 Chapter Review

<a id="sec_22_7_1"></a>

### 22.7.1 Key Takeaways

- Put each piece of knowledge where the people who change it work: documentation as code, in the repository, reviewed in pull requests.
- The C4 model gives diagrams a shared notation; diagrams generated from text or models can be reviewed and kept aligned with the code.
- Decision records capture why a decision was made and what was rejected, so that it can be respected or deliberately revised.
- The most reliable documentation is generated from the system or tested against it; hand-written documentation that nothing checks drifts.
- A lightweight template such as arc42 gives every system’s documentation the same shape; tailor it and keep only the sections that stay accurate.

<a id="sec_22_7_2"></a>

### 22.7.2 Review Questions

1.  Which kinds of architectural knowledge belong in the repository, and which belong elsewhere (<a href="#sec-docs-close-to-code">Section 22.1</a>)?
2.  Why do diagrams drawn in a graphical editor drift from the code, and how do model-based views prevent it (<a href="#sec-diagrams-c4">Section 22.2</a>)?
3.  What deserves a decision record, and how are records used when a decision is later revisited (<a href="#sec-decision-records">Section 22.3</a>)?
4.  How would you decide whether a piece of documentation is generated, hand-written and tested, or hand-written and reviewed (<a href="#sec-generated-docs">Section 22.4</a>)?
5.  How did the checkout team measure that its living documentation was accurate, and what result did the sample give (<a href="#sec-living-docs-worked-example">Section 22.6</a>)?

<a id="sec_22_8"></a>

## 22.8 Further Reading

<!-- library:further-reading ch22 -->

- Martraire, C. *Living Documentation*. Addison-Wesley, 2019. Knowledge placement, evergreen content, knowledge augmentation and generated documentation.
- Brown, S. *Software Architecture for Developers, Volume 2: Visualise, Document and Explore Your Software Architecture*. Leanpub, 2019. The C4 model, diagram notation and the model–code gap.
- Starke, G., Lösch, H., Simons, M., Müller, R. D. and Zörner, S. *arc42 by Example*. Leanpub, 2023. The arc42 template applied to real systems.
- Clements, P. et al. *Documenting Software Architectures: Views and Beyond*. Addison-Wesley, 2002. View-based documentation and its structure.
- Ray, J. *Policy as Code: Improving Cloud Native Security*. O’Reilly, 2024. Rules expressed, tested and enforced as code, as architecture rules are in Section 22.4.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 5](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch05-architecture-documentation.md): architecture views, dynamic views and documentation practice across systems.
- Section 22.1 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 18, Container and Kubernetes Delivery Security](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch18-container-and-kubernetes-delivery-security.md#sec-container-kubernetes-security).

---

← [21. Designing for Deployment](ch21-designing-for-deployment.md) · [Contents](../../README.md) · [23. Evolving Architecture and Technical Debt](ch23-evolving-architecture.md) →
