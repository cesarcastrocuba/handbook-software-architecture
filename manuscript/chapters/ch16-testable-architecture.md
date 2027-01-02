← [15. Distributed Workflows and Resilience](ch15-distributed-workflows-resilience.md) · [Contents](../../README.md) · [17. Code Quality and Craftsmanship](ch17-code-quality.md) →

<a id="sec-testable-architecture"></a>

# 16. Testable Architecture

Testability is an architectural property. Whether a piece of behaviour can be verified quickly, reliably and in isolation is decided by where its dependencies enter, how its boundaries are drawn and which side effects it performs, long before anyone writes a test. A testable architecture gives a team fast feedback on most behaviour, confidence that components work together, and evidence that each change is safe to release. This chapter covers designing for testability through seams and boundaries, the principles of good unit tests, test-driven and outside-in development, integration and component tests, consumer-driven contract testing, executable specifications, performance testing and the complete portfolio of test types, from fault injection and security tests to synthetic and exploratory testing. <a href="ch03-quality-attribute-tactics.md#sec-modifiability-testability">Section 3.2</a> introduced testability tactics; the *Solutions Architecture Handbook* covers test strategy, environments and quality attribute testing across systems in its [Chapter 16](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch16-testing-and-quality-verification.md). This chapter covers how the internal design of one system makes its behaviour verifiable.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - Tests are slow, brittle or break on every refactoring, and the team is losing trust in them.
> - Business logic cannot be tested without a database, a broker or a running service.
> - Components work alone but fail together, or a change in one service breaks its consumers.
> - The team wants requirements and tests to describe the same behaviour in the same words.

> [!TIP]
>
> ### Key Takeaway
>
> Design so that the most important behaviour can be tested without infrastructure: keep domain logic free of side effects and reach infrastructure through ports. Test observable behaviour, not implementation; use real infrastructure where integration is the risk; replace end-to-end tests between teams with consumer-driven contracts; and express key business rules as examples that both people and the build can read.

<a id="sec-designing-testability"></a>

## 16.1 Designing for Testability: Seams and Boundaries

A design is testable when the behaviour under test can be exercised and observed without dragging in everything it depends on. Seams and boundaries make that possible. <a href="#fig-16-1">Figure 16.1</a> shows the seams of a service designed with ports and adapters.



<a id="fig-16-1"></a>

![Seams in a ports-and-adapters service and the tests that use them](../../assets/diagrams/rendered/ch16-seams.png)

*Figure 16.1: Seams in a ports-and-adapters service and the tests that use them*



<a id="sec_16_1_1"></a>

### 16.1.1 Seams

**Definition.** A seam is a place where behaviour can be changed without editing the code at that place, for example by substituting a dependency through an interface (Feathers).

**Purpose.** Seams let a test replace slow, nondeterministic or external collaborators with controlled ones, and let new code be inserted into legacy code safely.

**What it includes.** Object seams, where a dependency is passed in through a constructor or parameter behind an interface (<a href="ch02-design-principles.md#sec-dependency-management">Section 2.6</a>); module seams, where a module’s public interface can be served by a test implementation (<a href="ch06-modularity.md#sec-module-interfaces">Section 6.2</a>); configuration seams, where the composition root wires real or test implementations; and process seams, where a remote dependency is replaced by a stub server. The composition root, the one place where the object graph is assembled, is the natural home for choosing between real and test implementations.

**Why it is needed.** Code that creates its own dependencies, calls static functions with side effects or reads global state has no seams. It can only be tested together with everything it touches, which makes tests slow, fragile and rare.

<a id="sec_16_1_2"></a>

### 16.1.2 Ports and Adapters as Test Boundaries

**Definition.** In a ports-and-adapters design (<a href="ch05-domain-centric-architectures.md#sec-hexagonal-architecture">Section 5.2</a>), ports are the interfaces through which the application core talks to the outside world, and adapters implement them for specific technologies.

**Purpose.** The port is the boundary where tests substitute infrastructure, so that the core can be tested in memory and each adapter can be tested against its real technology.

**What it includes.** Driving ports, such as application services, exercised directly by tests in place of controllers or message handlers; driven ports, such as repositories, clocks and gateways to other services, replaced by in-memory fakes in core tests; adapter tests that run each driven adapter against the real database, broker or stub server (<a href="#sec-integration-component-tests">Section 16.4</a>); and contract tests for ports, a shared suite that both the fake and the real adapter must pass, so that the fake stays faithful.

**Why it is needed.** Without such a boundary, teams choose between testing logic through the database, which is slow, and mocking the database driver, which tests nothing useful. Ports give a third option: fast tests of real logic against faithful fakes.

<a id="sec_16_1_3"></a>

### 16.1.3 Controlling Time, Randomness and Concurrency

**Definition.** Controlling nondeterminism means making time, random values, identifiers and concurrency inputs to the code rather than ambient facts it reads for itself.

**Purpose.** It makes tests deterministic and lets them cover cases, such as expiry at midnight or a race between two requests, that would otherwise appear only by chance.

**What it includes.** A clock port injected into code that depends on the current time; identifier and random-number generators passed in or seeded; asynchronous work exposed through awaitable results or explicit scheduling, so tests can wait for completion rather than sleep; executors that can run tasks synchronously in tests; and deterministic simulation for complex concurrent logic, where a test controls the interleaving of operations.

**Why it is needed.** Flaky tests usually come from uncontrolled time, ordering or shared state. A test that fails one run in fifty teaches the team to ignore failures, which defeats the purpose of having tests at all.

<a id="sec_16_1_4"></a>

### 16.1.4 Functional Core and Side-Effect Isolation

**Definition.** Side-effect isolation is the design of code so that decisions are made by pure functions and side effects are performed by a thin outer layer (<a href="ch05-domain-centric-architectures.md#sec-functional-core-imperative-shell">Section 5.5</a>).

**Purpose.** Pure functions are the easiest code to test: given inputs, check outputs, with no setup or substitutes.

**What it includes.** Domain logic that takes values and returns values or decisions, such as a list of events to publish (<a href="ch09-tactical-domain-modeling.md#sec-domain-events">Section 9.5</a>); an imperative shell that loads data, calls the core and performs the resulting effects; output-based tests for the core and a few integration tests for the shell; and aggregates whose methods change in-memory state and record events, tested without any infrastructure (<a href="ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">Chapter 9</a>).

**Why it is needed.** The more logic lives in code with side effects, the more tests need substitutes, and the more those tests couple to implementation. Moving decisions into pure code moves most testing into the cheapest and most robust form.

**Example.** In the Order service, the `Order` aggregate and the pricing policies are pure: they take an order and a set of prices and return a new state and a list of events. Application services depend on ports for the order repository, the stock client, the clock and the outbox. Core tests use in-memory fakes for these ports; a shared repository contract suite runs against both the fake and the real database adapter, so the fake cannot drift. The clock port let the team test order expiry across a daylight-saving change in milliseconds.

> [!WARNING]
>
> ### Common Pitfall
>
> Interfaces for everything. Every class gets an interface “for testability”, and tests mock internal collaborators one by one. The result is brittle tests and indirection without benefit. Put seams at architectural boundaries, at ports and module interfaces, and test the code inside them as a unit of behaviour.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where the main test boundary of a component lies.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Pure core, output-based tests | Logic can be expressed as functions of inputs | Fastest and most robust; needs side-effect isolation |
> | Application service with fakes at ports | Logic coordinates several dependencies | Fast; fakes must be kept faithful with contract suites |
> | Through real infrastructure | Little logic; mostly data access or integration | Realistic; slower and needs managed test environments |

<a id="sec-unit-testing-principles"></a>

## 16.2 Unit Testing Principles

Unit tests are the largest group of tests in most systems, so their quality decides how much the test suite helps or hinders change. <a href="#fig-16-2">Figure 16.2</a> relates the properties of a good unit test to the styles that achieve them.



<a id="fig-16-2"></a>

![Properties of a good unit test and the testing styles that support them](../../assets/diagrams/rendered/ch16-unit-tests.png)

