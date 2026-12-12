← [Appendix E — Software Design Review Checklist](appendix-e-design-review-checklist.md) · [Contents](../../README.md) · [Appendix G — Standards, Guidelines and Good Practices](appendix-g-standards-guidelines.md) →

<a id="sec_app_f"></a>

# Appendix F — Templates for Software Architecture Artifacts

The templates in this appendix describe what each document should contain, what to write in each section and the quality check a reviewer applies. They are outlines, not forms to be filled completely: match the depth to the risk of the change, mark a section not applicable with the reason, and delete sections that no reader will use. Each template ends with a short example from the reference checkout. <a href="appendix-h-artifact-catalog.md#sec_app_h">Appendix H</a> lists all the artifacts of software architecture work and shows which of them have a template here.

**Where the documents live.** All the documents are kept in the repository next to the code they describe, written in a plain-text format and reviewed in the same pull requests as the code (<a href="../chapters/ch22-architecture-as-code.md#sec-docs-close-to-code">22.1</a>). Identifiers stay stable so that other documents, tests and diagrams can link to them. The Solutions Architecture Handbook provides the solution-level counterparts — high-level design, interface control document and architecture review record — which these templates refine for one component.

<a id="sec_f_1"></a>

## F.1 Component Design

A component design document describes the internal structure of one deployable component or service: what it is responsible for, how it is organized and how its qualities are achieved. It is the arc42-style overview of <a href="../chapters/ch22-architecture-as-code.md#sec-arc42">Section 22.5</a> reduced to one component.

<a id="tbl-f-1"></a>



Table F.1: Template for a component design

| Section | What to write | Quality check |
|:---|:---|:---|
| Identifier, owner and status | Component name, owning team, status and last review date | Owner is a team, not a person; review date is recent |
| Purpose and scope | The business capability served and what is explicitly out of scope | Scope matches one bounded context or a clear part of one |
| Driving characteristics | Three to five characteristics with measures and the scenario for each | Each characteristic has a number and a way to test it |
| Context | Consumers, dependencies and the contracts between them (C4 context and container level) | Every dependency names its contract and its owner |
| Internal structure | Style, layers or rings, modules and the dependency rules between them (C4 component level) | Rules are enforced in the build; the diagram is generated or checked |
| Domain model | Aggregates, their invariants, value objects and domain events | Invariants are listed and covered by unit tests |
| Data | Stores owned, system of record, read models, caches and their staleness | One owner per table; staleness stated per read model |
| Contracts provided | APIs and events published, with links to their specifications | Each contract has a specification and a compatibility policy |
| Failure behaviour | Timeouts, retries, sagas, compensations and degraded modes | Every remote call has a timeout and a stated retry layer |
| Security | Trust boundaries, threat-model summary, authorization model, sensitive data | Threats map to mitigations and tests |
| Operability | Telemetry, health signals, runbooks, deployment and rollback | Alerts link to runbooks; rollback is tested or declared impossible |
| Decisions and debt | Links to decision records and to the debt register | Significant choices have records; debt has owners |



**Example.** The Order service design states its purpose as “own the life of an order from checkout to fulfilment hand-off”, lists the six characteristics of <a href="appendix-a-worked-cases.md#tbl-a-1">Table A.1</a>, shows the structure of <a href="appendix-a-worked-cases.md#fig-a-1">Figure A.1</a>, records the five invariants of the `Order` aggregate (<a href="../chapters/ch09-tactical-domain-modeling.md#sec-tactical-worked-example">9.7</a>) and links to the Order API specification, the event schemas and eleven decision records.

<a id="sec_f_2"></a>

## F.2 Module Contract

A module contract states what a module offers to the rest of the codebase and what it promises not to change without notice. It makes the interface of <a href="../chapters/ch06-modularity.md#sec-module-interfaces">Section 6.2</a> explicit, so that boundaries can be enforced and reviewed.

<a id="tbl-f-2"></a>



Table F.2: Template for a module contract

| Section | What to write | Quality check |
|:---|:---|:---|
| Module and owner | Module name, owning team and the capability it represents | The name is a business capability, not a technical layer |
| Public operations | The operations other modules may call, with inputs, outputs and errors | Operations are coarse enough that callers need few of them |
| Published events | Events the module publishes, with their meaning and payload | Events are business facts in the module’s language |
| Views and queries | Read-only views offered to other modules | No view exposes internal tables or entities |
| Data owned | Schemas and tables owned exclusively by the module | No other module reads or writes them |
| Allowed dependencies | Modules this module may depend on, and through which interface | Matches the dependency rules in the build; acyclic |
| Stability and change policy | Which parts are stable, which are experimental, and how changes are announced | Breaking changes have a deprecation period and a migration path |
| Consistency guarantees | Which operations are transactional and which are eventually consistent | Consistency is stated per operation, not assumed |
| Tests | Contract tests that consumers rely on, and fakes for consumers’ tests | Fakes pass the same contract tests as the real module |



