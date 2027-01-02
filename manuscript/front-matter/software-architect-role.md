← [Introduction](introduction.md) · [Contents](../../README.md) · [1. Software Architecture Foundations](../chapters/ch01-software-architecture-foundations.md) →

<a id="sec_the_software_architect_role"></a>

# The Software Architect Role

The software architect is accountable for the structural integrity of one system: that its parts have clear responsibilities, that its boundaries hold, that its quality attributes are designed in rather than hoped for, and that the team can keep changing it safely. The role sits closer to the code than any other architecture role. It works through the team’s everyday practices of design, review, testing and delivery, and its results are visible in how easily the system absorbs change. The rest of this handbook describes the knowledge the role applies; this section describes how the role works.

<a id="B_sec_responsibilities_manusc_ed3436d1a0"></a>

## Responsibilities

<div class="rc2-list-group">

1.  **Characteristics and trade-offs.** Identify the architecture characteristics that matter for the system, make them measurable, and decide trade-offs between them explicitly (<a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a> and <a href="../chapters/ch03-quality-attribute-tactics.md#sec-quality-attribute-tactics">Chapter 3</a>).
2.  **Structure and boundaries.** Choose the system’s style, define its modules or services from the domain, and keep the dependencies between them deliberate and enforced (Chapters <a href="../chapters/ch04-architectural-styles.md#sec-architectural-styles">4</a>–<a href="../chapters/ch06-modularity.md#sec-modularity">6</a> and <a href="../chapters/ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a>).
3.  **Interfaces and contracts.** Make sure that APIs, events and module interfaces are designed for their consumers and can evolve compatibly (Chapters <a href="../chapters/ch12-api-design.md#sec-api-design">12</a> and <a href="../chapters/ch14-messaging-events.md#sec-messaging-events">14</a>).
4.  **Quality by design.** Ensure that testability, security, performance, observability and deployability are designed into components rather than added after problems appear (Part V).
5.  **Decisions and documentation.** Make significant decisions visible, recorded and reviewable, and keep the architecture description close to the code (<a href="../chapters/ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>).
6.  **Evolution.** Protect architectural characteristics with fitness functions, keep technical debt visible and prioritized, and lead structural change in small steps (<a href="../chapters/ch23-evolving-architecture.md#sec-evolving-architecture">Chapter 23</a>).
7.  **People.** Grow design skills in the team, facilitate decisions and align the architecture with the team structure (<a href="../chapters/ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a>), including how the team uses AI assistants and agents without eroding the design (<a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">Chapter 25</a>).

</div>

<a id="B_sec_architect_tech_lead_and_8d371a525b"></a>

## Architect, Tech Lead and Developer

Software architecture is an activity before it is a job title. In many teams the software architect and the tech lead are the same person; in others, one architect works with several teams, each with its own tech lead. What matters is that the activities are performed and that everyone knows who performs them. The following table shows a typical allocation (R responsible, A accountable, C consulted, I informed).

<a id="tbl-0-7"></a>



Table 0.7: Typical allocation of software architecture activities

| Activity | Software architect | Tech lead | Developers | Solutions architect | Product owner |
|:---|:---|:---|:---|:---|:---|
| Architecture characteristics of the system | A/R | C | C | C | C |
| Style, module and service boundaries | A/R | C | C | C | I |
| Component and code-level design | C | A | R | I | I |
| Interfaces between the system and others | R | C | C | A | I |
| Fitness functions and architecture rules | A | R | R | I | I |
| Technical debt register and priorities | R | R | C | I | A |
| Decision records for the system | A | R | R | C | I |
| Delivery practices and pipeline | C | A/R | R | I | I |



The tech lead owns how the team delivers: its practices, its pipeline and the day-to-day technical decisions within the agreed structure. The software architect owns the structure itself and the reasons for it, across the whole system and over its lifetime. Developers make most design decisions, every day, within that structure; the architect’s job is to make those decisions easy to get right. When one person holds both roles, the distinction still helps: it separates the long view of the structure from the short view of the current iteration.

<a id="B_sec_architecture_in_the_tea_4b993c99e6"></a>

## Architecture in the Team’s Daily Work

The software architect works mostly inside the team’s normal flow rather than in separate architecture activities. Architecture happens in the following places:

- **Refinement and planning.** Spotting stories that touch boundaries, contracts or quality attributes, and scheduling the design conversation before the code (<a href="../chapters/ch01-software-architecture-foundations.md#sec-just-enough-design">Section 1.5</a>).
- **Design discussions.** Short, focused sessions on significant changes, using the decision tables and quality scenarios of the relevant chapters, ending in a decision record when the change is significant (<a href="../chapters/ch22-architecture-as-code.md#sec-decision-records">Section 22.3</a>).
- **Code review.** Reviewing changes for design and boundaries first, and turning recurring findings into automated rules (<a href="../chapters/ch17-code-quality.md#sec-code-review">Section 17.3</a> and <a href="../chapters/ch17-code-quality.md#sec-static-analysis">Section 17.4</a>).
- **Pairing.** Working on the hardest or most structural changes alongside developers, which keeps the architect’s knowledge of the code current and spreads design skills (<a href="../chapters/ch17-code-quality.md#sec_17_3_4">Section 17.3.4</a>).
- **The pipeline.** Maintaining fitness functions and architecture rules so that the structure is checked on every change (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">Section 3.7</a> and <a href="../chapters/ch23-evolving-architecture.md#sec-evolutionary-architecture">Section 23.1</a>).
- **Incidents and retrospectives.** Using failures to find where the design let a problem spread, and feeding improvements back into the structure (<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a> and <a href="../chapters/ch19-performance-concurrency.md#sec-performance-concurrency">Chapter 19</a>).

An architect who writes some production code, even a small amount, keeps the judgment that only contact with the code provides. An architect who writes none loses it within months.

<a id="B_sec_working_with_solutions__83e99f0c58"></a>

## Working with Solutions Architects

The solutions architect is accountable for how a system fits into the wider solution: its responsibilities among other systems, the contracts between them and the cross-system quality attributes. The software architect is accountable for how the system meets those obligations internally. The interface between the two roles is where most misunderstandings occur.

- **Inputs from the solution level.** Quality attribute scenarios and service-level objectives that apply to the system, cross-system contracts and their evolution rules, security and privacy obligations, platform constraints and decisions that the system must respect. The *Solutions Architecture Handbook* describes how these are produced.
- **Outputs to the solution level.** Evidence that the system meets its obligations, such as fitness-function results, contract test results and performance test results; the system’s own decision records where they affect other systems; risks and constraints discovered inside the system that change solution-level assumptions; and estimates of the cost of proposed changes.
- **Shared decisions.** Decisions that sit on the boundary, such as event schemas, API styles, consistency between systems and the split of responsibilities with neighbouring systems, are made together and recorded where both roles can find them (<a href="../chapters/ch22-architecture-as-code.md#sec_22_3_4">Section 22.3.4</a>).

When the two roles are held by the same person, these remain distinct perspectives, and switching between them deliberately avoids optimizing one system at the expense of the solution, or the reverse.

<a id="B_sec_mentoring_and_design_fa_ed79d7a538"></a>

## Mentoring and Design Facilitation

The software architect’s most durable contribution is a team that designs well without the architect in the room. That contribution comes from teaching and facilitation more than from decisions.

- **Mentoring.** Explaining the reasons behind decisions, not only the decisions; reviewing designs with developers rather than for them; pairing on unfamiliar techniques; and gradually handing over areas of the design as developers gain confidence.
- **Making knowledge explicit.** Turning tacit knowledge into principles, decision records, architecture rules and short guides that new team members can read (<a href="../chapters/ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>).
- **Facilitating decisions.** Running collaborative modeling, trade-off discussions and advice processes in which the people closest to the problem decide (<a href="../chapters/ch08-strategic-ddd.md#sec-collaborative-modeling">Section 8.5</a> and <a href="../chapters/ch24-socio-technical-architecture.md#sec-facilitating-decisions">Section 24.5</a>).
- **Creating safety.** Treating disagreement as information, inviting quieter team members to contribute, and admitting when a decision of the architect’s turned out to be wrong.

A useful test of the role is to ask how many of the team’s significant design decisions in the last quarter were made, well, without the architect’s direct involvement. A rising number is a sign of success, not of irrelevance.

<a id="B_sec_competencies_and_anti_p_3428f669fd"></a>

## Competencies and Anti-Patterns

The role needs depth in software design and at least one technology stack, breadth across the topics of this handbook, the ability to reason about trade-offs under uncertainty, clear writing and facilitation, and enough business understanding to connect structural decisions with outcomes.

Common anti-patterns:

- **Ivory-tower architect** — designs without writing or reviewing code; decisions are ignored or quietly reversed by the team.
- **Architecture astronaut** — adds abstraction, layers and generality beyond what the requirements justify (<a href="../chapters/ch23-evolving-architecture.md#sec-evolutionary-architecture">Section 23.1</a>).
- **Framework-first design** — lets a framework or product dictate the structure before the domain and characteristics are understood (<a href="../chapters/ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>).
- **Decision bottleneck** — every design choice waits for the architect, which slows the team and teaches it not to decide (<a href="../chapters/ch24-socio-technical-architecture.md#sec-facilitating-decisions">Section 24.5</a>).
- **Diagram-only architecture** — maintains diagrams that no longer match the code, with no rules or tests to keep them aligned (<a href="../chapters/ch22-architecture-as-code.md#sec-diagrams-c4">Section 22.2</a>).
- **Hero refactorer** — fixes structural problems alone and in large batches, rather than in small steps with the team, so knowledge does not spread (<a href="../chapters/ch23-evolving-architecture.md#sec-refactoring-at-scale">Section 23.4</a>).
- **Silent trade-offs** — accepts shortcuts without recording them, so technical debt is invisible until it is expensive (<a href="../chapters/ch23-evolving-architecture.md#sec-technical-debt">Section 23.2</a>).

---

← [Introduction](introduction.md) · [Contents](../../README.md) · [1. Software Architecture Foundations](../chapters/ch01-software-architecture-foundations.md) →
