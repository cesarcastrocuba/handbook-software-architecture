← [Document Control](document-control.md) · [Contents](../../README.md) · [The Software Architect Role](software-architect-role.md) →

<a id="sec_introduction"></a>

# Introduction

<a id="B_sec_purpose_manuscript_fron_1248837e54"></a>

## Purpose

This handbook is a practitioner reference for giving one software system a structure that its team can explain, test and change safely, and for keeping it that way. It explains what each design and architecture concept means, why it matters, which options and trade-offs exist, and how to recognize in code whether a structure is sound. It is written to be consulted during design work, code review and technical decision-making rather than read once from cover to cover.

The *Solutions Architecture Handbook* covers one solution across several systems and teams, and treats the internal structure of each system only at its interfaces. This handbook provides that missing depth: how a single system is structured, from architectural decisions down to modules, domain models, interfaces and code, and how that structure stays healthy as the system and its teams evolve.

<a id="B_sec_objectives_manuscript_f_303ac823e6"></a>

## Objectives

The handbook aims to help a software architect, tech lead or senior developer:

<div class="rc2-list-group">

1.  Identify the architecture characteristics that matter for a system and the tactics that achieve them.
2.  Choose and combine architectural styles with explicit trade-offs.
3.  Define module and service boundaries from the domain and enforce them in code.
4.  Design interfaces, data handling and distributed workflows that survive failure and change.
5.  Build testability, security, performance and operability into the design.
6.  Keep the architecture visible, documented and evolvable as the system and its teams change.

</div>

<a id="B_sec_scope_manuscript_front__4f6f16a613"></a>

## Scope

**In scope.** Design principles, quality attribute tactics and fitness functions in the codebase; architectural styles, domain-centric architectures, modularity and patterns; strategic and tactical domain-driven design; data design inside one system; decomposition, API design, client and front-end architecture, messaging and distributed workflows; testable architecture, code quality, secure design, performance, observability and deployability by design; architecture as code, technical debt, evolution and socio-technical structure; and model-backed components and AI-assisted development, including spec-driven development, inside one system.

**Out of scope.** Architecture governance, review boards and enterprise frameworks; requirements elicitation and solution-level artifacts such as high-level designs and interface control documents; cloud landing zones, networking, platform engineering and site reliability operations; AI and machine learning architecture across systems, such as knowledge platforms, model selection and AI governance; and product-specific configuration or language tutorials. These topics are covered by the *Solutions Architecture Handbook* and are cross-referenced where a chapter here depends on them.

<a id="B_sec_software_solutions_and__20b3ae8ef1"></a>

## Software, Solutions and Enterprise Architecture

Three architecture disciplines overlap but differ in scope, time horizon and audience. This handbook covers software architecture and the interfaces with the other two.

<a id="tbl-0-3"></a>



Table 0.3: Architecture discipline comparison

|  | Enterprise architecture | Solutions architecture | Software architecture |
|:---|:---|:---|:---|
| Scope | The whole organization | One solution or program, often spanning several systems and teams | The internal structure of one system |
| Time horizon | Years | Months to a few years | Releases and iterations |
| Typical concerns | Capability maps, portfolio, target state, investment governance | Cross-system integration, quality attributes, delivery feasibility | Module structure, domain models, interfaces, patterns, code quality, testability, evolution |
| Typical artifacts | Capability models, roadmaps, standards | Requirements, high-level designs, interface contracts, review records | Component designs, module contracts, decision records, fitness functions, code |
| Coverage here | Context: cross-references to the *Enterprise Architecture Handbook* | Interfaces: cross-references to the *Solutions Architecture Handbook* | Full coverage |



The boundary is not sharp. A decision about event schemas, for example, matters both inside a system and between systems. Where a topic exists in both books, this handbook treats it at design and code level and names the matching section of the *Solutions Architecture Handbook*, so that readers can move between the two levels without reading the same material twice.