**Example.** The Payment module contract offers `authorize`, `capture` and `refund`; publishes `PaymentAuthorized` and `PaymentFailed`; owns the `payment` schema and attempt records; depends on no other checkout module; and guarantees that each operation is idempotent for a given `payment_attempt_id` (<a href="../chapters/ch06-modularity.md#sec-modularity-worked-example">6.6</a>). Because the contract was explicit, extracting Payment later changed only its deployment (<a href="appendix-a-worked-cases.md#sec_a_5">A.5</a>).

<a id="sec_f_3"></a>

## F.3 API Specification

An API specification describes a network interface from the consumer’s side. The machine-readable specification (<a href="../chapters/ch12-api-design.md#sec-api-specifications">12.5</a>) is the source of truth; this template lists what it and its accompanying guide must cover.

<a id="tbl-f-3"></a>



Table F.3: Template for an API specification

| Section | What to write | Quality check |
|:---|:---|:---|
| Identifier, owner, version and status | API name, owning team, major version, lifecycle status | Version policy is stated; status is current |
| Consumers and goals | Known consumers and the goals the API serves | Each goal maps to at most a few calls |
| Style | Resource, RPC, query or asynchronous, and why | Style fits the interactions; the choice is recorded |
| Resources and operations | Resources, representations, actions and their semantics | Names follow the domain language and the style guide |
| Errors | Error types, status codes and the problem-details body | Types are stable and documented; no internal codes |
| Pagination and filtering | Cursor or offset paging, limits, filters and sorting | Limits are enforced; cursors are stable |
| Idempotency and concurrency | Idempotency keys, their retention and conditional requests | All creating operations are idempotent |
| Security | Authentication, scopes, object-level rules and rate limits | Every operation lists its authorization rule |
| Compatibility and deprecation | Compatible-change rules, deprecation notice and retirement process | Breaking changes require a new version |
| Service levels | Latency and availability objectives and usage limits | Objectives are measured and published |
| Examples and test environment | Request and response examples; mock server or sandbox | Examples are validated against the specification in the build |



**Example.** The Order API specification (<a href="../chapters/ch12-api-design.md#sec-api-worked-example">12.7</a>) declares a resource-oriented style for the storefront and partners, problem-details errors, cursor pagination up to 100 items, a required `Idempotency-Key` on every `POST` stored for 24 hours, major versions in the path with six months’ notice for retirement, and per-caller rate limits. The specification is linted and compared with the previous version in every build.

<a id="sec_f_4"></a>

## F.4 Architecture Decision Record

An architecture decision record captures one significant decision with its context, alternatives and consequences (<a href="../chapters/ch22-architecture-as-code.md#sec-decision-records">22.3</a>). It is short, immutable once accepted and superseded rather than edited when the decision changes.

<a id="tbl-f-4"></a>



Table F.4: Template for an architecture decision record

| Section | What to write | Quality check |
|:---|:---|:---|
| Identifier, title and status | A stable number, a title that states the decision, and its status | Title states the choice, not the question; status reflects reality |
| Date and decision owner | When it was decided and who is accountable | Owner is accountable, not only the author |
| Context and drivers | The forces that make a decision necessary: characteristics, constraints, scenarios | Drivers trace to measurable requirements or evidence |
| Options considered | The real alternatives, including doing nothing where relevant | Rejected options are genuine, not straw men |
| Decision | The option chosen, stated in one or two sentences | Unambiguous; a reader can tell whether code complies |
| Rationale and trade-offs | Why it wins against the drivers and what is given up | At least one negative consequence is recorded |
| Consequences and follow-up | Changes required, risks, and fitness functions that protect the decision | Follow-up actions have owners |
| Revisit trigger | The event, measure or date that would reopen the decision | Trigger is concrete and observable |
| Links | Related records, superseded records, issues and code | Links resolve |



