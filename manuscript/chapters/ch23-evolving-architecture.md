← [22. Architecture as Code and Living Documentation](ch22-architecture-as-code.md) · [Contents](../../README.md) · [24. Socio-Technical Architecture](ch24-socio-technical-architecture.md) →

<a id="sec-evolving-architecture"></a>

# 23. Evolving Architecture and Technical Debt

No architecture survives contact with years of changing requirements unchanged. Markets shift, teams grow, technologies age and early assumptions turn out wrong. The question is not whether the architecture will change but whether it can change deliberately, in small safe steps, or only through crises and rewrites. This chapter covers evolutionary architecture, technical debt and how to identify, classify and prioritize it, working with legacy code, refactoring at scale, and large-scale change and deprecation. <a href="ch17-code-quality.md#sec-code-quality">Chapter 17</a> covered everyday refactoring and <a href="ch11-decomposition.md#sec-migration-patterns">Section 11.5</a> covered incremental migration from a monolith to services; the *Solutions Architecture Handbook* covers modernization, architecture economics and roadmaps across systems in its [Chapter 18](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch18-architecture-evolution-and-economics.md). This chapter covers how a team keeps the internal architecture of one system fit for purpose over its whole life.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - Changes take longer every quarter, and the team suspects the architecture is the cause.
> - Technical debt is discussed often but never prioritized against features.
> - A large part of the system is legacy code that nobody dares to change.
> - A library, framework, API or pattern must be replaced across a large codebase or many teams.

> [!TIP]
>
> ### Key Takeaway
>
> Design for change by protecting the architectural characteristics that matter with fitness functions and by keeping decisions reversible where possible. Make technical debt visible, classify it by cause and cost, and pay down the debt in the code that changes most. Get legacy code under test before changing it, run large refactorings as incremental, measured programmes with a defined end, and finish every migration by removing what it replaces.

<a id="sec-evolutionary-architecture"></a>

## 23.1 Evolutionary Architecture

An evolutionary architecture supports guided, incremental change across multiple dimensions. It does not predict the future; it makes change cheap and protects what must not degrade. The architect’s role shifts from producing a design up front to setting the guardrails within which many teams can change the system safely, and to adjusting those guardrails as the business and the system evolve. <a href="#fig-23-1">Figure 23.1</a> shows the elements that guide evolution.



<a id="fig-23-1"></a>

![Guided evolution: fitness functions, incremental change and reversible decisions](../../assets/diagrams/rendered/ch23-evolution.png)

*Figure 23.1: Guided evolution: fitness functions, incremental change and reversible decisions*



<a id="sec_23_1_1"></a>

### 23.1.1 Designing for Change

**Definition.** Designing for change is the practice of structuring a system so that the changes most likely to happen are cheap to make, without speculating about specific future features.

**Purpose.** It keeps the cost of change low over the system’s life, which is where most of its total cost lies.

**What it includes.** Modularity and information hiding around the decisions most likely to change (<a href="ch02-design-principles.md#sec-information-hiding">Section 2.3</a> and <a href="ch06-modularity.md#sec-modularity">Chapter 6</a>); dependency inversion so that volatile details depend on stable policies (<a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>); contracts that can evolve compatibly (<a href="ch12-api-design.md#sec-api-evolution">Section 12.4</a> and <a href="ch14-messaging-events.md#sec-event-schemas">Section 14.5</a>); avoidance of speculative generality, which adds flexibility nobody uses; and a preference for simple designs that can be refactored over complex designs that try to anticipate every need. Richards and Ford describe architecture as the parts of a system that are hard to change, which makes reducing the number of such parts a central goal.

**Why it is needed.** Systems designed for a fixed set of requirements become expensive as soon as those requirements change, which they always do. Systems designed for change absorb new requirements in the places built to absorb them.

<a id="sec_23_1_2"></a>

### 23.1.2 Fitness Functions as Guardrails

**Definition.** An architectural fitness function is an objective, automated or manual check of how well a system meets an architectural characteristic, such as a dependency rule, a latency budget or a coupling metric (<a href="ch03-quality-attribute-tactics.md#sec-fitness-functions">Section 3.7</a>).

**Purpose.** Fitness functions protect the characteristics that matter while the system changes, so that evolution does not degrade them unnoticed.