This handbook is one of three companion handbooks that share the reference checkout scenario. The *Enterprise Architecture Handbook* gives the organization-wide context in which a system lives: strategy, capabilities, portfolio, standards and governance. Where an enterprise decision constrains a design choice in this handbook, such as an approved technology, an identity service or an accessibility standard, the chapter explains the choice at code level first and then names the section of the *Enterprise Architecture Handbook* that treats the enterprise decision; its [Section 1.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch01-enterprise-architecture-foundations.md#sec-ea-sa-swa) compares the three disciplines.

<a id="B_sec_audience_and_prerequisi_3d2fd5ef43"></a>

## Audience and Prerequisites

The primary readers are software architects and tech leads responsible for the structure of one system, and senior developers moving into design responsibility. Solutions architects use the handbook when they need to review or reason about the internals of a system, and engineering managers use its checklists to ask informed questions about design health.

<a id="tbl-0-4"></a>



Table 0.4: The handbook as a reference for each role and reader

| Profile | What they use the handbook for | Start with |
|:---|:---|:---|
| Software architect | The structure of one system, its decisions and how they are kept intact | The Software Architect Role; Chapters <a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">1</a>–<a href="../chapters/ch07-design-patterns.md#sec-design-patterns">7</a>, then the relevant later parts |
| Tech lead | Turning design into everyday practice in the team | Chapters <a href="../chapters/ch05-domain-centric-architectures.md#sec-domain-centric-architectures">5</a>, <a href="../chapters/ch06-modularity.md#sec-modularity">6</a>, <a href="../chapters/ch16-testable-architecture.md#sec-testable-architecture">16</a>, <a href="../chapters/ch17-code-quality.md#sec-code-quality">17</a>, <a href="../chapters/ch20-observability-operability.md#sec-observability-operability">20</a> and <a href="../chapters/ch21-designing-for-deployment.md#sec-designing-for-deployment">21</a> |
| Senior developer moving into design | Principles, tactics and patterns in order | Chapters <a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">1</a>–<a href="../chapters/ch03-quality-attribute-tactics.md#sec-quality-attribute-tactics">3</a>, then <a href="../chapters/ch05-domain-centric-architectures.md#sec-domain-centric-architectures">5</a>–<a href="../chapters/ch07-design-patterns.md#sec-design-patterns">7</a> |
| Developer | The boundaries, contracts and tests that touch their code | Chapters <a href="../chapters/ch02-design-principles.md#sec-design-principles">2</a>, <a href="../chapters/ch06-modularity.md#sec-modularity">6</a>, <a href="../chapters/ch12-api-design.md#sec-api-design">12</a> and <a href="../chapters/ch16-testable-architecture.md#sec-testable-architecture">16</a> |
| Domain-focused engineer | Modeling the business domain in code | Chapters <a href="../chapters/ch08-strategic-ddd.md#sec-strategic-ddd">8</a>–<a href="../chapters/ch10-data-design.md#sec-data-design">10</a> |
| Front-end architect or engineer | Client architecture and its interfaces | Chapters <a href="../chapters/ch12-api-design.md#sec-api-design">12</a> and <a href="../chapters/ch13-front-end-architecture.md#sec-front-end-architecture">13</a> |
| Engineer working on distributed components | Messaging, workflows and resilience | Chapters <a href="../chapters/ch11-decomposition.md#sec-decomposition">11</a>, <a href="../chapters/ch14-messaging-events.md#sec-messaging-events">14</a> and <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-distributed-workflows">15</a> |
| Security champion | Secure design at component and code level | <a href="../chapters/ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a> |
| Solutions architect | The internals of a system under review | Chapters <a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">1</a>, <a href="../chapters/ch04-architectural-styles.md#sec-architectural-styles">4</a>, <a href="../chapters/ch11-decomposition.md#sec-decomposition">11</a> and <a href="../chapters/ch23-evolving-architecture.md#sec-evolving-architecture">23</a>; <a href="../appendices/appendix-e-design-review-checklist.md#sec_app_e">Appendix E</a> |
| Engineering manager | Judging design health and delivery impact | Chapters <a href="../chapters/ch23-evolving-architecture.md#sec-evolving-architecture">23</a> and <a href="../chapters/ch24-socio-technical-architecture.md#sec-socio-technical">24</a>; <a href="../appendices/appendix-e-design-review-checklist.md#sec_app_e">Appendix E</a> |



Readers are assumed to program in at least one mainstream language and to have delivered software in a team. No specific language, framework or cloud provider is assumed; where code is needed to make a point, it is described in prose or short neutral sketches. Specialized concepts are explained where they first appear and listed in the glossary (<a href="../appendices/appendix-i-glossary.md#sec_app_i">Appendix I</a>).

<a id="B_sec_structure_of_the_handbo_09372fb5d4"></a>

## Structure of the Handbook

The chapters are grouped in six parts, each answering one question.

<a id="tbl-0-5"></a>



Table 0.5: Parts of the handbook

| Part | Chapters | Question |
|:---|:---|:---|
| I — Foundations | <a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">1</a>–<a href="../chapters/ch03-quality-attribute-tactics.md#sec-quality-attribute-tactics">3</a> | What makes a structure good, and how is quality achieved? |
| II — Structuring a system | <a href="../chapters/ch04-architectural-styles.md#sec-architectural-styles">4</a>–<a href="../chapters/ch07-design-patterns.md#sec-design-patterns">7</a> | Which shapes can a system take, and how are boundaries kept? |
| III — Domain and data | <a href="../chapters/ch08-strategic-ddd.md#sec-strategic-ddd">8</a>–<a href="../chapters/ch10-data-design.md#sec-data-design">10</a> | How does the domain drive the model and its data? |
| IV — Distributed and client design | <a href="../chapters/ch11-decomposition.md#sec-decomposition">11</a>–<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-distributed-workflows">15</a> | How do parts communicate across processes and with their clients? |
| V — Building quality in | <a href="../chapters/ch16-testable-architecture.md#sec-testable-architecture">16</a>–<a href="../chapters/ch21-designing-for-deployment.md#sec-designing-for-deployment">21</a> | How are testability, security, performance, observability and deployability designed in? |
| VI — Evolution and practice | <a href="../chapters/ch22-architecture-as-code.md#sec-architecture-as-code">22</a>–<a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">25</a> | How does the architecture stay visible and changeable over time? |



- **The Software Architect Role** describes how the role works in a team and how it relates to tech leads, developers and solutions architects.
- **Part I (Chapters <a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">1</a>–<a href="../chapters/ch03-quality-attribute-tactics.md#sec-quality-attribute-tactics">3</a>)** covers architecture foundations, design principles and quality attribute tactics, including fitness functions in the codebase.
- **Part II (Chapters <a href="../chapters/ch04-architectural-styles.md#sec-architectural-styles">4</a>–<a href="../chapters/ch07-design-patterns.md#sec-design-patterns">7</a>)** covers architectural styles, domain-centric architectures such as hexagonal and clean architecture, modularity and design patterns in architectural context.
- **Part III (Chapters <a href="../chapters/ch08-strategic-ddd.md#sec-strategic-ddd">8</a>–<a href="../chapters/ch10-data-design.md#sec-data-design">10</a>)** covers strategic domain-driven design, tactical domain modeling and data design inside the system.
- **Part IV (Chapters <a href="../chapters/ch11-decomposition.md#sec-decomposition">11</a>–<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-distributed-workflows">15</a>)** covers decomposition and service granularity, API design, client and front-end architecture, messaging and event-driven design, and distributed workflows and resilience.
- **Part V (Chapters <a href="../chapters/ch16-testable-architecture.md#sec-testable-architecture">16</a>–<a href="../chapters/ch21-designing-for-deployment.md#sec-designing-for-deployment">21</a>)** covers testable architecture and the complete test portfolio, including architecture tests, code quality and code and design metrics, secure software design, performance and concurrency, observability and operability, and designing for deployment.
- **Part VI (Chapters <a href="../chapters/ch22-architecture-as-code.md#sec-architecture-as-code">22</a>–<a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">25</a>)** covers architecture as code and living documentation, evolving architecture and technical debt, socio-technical architecture, and AI in software architecture: model-backed components, AI-assisted development and spec-driven development.
- **Conclusions** draw the cross-cutting principles together. **Appendices** provide worked cases on the reference scenario, catalogs of patterns, smells and tactics, a design review checklist, templates for the main artifacts, a map of the standards and guidelines the handbook applies, a catalog of software architecture artifacts, the glossary and, last, the answers to the review questions. **References** list the sources cited and recommended for further reading.

Every chapter follows the same anatomy: when to use it, a key takeaway, sections made of units that answer what a concept is, what it is for, what it includes and why it is needed, an example from the reference scenario for each section, a common pitfall, a decision and trade-off table, a worked example, a review checklist, a chapter review and further reading. The chapter review lists the key takeaways to keep after reading and three to five review questions; each question names the section that answers it, so a reader can check their understanding or a study group can use them for discussion. Each concept is explained in one primary location and referenced elsewhere.

<a id="B_sec_how_to_use_this_handboo_f1e279ff61"></a>

## How to Use This Handbook

Rows are ordered by the handbook’s reading sequence.

<a id="tbl-0-6"></a>



Table 0.6: Reading routes by need

| If you need to… | Start with |
|:---|:---|
| Decide which decisions deserve architectural attention | <a href="../chapters/ch01-software-architecture-foundations.md#sec-architectural-significance">1.2</a> |
| Turn quality goals into design tactics and checks | <a href="../chapters/ch01-software-architecture-foundations.md#sec-architecture-characteristics">1.3</a>; <a href="../chapters/ch03-quality-attribute-tactics.md#sec-scenarios-to-tactics">3.1</a>; <a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">3.7</a> |
| Untangle a hard-to-change part of the code | <a href="../chapters/ch02-design-principles.md#sec-design-principles">Chapter 2</a>; <a href="../chapters/ch17-code-quality.md#sec-refactoring">17.2</a> |
| Choose an architectural style or combine several | <a href="../chapters/ch04-architectural-styles.md#sec-architectural-styles">Chapter 4</a> |
| Keep business logic independent of frameworks and infrastructure | <a href="../chapters/ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a> |
| Draw and enforce module boundaries | <a href="../chapters/ch06-modularity.md#sec-modularity">Chapter 6</a> |
| Find the boundaries of the domain | <a href="../chapters/ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a> |
| Model aggregates and domain events | <a href="../chapters/ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a> |
| Choose storage, transactions, caching or read models | <a href="../chapters/ch10-data-design.md#sec-data-design">Chapter 10</a> |
| Decide whether and how to split a system into services | <a href="../chapters/ch11-decomposition.md#sec-decomposition">Chapter 11</a> |
| Design an API that can evolve | <a href="../chapters/ch12-api-design.md#sec-api-design">Chapter 12</a> |
| Structure a web or mobile client | <a href="../chapters/ch13-front-end-architecture.md#sec-front-end-architecture">Chapter 13</a> |
| Design events and consumers that tolerate duplicates and reordering | <a href="../chapters/ch14-messaging-events.md#sec-messaging-events">Chapter 14</a> |
| Keep a multi-step workflow correct and a component resilient | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a> |
| Make the design testable and the tests trustworthy | <a href="../chapters/ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a> |
| Build security into components and code | <a href="../chapters/ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a> |
| Diagnose latency, contention or missing observability | Chapters <a href="../chapters/ch19-performance-concurrency.md#sec-performance-concurrency">19</a> and <a href="../chapters/ch20-observability-operability.md#sec-observability-operability">20</a> |
| Deploy safely and often | <a href="../chapters/ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a> |
| Keep diagrams and decisions in step with the code | <a href="../chapters/ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a> |
| Measure code quality and design health | <a href="../chapters/ch17-code-quality.md#sec-code-design-metrics">Section 17.5</a> |
| Prioritize technical debt or change legacy code | <a href="../chapters/ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a> |
| Align teams with the architecture | <a href="../chapters/ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a> |
| Design a model-backed feature or work with coding agents | <a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">Chapter 25</a> |
| Review a design before building or changing it | <a href="../appendices/appendix-e-design-review-checklist.md#sec_app_e">Appendix E</a> |
| Choose or check the standards and guidelines a team follows | <a href="../appendices/appendix-g-standards-guidelines.md#sec_app_g">Appendix G</a> |
| Decide which architecture artifacts a system needs | <a href="../appendices/appendix-h-artifact-catalog.md#sec_app_h">Appendix H</a> |



<a id="B_sec_conventions_manuscript__75c5338a5e"></a>

## Conventions

**Normative language.** *Must* marks a condition without which the stated claim does not hold. *Should* marks a recommended default that may be overridden with a recorded reason. *May* marks an option.

**Numbers and products.** All numeric targets are illustrative and must be calibrated to each system’s demand, constraints and measurements. Languages, frameworks, tools and vendor products are named only as labelled examples.

**Cross-references.** References such as “<a href="../chapters/ch06-modularity.md#sec-enforcing-boundaries">Section 6.3</a>”, “<a href="../chapters/ch06-modularity.md#fig-6-1">Figure 6.1</a>” or “<a href="../chapters/ch06-modularity.md#tbl-6-1">Table 6.1</a>” point within this handbook and, in the digital editions, are links to that place. References to the companion books name them explicitly, as in “the *Solutions Architecture Handbook*, [Section 10.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch10-integration-architecture.md#sec_10_3)”; in the digital editions they link to the published companion books.

**Sources.** Each chapter’s further reading lists the sources it draws on. The references mark as *recommended reading* the books suggested for further depth that this edition was not written from.

<a id="B_sec_reference_scenario_manu_7393a6c2e6"></a>

## Reference Scenario

Both handbooks use the same online checkout so that examples describe the same system at different levels. Its assumptions are fixed:

- An Order service accepts orders; an Inventory service reserves stock; a Payments service calls an external payment provider; a Notification service informs customers.
- Peak load is 500 order submissions per second. Order acknowledgment must complete within 2 seconds at the 99th percentile, and an acknowledged order must be durable.
- No customer may be charged twice for one payment attempt, identified by a stable `payment_attempt_id`.

This handbook zooms into the **Order service** and the **web storefront client** that calls it. Inside the Order service, the bounded contexts of <a href="../chapters/ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a> (Catalogue, Pricing, Ordering, Payment and Fulfilment) become modules and, where justified, separate components: Payment, for example, starts as a module of the core and is extracted into the companion book’s Payments service in <a href="../appendices/appendix-a-worked-cases.md#sec_a_5">Appendix A.5</a>; later chapters add supporting components such as Loyalty and a backend for the web storefront. Numbers in examples, such as latencies, test counts and deployment frequencies, illustrate the reasoning and are not benchmarks. <a href="../appendices/appendix-a-worked-cases.md#sec_app_a">Appendix A</a> assembles the worked examples of the chapters into one reference design.

---

← [Document Control](document-control.md) · [Contents](../../README.md) · [The Software Architect Role](software-architect-role.md) →