*Figure 16.2: Properties of a good unit test and the testing styles that support them*



<a id="sec_16_2_1"></a>

### 16.2.1 What a Unit Is

**Definition.** A unit test verifies a small unit of behaviour, runs quickly and runs in isolation from other tests (Khorikov). The unit is a behaviour meaningful to the domain, not necessarily a single class.

**Purpose.** A precise definition settles the long-running argument about what to isolate and keeps tests focused on behaviour.

**What it includes.** Two schools: the classical school, which isolates tests from each other and treats a cluster of classes as a unit, replacing only shared or out-of-process dependencies; and the mockist or London school, which isolates each class and replaces all its collaborators (Freeman and Pryce). Khorikov argues that the classical approach produces tests more resistant to refactoring; the mockist approach is useful for designing interactions between roles in outside-in development (<a href="#sec-tdd-outside-in">Section 16.3</a>). Whatever the school, a unit test must not share state with other tests or depend on their order.

**Why it is needed.** Teams that equate a unit with a class write one test class per production class and mock every collaborator. Their tests then break on every refactoring that moves responsibilities, which is exactly when tests are most needed.

<a id="sec_16_2_2"></a>

### 16.2.2 Properties of a Good Unit Test

**Definition.** The properties of a good unit test are the qualities that make it valuable: protection against regressions, resistance to refactoring, fast feedback and maintainability (Khorikov).

**Purpose.** They give a vocabulary for reviewing tests and for deciding which tests to keep, rewrite or delete.

**What it includes.** Protection against regressions, which grows with the amount and importance of code exercised; resistance to refactoring, the ability to keep passing when behaviour is unchanged and implementation changes, which depends on asserting outcomes rather than internal calls; fast feedback, measured in milliseconds per test; and maintainability, meaning tests that are short, readable and structured as arrange, act, assert. A test that fails without a bug, a false positive, damages trust more than a missing test.

**Why it is needed.** A large suite of low-value tests slows builds and resists change. Judging tests by these properties lets a team invest in the tests that protect it and drop those that only cost.

<a id="sec_16_2_3"></a>

### 16.2.3 Testing Styles: Output, State and Communication

**Definition.** Testing styles describe what a test checks: the output returned by the code, the state of the system after the call, or the communications the code made with its collaborators (Khorikov).

**Purpose.** Choosing the style deliberately favours the most robust checks available for each piece of code.

**What it includes.** Output-based tests for pure functions, the most robust style; state-based tests for objects such as aggregates, checking observable state after an operation; communication-based tests, with mocks, reserved for interactions that cross the application boundary and are part of observable behaviour, such as sending a message or calling an external system; and avoidance of verifying calls between internal classes, which are implementation details.

**Why it is needed.** Mocks that verify internal calls lock in the current implementation. Restricting communication-based testing to the boundary keeps tests honest about behaviour and free to let the design evolve.

<a id="sec_16_2_4"></a>

### 16.2.4 Test Doubles

**Definition.** A test double is any object that stands in for a real dependency in a test. The common kinds are dummies, stubs, spies, mocks and fakes (Meszaros, as summarized by Freeman and Pryce and by Khorikov).

**Purpose.** Naming the kinds clarifies what each double is for and prevents the overuse of mocking frameworks.

**What it includes.** Stubs, which supply inputs to the code under test and should not be verified; mocks and spies, which record outgoing interactions to verify them; fakes, which are working lightweight implementations, such as an in-memory repository; dummies, which fill parameters that are not used; and the guidance to mock only types you own, wrapping third-party APIs in your own port first, so that tests express your design rather than a library’s (Freeman and Pryce).

**Why it is needed.** Indiscriminate mocking produces tests that pass while the system is broken, because the mocks describe a dependency that does not behave that way. Choosing the right double, and owning the interface it replaces, keeps tests meaningful.

**Example.** The pricing rules of the Order service are tested with output-based tests: given an order and a price list, the expected totals. The `Order` aggregate is tested by state: after adding lines and confirming, the status and recorded events are checked. The application service test uses a fake repository and fake stock client, and verifies with a mock only that an `OrderConfirmed` message was written to the outbox port, because that message is observable behaviour. When the team later split the pricing logic into three classes, none of these tests changed.

<a id="sec_16_2_5"></a>

### 16.2.5 Property-Based and Mutation Testing

**Definition.** Property-based testing checks that a stated property holds for many generated inputs, rather than for a few hand-picked examples; when it fails, the tool shrinks the input to a minimal counterexample. Mutation testing measures the strength of a test suite by introducing small faults into the code — changing an operator, removing a call — and checking whether some test fails.

**Purpose.** Example-based tests cover the cases their authors thought of. Property-based tests explore cases the authors did not think of, and mutation testing shows which parts of the code would let a defect through undetected. Both raise confidence in the code that matters most without multiplying hand-written examples.

**What it includes.** Properties stated in domain terms: invariants that must always hold (the sum of order lines equals the total), round trips (serializing and deserializing returns the original), equivalence with a simpler model (an optimized calculation agrees with a straightforward one) and idempotency (applying a command twice equals applying it once). Generators for domain types that respect their validity rules, built once and reused (<a href="ch09-tactical-domain-modeling.md#sec_9_2_4">Section 9.2.4</a>). Mutation testing applied selectively to the core domain and to security-relevant code, where the cost of running it is justified, with the surviving mutants reviewed rather than chased to zero. And a policy that a counterexample found by a property becomes a permanent example-based regression test.

**Why it is needed.** Rules such as pricing, rounding and state transitions have large input spaces in which defects hide at boundaries nobody listed. Coverage figures do not reveal whether tests would detect a fault; mutation testing does, and it often shows that a heavily covered module is weakly tested.

**Example.** The Order service has a property that, for any generated cart and any sequence of applicable promotions, the quoted total is non-negative and equal to the sum of its lines after rounding. In its first run it found a rounding defect for three-decimal currencies combined with a percentage discount, which had passed every example test. Mutation testing of the pricing rules is run weekly.

> [!WARNING]
>
> ### Common Pitfall
>
> Testing private methods. A team exposes internal methods or uses reflection to test them directly. The tests now pin the implementation, and a refactoring that preserves behaviour breaks them. Test private logic through the public behaviour that uses it, or extract it into its own unit if it deserves one.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the default isolation style for unit tests.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Classical (isolate only shared and external dependencies) | Default for domain and application logic | Robust to refactoring; failures may point less precisely |
> | Mockist (isolate each class) | Designing role interactions outside-in | Precise design feedback; more coupling to structure |
> | Mixed by layer | Pure core plus boundary interactions | Each layer tested in its best style; needs shared conventions |

<a id="sec-tdd-outside-in"></a>

## 16.3 Test-Driven and Outside-In Development

Tests can be written after the code to check it, or before the code to drive its design. Test-driven development uses them to drive design in small steps; outside-in development starts from the behaviour users see. <a href="#fig-16-3">Figure 16.3</a> shows the two loops of outside-in work.



<a id="fig-16-3"></a>

![The outer acceptance-test loop and inner unit-test loop of outside-in development](../../assets/diagrams/rendered/ch16-outside-in.png)

*Figure 16.3: The outer acceptance-test loop and inner unit-test loop of outside-in development*



<a id="sec_16_3_1"></a>

### 16.3.1 The Test-Driven Cycle

**Definition.** Test-driven development (TDD) is a practice in which a developer writes a failing test for the next small piece of behaviour, writes the simplest code that makes it pass, and then refactors, repeating in short cycles (Beck).

**Purpose.** It produces code that is tested by construction and designed from the point of view of its callers, with refactoring built into every cycle.

**What it includes.** The red, green, refactor cycle; small steps whose size the developer adjusts to their confidence; a list of test cases to drive the next steps; triangulation, adding examples until the general solution is forced; refactoring both production and test code once tests pass; and the discipline of never writing production code without a failing test that requires it (Beck).

**Why it is needed.** Code written first and tested later is often hard to test, because nothing forced its dependencies to be explicit. TDD makes testability a property of the design from the first line.

<a id="sec_16_3_2"></a>