**Example.** A record titled “Publish order events through a transactional outbox” states the driver (no committed order may lose its event, and no event may describe an order that was rolled back), compares dual writes, a distributed transaction and the outbox, chooses the outbox with change data capture as relay, records the cost (a relay to operate, at-least-once delivery and idempotent consumers everywhere) and names the revisit trigger: a platform-provided transactional publish mechanism that removes the relay. Its fitness function delivers each message twice in every consumer’s build (<a href="appendix-a-worked-cases.md#sec_a_4">A.4</a>).

<a id="sec_f_5"></a>

## F.5 Quality Attribute Scenario

A quality attribute scenario states one measurable requirement on a characteristic in six parts (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-scenarios-to-tactics">3.1</a>). It is the input to tactics, fitness functions and performance tests, and it is short enough to keep in the component design.

<a id="tbl-f-5"></a>



Table F.5: Template for a quality attribute scenario

| Section | What to write | Quality check |
|:---|:---|:---|
| Identifier and characteristic | A stable identifier and the characteristic it refines | The characteristic is one of the system’s driving characteristics |
| Source and stimulus | Who or what causes the event, and the event itself | The stimulus is specific: a request, a failure, a change request |
| Artifact and environment | The part of the system affected and the conditions, such as peak load or a failed dependency | The artifact is a named component or path, not “the system” |
| Response and measure | What the system does and the number that shows it succeeded | The measure has a unit, a percentile or limit, and a window |
| Priority and rationale | Ranking against other scenarios and the business reason | Ranked; the reason names an outcome, not a preference |
| Verification | The test, production metric or review that checks it, and how often | Each scenario has at least one automated check or a reason why not |
| Linked decisions | Tactics and decision records that address it | Every high-priority scenario has at least one linked decision |



**Example.** The availability scenario of the Order service (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-tactics-worked-example">3.8</a>) names the Payment component as source, no response for up to fifteen minutes as stimulus, campaign peak at 500 order submissions per second as environment and the order-acceptance path as artifact. The response is acceptance with the order held in `PAYMENT_PENDING`, measured as p99 acknowledgment within 2 seconds, with every pending order reaching a final state within one hour of recovery. A nightly fault-injection test verifies it.

<a id="sec_f_6"></a>

## F.6 Component Threat Model

A component threat model records what can go wrong with a component’s security, what the team does about it and how each mitigation is verified (<a href="../chapters/ch18-secure-software-design.md#sec-threat-modeling">18.1</a>). It is updated with every change that adds a trust boundary, a data flow or an entry point.

<a id="tbl-f-6"></a>



Table F.6: Template for a component threat model

| Section | What to write | Quality check |
|:---|:---|:---|
| Scope and version | Component, change or feature modelled, date and participants | Scope is one component or one feature; participants include a developer |
| Assets | Data and capabilities worth protecting, with their sensitivity | Personal and payment data are listed explicitly |
| Diagram | Data flows, trust boundaries, entry points and stores | Every boundary crossing is visible; the diagram is in the repository |
| Threats | Threats found per element, with a category such as STRIDE | Threats are specific to this design, not a generic list |
| Mitigations | The control chosen for each threat, or the accepted risk and who accepted it | Accepted risks have an owner and a review date |
| Verification | The test, scan or review that proves each mitigation | Each mitigation maps to an automated check where possible |
| Abuse cases | Misuse stories added to the backlog with their acceptance criteria | Abuse cases have tests like any other story |
| Open questions | What was not modelled and why | Gaps are explicit and scheduled |



**Example.** The threat model for saved payment methods (<a href="../chapters/ch18-secure-software-design.md#sec-security-worked-example">18.8</a>) lists as assets the provider token, the last four digits kept for display and the expiry date, with no card number ever entering the retailer’s systems. One threat is information disclosure through tokens in logs and traces, mitigated by redaction that is tested in the build. A token-replay abuse case changed the design: removing a saved method now also deletes the token at the provider.

<a id="sec_f_7"></a>

## F.7 Test Strategy

A test strategy states how a component’s behaviour and qualities are verified: which kinds of test exist, at which seams, where they run and what they cost (<a href="../chapters/ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a>). It is the plan from which the test portfolio is built and reviewed.

<a id="tbl-f-7"></a>



Table F.7: Template for a test strategy

| Section | What to write | Quality check |
|:---|:---|:---|
| Scope and risks | The component, its main risks and the scenarios that must be verified | Each risk and high-priority scenario has a verifying test type |
| Seams | The ports, fakes and test doubles the design provides | Business rules can be tested without infrastructure |
| Portfolio | The test types used, from the catalogue of <a href="../chapters/ch16-testable-architecture.md#sec_16_8_1">16.8.1</a>, with their purpose and proportion | No type is included without a risk it addresses |
| Contracts | Consumer-driven contracts and schema compatibility checks | Every published API and event has a contract check |
| Quality attribute tests | Performance, resilience and security tests, with workload and pass criteria | Pass criteria come from the quality scenarios |
| Environments and stages | Which tests run on each commit, in the pipeline stages and in production | Fast feedback stage under ten minutes; slower stages stated |
| Test data | How data is created, anonymized and reset | No production personal data in non-production environments |
| Measures | Run time, flakiness, escaped defects and mutation score, and how often they are reviewed | Measures have targets and an owner |



**Example.** The Order service’s strategy (<a href="../chapters/ch16-testable-architecture.md#sec-testing-worked-example">16.9</a>) relies on unit tests around the `Order` aggregate and executable specifications for the pricing rules, component tests that start the service with its database and broker in containers and stub its neighbours, and consumer-driven contracts with its consumers. The full pipeline for the service runs in nine minutes against a ten-minute budget, and mutation testing showed that the pricing specifications detect 94 % of injected faults.

<a id="sec_f_8"></a>

## F.8 Technical Debt Register Entry

A debt register entry records one item of technical debt with its cost to the changes the business needs, so that it can be prioritized against features (<a href="../chapters/ch23-evolving-architecture.md#sec-technical-debt">23.2</a>).

<a id="tbl-f-8"></a>



Table F.8: Template for a technical debt register entry

| Section | What to write | Quality check |
|:---|:---|:---|
| Identifier, title and owner | A stable identifier, a title naming the problem and an owning team | Owner is the team that pays the interest |
| Location | Modules, files or contracts affected | Specific enough to find in the code |
| Classification | Deliberate or inadvertent, prudent or reckless; kind such as design, code, test or dependency | The classification explains how it arose |
| Interest | The recurring cost: slower changes, incidents, workarounds, with evidence such as change history | Interest is measured or estimated, not asserted |
| Principal | The effort to repay, and the approach | Repayment can be done in increments |
| Priority and trigger | Rank against other debt and the event that makes repayment urgent | Ranked by interest on planned changes |
| Linked decisions | The decision record that accepted the debt, if any, and the fitness function that prevents recurrence | Deliberate debt links to its decision |
| Status | Open, in progress, repaid or accepted, with dates | Reviewed at least quarterly |



**Example.** One of the nine high-interest items in the Order service’s register (<a href="../chapters/ch23-evolving-architecture.md#sec-evolution-worked-example">23.6</a>) was the legacy returns code: it sat at the top of the hotspot report, and lead time for returns changes was three times the service average. Its interest was measured from change history; its repayment, incremental replacement behind the existing interface with characterization tests, was funded with a quarter of the team’s capacity because marketplace returns depended on it.

<a id="sec_f_9"></a>

## F.9 Feature Specification for Spec-Driven Development

A feature specification describes the intended behaviour of a change in the language of the domain, so that people agree on intent before code is written and coding agents work from a precise reference (<a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_1">25.4.1</a>). The plan and task list derived from it are kept next to it.

<a id="tbl-f-9"></a>



Table F.9: Template for a feature specification

| Section | What to write | Quality check |
|:---|:---|:---|
| Identifier, title, owner and status | Stable identifier, feature name, accountable person and status | Status distinguishes draft, agreed and implemented |
| Problem and users | The problem, the users affected and the outcome sought | The outcome is measurable |
| Behaviour | What the system does, in domain terms, without implementation detail | No class, table or framework names |
| Acceptance scenarios | Given–when–then scenarios for the main and edge cases | Each scenario can become a test |
| Quality and constraints | Applicable quality scenarios, security and privacy rules, and project principles | Links to existing scenarios rather than restating them |
| Out of scope | What the feature deliberately does not do | Prevents agents and people from adding it |
| Open questions | Questions marked rather than guessed, with who will answer them | No implementation starts while a blocking question is open |
| Plan and tasks | Link to the plan mapping the feature onto modules, contracts and data, and to the task list | The plan names affected decision records and contracts |



**Example.** The specification for explaining pending payments to customers (<a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_7">25.4.7</a>) describes eight acceptance scenarios, states that the existing `PAYMENT_PENDING` state is reused and that refunds are out of scope, and links to a plan of nine tasks in the Ordering module.

---

← [Appendix E — Software Design Review Checklist](appendix-e-design-review-checklist.md) · [Contents](../../README.md) · [Appendix G — Standards, Guidelines and Good Practices](appendix-g-standards-guidelines.md) →
