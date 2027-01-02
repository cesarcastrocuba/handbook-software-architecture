← [23. Evolving Architecture and Technical Debt](ch23-evolving-architecture.md) · [Contents](../../README.md) · [25. AI in Software Architecture](ch25-ai-in-software-architecture.md) →

<a id="sec-socio-technical"></a>

# 24. Socio-Technical Architecture

Software is built by people organized in teams, and the shape of those teams leaves its mark on the software. Boundaries between components tend to follow boundaries between teams; components that no team understands decay; and architecture decisions that the people who build the system do not share are quietly worked around. An architecture is therefore socio-technical: its structure, the structure of the teams that own it and the way decisions are made must be designed together. This chapter covers Conway’s law and the inverse Conway maneuver, team topologies and cognitive load, code ownership and repository strategy, delivery performance and its relation to architecture, and facilitating architecture decisions in teams. The *Solutions Architecture Handbook* covers teams and architecture at organization level in [Section 4.10](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch04-architecture-governance.md#sec_4_10). This chapter covers how the internal architecture of a system and the teams that build it fit each other.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - Components keep acquiring dependencies that mirror how teams talk rather than how the domain works.
> - Teams wait on each other for most changes, and coordination dominates delivery.
> - Some parts of the system have no clear owner, or one team owns more than it can understand.
> - Architecture decisions are made far from the teams, or are not made at all.

> [!TIP]
>
> ### Key Takeaway
>
> Design team boundaries and system boundaries together, so that each team owns components it can understand and change independently. Limit each team’s cognitive load, make ownership explicit in the repository, measure delivery performance to find where the architecture slows teams down, and spread architecture decision-making to the teams, with clear advice and records rather than central control.

<a id="sec-conways-law"></a>

## 24.1 Conway’s Law and the Inverse Conway Maneuver

The relationship between organizations and the systems they build is one of the oldest observations in software engineering, and one of the most often ignored. It is not a rule to obey or break but a force to work with: like gravity in a building, it acts whether or not the design accounts for it, and designs that account for it stand up better. <a href="#fig-24-1">Figure 24.1</a> shows the mirror between team structure and system structure.



<a id="fig-24-1"></a>

![Conway’s law: team boundaries and communication paths reflected in system structure](../../assets/diagrams/rendered/ch24-conway.png)

*Figure 24.1: Conway’s law: team boundaries and communication paths reflected in system structure*



Team boundaries for one system are set inside an enterprise organization design that decides how teams are grouped around value streams and platforms. The *Enterprise Architecture Handbook* treats team structures at enterprise scale in [Section 20.3](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch20-operating-model-and-organization-design.md#sec-team-structures).

<a id="sec_24_1_1"></a>

### 24.1.1 Conway’s Law

**Definition.** Conway’s law states that organizations that design systems tend to produce designs whose structure mirrors the communication structure of the organization (Conway, 1968).

**Purpose.** It explains why system boundaries drift towards team boundaries, and why changes that cross teams are slower than changes inside one.

**What it includes.** The observation that interfaces between components appear where communication between teams is formal or costly; the tendency of a single team to produce a tightly integrated component, and of several teams to produce several components; the effect of shared ownership, which produces shared, coupled code; and the effect of communication paths, so that teams that talk often produce components that are coupled often (Skelton and Pais). It applies to modules inside a monolith as much as to services.

**Why it is needed.** Architects who draw boundaries without regard to teams find that the code eventually follows the teams instead. Recognizing the force allows designs that work with it rather than against it.

<a id="sec_24_1_2"></a>

### 24.1.2 The Inverse Conway Maneuver

**Definition.** The inverse Conway maneuver is the deliberate shaping of team structure to encourage the system architecture the organization wants (Skelton and Pais).

**Purpose.** It uses Conway’s law as a design tool: if team boundaries shape system boundaries, choosing team boundaries well helps produce good system boundaries.

**What it includes.** Identifying the target architecture, such as bounded contexts (<a href="ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a>) or modules (<a href="ch06-modularity.md#sec-modularity">Chapter 6</a>); aligning teams with those boundaries, so that each team owns one or a few cohesive parts; designing communication between teams to match the intended interactions between components; avoiding team structures by technical layer, such as separate front-end, back-end and database teams, which tend to produce layered systems where every feature crosses every team; and accepting that reorganization has costs and should follow stable boundaries, not tentative ones.

**Why it is needed.** Many architectural migrations fail because the teams are left organized for the old architecture. A modular target with a layered organization usually produces a layered result.

<a id="sec_24_1_3"></a>

### 24.1.3 Aligning Boundaries with the Domain

**Definition.** Domain alignment is the matching of team boundaries and component boundaries to the boundaries of the business domain, such as subdomains and bounded contexts.

**Purpose.** It makes each team responsible for a coherent part of the business, so that most business changes fall within one team.

**What it includes.** Teams aligned to streams of business change, such as ordering, payment or fulfilment; bounded contexts owned by exactly one team, while one team may own several small contexts (<a href="ch08-strategic-ddd.md#sec-bounded-contexts">Section 8.3</a>); context maps used to understand team relationships as well as model relationships (<a href="ch08-strategic-ddd.md#sec-context-mapping">Section 8.4</a>); core subdomains given to the strongest, most stable teams (<a href="ch08-strategic-ddd.md#sec-subdomains">Section 8.1</a>); and review of alignment when the business changes direction.

**Why it is needed.** Business changes arrive in business terms. When the system and the teams are organized the same way, a change in pricing is a change for the pricing team; when they are not, it is a project across five teams.

<a id="sec_24_1_4"></a>

### 24.1.4 Communication as a Design Input

**Definition.** Treating communication as a design input means considering how much and how often teams must communicate when deciding component boundaries and interfaces.

**Purpose.** It keeps the communication load between teams proportional to the coupling between their components, and reduces both.

**What it includes.** Estimating, for each proposed boundary, how often changes would cross it; preferring boundaries where interfaces are stable and narrow (<a href="ch06-modularity.md#sec-module-interfaces">Section 6.2</a>); explicit contracts and documentation at team boundaries (<a href="ch12-api-design.md#sec-api-design">Chapter 12</a> and <a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a>); collaboration as a temporary mode while a boundary is being discovered, followed by a clearer interface (<a href="#sec-team-topologies">Section 24.2</a>); and attention to physical and time-zone distance, which raises the cost of communication.

**Why it is needed.** Every dependency between components is also a dependency between people. Designs that ignore the cost of communication look elegant on paper and stall in delivery.

**Example.** The original checkout had a front-end team, a back-end team and a database team. Every feature, such as gift orders, needed work from all three, and the system had grown into three layers with a shared schema. The rebuild started with an ordering team and a catalogue team (<a href="ch08-strategic-ddd.md#sec_8_6_4">Section 8.6.4</a>) and grew, within eighteen months, into five stream-aligned teams for the storefront, Catalogue, Ordering, Payment and Fulfilment, each owning its bounded contexts end to end. Within a year of the last team forming, ninety percent of changes touched only one team’s repositories, against fifteen percent before.

<a id="sec_24_1_5"></a>

### 24.1.5 Architecture Across Organizational Boundaries

**Definition.** Architecture across organizational boundaries is the design of interfaces and responsibilities between parts of a system built by different organizations: vendors, partners, outsourced teams or other business units with their own priorities and release cycles.

**Purpose.** Conway’s law applies with particular force when the communication path between two teams runs through contracts, account managers and change requests. Designing for that reality keeps the system’s most rigid boundaries in the places where organizational boundaries are also rigid, and keeps rapid change on the side the team controls.

**What it includes.** Placing interfaces with external organizations at stable, well-understood business boundaries, rather than inside a domain that changes frequently. Explicit, versioned contracts with a compatibility policy, written into the commercial agreement where necessary (<a href="ch12-api-design.md#sec-api-evolution">Section 12.4</a>). Anti-corruption layers on the team’s side, so that the partner’s model and release cycle do not shape the internal design (<a href="ch09-tactical-domain-modeling.md#sec-anti-corruption">Section 9.6</a>). Conformance and contract tests that the partner can run against a sandbox, so that integration does not depend on joint testing windows. Clear ownership of each side of the interface, including who operates it, who is alerted and how incidents are handled across the boundary. And recognition that change across the boundary will be slow: features that require coordinated change with an external party are planned accordingly, or the boundary is moved.

**Why it is needed.** Systems built by several organizations often place interfaces where it was convenient at contract time, not where the domain is stable. Every change then requires a negotiation, and the slowest organization sets the pace for all. Designing with the organizational boundary in mind confines that slowness to changes that genuinely cross it.

**Example.** The checkout integrates with three logistics partners. The interface sits at the shipment boundary — “here is a shipment to deliver”, “here is a tracking update” — rather than at the order, so that order changes never require partner changes. Each partner integration has its own adapter, a published conformance test suite and a named operational contact.

> [!WARNING]
>
> ### Common Pitfall
>
> Drawing service boundaries without changing teams. The architecture defines eight services, but the same three layered teams build them. Every service is changed by every team, and the services end up as tightly coupled as the monolith they replaced. Align team ownership with the boundaries you want.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how teams are organized around a system.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | By business domain (stream-aligned) | Most product development | Independent change; specialists spread across teams |
> | By technical layer | Small systems or rare specialist skills | Deep specialization; every feature crosses teams |
> | By component without domain alignment | Legacy structures | Clear ownership; business changes cross teams |

<a id="sec-team-topologies"></a>

## 24.2 Team Topologies and Cognitive Load

A team can own only as much as it can understand. Architecture influences that limit directly: the number of components, technologies and integration points a team owns, and the quality of the platform beneath them, decide how much of a team’s capacity goes to understanding its software rather than improving it. Team topologies describe a small set of team types and interaction modes that, combined with attention to cognitive load, keep teams effective. <a href="#fig-24-2">Figure 24.2</a> shows the team types and how they interact.



<a id="fig-24-2"></a>

![Team types and interaction modes around a stream-aligned team](../../assets/diagrams/rendered/ch24-topologies.png)

*Figure 24.2: Team types and interaction modes around a stream-aligned team*



<a id="sec_24_2_1"></a>

### 24.2.1 Team Types

**Definition.** Team Topologies describes four fundamental team types: stream-aligned, enabling, complicated-subsystem and platform teams (Skelton and Pais).

**Purpose.** A small vocabulary of team types clarifies each team’s purpose and how it should relate to others.

**What it includes.** Stream-aligned teams, aligned to a flow of business change and able to deliver it end to end; enabling teams, which help stream-aligned teams acquire new capabilities and then step back; complicated-subsystem teams, which own parts that require deep specialist knowledge, such as a pricing engine or a recommendation model; and platform teams, which provide internal services that reduce the load on stream-aligned teams (the *Solutions Architecture Handbook*, [Chapter 17](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch17-platform-architecture.md)). Most teams should be stream-aligned; the others exist to support them.

Model-backed features fit the same types. The stream-aligned team that owns a journey owns the assistant in it, as the ordering team owns the order-support assistant in <a href="ch25-ai-in-software-architecture.md#sec-ai-worked-example">Section 25.6</a>; a platform team provides model access, evaluation tooling and cost reporting as a service; and an enabling team can help other teams adopt evaluation and the agreements on AI coding tools before stepping back (<a href="ch25-ai-in-software-architecture.md#sec_25_5_3">Section 25.5.3</a>). A central AI team that builds features for every journey recreates the handoffs this topology removes.

**Why it is needed.** Organizations with many team types and unclear purposes create handoffs and dependencies. A clear set of types makes it obvious which team should own a new component and how other teams should support it.

<a id="sec_24_2_2"></a>

### 24.2.2 Interaction Modes

**Definition.** Interaction modes describe how two teams work together: collaboration, X-as-a-service or facilitating (Skelton and Pais).

**Purpose.** Choosing a mode for each team relationship makes expectations explicit and shows when a relationship should change.

**What it includes.** Collaboration, in which two teams work closely for a limited time to discover a boundary or build something new together; X-as-a-service, in which one team consumes another’s component or platform through a clear interface with little coordination; facilitating, in which one team helps another learn or adopt something; and the evolution of modes over time, typically from collaboration to X-as-a-service as a boundary stabilizes. <a href="#tbl-24-1">Table 24.1</a> relates modes to the architecture of the interface between the teams.

<a id="tbl-24-1"></a>



Table 24.1: Team interaction modes and the interfaces they imply

| Mode | Typical duration | Interface between components |
|:---|:---|:---|
| Collaboration | Weeks to a few months | Fluid, changing together |
| X-as-a-service | Long-lived | Stable, documented contract |
| Facilitating | Weeks | No component interface; knowledge transfer |



**Why it is needed.** Permanent collaboration between teams means a missing boundary; permanent X-as-a-service while a boundary is still unclear means a premature one. Naming the mode lets teams see which situation they are in.

<a id="sec_24_2_3"></a>

### 24.2.3 Cognitive Load

**Definition.** Cognitive load is the amount of mental effort a team must spend to understand and operate the software it owns (Skelton and Pais).

**Purpose.** Limiting it keeps teams able to change their components quickly and safely, and directs architecture and platform work to where it reduces load.

**What it includes.** Intrinsic load, inherent in the domain and technology; extraneous load, caused by the environment, such as complex deployments or poor tooling, which platforms and good design should remove; germane load, the effort of learning the domain and improving the system, which teams should spend their capacity on; signals of overload, such as slow onboarding, frequent incidents in rarely touched components and reluctance to change certain areas; and remedies such as moving components to another team, simplifying them or improving the platform.

**Why it is needed.** A team that owns more than it can hold in mind changes everything slowly and some things dangerously. Sizing ownership to cognitive capacity is as much an architectural decision as sizing components.

<a id="sec_24_2_4"></a>

### 24.2.4 Designing Components for Team Ownership

**Definition.** Designing components for team ownership means shaping components so that each can be understood, changed, deployed and operated by one team.

**Purpose.** It aligns the granularity of the architecture with the capacity of the organization.

**What it includes.** Components sized to a team’s cognitive capacity rather than to an abstract ideal of “micro” or “macro” (<a href="ch11-decomposition.md#sec-granularity-drivers">Section 11.3</a>); a team API, the set of interfaces, documentation and ways of working through which other teams interact with a team and its components (Skelton and Pais); self-service platforms that remove extraneous load (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); and limits on the number of distinct technologies a team must master. The *Solutions Architecture Handbook* discusses cognitive load and developer experience across an organization in [Section 4.10](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch04-architecture-governance.md#sec_4_10).

**Why it is needed.** Components designed without regard for who owns them either split one team’s attention across too many parts or force several teams to share one. Both slow delivery.

**Example.** The checkout’s five stream-aligned teams are supported by a platform team that provides the deployment platform, observability stack and messaging, consumed as a service. Pricing rules became complex enough to justify a complicated-subsystem team that owns the pricing engine behind a stable interface. When Ordering adopted event sourcing for a new capability, an enabling team worked with it for six weeks and then stepped back. A survey every quarter asks each team which components it finds hardest to change.

> [!WARNING]
>
> ### Common Pitfall
>
> Too many components per team. After a decomposition, a team of six owns fourteen services in four languages. Each service is small, but together they exceed what the team can understand, and incidents rise. Size ownership to cognitive load, and merge components or move them when a team is overloaded.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to relieve an overloaded team.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Improve the platform | Load is extraneous: deployment, operations, tooling | Benefits all teams; platform investment |
> | Move components to another team | Ownership has grown beyond one stream | Lower load; requires a suitable receiving team |
> | Simplify or merge components | Many small components with high coordination cost | Fewer parts; restructuring effort |

<a id="sec-code-ownership"></a>

## 24.3 Code Ownership and Repository Strategy

Ownership decides who maintains, reviews and answers for each part of the code. Repository strategy decides how the code is stored, built and shared. Both shape how teams work together. They are often decided early, by whoever creates the first repository, and revisited only when they hurt; treating them as architectural decisions from the start avoids expensive migrations later. <a href="#fig-24-3">Figure 24.3</a> shows ownership mapped onto repositories.



<a id="fig-24-3"></a>

![Code ownership mapped onto monorepo and multi-repo layouts](../../assets/diagrams/rendered/ch24-ownership.png)

*Figure 24.3: Code ownership mapped onto monorepo and multi-repo layouts*



<a id="sec_24_3_1"></a>

### 24.3.1 Ownership Models

**Definition.** A code ownership model defines who may change which code and who is accountable for it: strong ownership, weak ownership or collective ownership.

**Purpose.** It ensures that every part of the system has someone who understands it, maintains it and answers for it.

**What it includes.** Strong ownership, in which only the owning team changes its code; weak ownership, in which others may change it with the owner’s review; collective ownership, in which any team member may change any code under shared conventions, usually within a team (<a href="ch17-code-quality.md#sec-professional-practice">Section 17.6</a>); ownership at the level of components or bounded contexts rather than individual files; and explicit ownership of operations, documentation and debt, not only of code.

**Why it is needed.** Code that everybody owns is often maintained by nobody, and code that nobody owns decays fastest. An explicit model, usually weak ownership between teams and collective ownership within them, balances responsibility with flow.

<a id="sec_24_3_2"></a>

### 24.3.2 Making Ownership Explicit

**Definition.** Explicit ownership records, in machine-readable form, which team owns each part of the code and each deployed component.

**Purpose.** It lets tools route reviews, alerts and questions to the right people, and reveals orphaned code.

**What it includes.** Code-owner files that map paths to teams and require their review (<a href="ch17-code-quality.md#sec-code-review">Section 17.3</a>); ownership metadata in service catalogues and developer portals (<a href="ch22-architecture-as-code.md#sec-generated-docs">Section 22.4</a>); ownership of alerts and runbooks (<a href="ch20-observability-operability.md#sec-operability-hooks">Section 20.2</a>); checks that fail when new directories or services have no owner; periodic review of ownership after reorganizations; and a process for adopting or retiring orphaned components (<a href="ch23-evolving-architecture.md#sec-large-scale-change">Section 23.5</a>).

**Why it is needed.** Implicit ownership lives in people’s memories and disappears with reorganizations. Explicit ownership survives them and makes gaps visible.

<a id="sec_24_3_3"></a>

### 24.3.3 Monorepo and Multi-Repo Strategies

**Definition.** A monorepo stores many projects in one repository; a multi-repo strategy stores each project or component in its own repository.

**Purpose.** The choice shapes how code is shared, how changes across components are made, and how builds and dependencies are managed.

**What it includes.** For monorepos: atomic changes across components, a single version of each internal dependency, easier large-scale changes (<a href="ch23-evolving-architecture.md#sec-large-scale-change">Section 23.5</a>) and shared tooling, at the cost of build systems and access controls that scale (Winters, Manshreck and Wright). For multi-repos: clear boundaries, independent tooling and access per repository, and simple builds, at the cost of versioned internal dependencies and harder cross-cutting changes. Hybrids, such as one repository per team or per bounded context, are common. <a href="#tbl-24-2">Table 24.2</a> summarizes the trade-offs.

<a id="tbl-24-2"></a>



Table 24.2: Monorepo and multi-repo trade-offs

| Concern | Monorepo | Multi-repo |
|:---|:---|:---|
| Cross-component change | One atomic change | Coordinated changes and releases |
| Internal dependencies | Single version, always current | Versioned, may diverge |
| Boundaries | Enforced by tooling and rules | Enforced by repository separation |
| Build and tooling | Needs scalable build system | Simple per repository |
| Access control | Fine-grained rules needed | Per repository |



**Why it is needed.** Repository strategy is often chosen by habit and later found to fight the architecture or the organization. Choosing deliberately avoids costly migrations later.

<a id="sec_24_3_4"></a>

### 24.3.4 Shared Code and Inner Source

**Definition.** Shared code is code used by several teams, such as libraries and frameworks. Inner source applies open-source practices to contributions across teams inside an organization.

**Purpose.** It lets teams reuse and improve common code without creating a bottleneck in its owning team.

**What it includes.** A clear owner for each shared library; contribution guidelines, review by owners and documentation of the library’s scope; versioning and compatibility rules (<a href="ch06-modularity.md#sec-module-communication">Section 6.4</a>); restraint in what is shared, since shared business logic couples teams more than duplication would (<a href="ch02-design-principles.md#sec-cohesion-coupling">Section 2.2</a>); and inner-source practices such as public backlogs, trusted committers and contributions from consuming teams.

**Why it is needed.** Shared code without an owner rots; shared code with an owner who accepts no contributions becomes a queue. Inner source spreads the work while keeping accountability.

The ownership models differ in who may change the code and who answers for it.

<a id="tbl-24-3"></a>



Table 24.3: Code ownership models compared

| Model | Who may change the code | Accountability | Fits |
|:---|:---|:---|:---|
| Strong ownership | The owning team only | Clear, one team | Components with complex or risky internals |
| Weak ownership | Anyone, with the owner’s review | Owning team | Most product components |
| Collective ownership | Anyone in the group | Shared | Small groups with a common context |



**Example.** The checkout uses one repository per bounded context, plus a platform repository and a shared architecture repository. Code-owner files require review by the owning team for every path, and the developer portal lists each component’s owner, on-call rotation and runbooks. The shared money and logging libraries are owned by the platform team and accept contributions from any team; a checkout team added currency rounding modes to the money library, reviewed by the platform team, rather than building its own.

<a id="sec_24_3_5"></a>

### 24.3.5 Knowledge Distribution and the Bus Factor

**Definition.** Knowledge distribution is how widely the understanding of a component is shared within and across teams. The bus factor is the number of people who would have to leave before a component could no longer be maintained safely.

**Purpose.** Ownership by a team (<a href="#sec_24_3_1">Section 24.3.1</a>) only works if the knowledge is held by the team, not by one of its members. Spreading knowledge deliberately protects the team from departures and absences, shortens onboarding and improves design, because more people can challenge it.

**What it includes.** Measuring concentration: version history shows which files have been changed by only one person in the past year, and these are the first candidates for spreading knowledge. Practices that spread it as part of normal work: pairing and ensemble programming on unfamiliar areas (<a href="ch17-code-quality.md#sec_17_3_4">Section 17.3.4</a>), reviews by someone who did not write the code, rotation of on-call and of ownership of maintenance tasks, and deliberately assigning changes in concentrated areas to someone new with the expert as reviewer. Documentation of the reasoning that is hardest to recover from code — decision records, runbooks, the onboarding guide (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>). And attention during team changes: when someone is about to move on, the team plans the handover of their concentrated areas rather than discovering them afterwards.

**Why it is needed.** Many teams discover their bus factor during an incident, when the only person who understands a component is unavailable. Concentrated knowledge also hides design problems, because nobody else reads the code closely enough to question it.

**Example.** An analysis of the Order service’s history showed that the payment reconciliation job had been changed by one developer for two years. The team assigned the next three changes to two other developers, with the original author reviewing, and added a runbook and a decision record for its retry rules. When the original author moved teams six months later, the handover took one meeting.

> [!WARNING]
>
> ### Common Pitfall
>
> Orphaned components. After a reorganization, three services have no owning team. Their alerts go to a channel nobody reads, and their dependencies fall years behind. Record ownership in machine-readable form, check for gaps, and assign or retire every orphan.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the repository strategy for a system.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Monorepo | Many components change together; strong build tooling | Atomic changes; tooling and access at scale |
> | Repository per team or bounded context | Teams are aligned to contexts | Boundaries match ownership; cross-cutting changes harder |
> | Repository per component | Independent components with separate lifecycles | Maximum independence; many repositories to maintain |

<a id="sec-delivery-performance"></a>

## 24.4 Delivery Performance and Architecture

How fast and how safely teams deliver depends heavily on architecture. Measuring delivery performance shows where the architecture helps and where it gets in the way. Research across many organizations has found that the ability of teams to change and deploy their components independently is among the strongest predictors of delivery performance, which makes architecture a lever for business outcomes and not only a technical concern. <a href="#fig-24-4">Figure 24.4</a> shows the relationships between architecture, practices and outcomes.



<a id="fig-24-4"></a>

![Architecture and practices influencing delivery performance and outcomes](../../assets/diagrams/rendered/ch24-delivery.png)

*Figure 24.4: Architecture and practices influencing delivery performance and outcomes*



Delivery measures for one system are also inputs to enterprise measures of flow across value streams. The *Enterprise Architecture Handbook* covers delivery and flow measures at enterprise level in [Section 21.3](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch21-measuring-enterprise-architecture.md#sec-delivery-flow-measures).

<a id="sec_24_4_1"></a>

### 24.4.1 Measuring Delivery Performance

**Definition.** Delivery performance is measured by throughput and instability. DORA’s current model has five measures: change lead time, deployment frequency and failed deployment recovery time for throughput; change fail rate and deployment rework rate for instability (DORA, *Software delivery performance metrics*). The model grew out of the four key measures of Forsgren, Humble and Kim.

**Purpose.** These measures give an objective view of how well a team’s architecture and practices support delivery, and show that speed and stability improve together rather than trading off.

**What it includes.** Change lead time, from commit to running in production; deployment frequency, how often a team deploys to production; failed deployment recovery time, how long it takes to recover from a deployment that needs immediate intervention; change fail rate, the share of deployments that need such intervention, often a rollback or a hotfix; deployment rework rate, the share of deployments that were unplanned and made to fix an incident in production; measurement per team or component, not as a single organizational number; trends over time rather than comparisons between unlike teams; and care that the measures are used for learning, not for ranking teams (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>).

**Why it is needed.** Without measures, debates about architecture and process are opinions. With them, teams can see whether a change in architecture actually helped delivery. DORA’s 2024 research found that higher adoption of AI coding tools went with lower delivery stability (<span data-source="dora-2024-accelerate-state-devops">Accelerate State of DevOps Report</span>). Small batches and strong tests matter more, not less, when code is generated faster. DORA’s 2025 report found that AI adoption now also goes with higher throughput, but still with higher instability (<span data-source="dora-2025-state-ai-assisted">State of AI-assisted Software Development</span>).

<a id="sec_24_4_2"></a>

### 24.4.2 Loosely Coupled Architecture

**Definition.** A loosely coupled architecture, in the sense used in delivery research, is one in which teams can test and deploy their components independently, without fine-grained coordination with other teams (Forsgren, Humble and Kim).

**Purpose.** It is one of the strongest predictors of delivery performance, because it lets teams move without waiting for each other.

**What it includes.** Teams able to make large-scale changes to their components without permission from outside the team; able to complete work without communicating with people outside the team; able to deploy on demand, regardless of other components; and able to test without an integrated environment (<a href="ch16-testable-architecture.md#sec-contract-testing">Section 16.5</a> and <a href="ch21-designing-for-deployment.md#sec-trunk-based-cd">Section 21.4</a>). The property is about independence of change, not about any particular style: a well-modularized monolith can satisfy it, and a set of services that must be deployed together does not.

**Why it is needed.** Organizations sometimes adopt services expecting faster delivery, then find delivery slower because the services are coupled. Measuring independence of change, not number of services, keeps the focus on what matters.

<a id="sec_24_4_3"></a>

### 24.4.3 Finding Architectural Bottlenecks

**Definition.** An architectural bottleneck is a part of the architecture that limits delivery for several teams, such as a shared database, a component every feature must change or a release that must be coordinated.

**Purpose.** Finding bottlenecks directs architectural investment to the changes that most improve flow.

**What it includes.** Analysis of which components appear in most changes, and which changes span several teams; value-stream mapping of the path from idea to production, identifying waits and handoffs; lead time broken down by stage, such as review, testing and deployment; dependency analysis between teams’ backlogs; and developer surveys about what slows them down (<a href="ch23-evolving-architecture.md#sec-technical-debt">Section 23.2</a>). <a href="#tbl-24-4">Table 24.4</a> lists common bottlenecks and responses.

<a id="tbl-24-4"></a>



Table 24.4: Common architectural bottlenecks in delivery

| Bottleneck | Symptom | Typical architectural response |
|:---|:---|:---|
| Shared database | Schema changes need cross-team coordination | Database per component, published data (<a href="ch10-data-design.md#sec-data-design">Chapter 10</a> and <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a>) |
| Shared release | Teams wait for a joint deployment | Independent pipelines, contract tests (<a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a> and <a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>) |
| Hub component | Most features change one component | Split by domain or move logic to owners (<a href="ch06-modularity.md#sec-modularity">Chapter 6</a>) |
| Shared environment | Teams queue for integrated testing | Component tests with stubs, contracts (<a href="ch16-testable-architecture.md#sec-integration-component-tests">Section 16.4</a>) |
| Central team approval | Changes wait for review outside the team | Guardrails and fitness functions in the pipeline (<a href="ch23-evolving-architecture.md#sec-evolutionary-architecture">Section 23.1</a>) |



**Why it is needed.** Teams often attribute slow delivery to process or effort. The cause is frequently architectural, and only data about where work waits reveals it.

<a id="sec_24_4_4"></a>

### 24.4.4 Developer Experience as an Architectural Concern

**Definition.** Developer experience is the quality of the environment in which developers build, test and run software: the speed of feedback, the clarity of systems and the friction of tools.

**Purpose.** It treats the effectiveness of developers as an outcome that architecture and platforms can improve.

**What it includes.** Fast local builds and tests, aided by modular design (<a href="ch06-modularity.md#sec-modularity">Chapter 6</a>); fast, reliable pipelines (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); clear documentation and ownership (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a> and <a href="#sec-code-ownership">Section 24.3</a>); self-service environments and platforms; low cognitive load (<a href="#sec-team-topologies">Section 24.2</a>); and regular measurement through surveys and system metrics. Developer experience across an organization is covered in the *Solutions Architecture Handbook*, [Section 4.10](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch04-architecture-governance.md#sec_4_10).

**Why it is needed.** Slow feedback and high friction compound across every change and every developer. An architecture that is easy to work in delivers faster and retains the people who know it.

**Example.** Before the rebuild, the checkout deployed monthly, with a change failure rate near one in three. Change lead times, from commit to production, were three weeks. Value-stream mapping showed that changes spent most of their time waiting for a shared staging environment and a joint release. After the rebuild, with independent pipelines and contract tests, the Ordering team deploys about fifteen times a week with lead times under an hour and a change failure rate under one in twenty. The remaining bottleneck, a shared customer database, is the subject of the current architecture roadmap.

<a id="sec_24_4_5"></a>

### 24.4.5 Work Methods and Tracking Tools

**Definition.** Work methods are the rules by which a team plans, limits and reviews its work. Tracking tools hold the items, boards and reports that make the method visible.

**Purpose.** Choosing both deliberately lets the method serve the architecture and the flow of changes, instead of the tool dictating the method.

**What it includes.** The method’s cadence, limits on work in progress and review points; how items map to components and teams; the link between items, branches, pull requests and deployments; and the measures of <a href="#sec_24_4_1">Section 24.4.1</a> taken from the same data.

<a id="tbl-24-5"></a>



Table 24.5: Work management methods compared

| Method | Core idea | Fits when |
|:---|:---|:---|
| Scrum | Fixed sprints with planning, review and retrospective; a product owner orders the backlog | A product team can commit to goals for two to four weeks |
| Kanban | Visualized flow with explicit limits on work in progress; no fixed iterations | Work arrives continuously, such as platform, operations or maintenance work |
| Scrumban | Sprints for planning, Kanban limits for flow | Teams moving from Scrum to flow, or mixing planned and incoming work |
| Extreme Programming (XP) | Short iterations plus engineering practices: pair programming, test-driven development, continuous integration, small releases | A team wants its method to set how code is written, not only how work is planned |
| Shape Up | Six-week cycles of shaped work, a cool-down and a betting table | A small product organization that shapes problems before building |
| Scaled frameworks (LeSS, SAFe) | Coordination of many teams on one product | Many teams must plan together; they add roles and events |



<a id="tbl-24-6"></a>



Table 24.6: Market examples of work tracking tools (December 2026)

| Kind | Examples |
|:---|:---|
| Built into code hosting | <span data-product="azure-boards">Azure Boards</span> (Azure DevOps), <span data-product="github-issues">GitHub Issues</span> and Projects, <span data-product="gitlab">GitLab</span> issues and boards |
| Standalone, commercial | <span data-product="jira">Jira</span>, <span data-product="linear">Linear</span>, <span data-product="youtrack">YouTrack</span> |
| Open source | <span data-product="openproject">OpenProject</span>, <span data-product="plane">Plane</span>, <span data-product="redmine">Redmine</span>, <span data-product="taiga">Taiga</span> |



Examples, not recommendations; names and offers change, so check the provider’s current documentation.

The methods are not rival products but different answers to different work. Scrum suits work that can be planned in short iterations. Kanban suits work that arrives unpredictably and is measured as flow. Many teams combine them. Scaled frameworks help when many teams must align, and they add overhead that small organizations do not need. Architecture influences the choice: loosely coupled components let teams use their own cadence (<a href="#sec_24_4_2">Section 24.4.2</a>), while tightly coupled ones force shared plans.

Methods and engineering practices sit at different levels. Scrum, Kanban and Shape Up decide how work is planned, limited and reviewed; they say nothing about how a change is written. Pair programming, ensemble programming and test-driven development decide that, and they fit inside any of the methods (<a href="ch17-code-quality.md#sec_17_3_4">Section 17.3.4</a> compares pairing with review after the fact). Extreme Programming is the exception that joins both levels: it prescribes iterations and the practices together. A team can therefore run Kanban and pair on risky changes, or run Scrum without any pairing; comparing Scrum with pair programming compares a planning rhythm with a way of writing code.

Tools built into code hosting keep items next to the code, pull requests and pipelines, which makes the link from item to deployment automatic. Standalone tools offer richer planning, reporting and workflows across many repositories. Open-source tools can be run on the organization’s own infrastructure. The tool should support the chosen method and expose its data for measurement; a method bent to fit a tool’s defaults usually loses its point.

**Why it is needed.** Teams often inherit a method and a tool from another part of the organization. A platform team forced into sprints, or a product team without any planning rhythm, shows the mismatch in its delivery measures long before anyone names it.

**Example.** The retailer’s platform team ran two-week sprints, but more than half of its work came from requests during the sprint. Commitments were missed in eight of ten sprints. The team moved to Kanban with a limit of six items in progress and a weekly replenishment meeting, in the same tracking tool. Lead time for requests fell from 11 to 5 days over a quarter, and the product teams kept their sprints.

> [!WARNING]
>
> ### Common Pitfall
>
> Measuring to rank teams. Management publishes deployment counts per team and rewards the highest. Teams split deployments to raise their numbers, and nothing improves. Use delivery measures within teams to find bottlenecks and track improvement, not to compare unlike teams.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where to invest to improve delivery performance.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Decouple architectural bottlenecks | Work waits on shared components or releases | Largest gains; architectural effort |
> | Improve pipelines and platforms | Builds, tests or deployments are slow | Broad benefit; platform investment |
> | Change practices | Waits are in review, batching or approvals | Quick wins; needs habit change |

<a id="sec-facilitating-decisions"></a>

## 24.5 Facilitating Architecture Decisions in Teams

When many teams build a system, architecture decisions cannot all pass through one architect. Decentralized decision-making, supported by advice, principles and records, keeps decisions fast and well informed. The change is cultural as much as procedural: teams must accept responsibility for decisions, and architects must accept that their influence comes from advice, guardrails and trust rather than approval. <a href="#fig-24-5">Figure 24.5</a> shows a decentralized decision process.



<a id="fig-24-5"></a>

![A decentralized architecture decision process with advice and records](../../assets/diagrams/rendered/ch24-decisions.png)

*Figure 24.5: A decentralized architecture decision process with advice and records*



<a id="sec_24_5_1"></a>

### 24.5.1 Decentralized Decision-Making

**Definition.** Decentralized architecture decision-making lets the teams who build and run a system make architecture decisions that affect it, rather than reserving them for a central architect or board.

**Purpose.** It puts decisions with the people who have the most context and will live with the consequences, and removes a central bottleneck.

**What it includes.** Decision rights defined by scope, so that teams decide what affects only their components, and decisions with wider effects follow a broader process; an advice process, in which anyone may make a decision after seeking advice from those affected and those with expertise, without needing their approval; recorded decisions (<a href="ch22-architecture-as-code.md#sec-decision-records">Section 22.3</a>); and guardrails, such as principles and fitness functions, that bound team decisions (<a href="ch23-evolving-architecture.md#sec-evolutionary-architecture">Section 23.1</a>). Decision rights across an organization are covered in the *Solutions Architecture Handbook*, [Section 4.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch04-architecture-governance.md#sec_4_2).

**Why it is needed.** Centralized decision-making does not scale with the number of teams and separates decisions from the people who understand their consequences. Decentralized decisions with advice and records scale while keeping quality.

<a id="sec_24_5_2"></a>

### 24.5.2 The Advice Process and Architecture Forums

**Definition.** The advice process is a decision practice in which the decider must seek advice from everyone meaningfully affected and from people with relevant expertise, then decides and records the decision. An architecture forum is a regular, open meeting where decisions and advice are shared.

**Purpose.** It combines the speed of individual decisions with the knowledge of the wider organization.

**What it includes.** A decider, usually the team or person who will implement the decision; advice sought from affected teams and experts, often by sharing a draft decision record as a pull request (<a href="ch22-architecture-as-code.md#sec-decision-records">Section 22.3</a>); a regular architecture forum where proposals are presented and advice is given, without the forum deciding; architecture principles that guide decisions; and a technology radar or similar summary of recommended and discouraged technologies. The approach is described in depth by Harmel-Law (2024).

**Why it is needed.** Without a structured way to seek advice, decentralized decisions repeat mistakes and diverge. The advice process gives every decider access to the organization’s experience while leaving the decision with them.

<a id="sec_24_5_3"></a>

### 24.5.3 The Role of the Architect

**Definition.** In a decentralized model, the architect’s role shifts from making decisions to enabling good decisions: shaping guardrails, giving advice, connecting teams and keeping the whole coherent.

**Purpose.** It keeps architectural expertise influential where it matters, without becoming a bottleneck.

**What it includes.** Writing and maintaining principles, guardrails and fitness functions; coaching teams on analysis and trade-offs; facilitating decisions that span teams; maintaining the shared model of the system and its documentation (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>); spotting conflicts between team decisions and raising them early; staying close to the code, for example by pairing and reviewing (<a href="ch17-code-quality.md#sec-code-review">Section 17.3</a>); and making the few decisions that genuinely need a single decider (Richards and Ford).

**Why it is needed.** Architects who decide everything become bottlenecks and lose touch with the code; architects who decide nothing leave the system to drift. Enabling decisions keeps both coherence and flow.

<a id="sec_24_5_4"></a>

### 24.5.4 Facilitation Techniques

**Definition.** Facilitation techniques are structured ways of running workshops and discussions so that decisions draw on everyone’s knowledge and reach a clear outcome.

**Purpose.** They make architecture discussions productive, inclusive and time-bounded.

**What it includes.** Collaborative modeling sessions such as event storming for discovering domains and boundaries (<a href="ch08-strategic-ddd.md#sec-collaborative-modeling">Section 8.5</a>); quality attribute workshops that elicit scenarios (<a href="ch01-software-architecture-foundations.md#sec_1_3_2">Section 1.3.2</a>); structured trade-off analysis comparing options against agreed criteria (<a href="ch01-software-architecture-foundations.md#sec_1_4_2">Section 1.4.2</a>); time-boxed design reviews with a clear question; techniques that give quieter participants a voice, such as silent writing before discussion; and a clear decision rule stated before the discussion, such as advice process or consent.

**Why it is needed.** Unstructured meetings favour the loudest and most senior voices, and often end without a decision. Facilitation brings out the knowledge in the room and ends with an outcome that can be recorded.

**Example.** The checkout’s teams decide architecture within their bounded contexts using the advice process. When Ordering proposed adopting event sourcing for returns, it shared a draft record with the Payment, Fulfilment and platform teams and presented it at the fortnightly architecture forum, where the platform team pointed out an operational limit of the event store. Ordering adjusted its design and recorded the decision. The architect’s work that month was mostly facilitation: running an event-storming session for the new marketplace capability and updating the fitness functions for its boundaries.

<a id="sec_24_5_5"></a>

### 24.5.5 Growing Architecture Skills in the Team

**Definition.** Growing architecture skills means deliberately developing the ability of developers to make and evaluate architectural decisions, so that architecture becomes a shared competence of the team rather than the work of one role.

**Purpose.** Decentralized decision-making (<a href="#sec_24_5_1">Section 24.5.1</a>) is only as good as the decisions teams can make. Investing in skills raises the quality of everyday design, reduces the load on architects and creates the next generation of people who can hold the whole system in mind.

**What it includes.** Practice on safe problems: architecture katas, in which small groups design a system for a short brief and present their trade-offs for critique; design reviews of past decisions, asking what the team would choose now and why. Involvement in real decisions: developers write decision records, lead lightweight evaluations (<a href="ch01-software-architecture-foundations.md#sec_1_5_4">Section 1.5.4</a>) and present proposals in the architecture forum, with an experienced architect as advisor rather than author. Exposure to the wider system: rotations into other teams, participation in incident reviews and walks through the context map. Shared reading and discussion of the sources in this handbook’s references. And recognition: architectural contributions are visible in career frameworks and reviews, not treated as a distraction from feature work.

**Why it is needed.** In many organizations, architectural skill grows only by accident, through years of exposure to failures. Teams then depend on a few people for every significant decision, and those people become bottlenecks. Deliberate practice spreads the skill faster and more evenly.

**Example.** The checkout’s architecture forum runs a kata every two months, using a brief drawn from a real upcoming change. Developers write most decision records, and in the second year after the reorganization more than half of the records were authored by developers who had not written one before. Two of them later became architects of new contexts.

> [!WARNING]
>
> ### Common Pitfall
>
> The architecture review board as a gate. Every significant change waits for a monthly board meeting, which sees each proposal for twenty minutes and approves most of them. Teams either wait or stop calling their decisions architectural. Push decisions to teams with an advice process, and keep central review for the few decisions that need it.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how architecture decisions are made across teams.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Advice process with records and forum | Many teams with clear guardrails | Fast and well informed; needs a culture of seeking advice |
> | Central architect or board decides | Few teams or high-risk, cross-cutting decisions | Consistent; bottleneck and distance from code |
> | Each team decides alone | Truly independent components | Fastest; risk of divergence and repeated mistakes |

<a id="sec-socio-technical-worked-example"></a>

## 24.6 Worked Example — Reorganizing Around the Checkout’s Contexts

*In practice:* Before the rebuild, the checkout was built by three layer-based teams, with a central architecture board approving designs monthly. Most features required all three teams, the database team was a permanent bottleneck, and the board reviewed designs it had little time to understand. Lead time for a typical feature, from request to release, was six weeks. Developers described their work as waiting: for the database team to change a schema, for the board to meet, for the joint release. Several experienced developers had left, citing the pace of change, and the remaining team members knew only their own layer of the system.

**Design.** <a href="#tbl-24-7">Table 24.7</a> records the socio-technical design adopted with the rebuild.

<a id="tbl-24-7"></a>



Table 24.7: Socio-technical design for the checkout

| Concern | Decision |
|:---|:---|
| Team structure | Five stream-aligned teams by bounded context; inverse Conway maneuver |
| Supporting teams | Platform team; complicated-subsystem team for pricing; enabling team on demand |
| Interaction modes | Collaboration while boundaries were discovered, then X-as-a-service |
| Cognitive load | Ownership sized per team; quarterly survey; platform removes deployment load |
| Ownership | Code-owner files; ownership in the developer portal; checks for orphans |
| Repositories | One per bounded context, plus platform and shared architecture repositories |
| Delivery | Five delivery measures per team (<a href="#sec_24_4_1">Section 24.4.1</a>), reviewed monthly; bottlenecks on the roadmap |
| Decisions | Advice process with decision records and a fortnightly architecture forum |



**Partners, knowledge and skills.** Three practices supported the new structure. The integrations with logistics partners were placed at the shipment boundary, with conformance tests partners could run themselves, so that the partners’ release cycles stopped constraining the ordering team (<a href="#sec_24_1_5">Section 24.1.5</a>). A history analysis identified five components changed by only one person in the previous year, and each received a deliberate plan for spreading knowledge (<a href="#sec_24_3_5">Section 24.3.5</a>). The architecture forum added katas and mentored decision records, so that decision-making skill spread with decision-making authority (<a href="#sec_24_5_5">Section 24.5.5</a>).

**Verification.** The teams tracked the share of changes touching only one team, delivery measures and survey results for a year. The share of single-team changes rose from fifteen to ninety percent, and cognitive-load survey scores improved for four of the five teams; the fifth led to moving the notifications component to another team. The transition was not free: the first two months produced less than the old structure, while teams learned unfamiliar layers and the platform team built the self-service tooling the stream-aligned teams needed. The teams agreed afterwards that collaboration mode during that period, rather than immediate service interfaces, was what made the boundaries settle quickly.

**Teams and what they own.** The structure reached after eighteen months is the reference for the rest of the book. The storefront team, seven people, owns the web client’s checkout and account pages, the mobile app and both backends for frontend. The catalogue team, six people, owns the Catalogue service, search and the product pages. The ordering team, seven people, owns Ordering, Customer and the order events; Notification, which it also owned at first, moved to the fulfilment team after the first cognitive-load survey. The payment team, five people, formed when Payment was extracted (<a href="../appendices/appendix-a-worked-cases.md#sec_a_5">Appendix A.5</a>), owns the Payment service, reconciliation and the provider relationship. The fulfilment team, six people, owns Fulfilment, the partner integrations and the Customer Care context. The pricing team of four is the complicated-subsystem team for the pricing engine, and a platform team of six runs the deployment platform, observability and messaging.

**Alternatives considered.** Three other structures were discussed when the rebuild started. Keeping the layer-based teams and improving coordination would have avoided the transition cost, but it would have preserved the shared schema and the three-team changes that caused the six-week lead time. Feature teams that take any work from a shared backlog across the whole codebase were considered for their flexibility; they were rejected because nobody would have owned the order events or the saga in the long term, and because each team would have needed to know every context. A single large team of about thirty people was rejected because coordination within it would have recreated the meetings the rebuild was meant to remove.

**The transition plan.** The change was made in four steps over eighteen months. The first three followed the eight-month decomposition of <a href="ch11-decomposition.md#sec-decomposition-worked-example">Section 11.7</a>; the fourth came with the extraction of Payment eighteen months after the modular core was built (<a href="../appendices/appendix-a-worked-cases.md#sec_a_5">Appendix A.5</a>). The ordering and catalogue teams were formed first, from the back-end and database teams, together with the platform team. The storefront team followed when the new client was started, and the fulfilment team when the warehouse integration moved behind its anti-corruption layer. The payment team was formed last, when the regulatory audit made Payment’s separate deployment necessary. Each step changed both the code ownership file and the on-call rota on the same day, so that responsibility and authority moved together.

**Result.** Lead time for a typical feature fell from six weeks to under a week. The architecture board was replaced by the architecture forum, and the number of recorded decisions rose from a handful a year to more than a hundred, most of them made within teams with advice from others.

> [!NOTE]
>
> ### Review Checklist — Socio-Technical Architecture
>
> - Team boundaries are aligned with the intended component and domain boundaries.
> - Most teams are stream-aligned; platform, enabling and complicated-subsystem teams support them.
> - Interaction modes between teams are explicit and evolve as boundaries stabilize.
> - Each team’s ownership fits its cognitive capacity, and overload is measured and acted on.
> - Ownership of code, components, alerts and runbooks is explicit and checked for gaps.
> - The repository strategy is chosen deliberately and matches ownership.
> - Delivery performance is measured per team and used to find architectural bottlenecks.
> - Architecture decisions are decentralized with an advice process, records, guardrails and facilitation.
> - Interfaces with external organizations sit at stable business boundaries, with contracts and conformance tests.
> - Knowledge concentration is measured, and components known by one person have a plan to spread knowledge.
> - The team practises architectural decision-making through katas, mentored records and evaluations.

<a id="sec_24_7"></a>

## 24.7 Chapter Review

<a id="sec_24_7_1"></a>

### 24.7.1 Key Takeaways

- Conway’s law is a force to work with: systems mirror the communication structure of the organizations that build them, so team and component boundaries should be designed together.
- A team can own only as much as it can understand; architecture sets that cognitive load through the number of components, technologies and integrations a team owns.
- Ownership must be explicit; repository strategy, inner source and knowledge sharing decide how code is built, shared and kept understood.
- Delivery performance depends heavily on a loosely coupled architecture; measure it to find architectural bottlenecks.
- When many teams build a system, decentralize decisions through an advice process, principles and records, with the architect as facilitator rather than gatekeeper.

<a id="sec_24_7_2"></a>

### 24.7.2 Review Questions

1.  What is the inverse Conway maneuver, and what are its limits (<a href="#sec-conways-law">Section 24.1</a>)?
2.  Which options exist to relieve an overloaded team, and how does the platform reduce cognitive load (<a href="#sec-team-topologies">Section 24.2</a>)?
3.  When would you choose a monorepo over a repository per team or bounded context (<a href="#sec-code-ownership">Section 24.3</a>)?
4.  How does the advice process keep architecture decisions fast without losing quality, and what does the architect do in it (<a href="#sec-facilitating-decisions">Section 24.5</a>)?
5.  In <a href="#sec-socio-technical-worked-example">Section 24.6</a>, how did the share of changes touching only one team change after the reorganization, and why were layer-based teams not kept?

<a id="sec_24_8"></a>

## 24.8 Further Reading

<!-- library:further-reading ch24 -->

- Forsgren, N., Humble, J. and Kim, G. *Accelerate: The Science of Lean Software and DevOps*. IT Revolution, 2018. The research behind the delivery performance measures and the role of loosely coupled architecture.
- DORA. *DORA Research Program and Software Delivery Performance Metrics*. Consulted December 2026. The current five measures; the history page explains the rename of time to restore service (2023) and the addition of deployment rework rate (2024).
- Conway, M. “How Do Committees Invent?”. *Datamation*, 14(4), 1968. The original statement of Conway’s law.
- Winters, T., Manshreck, T. and Wright, H. *Software Engineering at Google*. O’Reilly Media, 2020. Ownership, code review and monorepo practices at scale.
- Richards, M. and Ford, N. *Fundamentals of Software Architecture*, 2nd ed. O’Reilly Media, 2025. The role and soft skills of the architect.
- Harmel-Law, A. *Facilitating Software Architecture*. O’Reilly, 2024. The advice process and decentralized architecture decisions.
- Skelton, M. and Pais, M. *Team Topologies: Organizing Business and Technology Teams for Fast Flow*, 2nd ed. IT Revolution, 2025. The revised edition of team types, interaction modes and cognitive load.
- Brooks, F. P., Jr. *The Mythical Man-Month: Essays on Software Engineering*. Addison-Wesley, 1975. Communication overhead, conceptual integrity and the limits of adding people to a late project.
- Kaiser, S. *Architecture for Flow: Adaptive Systems with Domain-Driven Design, Wardley Mapping, and Team Topologies*. Addison-Wesley, 2025. Combining Wardley mapping, domain-driven design and Team Topologies to align architecture with the flow of change.
- Forsgren, N. and Noda, A. *Frictionless: 7 Steps to Remove Barriers, Unlock Value, and Outpace Your Competition in the AI Era*. Shift Key Press, 2025. Finding and removing the friction that slows developers, including in AI-assisted work.
- Schwaber, K. and Sutherland, J. *The Scrum Guide*. 2020.
- Anderson, D. J. *Kanban: Successful Evolutionary Change for Your Technology Business*. Blue Hole Press, 2010.
- Singer, R. *Shape Up: Stop Running in Circles and Ship Work that Matters*. Basecamp, 2019.

<!-- /library -->

- *Solutions Architecture Handbook*, [Section 4.10](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch04-architecture-governance.md#sec_4_10): teams and architecture, team types and cognitive load at organization level.

---

← [23. Evolving Architecture and Technical Debt](ch23-evolving-architecture.md) · [Contents](../../README.md) · [25. AI in Software Architecture](ch25-ai-in-software-architecture.md) →