### 16.3.2 Outside-In and Walking Skeletons

**Definition.** Outside-in development starts each feature with an acceptance test that exercises the system from its boundary, then drives the inner objects with unit tests until the acceptance test passes (Freeman and Pryce). A walking skeleton is the thinnest end-to-end implementation that can be built, deployed and tested automatically.

**Purpose.** It keeps work focused on behaviour users need and exposes integration and deployment problems at the start of a project rather than at the end.

**What it includes.** A walking skeleton built first, with build, deployment and one end-to-end test; for each feature, a failing acceptance test at the system boundary; inner unit-test loops that discover the roles and interfaces each object needs from its neighbours, often expressed as mocked collaborators; and the acceptance test passing as the signal that the feature is done.

**Why it is needed.** Inside-out development builds well-tested components that do not fit together or do not deliver what users need. Starting from the outside keeps every unit test traceable to a behaviour someone asked for.

<a id="sec_16_3_3"></a>

### 16.3.3 Listening to the Tests

**Definition.** Listening to the tests is the practice of treating difficulty in writing a test as feedback about the design of the code under test (Freeman and Pryce).

**Purpose.** It turns test pain into design improvements instead of workarounds.

**What it includes.** Signals and their usual causes: long test setup, which suggests an object with too many dependencies; the need to mock concrete classes or static calls, which suggests a missing seam; tests that must reach into private state, which suggest a missing abstraction or query; many tests breaking for one change, which suggests duplication or tests coupled to implementation; and difficulty naming a test, which suggests unclear responsibility. The responses are design changes covered in <a href="ch02-design-principles.md#sec-design-principles">Chapter 2</a> and <a href="ch07-design-patterns.md#sec-design-patterns">Chapter 7</a>.

**Why it is needed.** Teams that fight test difficulty with more powerful mocking tools hide design problems instead of solving them. The test is often the first client of the code and the first to notice when its design is awkward.

<a id="sec_16_3_4"></a>

### 16.3.4 Applying TDD Pragmatically

**Definition.** Pragmatic application of TDD is the choice of where test-first development pays off and where other practices serve better.

**Purpose.** It keeps the practice valuable rather than dogmatic.

**What it includes.** Test-first for domain logic, business rules and bug fixes, where a failing test reproduces the defect before it is fixed; spikes, throwaway code written to learn about an unfamiliar library or approach, followed by test-driven reimplementation; characterization tests for legacy code, which record current behaviour before changing it (Feathers); and lighter approaches for user-interface layout or exploratory prototypes, where examples are hard to state in advance.

**Why it is needed.** All-or-nothing debates about TDD distract from its benefits. Using it where it gives the most design feedback and protection, and saying explicitly where it does not, keeps the team consistent.

**Example.** The rebuild of order placement began with a walking skeleton: an API endpoint that accepted an order, stored it and returned an identifier, deployed through the pipeline with one acceptance test. Each saga step was then added outside-in, starting with an acceptance test such as “an order whose stock cannot be reserved is rejected”. Defects reported in production are fixed test-first; the test that reproduces the defect is merged with the fix.

> [!WARNING]
>
> ### Common Pitfall
>
> Writing tests that cannot fail. Tests are added after the code and pass on the first run, including some that assert nothing useful. Watch every new test fail at least once, either by writing it first or by temporarily breaking the code, to prove that it can detect a defect.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how tests and production code are developed together.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Test-driven, inside-out | Domain logic with clear rules | Strong unit design; integration discovered later |
> | Outside-in with acceptance tests | New features with clear user-visible behaviour | Work tied to behaviour; more test layers to maintain |
> | Test after, with review of test quality | Exploratory or layout work | Faster start; tests may miss design feedback |

<a id="sec-integration-component-tests"></a>

## 16.4 Integration and Component Tests

Unit tests prove that logic is right; they cannot prove that it works with a real database, broker or framework. Integration and component tests cover that risk, at higher cost per test. <a href="#fig-16-4">Figure 16.4</a> shows the test scopes in one service.



<a id="fig-16-4"></a>

![Test scopes for one service: unit, adapter integration, component and end-to-end](../../assets/diagrams/rendered/ch16-scopes.png)

*Figure 16.4: Test scopes for one service: unit, adapter integration, component and end-to-end*



<a id="sec_16_4_1"></a>

### 16.4.1 Integration Tests for Adapters

**Definition.** An adapter integration test verifies one adapter against the real technology it adapts, such as a repository against a real database or a message publisher against a real broker.

**Purpose.** It catches the defects that fakes cannot: mapping errors, query mistakes, transaction behaviour, serialization and configuration.

**What it includes.** Real instances of databases and brokers started for the test, commonly in containers, with the same engine and version as production; schema migrations applied as in deployment (<a href="ch10-data-design.md#sec-schema-evolution">Section 10.7</a> and <a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); a small number of tests per adapter, covering the port’s contract; test data created by each test and isolated by transaction rollback, unique identifiers or per-test schemas; and the shared port contract suite run against the adapter (<a href="#sec-designing-testability">Section 16.1</a>).

**Why it is needed.** In-memory substitutes for databases differ from production engines in subtle ways, from transaction isolation to SQL dialect. Tests against the real engine find those differences before customers do.

<a id="sec_16_4_2"></a>

### 16.4.2 Component Tests

**Definition.** A component test exercises a whole deployable component through its public interfaces, with its own infrastructure real or close to real and its external dependencies replaced by stubs.

**Purpose.** It verifies that the component as built, configured and wired works, without depending on other teams’ services being available.

**What it includes.** The component started in process or as its built artifact; its own database and broker in containers; stub servers or fake message producers for other components and external services; tests through the public API and message interfaces, asserting responses, stored state and published messages; and scenarios for failures of dependencies, such as timeouts and errors, which are hard to produce against real services (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>).

**Why it is needed.** Many defects live in wiring: dependency injection, configuration, serialization, security filters and middleware. Unit tests skip them; end-to-end tests find them late and ambiguously. Component tests find them in the team’s own pipeline.

<a id="sec_16_4_3"></a>

### 16.4.3 End-to-End Tests and the Test Portfolio

**Definition.** An end-to-end test exercises several deployed components together through a user-facing interface. The test portfolio is the mix of test types a system uses and how many of each.

**Purpose.** A deliberate portfolio puts most checks where they are fast and precise and keeps a few broad tests for confidence in the assembled system.