**What it includes.** Atomic fitness functions that check one characteristic, such as cycles between modules (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); holistic ones that check several together, such as latency under load (<a href="ch16-testable-architecture.md#sec-performance-testing">Section 16.7</a>); triggered checks in the pipeline and continuous checks in production; thresholds derived from quality scenarios (<a href="ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a>); and review of fitness functions when priorities change, since the characteristics that matter evolve too. Building evolutionary architectures around fitness functions is described by Ford, Parsons, Kua and Sadalage in the second edition of their book (2022).

<a href="#tbl-23-1">Table 23.1</a> gives examples of fitness functions for common characteristics.

<a id="tbl-23-1"></a>



Table 23.1: Examples of architectural fitness functions

| Characteristic | Fitness function | Where it runs |
|:---|:---|:---|
| Modularity | No dependency from the domain to adapters; no cycles between modules | Pipeline, on every change |
| Performance | p99 of order placement within budget under the peak workload mix | Nightly load test |
| Coupling at runtime | At most two synchronous calls on the order placement path | Trace analysis in production |
| Evolvability of contracts | New event schemas compatible with registered versions | Producer build |
| Security | No dependency with a known critical vulnerability | Pipeline and daily scan |



**Why it is needed.** Without guardrails, every change is judged only on whether it delivers its feature. Architectural qualities erode a little with each change until they are lost. Fitness functions make that erosion visible at the change that causes it.

<a id="sec_23_1_3"></a>

### 23.1.3 Reversibility and the Last Responsible Moment

**Definition.** Reversibility is the ease with which a decision can be undone. The last responsible moment is the latest point at which a decision can be made before the cost of not deciding exceeds the benefit of waiting.

**Purpose.** Keeping decisions reversible, or deferring irreversible ones until more is known, reduces the cost of being wrong.

**What it includes.** Classification of decisions by reversibility, with lightweight processes for reversible ones and careful analysis for irreversible ones (<a href="ch01-software-architecture-foundations.md#sec-software-architecture-foundations">Chapter 1</a>); abstractions that isolate decisions likely to be revisited, such as the choice of a message broker behind a port (<a href="ch16-testable-architecture.md#sec-designing-testability">Section 16.1</a>); spikes and prototypes that buy information before committing; staged commitments, such as starting with a modular monolith before splitting services (<a href="ch11-decomposition.md#sec-when-to-distribute">Section 11.1</a>); and decision records that state the conditions under which a decision should be revisited (<a href="ch22-architecture-as-code.md#sec-decision-records">Section 22.3</a>).

**Why it is needed.** Many early architectural decisions are made with the least information the project will ever have. Making those decisions reversible, or deferring them, avoids locking in guesses.

<a id="sec_23_1_4"></a>

### 23.1.4 Incremental Change and Feedback

**Definition.** Incremental change is the practice of evolving an architecture through small, independently deployable steps, each verified in production before the next.

**Purpose.** It reduces the risk of architectural change and provides feedback that informs the next step.

**What it includes.** Architecture changes delivered through the same pipeline and practices as features (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); parallel change and expand-and-contract for interfaces and data (<a href="ch21-designing-for-deployment.md#sec-configuration">Section 21.2</a>); feature flags and abstractions that let old and new structures coexist (<a href="ch21-designing-for-deployment.md#sec-feature-flags">Section 21.5</a>); measurement of the effect of each step on fitness functions and delivery metrics; and the willingness to stop or reverse a direction that evidence does not support.

**Why it is needed.** Large architectural changes planned up front and delivered at the end fail often and expensively. Small steps with feedback let the architecture move in the direction the evidence supports.

**Example.** Ordering’s fitness functions include dependency rules between its modules, a p99 budget for order placement checked nightly, a maximum of two synchronous calls on the order placement path and compatibility checks for its events. When the team considered replacing the message broker, the decision record classified it as costly to reverse; the team first moved all broker access behind the existing publisher and consumer ports, ran a two-week spike with the candidate broker behind the same ports, and only then decided, keeping the option to return.

<a id="sec_23_1_5"></a>

### 23.1.5 Measuring Evolvability

**Definition.** Evolvability is the ease with which a system absorbs the changes its business needs. Measuring it means tracking indicators of how expensive change has become — in time, in scope and in risk — so that a decline is noticed before it becomes a crisis.

**Purpose.** Architecture rarely fails suddenly; it becomes gradually harder to change. Measures of evolvability make that trend visible, connect it to specific parts of the system and give evidence for investing in structural work before delivery slows to a crawl.

**What it includes.** Delivery measures that reflect the cost of change: change lead time, deployment frequency and change fail rate, tracked per component where possible (<a href="ch24-socio-technical-architecture.md#sec_24_4_1">Section 24.4.1</a>). Change-scope measures: the number of files, modules or teams touched by a typical change, and the share of changes confined to one module (<a href="ch06-modularity.md#sec-modularity-worked-example">Section 6.6</a>). Coupling and hotspot measures from version history: files that change together across boundaries, and files that are both complex and frequently changed (<a href="#sec_23_2_2">Section 23.2.2</a>). Architectural measures from fitness functions: dependency violations, cycles and contract breaks over time. And a short review, quarterly or after each significant change, that reads the trends together and decides whether structural work should enter the plan. No single number is enough; the combination shows where and why change is getting harder.

**Why it is needed.** Without measures, declining evolvability is noticed as a vague sense that “everything takes longer”, which is easy to dismiss and hard to act on. With measures, the team can show that lead time in one component has tripled while the rest is stable, and point to the coupling that explains it.

**Example.** The Order service team reviews four measures each quarter: lead time per component, the share of single-module changes, the top ten hotspots and fitness-function violations. A rise in lead time for returns, together with a hotspot report dominated by legacy returns code, justified the returns work in the evolution programme of <a href="#sec-evolution-worked-example">Section 23.6</a>.

> [!WARNING]
>
> ### Common Pitfall
>
> Designing for every future. The team builds plug-in mechanisms, generic workflow engines and configurable everything to be ready for change. Most of the flexibility is never used, and it makes the changes that do come harder. Design for the changes you can see, and keep the rest simple enough to refactor.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to approach an uncertain architectural decision.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Decide now, behind an abstraction | Decision needed now; likely to be revisited | Progress continues; abstraction has a cost |
> | Defer to the last responsible moment | Information is coming soon | Better-informed decision; temporary workarounds |
> | Spike or prototype first | Decision is costly to reverse | Evidence before commitment; time spent on the spike |

<a id="sec-technical-debt"></a>

## 23.2 Technical Debt: Identify, Classify, Prioritize

Technical debt is a useful metaphor only if it leads to decisions. That requires knowing where the debt is, what kind it is and what it costs. Most teams know intuitively which parts of their system are painful; the work of managing debt is to turn that intuition into evidence that others can weigh against features, and into a plan that reduces the pain where it matters most. <a href="#fig-23-2">Figure 23.2</a> shows the cycle of managing technical debt.



<a id="fig-23-2"></a>

![Managing technical debt: identify, classify, prioritize, pay down and prevent](../../assets/diagrams/rendered/ch23-debt.png)

*Figure 23.2: Managing technical debt: identify, classify, prioritize, pay down and prevent*



Technical debt in one system adds up, across the portfolio, to a debt that the enterprise must fund and prioritize. A team that classifies its debt in the same terms can make its case in that portfolio. The *Enterprise Architecture Handbook* covers technical debt at portfolio level in [Section 13.6](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch13-technology-architecture-and-standards.md#sec-portfolio-technical-debt).

<a id="sec_23_2_1"></a>

### 23.2.1 What Technical Debt Is

**Definition.** Technical debt is the future cost of change created by a design or implementation that is expedient now but makes later work harder. Like financial debt, it has a principal, the effort to fix it, and interest, the extra effort it imposes on every change that touches it.

**Purpose.** The metaphor lets technical people explain to others why some work is slowing down and why paying down certain debt is a business investment.

**What it includes.** Deliberate debt, taken knowingly to meet a deadline, which should be recorded with a plan (<a href="ch17-code-quality.md#sec-professional-practice">Section 17.6</a>); inadvertent debt, which arises when the team learns a better design after building the first one; bit rot, debt that arises as dependencies, platforms and requirements change around code that does not; and the distinction between debt and defects, since debt is about cost of change, not incorrect behaviour. A widely cited classification distinguishes deliberate from inadvertent and reckless from prudent debt (Fowler’s technical debt quadrant).

**Why it is needed.** “Technical debt” used for every complaint about code loses meaning and persuasive power. A precise definition focuses attention on what actually costs the business.

<a id="sec_23_2_2"></a>

### 23.2.2 Identifying Debt

**Definition.** Identifying debt is the systematic search for parts of a system whose design or implementation makes change more expensive than it should be.

**Purpose.** It replaces anecdotes with evidence about where debt is and how much it costs.

**What it includes.** A debt register in the repository or backlog, with location, description, cause, estimated principal and observed interest; static measures such as complexity, duplication, coupling and architecture rule violations (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); behavioural measures from version control, such as change frequency, files that change together and the number of authors, which reveal hotspots and hidden coupling; delivery measures such as lead time and defect rates per area; developer surveys asking which areas slow them down; and outdated dependencies and platforms (<a href="ch18-secure-software-design.md#sec-supply-chain">Section 18.6</a>).

**Why it is needed.** Debt that is not recorded cannot be prioritized and is forgotten until it causes an incident. Combining code measures with change history finds the debt that is actually costing time.

<a id="sec_23_2_3"></a>

### 23.2.3 Classifying Debt

**Definition.** Classifying debt groups items by kind and by cause, so that each kind can be addressed with the right remedy and its recurrence prevented.

**Purpose.** It turns a long list into a picture of where the system and the process are weak.

**What it includes.** Kinds of debt, as <a href="#tbl-23-2">Table 23.2</a> shows, and their typical remedies; causes, such as time pressure, missing skills, changed requirements or unowned code; and the scale of each item, from a single function to a cross-cutting architectural problem.

<a id="tbl-23-2"></a>



Table 23.2: Kinds of technical debt and typical remedies

| Kind | Examples | Typical remedy |
|:---|:---|:---|
| Code | Long functions, duplication, unclear names | Everyday refactoring (<a href="ch17-code-quality.md#sec-code-quality">Chapter 17</a>) |
| Design | Misplaced responsibilities, leaky abstractions | Planned refactoring of a module |
| Architecture | Wrong boundaries, cycles, shared databases | Incremental restructuring (<a href="#sec-refactoring-at-scale">Section 23.4</a>) |
| Test | Missing or brittle tests, slow suites | Characterization tests, test redesign (<a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a>) |
| Dependency and platform | Outdated libraries, unsupported runtimes | Continuous updates, migration (<a href="#sec-large-scale-change">Section 23.5</a>) |
| Documentation | Missing decisions, stale diagrams | Living documentation (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>) |



**Why it is needed.** Different kinds of debt need different remedies and different owners. Classifying them also shows patterns, such as recurring test debt that points to a missing practice rather than to code.

<a id="sec_23_2_4"></a>

### 23.2.4 Prioritizing and Paying Down Debt

**Definition.** Prioritizing debt ranks items by the value of paying them down: the interest saved and the risk reduced, relative to the principal.

**Purpose.** It directs limited effort to the debt that costs most, and gives a defensible basis for negotiating debt work against features.

**What it includes.** Prioritization by interest, focusing on debt in code that changes often, since debt in code that never changes costs almost nothing; risk, such as security exposure or unsupported platforms; and alignment with upcoming features, paying down debt in an area just before working there. It also includes paydown strategies: continuous refactoring within feature work (<a href="ch17-code-quality.md#sec-refactoring">Section 17.2</a>), a fixed share of capacity reserved for debt, and dedicated initiatives for large items with a business case; and prevention through quality gates and recorded decisions. Architecture economics across systems is covered in the *Solutions Architecture Handbook*, [Section 18.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch18-architecture-evolution-and-economics.md#sec_18_2).

**Why it is needed.** Paying down all debt is neither possible nor worthwhile. Prioritizing by interest concentrates effort where it speeds up delivery, which is the argument that persuades stakeholders.

**Example.** Ordering’s debt register holds twenty-six items. A hotspot analysis of the last year’s commits showed that the pricing module and the order-history queries accounted for forty percent of changes and most of the lead time. Those two items were paid down first, as part of features planned in those areas. A deprecated date library, used in one stable module that has not changed in a year, was classified as low interest and left for the next platform upgrade.

<a id="sec_23_2_5"></a>

### 23.2.5 Communicating Debt to the Business

**Definition.** Communicating technical debt means explaining its cost and the value of reducing it in terms that people who decide priorities can weigh against features: time to market, risk, cost and customer impact.

**Purpose.** Debt is paid down only when time is allocated to it, and that time competes with visible business work. Framing debt in business terms turns a technical complaint into an investment decision that product and business leaders can make knowingly.

**What it includes.** Linking each significant debt item to the business outcomes it affects: features it slows, incidents it causes, risks it carries, costs it adds (<a href="#sec_23_2_4">Section 23.2.4</a>). Quantifying where possible, with ranges rather than false precision: “changes to returns take three times longer than comparable changes elsewhere”, “this component caused four of the last ten incidents”. Proposing specific, bounded investments with expected effects, rather than open-ended clean-up. Using the business’s planning cycle and language, for example presenting debt work as part of the roadmap alongside the features it enables. Reporting results after the work, so that the next request is backed by evidence that earlier investments paid off. And honesty about uncertainty: some debt is cheap to carry, and saying so builds credibility for the items that are not.

**Why it is needed.** Teams that describe debt in technical terms — “the code is messy”, “we need to refactor” — are usually told to do it later. The debt then accumulates until a crisis forces an expensive and disruptive response. Communication in business terms allows steady, planned investment instead.

**Example.** The Order service team presented the returns work as an enabler for the marketplace sellers feature: without it, sellers’ returns would require changes in the legacy module, estimated at three months; with it, at three weeks after the replacement. The product lead approved a quarter of the team’s capacity for returns, and the team reported the actual effect on the marketplace delivery afterwards.

> [!WARNING]
>
> ### Common Pitfall
>
> Paying down the most visible debt. The team rewrites the ugliest module, which nobody has changed in two years, while the moderately messy module that changes weekly keeps slowing every feature. Prioritize by change frequency and cost, not by aesthetics.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how capacity is allocated to technical debt.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Continuous paydown within feature work | Most code and design debt | Steady improvement; invisible to stakeholders |
> | Fixed share of capacity | Persistent debt across areas | Predictable effort; needs prioritization discipline |
> | Dedicated initiative with a business case | Large architectural or platform debt | Focused progress; competes with features for funding |

<a id="sec-legacy-code"></a>

## 23.3 Working with Legacy Code

Legacy code is code without tests, in Feathers’s definition, whatever its age. It cannot be changed with confidence because nobody can tell what a change breaks. Working with it means getting it under test first. The techniques are mechanical and low-risk by design, because the code they are applied to is, by definition, code whose behaviour nobody can fully vouch for. <a href="#fig-23-3">Figure 23.3</a> shows the legacy code change algorithm.



<a id="fig-23-3"></a>

![Changing legacy code: identify change points, break dependencies, test, then change](../../assets/diagrams/rendered/ch23-legacy.png)

*Figure 23.3: Changing legacy code: identify change points, break dependencies, test, then change*



Whether to invest in legacy code depends on the lifecycle position of the application: a system scheduled for retirement deserves less refactoring than one the enterprise will keep for years. The *Enterprise Architecture Handbook* covers application lifecycle and obsolescence in [Section 11.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch11-application-portfolio-management.md#sec-lifecycle-obsolescence).

<a id="sec_23_3_1"></a>

### 23.3.1 The Legacy Change Algorithm

**Definition.** The legacy change algorithm is a sequence of steps for changing code that lacks tests: identify change points, find test points, break dependencies, write tests, then make the change and refactor (Feathers).

**Purpose.** It gives teams a safe, repeatable way to change code they do not fully understand.

**What it includes.** Identifying the places in the code where the change must be made; finding test points, places where the effect of the code can be observed; breaking the dependencies that prevent the code from being instantiated or observed in a test; writing tests that pin current behaviour; making the change with tests in place; and refactoring the code now that it is covered (Feathers). Each cycle leaves the code a little more testable than before.

**Why it is needed.** The alternative, editing and praying, makes every change risky, and the team responds by changing as little as possible. Code then accretes workarounds, and its legacy status hardens.

<a id="sec_23_3_2"></a>

### 23.3.2 Characterization Tests

**Definition.** A characterization test records what the code actually does, rather than what it should do, so that changes that alter that behaviour are detected (Feathers).

**Purpose.** It establishes a safety net quickly, without first having to understand or agree on the intended behaviour.

**What it includes.** Tests written by calling the code with representative inputs and asserting whatever outputs it produces; approval or snapshot testing, where outputs are recorded and later compared; recorded traffic or production samples, anonymized, as inputs for complex code (<a href="ch18-secure-software-design.md#sec-secrets-crypto">Section 18.5</a>); attention to surprising behaviour, which may be a defect or a requirement and is clarified with domain experts; and gradual replacement of characterization tests by tests of intended behaviour as understanding grows (<a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a>).

**Why it is needed.** Legacy code often embodies business rules nobody remembers. Characterization tests preserve those rules through refactoring, including the ones that would have been “fixed” by mistake.

<a id="sec_23_3_3"></a>

### 23.3.3 Breaking Dependencies

**Definition.** Dependency-breaking techniques are small, safe edits that introduce seams into code so that its parts can be tested in isolation (Feathers; <a href="ch16-testable-architecture.md#sec-designing-testability">Section 16.1</a>).

**Purpose.** They make code testable with minimal, low-risk changes before any tests exist.

**What it includes.** Extracting an interface from a concrete dependency; parameterizing a constructor or method to accept a dependency instead of creating it; wrapping static or global calls behind an instance method that a test can override; extracting and overriding a method that performs a side effect; and relying on automated refactorings, which are safe even without tests (<a href="ch17-code-quality.md#sec-refactoring">Section 17.2</a>). Each technique introduces a seam with as little change as possible.

**Why it is needed.** Most legacy code cannot be tested because it creates its own dependencies or calls global state. A few mechanical edits usually unlock it, after which ordinary testing and refactoring apply.

<a id="sec_23_3_4"></a>

### 23.3.4 Adding Features to Legacy Code

**Definition.** Adding features to legacy code safely means placing new behaviour in new, tested code and connecting it to the old code with minimal edits.

**Purpose.** It lets the team deliver new features without first having to fix the whole legacy area.

**What it includes.** Sprout methods and classes, which put new logic in new, tested units called from the old code; wrap methods and classes, which add behaviour before or after existing behaviour without modifying it (Feathers); anti-corruption layers between new and legacy models (<a href="ch09-tactical-domain-modeling.md#sec-anti-corruption">Section 9.6</a>); and the strangler approach at larger scale, in which new components gradually take over the responsibilities of the old one (<a href="ch11-decomposition.md#sec-migration-patterns">Section 11.5</a> and the *Solutions Architecture Handbook*, [Section 18.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch18-architecture-evolution-and-economics.md#sec_18_1)).

**Why it is needed.** Waiting until legacy code is clean before adding features means waiting forever. New code can be good from the start, and over time the proportion of good code grows.

The techniques for adding features to untested code differ in how much of the old code they touch.

<a id="tbl-23-3"></a>



Table 23.3: Techniques for adding features to untested code

| Technique | What it does | Old code touched | Use when |
|:---|:---|:---|:---|
| Sprout method or class | Writes the new behaviour in new, tested code called from the old | One call site | The new behaviour is separable |
| Wrap method or class | Surrounds an old method with new behaviour before or after it | The method’s callers or one delegation | Behaviour must be added around existing behaviour |
| Characterize, then change | Pins current behaviour with tests, then edits in place | The changed area | The change must go inside the old logic |



**Example.** The legacy returns module, 6,000 lines without tests, needed a new rule for partial refunds. The team identified two change points, broke the dependency on a static database helper by wrapping it in an instance method, and wrote forty characterization tests using anonymized returns from production. Two tests revealed surprising behaviour; one was a rule the finance team confirmed, the other a defect logged for later. The new rule was added as a sprouted, tested class, called from one line in the old code.

<a id="sec_23_3_5"></a>

### 23.3.5 Rewrite or Refactor

**Definition.** The rewrite-or-refactor decision is the choice between replacing a component with new code built separately and improving the existing code incrementally while it keeps running. Between the two lies incremental replacement, in which parts are rewritten one at a time behind stable interfaces.

**Purpose.** Rewrites promise a clean result but carry high risk; incremental refactoring is safer but can seem endless. Making the decision explicitly, with criteria, prevents both the big-bang rewrite that never finishes and the endless patching of code that should have been replaced.

**What it includes.** Criteria that favour incremental refactoring: the code’s behaviour is valuable and only partly understood, the component must keep evolving during the work, and tests or characterization tests can be added (<a href="#sec_23_3_2">Section 23.3.2</a>). Criteria that favour replacing a part: the technology is unsupported or cannot meet a requirement, the design is fundamentally misaligned with the domain, or the cost of understanding the code exceeds the cost of re-specifying its behaviour. A strong preference for incremental replacement over full rewrites: a new implementation behind the same interface, routed gradually with a strangler or branch by abstraction, compared with the old one through parallel runs (<a href="ch11-decomposition.md#sec-migration-patterns">Section 11.5</a>). A rule that any rewrite delivers value in production within weeks, not after a long separate build. And an explicit plan for the behaviour nobody documented, because the old code’s edge cases are usually the reason it is valuable.

**Why it is needed.** Full rewrites routinely take longer than planned, freeze or duplicate feature work during the rewrite and lose undocumented behaviour that customers depended on. Refusing ever to replace code, on the other hand, keeps teams fighting a design that cannot meet the business’s needs. A principled decision avoids both failures.

**Example.** The legacy returns module is being replaced incrementally rather than rewritten. Characterization tests captured its behaviour; a new `Returns` context was built behind the same interface; return types were routed one at a time, starting with the simplest; and a parallel run compared refund amounts for a month before each switch. Two undocumented rules — partial refunds for bundles and restocking fees for one category — were found by the comparison and carried over to the new context.

> [!WARNING]
>
> ### Common Pitfall
>
> Fixing behaviour while refactoring. While getting legacy code under test, a developer “fixes” an odd calculation, which turns out to be a rule customers rely on. Pin current behaviour first, refactor without changing it, and change behaviour only in a separate, reviewed step.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to change an area of legacy code.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Characterize, break dependencies, then change | The area will keep changing | Lasting safety; upfront effort |
> | Sprout or wrap new behaviour | A feature is needed now in rarely changed code | Fast and safe; legacy core remains |
> | Replace incrementally with a new component | Area is a hotspot and its structure is unsalvageable | Clean result over time; long coexistence |

<a id="sec-refactoring-at-scale"></a>

## 23.4 Refactoring at Scale

Some structural problems cannot be fixed within one change or one team’s sprint: a cycle between core modules, a pattern applied in two thousand places, an ownership boundary drawn in the wrong place. Large refactorings need planning, measurement and support. They are as much organizational undertakings as technical ones: they compete with features for capacity, touch code owned by other teams and succeed only if someone sees them through to the end. <a href="#fig-23-4">Figure 23.4</a> shows the phases of a large refactoring.



<a id="fig-23-4"></a>

![Phases of a large-scale refactoring: the pricing and promotions cycle](../../assets/diagrams/rendered/ch23-refactoring-scale.png)

*Figure 23.4: Phases of a large-scale refactoring: the pricing and promotions cycle*



<a id="sec_23_4_1"></a>

### 23.4.1 Making the Case

**Definition.** Making the case for a large refactoring means establishing, with evidence, why it is worth the investment and what success looks like (Lemaire).

**Purpose.** It secures time and support from the people who decide priorities, and gives the team a target to measure against.

**What it includes.** Evidence of cost, such as lead time, defect rates, incident counts or developer survey results for the affected area; the business impact of that cost, such as features delayed or customers affected; a description of the target state and why it reduces the cost; metrics that will show progress and success; an estimate of effort and risk; and alignment with the product roadmap, so that the refactoring enables planned work rather than competing with it (Lemaire).

**Why it is needed.** Refactorings proposed as “the code is messy” are rarely funded. Refactorings proposed as “this area adds two weeks to every payment feature, and five are planned” are.

<a id="sec_23_4_2"></a>

### 23.4.2 Planning in Increments

**Definition.** Incremental planning breaks a large refactoring into a sequence of small, independently releasable steps, each of which leaves the system working.

**Purpose.** It keeps risk low, lets delivery continue in parallel and allows the plan to adapt as the team learns.

**What it includes.** Milestones that each deliver measurable value; techniques for coexistence, such as branch by abstraction, in which an abstraction is introduced over the old implementation, a new implementation is built behind it and callers are switched gradually; parallel change for interfaces; characterization tests before restructuring legacy areas (<a href="#sec-legacy-code">Section 23.3</a>); identification of steps that can be automated; and explicit handling of the work that touches other teams’ code (Lemaire).

**Why it is needed.** Big-bang refactorings on long-lived branches are among the riskiest changes a team can make. Incremental steps on the trunk are safer, visible and reversible.

<a id="sec_23_4_3"></a>

### 23.4.3 Automation and Tooling

**Definition.** Refactoring automation uses tools to apply the same transformation across many files or repositories, consistently and quickly.

**Purpose.** It makes refactorings that would take months by hand achievable in days, with fewer errors.

**What it includes.** Automated refactorings in development tools for local changes; code-rewriting tools, often called codemods, that transform code based on its syntax tree; scripts that open changes across many repositories in batches; architecture rules and linters that prevent new uses of the old pattern while the migration runs (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); progress tracking by counting remaining occurrences; and tests to verify each batch (Winters, Manshreck and Wright).

**Why it is needed.** Manual edits at scale are slow, inconsistent and demoralizing. Automation turns a refactoring from a heroic effort into a routine process, and prevents the old pattern from returning.

<a id="sec_23_4_4"></a>

### 23.4.4 Executing and Finishing

**Definition.** Execution is the running of a large refactoring as a programme with owners, communication and measurement. Finishing is the removal of the old structure once the new one is in use everywhere.

**Purpose.** It ensures that the refactoring is completed, rather than leaving the codebase with two ways of doing everything.

**What it includes.** A small dedicated group or a rotating owner for the refactoring; communication with affected teams about what changes and when; regular reporting of progress against metrics; handling of the long tail of hard cases, often the last ten percent of usages; a definition of done that includes deleting the old code, its tests and its documentation; and a retrospective that records lessons for the next large change (Lemaire).

**Why it is needed.** Abandoned refactorings are worse than none: they add a second pattern without removing the first. Planning for the long tail and for deletion is what distinguishes a completed refactoring from an abandoned one.

**Example.** A cycle between Ordering’s pricing and promotions modules forced every pricing change to touch promotions. The case cited eleven features in the next two quarters touching pricing. The team introduced a pricing port owned by pricing, implemented by an adapter over the old code; migrated twenty-three call sites in five releases; added an architecture rule forbidding new dependencies from promotions to pricing internals; and removed the old interface in a final change. Lead time for pricing features fell by a third.

> [!WARNING]
>
> ### Common Pitfall
>
> The never-ending migration. A new data-access pattern is introduced and used for new code, but the old pattern remains in half the codebase three years later. Every developer must know both. Plan for the long tail, block new uses of the old pattern, and treat deletion as part of done.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a large refactoring is executed.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Incremental, by the owning team within feature work | Refactoring confined to one team’s code | Low coordination; slower progress |
> | Dedicated programme with automation | Refactoring spans many teams or files | Fast and consistent; needs funding and coordination |
> | Rewrite of the area | Incremental path is impractical | Clean result; high risk and long coexistence (<a href="ch17-code-quality.md#sec-refactoring">Section 17.2</a>) |

<a id="sec-large-scale-change"></a>

## 23.5 Large-Scale Change and Deprecation

In large organizations, many changes cut across teams: upgrading a framework everywhere, replacing an internal library, retiring an API version. Such changes need mechanisms for making them centrally and for retiring what they replace. An organization that can make such changes in weeks keeps its whole estate current; one that cannot accumulates versions, patterns and platforms that each cost a little to keep alive. <a href="#fig-23-5">Figure 23.5</a> shows a large-scale change and the deprecation that completes it.



<a id="fig-23-5"></a>

![A large-scale change across teams and the deprecation that completes it](../../assets/diagrams/rendered/ch23-lsc.png)

*Figure 23.5: A large-scale change across teams and the deprecation that completes it*



Deprecating a technology across many systems is planned at enterprise level, with dates and support policies for each version. The *Enterprise Architecture Handbook* covers technology lifecycle and obsolescence in [Section 13.3](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch13-technology-architecture-and-standards.md#sec-technology-lifecycle).

<a id="sec_23_5_1"></a>

### 23.5.1 Large-Scale Changes

**Definition.** A large-scale change is a change that is logically related but must be applied across many files, repositories or teams, often too large to be made or reviewed as one change (Winters, Manshreck and Wright).

**Purpose.** It lets an organization keep its whole codebase on current versions and patterns, rather than letting each team drift.

**What it includes.** Central ownership of the change by a team that understands it, such as the owner of the library being replaced; automated generation of the edits (<a href="#sec-refactoring-at-scale">Section 23.4</a>); splitting into many small, independently reviewable changes, grouped by owner; review by owners focused on local effects, while the central team owns correctness of the transformation; testing through each team’s pipeline; and policies that allow the central team to make such changes in others’ code (Winters, Manshreck and Wright).

**Why it is needed.** Asking every team to make the same change themselves takes months and produces a long tail of teams that never get to it. Central, automated changes complete in weeks and keep the organization consistent.

<a id="sec_23_5_2"></a>

### 23.5.2 Deprecation

**Definition.** Deprecation is the managed process of retiring a system, API, library or pattern in favour of a replacement, from announcement to removal.

**Purpose.** It frees the organization from maintaining obsolete things, which consume effort, add risk and confuse newcomers.

**What it includes.** A clear owner and a replacement that is ready before deprecation begins; announcement with reasons, migration guidance and dates; advisory deprecation, which warns users, and compulsory deprecation, which sets deadlines and eventually blocks use (Winters, Manshreck and Wright); tooling that finds remaining users; migration help, including automated changes where possible; and removal of the deprecated code, its documentation and its infrastructure.

<a href="#tbl-23-4">Table 23.4</a> shows the typical stages of a deprecation.

<a id="tbl-23-4"></a>



Table 23.4: Stages of a deprecation

| Stage | Actions | Signal to users |
|:---|:---|:---|
| Announce | Publish reasons, replacement, guide and dates | Documentation and announcements |
| Advisory | Mark as deprecated; offer automated migration | Warnings at build or call time |
| Compulsory | Block new usages; migrate remaining users with owners | Failing checks for new uses |
| Remove | Delete code, documentation and infrastructure | Old interface no longer available |



Hosted models are dependencies with an unusually short deprecation cycle: providers retire model versions within months, on their own schedule, and the deprecation is compulsory for every consumer. Teams that keep the model behind a port, with its version in configuration and an evaluation set that can approve a replacement, turn that deprecation into a routine change (<a href="ch25-ai-in-software-architecture.md#sec_25_1_1">Section 25.1.1</a>). In <a href="ch25-ai-in-software-architecture.md#sec-ai-worked-example">Section 25.6</a>, the retirement of the pinned model was handled in two days by changing one configuration value, running the evaluation set and adjusting one prompt.

**Why it is needed.** Systems are easier to start than to stop. Without a deprecation process, organizations accumulate obsolete libraries and API versions that each cost a little to maintain and together cost a lot.

<a id="sec_23_5_3"></a>

### 23.5.3 Deprecating Interfaces and Contracts

**Definition.** Deprecating an interface or contract is the retirement of an API version, event schema or module interface while its consumers move to the replacement.

**Purpose.** It lets providers evolve their contracts without breaking consumers or supporting old versions indefinitely.

**What it includes.** Versioning and evolution rules that make deprecation predictable (<a href="ch12-api-design.md#sec-api-evolution">Section 12.4</a> and <a href="ch14-messaging-events.md#sec-event-schemas">Section 14.5</a>); deprecation markers in specifications and signals in responses, such as deprecation and sunset headers for HTTP APIs; usage telemetry per consumer, so that the provider knows who still depends on the old version (<a href="ch20-observability-operability.md#sec-instrumentation">Section 20.1</a>); consumer-driven contracts that show when no consumer relies on an old field (<a href="ch16-testable-architecture.md#sec-contract-testing">Section 16.5</a>); direct contact with remaining consumers; and a published policy for minimum support periods.

**Why it is needed.** Providers who cannot see who uses an old interface cannot retire it safely and end up supporting it forever. Telemetry, contracts and a clear policy make retirement a routine event.

<a id="sec_23_5_4"></a>

### 23.5.4 Sustaining Evolution

**Definition.** Sustaining evolution is the set of habits and structures that keep an architecture changing in small steps throughout its life, rather than in periodic crises.

**Purpose.** It avoids the cycle in which systems decay until they must be rewritten, at great cost and risk.

**What it includes.** Regular architecture reviews of fitness functions, hotspots and the debt register; capacity for continuous paydown (<a href="#sec-technical-debt">Section 23.2</a>); keeping dependencies and platforms current (<a href="ch18-secure-software-design.md#sec-supply-chain">Section 18.6</a>); deprecation as a normal part of introducing replacements; architecture roadmaps that connect technical evolution with business plans (the *Solutions Architecture Handbook*, [Section 18.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch18-architecture-evolution-and-economics.md#sec_18_3)); and team structures with clear ownership of every part of the system (<a href="ch24-socio-technical-architecture.md#sec-socio-technical">Chapter 24</a>).

**Why it is needed.** Every system decays when left alone, because its environment keeps changing. Systems that evolve continuously remain valuable; systems that do not eventually need a rewrite that repeats the cycle.

**Example.** The checkout’s platform team replaced an internal HTTP client library used by fourteen services. The new library was released with a migration guide, the old one marked deprecated with a compile-time warning, and a codemod generated migration changes for each repository, reviewed by owning teams. Within six weeks, twelve services had migrated; the platform team migrated the last two directly with the owners’ agreement, then deleted the old library. The same quarter, version 1 of the order events was sunset after telemetry showed no remaining consumers.

> [!WARNING]
>
> ### Common Pitfall
>
> Deprecation without a replacement or an owner. A library is declared deprecated, but the replacement is incomplete and nobody owns the migration. Teams keep using the old library, now with warnings they ignore. Deprecate only when a replacement is ready, with an owner, dates and help for migrating.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a cross-team change is carried out.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Central, automated change reviewed by owners | Mechanical changes across many codebases | Fast and consistent; needs tooling and permissions |
> | Each team migrates by a deadline | Changes require local judgment | Local ownership; slow, with a long tail |
> | Advisory deprecation only | Low cost of keeping the old version | Little effort; old version lingers indefinitely |

<a id="sec-evolution-worked-example"></a>

## 23.6 Worked Example — Two Years of Evolving the Order Service

*In practice:* Two years after the rebuild, the Order service faced new pressures: gift orders, marketplace sellers and a second payment provider. Lead time had crept up from one to three days, the debt register held forty items, the returns module was still legacy code, and an internal HTTP client and an old event version were overdue for retirement.

**Design.** <a href="#tbl-23-5">Table 23.5</a> records the evolution programme the team adopted.

<a id="tbl-23-5"></a>



Table 23.5: Evolution programme for the Order service

| Concern | Decision |
|:---|:---|
| Guardrails | Fitness functions for dependencies, budgets, synchronous calls and event compatibility |
| Uncertain decisions | Second payment provider behind the payment port; broker choice spiked before commitment |
| Debt | Register with kind, cause and interest; hotspots paid down before features in those areas |
| Capacity | Fifteen percent of each iteration for debt; dedicated initiative for the pricing cycle |
| Legacy | Returns module under characterization tests; new rules sprouted; incremental replacement |
| Large refactoring | Pricing port with branch by abstraction; rule against new dependencies; old interface removed |
| Cross-team change | Central migration of the HTTP client; sunset of order events version 1 |



**Measures and the case for investment.** The programme was triggered and steered by evidence. Quarterly evolvability measures showed lead time for returns at three times the service average and the legacy returns code at the top of the hotspot report (<a href="#sec_23_1_5">Section 23.1.5</a>). The team presented the work to product leadership as the enabler for marketplace returns, with an estimate of the time saved, and secured a quarter of its capacity (<a href="#sec_23_2_5">Section 23.2.5</a>). Returns are being replaced incrementally behind the existing interface, with characterization tests and a parallel run, rather than rewritten (<a href="#sec_23_3_5">Section 23.3.5</a>).

**Verification.** The team tracked lead time, change failure rate, fitness-function results and the size of the debt register each month. Fitness functions caught six regressions at the change that caused them.

**The second provider.** The most visible change of the period was the second payment provider, added for two markets where the first one had poor acceptance rates. The payment port had been designed for one provider, but its contract was written in domain terms, so the second provider needed a new adapter, its contract fixtures and a routing rule by market in the Payment component. The decision that remained open was how to choose between providers at run time. Automatic failover from one provider to the other was rejected for now: it would have required reconciling two providers for the same attempt and a way to prevent a charge at both, and the business case did not justify that complexity. Routing by market was chosen, with failover recorded as a later option behind the same port.

**Alternatives considered for returns.** The returns module was the hardest choice of the programme. A rewrite was estimated at five months, with a freeze on returns features while marketplace sellers were waiting for them, and with the risk that rules known only to the old code would be lost. Wrapping the module and leaving it untouched would have been cheapest, but it held the hotspot that slowed every change in the area. The incremental replacement was chosen because characterization tests could pin the existing behaviour first and because each replaced rule could go live behind a flag and be compared with the old one on real returns.

**The debt register in figures.** The register’s forty items at the start were classified by the fields of <a href="#sec-technical-debt">Section 23.2</a>. Fourteen were architectural, such as the synchronous call from Fulfilment to Ordering; eighteen were code-level, concentrated in returns and pricing; and eight were in tests and tooling. Nine were rated high-interest because they slowed changes the roadmap needed within two quarters. All nine were paid within the period, starting with the three in the code that marketplace returns would touch. New items kept arriving at about two a month, which the team treated as normal: the register’s purpose is to make the cost of shortcuts visible, not to reach zero.

**Result.** After nine months, lead time was back to about one day, the debt register held twenty-two items with no high-interest item older than a quarter, the returns module had sixty percent of its behaviour covered and a third of it replaced, and both retirements were complete. Gift orders and marketplace sellers were delivered without a rewrite.

> [!NOTE]
>
> ### Review Checklist — Evolving Architecture and Technical Debt
>
> - The characteristics that matter are protected by fitness functions in the pipeline and in production.
> - Irreversible decisions are identified, deferred or isolated behind abstractions.
> - Architectural change is delivered in small, measured steps through the normal pipeline.
> - Technical debt is recorded with kind, cause, principal and interest, and prioritized by interest.
> - Legacy code is brought under characterization tests before it is changed.
> - Large refactorings have a business case, incremental milestones, automation and a definition of done that includes deletion.
> - Cross-team changes are made centrally where mechanical, and deprecations have owners, replacements and dates.
> - Evolvability is measured per component and reviewed regularly, combining delivery, change-scope and hotspot data.
> - Debt work is proposed in business terms with expected effects, and results are reported afterwards.
> - Replacement is incremental behind stable interfaces, with characterization tests and parallel runs, rather than a big-bang rewrite.

*Developed as a case:* [Two years of evolution](https://cesarcastrocuba.github.io/docforge-software-architecture/site/platform-evolution/index.html).

<a id="sec_23_7"></a>

## 23.7 Chapter Review

<a id="sec_23_7_1"></a>

### 23.7.1 Key Takeaways

- An evolutionary architecture does not predict the future; it makes change cheap and uses fitness functions to protect what must not degrade.
- Technical debt is useful only when it leads to decisions: identify it, classify it, estimate its interest and communicate it in business terms.
- Legacy code is code without tests; characterize its behaviour, break dependencies at seams, then change it, and prefer incremental replacement to a rewrite.
- Large refactorings need a case, increments that each leave the system releasable, automation and a definition of finished.
- Cross-team changes and deprecations need mechanisms of their own, such as central automated changes reviewed by owners and published retirement schedules.

<a id="sec_23_7_2"></a>

### 23.7.2 Review Questions

1.  How do fitness functions and reversibility let an architecture evolve without predicting the future (<a href="#sec-evolutionary-architecture">Section 23.1</a>)?
2.  How would you classify and prioritize forty items in a debt register, and how would you explain the high-interest ones to the business (<a href="#sec-technical-debt">Section 23.2</a>)?
3.  What is a characterization test, and why does it come before any change to legacy code (<a href="#sec-legacy-code">Section 23.3</a>)?
4.  When is a rewrite justified instead of refactoring, and why did the team reject a rewrite of the returns module (<a href="#sec-legacy-code">Section 23.3</a> and <a href="#sec-evolution-worked-example">Section 23.6</a>)?

<a id="sec_23_8"></a>

## 23.8 Further Reading

<!-- library:further-reading ch23 -->

- Feathers, M. *Working Effectively with Legacy Code*. Prentice Hall, 2004. The legacy change algorithm, characterization tests and dependency-breaking techniques.
- Lemaire, M. *Refactoring at Scale*. O’Reilly, 2021. Making the case, planning, executing and finishing large refactorings.
- Winters, T., Manshreck, T. and Wright, H. *Software Engineering at Google*. O’Reilly Media, 2020. Large-scale changes and deprecation.
- Newman, S. *Monolith to Microservices*. O’Reilly Media, 2019. Incremental migration patterns and coexistence.
- Richards, M. and Ford, N. *Fundamentals of Software Architecture*. O’Reilly, 2020. Architecture characteristics and fitness functions.
- Ford, N., Parsons, R., Kua, P. and Sadalage, P. *Building Evolutionary Architectures*. O’Reilly Media, 2nd edition, 2022. Guided incremental change and fitness functions.
- Beck, K. *Tidy First?* O’Reilly, 2023. Small, safe structural changes and when they pay for themselves.
- Tune, N. and Perrin, J.-G. *Architecture Modernization: Socio-Technical Alignment of Software, Strategy, and Structure*. Manning, 2024. Planning and governing a long modernization programme.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 18](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch18-architecture-evolution-and-economics.md): modernization and migration, architecture economics and roadmaps across systems.
- This chapter in the security trilogy: *Security Architecture Handbook*, [Chapter 23, Measuring and Evolving Security Architecture](https://github.com/cesarcastrocuba/handbook-security-architecture/blob/read/manuscript/chapters/ch23-measuring-and-evolving-security-architecture.md#sec-measuring-evolving).
- Section 23.2 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 23, Measuring and Scaling Secure Delivery](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch23-measuring-and-scaling-secure-delivery.md#sec-measuring-scaling).

---

← [22. Architecture as Code and Living Documentation](ch22-architecture-as-code.md) · [Contents](../../README.md) · [24. Socio-Technical Architecture](ch24-socio-technical-architecture.md) →