**What it includes.** Many unit tests, fewer integration and component tests, and few end-to-end tests, the shape known as the test pyramid; alternative shapes, such as a larger integration layer for components with little logic; end-to-end tests limited to critical journeys, such as placing an order; production checks such as synthetic monitoring as a complement (<a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a>); and measures of the portfolio, such as run time, flakiness and escaped defects, reviewed regularly. The *Solutions Architecture Handbook* covers environments and test strategy across systems in Sections [16.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch16-testing-and-quality-verification.md#sec_16_1) and [16.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch16-testing-and-quality-verification.md#sec_16_2).

**Why it is needed.** Large end-to-end suites are slow, flaky and expensive to diagnose, and they couple every team’s release to every other’s. Keeping them small forces most verification into tests each team owns and runs quickly.

<a id="sec_16_4_4"></a>

### 16.4.4 Test Data and Environments

**Definition.** Test data management is the creation, isolation and disposal of the data tests depend on. Test environments are the runtime setups in which tests above the unit level run.

**Purpose.** Reliable, independent data and reproducible environments keep tests repeatable and allow them to run in parallel.

**What it includes.** Test data builders and object mothers that create valid objects with defaults and let tests state only what matters; data created by the test rather than shared fixtures; synthetic or anonymized data instead of copies of production personal data (<a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a>); ephemeral environments created per pipeline run or per branch from code (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>); and the same configuration mechanisms as production, so that environment differences are explicit (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>).

**Why it is needed.** Shared, long-lived test data is the main source of interference between tests and of “works on my machine” failures. Tests that own their data and run in reproducible environments fail only when something is actually wrong.

The three kinds of test above unit level differ in scope, speed and what they replace.

<a id="tbl-16-1"></a>



Table 16.1: Tests above unit level compared

| Test | Scope | Real dependencies | Speed | Main use |
|:---|:---|:---|:---|:---|
| Adapter integration | One adapter | The technology it adapts | Seconds | Mappings, queries, protocol details |
| Component | One deployable component | Its own infrastructure | Seconds to minutes | Behaviour through public interfaces |
| End-to-end | Several deployed components | All of them | Minutes | A few critical user journeys |



**Example.** The Order service has about 1,400 unit tests running in eight seconds, 60 adapter tests against a containerized database and broker, and 45 component tests that start the service with stub servers for Inventory and Payment and assert on API responses, stored orders and outbox messages. Component tests include Inventory timeouts and Payment rejections. Three end-to-end tests cover placing, cancelling and returning an order in a pre-production environment.

<a id="sec_16_4_5"></a>

### 16.4.5 Keeping the Suite Fast and Reliable

**Definition.** Suite health is the speed and reliability of the test suite as a whole: how long a developer waits for feedback, and how often a test fails for a reason unrelated to the change being tested. A flaky test is one that passes and fails on the same code.

**Purpose.** A test suite only shapes behaviour if developers run it and trust its result. Slow suites are skipped locally and batched in CI; flaky suites teach teams to rerun until green, at which point a real failure is indistinguishable from noise.

**What it includes.** A target for feedback time at each level — for example, the unit and component suites under five minutes on a developer machine, the whole pipeline under fifteen — and a regular check against it. Parallel execution with isolated test data, so that tests do not depend on order or shared state (<a href="#sec_16_4_4">Section 16.4.4</a>). Removal of the usual causes of flakiness: fixed sleeps replaced by bounded waits on conditions, real clocks replaced by controlled ones (<a href="#sec_16_1_3">Section 16.1.3</a>), shared environments replaced by containers started per run. A flaky-test policy: a test that fails intermittently is fixed or removed within a set time, with an owner, and quarantine is temporary and visible rather than a place where tests go to be forgotten. Test impact analysis or build caching, so that a change runs the tests it can affect first. And metrics — suite duration, flaky-failure rate and the share of failures that found real defects — reviewed with the same attention as production metrics.

**Why it is needed.** Suites decay like code. Each slow or flaky test seems tolerable on its own, but together they push feedback from minutes to hours and erode trust until failures are ignored. The cost appears as escaped defects and as releases batched to amortize the slow pipeline.

**Example.** The Order service team set a ten-minute budget for its pipeline. When it rose to fourteen minutes, a review found that two component tests started their own broker containers; sharing one container per test run and isolating topics by test restored the budget. The team’s flaky-test policy allows a quarantined test to stay in quarantine for at most five working days.

> [!WARNING]
>
> ### Common Pitfall
>
> The ice-cream cone. Most verification is done by slow end-to-end user-interface tests, with few unit tests underneath. Every failure takes hours to diagnose, and the suite is rerun until it passes. Push each check down to the lowest level that can detect the defect.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where to verify a component’s integration with its infrastructure and neighbours.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Adapter integration tests | Mapping and query logic are the main risk | Precise and fairly fast; one adapter at a time |
> | Component tests with stubs | Wiring and failure handling are the main risk | Team-owned confidence; stubs must match reality (<a href="#sec-contract-testing">Section 16.5</a>) |
> | End-to-end tests | Critical journeys across teams | Highest realism; slow, flaky and shared |

<a id="sec-contract-testing"></a>

## 16.5 Consumer-Driven Contract Testing

When components are built by different teams, the most dangerous defects are changes that one team makes and another team’s code does not expect. Contract tests catch them in the build without end-to-end environments. <a href="#fig-16-5">Figure 16.5</a> shows the flow of a consumer-driven contract.



<a id="fig-16-5"></a>

![Consumer-driven contract testing between a consumer and a provider](../../assets/diagrams/rendered/ch16-contracts.png)

*Figure 16.5: Consumer-driven contract testing between a consumer and a provider*



<a id="sec_16_5_1"></a>

### 16.5.1 Contracts and Who Owns Them

**Definition.** A contract test verifies that a provider and a consumer agree on the interface between them. In consumer-driven contract testing, each consumer states the parts of the interface it relies on, and the provider verifies that it meets all consumers’ expectations.

**Purpose.** It lets providers change freely everything that no consumer uses, and know exactly which consumer breaks when they change something that one does.

**What it includes.** Consumer-defined expectations, such as requests and the fields of responses they read, or the messages and fields they consume (<a href="ch14-messaging-events.md#sec-event-schemas">Section 14.5</a>); provider verification run in the provider’s build; a broker or shared store for contracts with version and environment information; and provider-driven alternatives, where the provider publishes a specification (<a href="ch12-api-design.md#sec-api-specifications">Section 12.5</a>) and consumers test against it, which suits public APIs with unknown consumers.

**Why it is needed.** Specifications describe what a provider offers, not what consumers depend on. A field that the specification marks optional may be the one every consumer reads. Consumer contracts make real dependencies visible.

<a id="sec_16_5_2"></a>

### 16.5.2 Writing Consumer Contracts

**Definition.** Writing a consumer contract means expressing, in the consumer’s tests, the interactions it needs from the provider and generating from them a contract the provider can verify.

**Purpose.** It ties the contract to code that actually uses the provider, so that the contract cannot drift from the consumer’s real needs.

**What it includes.** Consumer tests run against a mock provider generated from the expected interactions; matching rules that check types and formats rather than exact values where values vary; minimal expectations, only the fields the consumer reads; provider states that name the preconditions an interaction needs, such as “an order exists”; and contracts for asynchronous messages as well as request–response calls.

**Why it is needed.** Contracts that over-specify, for example by asserting entire response bodies, break on changes the consumer would not notice and teach providers to ignore contract failures. Minimal contracts fail only when it matters.

<a id="sec_16_5_3"></a>

### 16.5.3 Provider Verification and Deployment Safety

**Definition.** Provider verification replays each consumer’s contract against the real provider and reports which consumer versions it satisfies. Deployment safety checks use those results to decide whether a version can be released to an environment.

**Purpose.** It replaces “deploy and see” with a build-time answer to “will this change break anyone in production?”

**What it includes.** Verification in the provider’s pipeline against the contracts of consumer versions in each environment; set-up hooks for provider states, usually with the provider’s real logic and test data; recorded results per provider and consumer version; a deployment gate that asks whether the version to be deployed is compatible with the versions already in the target environment; and notifications when a consumer publishes a contract that the current provider does not satisfy.

**Why it is needed.** Contract tests that run but do not gate deployment are advice. Connected to the deployment pipeline, they make independent release of components safe (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>).

<a id="sec_16_5_4"></a>

### 16.5.4 Limits of Contract Testing

**Definition.** The limits of contract testing are the classes of defect it does not detect and the conditions under which it is not worth its cost.

**Purpose.** Knowing them keeps contract tests in their place in the portfolio.

**What it includes.** Contracts verify structure and selected values, not full business behaviour, which the provider’s own tests must cover; they do not check performance, security or availability; they need consumers who maintain them, so they fit internal APIs and events between cooperating teams better than public APIs; and they add tooling and a broker to operate. Semantic changes, such as a field whose meaning changes while its type stays the same, are caught only if consumers assert on values that reveal them.

**Why it is needed.** Contract testing oversold as a replacement for all integration testing leaves gaps; dismissed as too much effort, it leaves teams with shared end-to-end environments. Used for what it does well, it removes most cross-team integration surprises.

**Example.** The web BFF publishes contracts for the Order API calls it makes: placing an order and reading its status, with the six response fields it uses. Loyalty publishes a message contract for `order.confirmed.v1`. Ordering’s pipeline verifies both before every deployment. When Ordering renamed an internal field and reorganized its response, verification passed because no consumer read the old shape; when a developer changed `total` from gross to net, Loyalty’s contract, which asserts a gross example, failed in the build.

> [!WARNING]
>
> ### Common Pitfall
>
> Contracts written by the provider for the consumer. The provider team writes “consumer” contracts to satisfy a process, and they describe what the provider returns, not what consumers need. Contracts must come from consumer code, or they verify nothing the specification did not already say.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how compatibility between components is verified.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Consumer-driven contracts | Known internal consumers and independent deployments | Precise compatibility checks; consumers maintain contracts |
> | Provider specification with compatibility checks | Public or many unknown consumers | Scales to any consumer; misses what consumers actually use |
> | Shared end-to-end environment | Few components released together | Realistic; slow, flaky and couples releases |

<a id="sec-executable-specifications"></a>

## 16.6 Executable Specifications (BDD)

Business rules are often specified in one place, implemented in another and tested in a third. Behaviour- driven development (BDD) and specification by example bring them together as concrete examples that people agree on and the build executes. <a href="#fig-16-6">Figure 16.6</a> shows the flow from conversation to automated specification.



<a id="fig-16-6"></a>

![From examples agreed in conversation to executable specifications in the build](../../assets/diagrams/rendered/ch16-bdd.png)

*Figure 16.6: From examples agreed in conversation to executable specifications in the build*



<a id="sec_16_6_1"></a>

### 16.6.1 Specifying with Concrete Examples

**Definition.** Specification by example is the practice of describing required behaviour through concrete examples, agreed by business, development and testing roles, that serve as both requirements and acceptance tests (Smart; Nicieja).

**Purpose.** Concrete examples expose misunderstandings and missing rules that abstract requirements hide.

**What it includes.** Collaborative sessions where people with different perspectives discuss a story and derive rules and examples; example mapping, which arranges a story, its rules, examples for each rule and open questions; key examples, a small set that illustrates each rule and its boundaries; and the use of the ubiquitous language (<a href="ch08-strategic-ddd.md#sec-ubiquitous-language">Section 8.2</a>), so that examples read in the domain’s terms.

**Why it is needed.** “Customers get free shipping on large orders” leaves the threshold, the currency and the treatment of discounts open. The example “an order of 49.99 after discount pays shipping; an order of 50.00 does not” settles them before code is written.

<a id="sec_16_6_2"></a>

### 16.6.2 Gherkin and Structured Scenarios

**Definition.** Gherkin is a structured, plain-language format for writing examples as scenarios with given, when and then steps, readable by people and parsed by test tools.

**Purpose.** A shared format lets the same text serve as documentation and as input to automation.

**What it includes.** Features grouping related scenarios; scenarios with a given context, a when action and then outcomes; scenario outlines with tables of examples; declarative steps that describe business intent rather than user-interface actions; a small number of scenarios per rule; and living documentation generated from the specifications and their latest results (Smart). Gherkin is one labelled example; examples in tables or in ordinary test code serve the same purpose when business readers are comfortable with them.

**Why it is needed.** Scenarios written as click-by-click scripts are long, brittle and unreadable to the business. Declarative scenarios survive user-interface changes and stay meaningful to the people who agreed them.

<a id="sec_16_6_3"></a>

### 16.6.3 Automating Specifications at the Right Level

**Definition.** Automating a specification means binding its steps to code that exercises the system, at the lowest level that can demonstrate the behaviour.

**Purpose.** It keeps executable specifications fast and reliable while preserving their readability.

**What it includes.** Step definitions that call application services or domain objects for business rules, rather than driving the user interface; a small number of specifications that run through the API or user interface for critical journeys; a layer of domain-oriented test helpers between steps and the system, so that a change in the interface changes one helper and not many steps; and the same test data practices as other tests (<a href="#sec-integration-component-tests">Section 16.4</a>).

**Why it is needed.** If every scenario runs through the browser, the specification suite becomes the slowest and flakiest part of the build, and teams stop maintaining it. Binding most scenarios below the user interface keeps them affordable.

<a id="sec_16_6_4"></a>

### 16.6.4 Keeping Specifications Alive

**Definition.** Keeping specifications alive means maintaining them as the authoritative description of behaviour, changed together with the code and reviewed by the people who own the rules.

**Purpose.** It prevents executable specifications from decaying into another test suite that nobody but developers reads.

**What it includes.** Specifications stored with the code and changed in the same pull request as the behaviour; business review of changed specifications; published living documentation with results; regular pruning of redundant or obsolete scenarios; and ownership by the team that owns the bounded context, so that each specification speaks one context’s language (<a href="ch08-strategic-ddd.md#sec-strategic-ddd">Chapter 8</a>).

**Why it is needed.** BDD adopted only as a test syntax adds a layer of indirection without the benefit of shared understanding. The value comes from the conversation and from specifications people still trust.

**Example.** Free-shipping and loyalty-discount rules for the checkout were agreed in an example-mapping session with the product owner and a tester, producing twelve key examples and two questions that changed the rules. The examples are kept as scenario outlines bound to Ordering’s pricing application service, run in under a second, and are published as living documentation that the product owner reviews when rules change.

> [!WARNING]
>
> ### Common Pitfall
>
> BDD without the conversation. Developers write Gherkin scenarios alone, after the code, in user-interface terms. Nobody else reads them, and they run slowly through the browser. Start with examples agreed with the business, and automate them at the level of the rule.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how business rules are specified and verified.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Executable specifications in a plain-language format | Business readers review rules regularly | Shared understanding and living documentation; tooling layer to maintain |
> | Examples in ordinary test code | Technical readers only, or simple rules | Less tooling; less visible to the business |
> | Separate requirements and tests | Rules are stable and rarely discussed | Familiar; documents and tests drift apart |

<a id="sec-performance-testing"></a>

## 16.7 Performance Testing

Performance claims need evidence, and evidence comes from tests with realistic load, data and environments, run often enough to catch regressions. <a href="#fig-16-7">Figure 16.7</a> shows the kinds of performance test and where they run.



<a id="fig-16-7"></a>

![Kinds of performance test and where each runs](../../assets/diagrams/rendered/ch16-perf-testing.png)

*Figure 16.7: Kinds of performance test and where each runs*



<a id="sec_16_7_1"></a>

### 16.7.1 Kinds of Performance Test

**Definition.** Performance tests measure a system’s responsiveness, throughput and resource use under defined load. Their kinds differ in the load profile and the question they answer (Molyneaux).

**Purpose.** Choosing the right kind of test answers the right question, such as “do we meet the objective at peak?” or “what breaks first?”.

**What it includes.** Load tests at expected peak to verify objectives; stress tests beyond peak to find the breaking point and observe failure behaviour; soak tests at sustained load over hours to reveal leaks and degradation; spike tests with sudden bursts to check elasticity and load shedding (<a href="ch15-distributed-workflows-resilience.md#sec-bulkheads-backpressure">Section 15.5</a>); scalability tests that add capacity to confirm that throughput grows; and micro-benchmarks for hot code paths, interpreted with care because they omit the rest of the system.

**Why it is needed.** A system that passes a load test may still leak memory over a weekend or collapse under a flash sale. Each kind of test reveals a different failure.

<a id="sec_16_7_2"></a>

### 16.7.2 Workload Modeling and Test Data

**Definition.** Workload modeling defines the mix, rate and pattern of operations a test generates, based on how real users and systems use the component.

**Purpose.** It makes test results representative of production behaviour.

**What it includes.** Operation mixes derived from production telemetry, such as eighty percent browsing, fifteen percent basket changes and five percent checkouts; arrival patterns, including bursts and daily cycles; open workload models, where requests arrive at a set rate regardless of response times, which reveal queueing that closed models hide; realistic data volumes and distributions, including large customers and hot products; think times and session behaviour for user-facing flows; and synthetic data in place of production personal data (<a href="ch18-secure-software-design.md#sec-secrets-crypto">Section 18.5</a>).

**Why it is needed.** Tests that hammer one endpoint with identical requests measure the cache, not the system. Realistic workloads find the contention and data-dependent slowdowns that users will hit.

<a id="sec_16_7_3"></a>

### 16.7.3 Continuous Performance Testing

**Definition.** Continuous performance testing runs performance checks automatically as part of the delivery pipeline and compares results with baselines.

**Purpose.** It catches regressions at the change that introduced them, rather than weeks later in a pre-release test.

**What it includes.** Short performance tests on each merge for critical operations, with thresholds on latency percentiles and resource use; longer load and soak tests nightly or before release in a production-like environment; baselines and trend charts, with alerts on significant changes; budgets from <a href="ch19-performance-concurrency.md#sec-latency-throughput">Section 19.1</a> as test thresholds; stable test environments with controlled noise; and analysis with the same telemetry used in production (<a href="ch20-observability-operability.md#sec-instrumentation">Section 20.1</a>).

**Why it is needed.** A ten percent regression per release is hard to notice and impossible to attribute after five releases. Measured per change, it is obvious and cheap to fix.

<a id="sec_16_7_4"></a>

### 16.7.4 Testing in Production

**Definition.** Testing in production uses carefully controlled techniques to verify performance with real infrastructure and traffic.

**Purpose.** It verifies behaviour that no test environment can reproduce, such as real traffic patterns, data distributions and dependency behaviour.

**What it includes.** Progressive delivery with performance comparisons between old and new versions (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); shadow traffic, where copies of real requests are sent to a new version without affecting users; synthetic transactions that exercise key journeys continuously; load tests in production at quiet times with test data that is clearly marked and isolated; and safeguards such as kill switches and limits.

**Why it is needed.** Test environments differ from production in size, data and neighbours. Some performance risks can only be retired with production evidence, and controlled techniques obtain it safely.

**Example.** Ordering’s pipeline runs a five-minute load test of order placement on every merge, failing if the p99 exceeds its budget by more than ten percent of the baseline. A nightly test runs the workload mix observed on the last peak day, at one and a half times its rate, for two hours. Before the annual sale, a stress test at three times peak confirmed that load shedding protected order placement and showed that the next bottleneck would be the stock database.

> [!WARNING]
>
> ### Common Pitfall
>
> One performance test before launch. The team runs a load test a week before release, finds a major problem, and has no time to fix it properly. Test performance continuously from the walking skeleton onwards, and keep the results as baselines.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide when performance is verified.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Per-change automated checks | Critical operations with stable environments | Catches regressions early; needs low-noise environments |
> | Scheduled load and soak tests | Peak readiness and long-running behaviour | Realistic; feedback delayed by hours or days |
> | Production comparison and shadow traffic | Risks test environments cannot reproduce | Real evidence; needs safeguards and mature delivery |

<a id="sec-test-portfolio"></a>

## 16.8 The Complete Test Portfolio

The previous sections covered the tests that most shape a component’s design. A complete test architecture also includes tests aimed at specific risks: failure, attack, structural erosion, visual regression, broken deployments and behaviour nobody thought to specify. Choosing among them is a matter of risk, not of completeness for its own sake. <a href="#fig-16-8">Figure 16.8</a> places each kind of test by the scope it covers and the stage at which it runs.



<a id="fig-16-8"></a>

![The test portfolio by scope and stage: from the editor to production](../../assets/diagrams/rendered/ch16-portfolio.png)

*Figure 16.8: The test portfolio by scope and stage: from the editor to production*



<a id="sec_16_8_1"></a>

### 16.8.1 A Catalogue of Test Types

**Definition.** A test catalogue is the list of test types a team uses, each with the risk it addresses, the scope it covers, where it runs and who owns it.

**Purpose.** It makes the test architecture explicit, so that gaps and duplications are visible and each kind of test is chosen for a reason.

**What it includes.** <a href="#tbl-16-2">Table 16.2</a> lists the test types used across this handbook, with the risk each addresses and the section that covers it. A team selects from it by risk: a payment component needs fault-injection and security tests; a public web client needs accessibility and visual tests; a library with many consumers needs compatibility tests more than end-to-end ones.

<a id="tbl-16-2"></a>



Table 16.2: Test types, the risks they address and where they are covered

| Test type | Risk it addresses | Covered in |
|:---|:---|:---|
| Unit, property-based and mutation tests | Wrong business rules; weak tests | <a href="#sec-unit-testing-principles">16.2</a> |
| Acceptance and executable specifications | Building the wrong behaviour | <a href="#sec-tdd-outside-in">16.3</a>, <a href="#sec-executable-specifications">16.6</a> |
| Adapter integration tests | Wrong use of databases, brokers and libraries | <a href="#sec-integration-component-tests">16.4</a> |
| Component tests | A component failing as a whole | <a href="#sec-integration-component-tests">16.4</a> |
| Consumer-driven contract tests | Breaking a consumer | <a href="#sec-contract-testing">16.5</a>, <a href="ch14-messaging-events.md#sec_14_5_4">14.5.4</a> |
| End-to-end journeys | Broken critical paths across components | <a href="#sec-integration-component-tests">16.4</a> |
| Load, stress, soak and spike tests | Missed performance objectives | <a href="#sec-performance-testing">16.7</a> |
| Fault-injection and resilience tests | Unsafe behaviour when dependencies fail | <a href="#sec_16_8_2">16.8.2</a>, <a href="ch15-distributed-workflows-resilience.md#sec-resilience-worked-example">15.7</a> |
| Security tests (static, composition, dynamic, fuzzing, penetration) | Exploitable weaknesses | <a href="#sec_16_8_3">16.8.3</a>, <a href="ch18-secure-software-design.md#sec-verification-standards">18.7</a> |
| Approval, snapshot and visual tests | Unintended changes to output or appearance | <a href="#sec_16_8_4">16.8.4</a> |
| Accessibility tests | Exclusion of users with disabilities | <a href="ch13-front-end-architecture.md#sec-front-end-performance">13.7</a> |
| Architecture tests and fitness functions | Erosion of structure and characteristics | <a href="ch03-quality-attribute-tactics.md#sec-fitness-functions">3.7</a>, <a href="ch06-modularity.md#sec-enforcing-boundaries">6.3</a>, <a href="#sec_16_8_6">16.8.6</a>, <a href="ch17-code-quality.md#sec_17_4_2">17.4.2</a> |
| Migration and compatibility tests | Failed schema or version upgrades | <a href="ch10-data-design.md#sec-schema-evolution">10.7</a>, <a href="ch21-designing-for-deployment.md#sec_21_2_4">21.2.4</a> |
| Telemetry contract tests | Broken dashboards and alerts; leaked data | <a href="ch20-observability-operability.md#sec_20_5_2">20.5.2</a> |
| Smoke and synthetic tests | A broken deployment or a failing journey in production | <a href="#sec_16_8_5">16.8.5</a> |
| Exploratory testing | Problems nobody specified | <a href="#sec_16_8_5">16.8.5</a> |



**Why it is needed.** Teams tend to accumulate tests of the kinds they already know and to miss whole categories, such as resilience or accessibility, until an incident exposes them. A catalogue turns “do we have enough tests?” into a set of specific questions about risks.

<a id="sec_16_8_2"></a>

### 16.8.2 Fault-Injection and Resilience Tests

**Definition.** Fault-injection tests deliberately introduce failures, such as latency, errors, crashes or lost messages, into a component’s dependencies or its own processes and check that it behaves as designed.

**Purpose.** They verify the timeouts, retries, circuit breakers, compensations and idempotency that resilience depends on (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>), which ordinary tests never exercise because dependencies in tests always answer.

**What it includes.** Component tests with stub servers that return errors, delay responses or drop connections; tests that kill the process between two steps of a saga or between writing an outbox row and publishing it; duplicate and reordered message deliveries (<a href="ch14-messaging-events.md#sec_14_1_5">Section 14.1.5</a>); assertions on invariants rather than on logs, such as “no payment attempt produced two charges”; experiments in pre-production with the real platform, and in production only with a limited blast radius and an abort condition; and each experiment linked to the failure scenario it verifies.

**Why it is needed.** Resilience mechanisms that are never exercised are often misconfigured: a timeout longer than the caller’s deadline, a retry that creates a new idempotency key, a compensation that was never run. These defects surface during real incidents, when they do the most harm.

<a id="sec_16_8_3"></a>

### 16.8.3 Security Tests in the Test Architecture

**Definition.** Security tests are the automated and manual checks that look for exploitable weaknesses in code, dependencies and running components.

**Purpose.** Placing them in the test architecture makes security evidence a by-product of every change, as <a href="ch18-secure-software-design.md#sec-verification-standards">Section 18.7</a> recommends, rather than an annual event.

**What it includes.** Static analysis of the code on every change (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); software composition analysis of dependencies against vulnerability databases (<a href="ch18-secure-software-design.md#sec-supply-chain">Section 18.6</a>); generated negative access-control tests for every operation (<a href="ch18-secure-software-design.md#sec_18_4_3">Section 18.4.3</a>); fuzz testing of parsers and input-handling code with generated malformed input, run on a schedule because it is open-ended; authenticated dynamic scans of running components in a test environment; and penetration tests before major releases and periodically, whose findings become regression tests.

**Why it is needed.** Security defects are rarely found by functional tests, which use valid input and authorized users. A test architecture without negative and adversarial tests checks only that the system works for people who use it as intended.

<a id="sec_16_8_4"></a>

### 16.8.4 Approval, Snapshot and Visual Tests

**Definition.** Approval tests, also called snapshot tests, compare a complex output, such as a document, a report or a rendered component, with a previously approved version. Visual regression tests do the same for screenshots of a user interface.

**Purpose.** They protect outputs that are tedious to assert field by field and make every change to them a visible, reviewed decision.

**What it includes.** Approved outputs stored with the code and reviewed in pull requests when they change; outputs normalized before comparison, removing timestamps, identifiers and other values that change on every run; small, focused snapshots rather than whole pages; visual tests of design-system components in a fixed browser and viewport; and a rule that a snapshot is updated only after a person has looked at the difference.

**Why it is needed.** Without such tests, changes to invoices, emails, exports or screens are found by customers. Used carelessly, snapshots become a rubber stamp: large snapshots that are updated automatically whenever they differ test nothing.

<a id="sec_16_8_5"></a>

### 16.8.5 Smoke, Synthetic and Exploratory Testing

**Definition.** Smoke tests check, right after a deployment, that a component starts and its critical paths respond. Synthetic tests run scripted user journeys against production continuously. Exploratory testing is skilled, time-boxed manual investigation of a feature to find problems that nobody specified.

**Purpose.** Smoke and synthetic tests catch failures that only exist in the deployed system, such as wrong configuration or an expired certificate; exploratory testing finds the surprises that scripted tests, by definition, cannot.

**What it includes.** A small smoke suite run by the pipeline after each deployment and before traffic is shifted, as a gate for progressive delivery (<a href="ch21-designing-for-deployment.md#sec_21_5_3">Section 21.5.3</a>); synthetic journeys, such as placing a test order with a test payment method, every few minutes from outside the system, with their own objectives and alerts (<a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a>); test data and accounts that are clearly marked and excluded from business reporting; and exploratory sessions with a charter, a time box and notes, run for each significant feature by people who did not build it, whose findings become automated tests where they reveal a rule.

**Why it is needed.** A component can pass every test in the pipeline and still fail in production because of something outside the code. And automated tests only check what someone thought to check; the rest is found by exploring or by users.

**Example.** The Order service’s test catalogue lists all sixteen types of <a href="#tbl-16-2">Table 16.2</a> with an owner and a stage. Fault-injection tests run nightly in pre-production and cover each failure scenario of <a href="ch15-distributed-workflows-resilience.md#sec-resilience-worked-example">Section 15.7</a>. Fuzz tests of the request parser run weekly and found two crashes on deeply nested input in their first month, fixed by the shared parsing limits of <a href="ch18-secure-software-design.md#sec_18_3_4">Section 18.3.4</a>. Approval tests protect the order confirmation email and the finance export. After each canary step, a smoke suite places and cancels a test order; in production, a synthetic journey does the same every five minutes. A two-hour exploratory session on the gift-card feature found that a card could be redeemed twice by submitting two tabs at once, which became a property-based test of the balance rules.

<a id="sec_16_8_6"></a>

### 16.8.6 Architecture Tests

**Definition.** Architecture tests are automated tests that check the structure of the code against the architecture’s rules: allowed dependencies between layers and modules, absence of cycles, naming and placement conventions, and the use of public interfaces only. They are the most common kind of architecture fitness function (<a href="ch03-quality-attribute-tactics.md#sec-fitness-functions">Section 3.7</a>).

**Purpose.** They make structural decisions part of the test suite, so that a change that breaks a boundary fails in the build like a change that breaks a business rule, whoever or whatever wrote it.

**What it includes.** Layer and dependency-rule tests, such as “classes in `domain` do not depend on adapters or frameworks” (<a href="ch05-domain-centric-architectures.md#sec-dependency-rule">Section 5.1</a>); module boundary tests that allow access only through each module’s public interface (<a href="ch06-modularity.md#sec-enforcing-boundaries">Section 6.3</a>); cycle tests between packages and modules (<a href="ch02-design-principles.md#sec-component-principles">Section 2.5</a>); convention tests, such as “every use case has a test” or “repositories are interfaces in the domain and implementations in adapters”; dependency allow lists for third-party libraries per module (<a href="ch18-secure-software-design.md#sec_18_6_1">Section 18.6.1</a>); API and event compatibility checks that compare a contract with its previous version (Sections <a href="ch12-api-design.md#sec-api-evolution">12.4</a> and <a href="ch14-messaging-events.md#sec-event-schemas">14.5</a>); and characteristic-based fitness functions, such as a latency or complexity limit, where they can run in the pipeline (<a href="ch17-code-quality.md#sec-code-design-metrics">Section 17.5</a>). Architecture tests are written with the library for the platform that expresses such rules as ordinary unit tests — ArchUnit for Java and its ports for other platforms are labelled examples — or with dependency-analysis tools run in the build. They are introduced with a baseline of existing violations that may only shrink (<a href="ch17-code-quality.md#sec_17_4_5">Section 17.4.5</a>), and their failure messages name the rule, the violation and the preferred alternative, which also guides coding agents (<a href="ch25-ai-in-software-architecture.md#sec_25_5_1">Section 25.5.1</a>).

**Why it is needed.** Architecture erodes through many small, individually reasonable changes that reviewers do not notice. Architecture tests run on every change and do not tire, so the structure described in the design remains the structure of the code.

**Example.** The Order service has fourteen architecture tests in a dedicated test module. They check that the domain packages of each bounded context import nothing from adapters, frameworks or other contexts; that modules communicate only through their public interfaces and published events; that there are no cycles between modules; that only the Payment module’s adapters import the payment provider’s client library; and that the Order API and event schemas remain backward compatible with the last release. When the tests were introduced they found eleven violations, recorded as a baseline that reached zero within two quarters (<a href="ch17-code-quality.md#sec-code-quality-worked-example">Section 17.7</a>).

> [!WARNING]
>
> ### Common Pitfall
>
> Every test type everywhere. A team adds each new kind of test it reads about to every component, and the pipeline grows to two hours. Choose test types by the risks each component carries, record the choice in the catalogue, and remove tests whose risk is covered elsewhere.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where risk-specific tests run.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | In every change’s pipeline | Fast, deterministic tests such as static analysis and approval tests | Immediate feedback; adds to pipeline time |
> | Nightly or weekly in pre-production | Slow or open-ended tests such as fault injection, fuzzing and soak tests | Broad coverage; feedback a day later |
> | Continuously in production | Smoke and synthetic tests; controlled experiments | Real conditions; needs safeguards and test-data hygiene |

<a id="sec-testing-worked-example"></a>

## 16.9 Worked Example — A Test Architecture for the Order Service

*In practice:* Before the rebuild, the order logic had 300 unit tests that mocked every class, and most confidence came from a nightly suite of 400 browser tests against a shared environment. The nightly run took three hours, failed on most nights for reasons unrelated to the change, and was rerun until green. Each monthly release waited for a shared test week in which all teams tested together.

**Design.** <a href="#tbl-16-3">Table 16.3</a> records the test architecture of the rebuilt Order service.

<a id="tbl-16-3"></a>



Table 16.3: Test architecture for the Order service

| Concern | Decision |
|:---|:---|
| Design for testability | Pure domain core; ports for repository, clock, stock, payment and outbox |
| Unit tests | Classical style; output- and state-based; mocks only at the outbox and external ports |
| Development practice | Walking skeleton, outside-in acceptance tests, test-first bug fixes |
| Adapter tests | Real database and broker in containers; shared port contract suites |
| Component tests | Service started with stub servers; failure scenarios for Inventory and Payment |
| Contracts | Consumer contracts from the web BFF and Loyalty, verified and gating deployment |
| Business rules | Pricing and shipping rules as executable specifications at service level |
| End-to-end | Three critical journeys in pre-production |



**Verification.** The team tracked build time, flaky-test rate and escaped defects for three months. The full pipeline for the service runs in nine minutes, with no test quarantined for flakiness. Mutation testing of the pricing rules showed that the specifications detected 94 % of injected faults.

**Suite health and properties.** Two practices kept the architecture effective after its introduction. The team set a ten-minute budget for the service pipeline and a five-day limit on quarantined tests, and reviewed suite duration and flaky-failure rate every month (<a href="#sec_16_4_5">Section 16.4.5</a>). The pricing and state-transition rules were covered by property-based tests in addition to examples, and mutation testing ran weekly on the domain package (<a href="#sec_16_2_5">Section 16.2.5</a>).

**The portfolio in numbers.** After the rebuild, the Order service’s suite had a shape the team could describe in figures. About 1,400 unit tests cover the domain and application packages and run in about forty seconds without infrastructure. About 120 adapter tests run against a real database and broker in containers, in about three minutes. Sixty component tests start the service with stub servers for Inventory, Payment and the provider and exercise the failure scenarios of <a href="ch15-distributed-workflows-resilience.md#sec-resilience-worked-example">Section 15.7</a>. Fourteen consumer contracts, from the web backend for frontend, the mobile backend for frontend, three partners’ integrations, Loyalty and Notification among others, are verified on every change to the API or events. Three end-to-end journeys run in pre-production after each deployment: place and confirm an order, cancel before shipment, and recover from a payment timeout.

**Alternatives considered.** The test strategy record kept the two approaches the team did not take. Parallelizing the 400 browser tests across many machines would have cut the nightly run to about twenty minutes, but it would have kept the shared environment, the flakiness and the late feedback; speed was not the main problem, confidence was. A unit-test style that mocks every collaborator, which the old suite used, was rejected because those tests broke on every refactoring and passed when behaviour was wrong; the classical style with fakes at ports was chosen instead (<a href="#sec-unit-testing-principles">Section 16.2</a>). A shared integration environment in which all services’ latest versions run together was kept only for exploratory testing, not as a gate, because consumer contracts gave the same protection without coupling releases.

**What the tests revealed.** The new architecture found defects that the old suite had missed for years. A component test for the provider timeout showed that the reconciliation job and the saga could both act on the same pending order; the fencing token of <a href="ch15-distributed-workflows-resilience.md#sec-sidecar-ambassador">Section 15.6</a> was added to the job. A contract test from the mobile backend for frontend failed when a field was renamed in a refactoring, before the change was merged. And a property-based test of the pricing rules found a rounding difference in orders with more than one hundred lines, which matched one of the old system’s unexplained finance discrepancies.

**Result.** Ordering releases several times a day, independently of other teams. In the first quarter after the rebuild, two defects reached production, against an average of eleven per quarter before, and the shared test week was retired.

> [!NOTE]
>
> ### Review Checklist — Testable Architecture
>
> - Domain logic is free of side effects and can be tested without infrastructure.
> - Seams sit at ports and module interfaces, and fakes are kept faithful by contract suites.
> - Time, randomness and concurrency are inputs that tests can control.
> - Unit tests assert observable behaviour and survive refactoring; mocks are used only at boundaries.
> - Adapters are tested against real infrastructure; components are tested with stubbed neighbours.
> - End-to-end tests cover only critical journeys, and the portfolio is measured and reviewed.
> - Consumer-driven contracts gate deployment between independently released components.
> - Key business rules are agreed as examples and executed at the level of the rule.
> - Rules with large input spaces have property-based tests, and mutation testing checks the strength of core tests.
> - The suite has a feedback-time budget and a flaky-test policy with owners and time limits.
> - Performance objectives are verified by load, stress, soak and spike tests with realistic workloads and data.
> - The team keeps a catalogue of test types chosen by risk, including fault-injection, security, approval and synthetic tests.
> - Architecture tests check dependency rules, module boundaries, cycles and conventions in every build, with a baseline that only shrinks.

<a id="sec_16_10"></a>

## 16.10 Chapter Review

<a id="sec_16_10_1"></a>

### 16.10.1 Key Takeaways

- Testability is designed in: seams, ports and a functional core let behaviour be exercised and observed without its infrastructure, and time, randomness and concurrency must be controllable.
- Good unit tests protect against regressions, resist refactoring and run fast; test behaviour through public interfaces and use doubles mainly for shared and external dependencies.
- Test-driven and outside-in development use tests to drive design; tests that are hard to write are feedback about the design.
- Integration tests prove adapters against real infrastructure, component tests prove a component in isolation, and only a few end-to-end tests are needed on top.
- Consumer-driven contracts catch incompatible changes between teams in the build, without shared end-to-end environments.
- A complete portfolio adds tests for specific risks, such as performance, failure, attack and structural erosion, each placed where it runs reliably and cheaply.

<a id="sec_16_10_2"></a>

### 16.10.2 Review Questions

1.  Where should the main test boundary of a component lie, and how does a functional core change the answer (<a href="#sec-designing-testability">Section 16.1</a>)?
2.  What distinguishes the classical and mockist styles of unit testing, and why does excessive mocking make refactoring harder (<a href="#sec-unit-testing-principles">Section 16.2</a>)?
3.  What can consumer-driven contract tests prove, and what can they not prove (<a href="#sec-contract-testing">Section 16.5</a>)?
4.  Which kinds of performance test would you run on every change, which on a schedule and which in production (<a href="#sec-performance-testing">Section 16.7</a>)?
5.  In <a href="#sec-testing-worked-example">Section 16.9</a>, what replaced the three-hour nightly browser suite, and which defect did the new component tests reveal?

<a id="sec_16_11"></a>

## 16.11 Further Reading

<!-- library:further-reading ch16 -->

- Molyneaux, I. *The Art of Application Performance Testing*. O’Reilly, 2009. Kinds of performance test and workload modeling.
- Rajput, D. *Hands-On Microservices — Monitoring and Testing*. Packt, 2018. Monitoring and Testing\* (2018): performance and continuous testing of services.
- Khorikov, V. *Unit Testing Principles, Practices, and Patterns*. Manning, 2020. Properties of good tests, testing styles, schools of unit testing and test doubles.
- Freeman, S. and Pryce, N. *Growing Object-Oriented Software, Guided by Tests*. Addison-Wesley,
  2009. Outside-in development, walking skeletons, mock roles and listening to tests.
- Beck, K. *Test-Driven Development: By Example*. Addison-Wesley, 2002. The test-driven cycle and its patterns.
- Feathers, M. *Working Effectively with Legacy Code*. Prentice Hall, 2004. Seams, dependency breaking and characterization tests.
- Smart, J. F. *BDD in Action*. Manning, 2015. Behaviour-driven development and living documentation.
- Nicieja, K. *Writing Great Specifications*. Manning, 2018. Specification by example and Gherkin style.
- Crispin, L. and Gregory, J. *Agile Testing*. Addison-Wesley, 2008. The testing quadrants and the whole-team approach to a test portfolio.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 16](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch16-testing-and-quality-verification.md): test strategy, environments and quality attribute testing across systems.

---

← [15. Distributed Workflows and Resilience](ch15-distributed-workflows-resilience.md) · [Contents](../../README.md) · [17. Code Quality and Craftsmanship](ch17-code-quality.md) →
