← [Conclusions](../back-matter/conclusions.md) · [Contents](../../README.md) · [Appendix B — Design and Architecture Pattern Catalog](appendix-b-pattern-catalog.md) →

<a id="sec_app_a"></a>

# Appendix A — Worked Cases on the Reference Scenario

The chapters develop the checkout of the Solutions Architecture Handbook one concern at a time, in the worked example at the end of each chapter. This appendix assembles those steps into cases that cross chapters. A.1 is the reference design of the Order service as it stands at the end of the book; A.2 follows one order through every layer; A.3 to <a href="#sec_a_6">A.6</a> show the structure under change, failure, extraction and review, and A.7 collects the figures the chapters share with an index of the cases. Figures, measures and dates are illustrative: they come from the narrative of the chapters and are not benchmarks.

<a id="sec_a_1"></a>

## A.1 Reference Design: The Order Service

**Context and scope.** The Order service owns the life of an order from checkout to fulfilment hand-off. Its consumers are the web storefront and mobile backends for frontends, three logistics partners and the event subscribers (Notification, Loyalty, Fulfilment and analytics). It depends on Inventory for reservations and on Payments for authorization and capture; the external payment provider is reached only through Payments. <a href="#fig-a-1">Figure A.1</a> shows the internal structure that results from Chapters <a href="../chapters/ch05-domain-centric-architectures.md#sec-domain-centric-architectures">5</a>, <a href="../chapters/ch06-modularity.md#sec-modularity">6</a>, <a href="../chapters/ch09-tactical-domain-modeling.md#sec-tactical-domain-modeling">9</a> and <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-distributed-workflows">15</a>.



<a id="fig-a-1"></a>

![Internal structure of the Order service: ports, adapters, aggregate and outbox](../../assets/diagrams/rendered/appa-order-service.png)

*Figure A.1: Internal structure of the Order service: ports, adapters, aggregate and outbox*



**Characteristics and measures.** <a href="#tbl-a-1">Table A.1</a> lists the characteristics the service is held to, with the measure and the mechanism that delivers each. The first three rows carry the ranked characteristics of <a href="../chapters/ch01-software-architecture-foundations.md#sec-foundations-worked-example">Section 1.6</a>, integrity and availability of the order path among them; the others were added as later chapters measured them, and <a href="../chapters/ch03-quality-attribute-tactics.md#sec-tactics-worked-example">Section 3.8</a> shows the tactics that meet them.

<a id="tbl-a-1"></a>



Table A.1: Characteristics, measures and mechanisms of the Order service

| Characteristic | Measure | Main mechanism | Sections |
|:---|:---|:---|:---|
| Correctness of orders | No invariant violation reaches production | `Order` aggregate with five invariants, optimistic versions | <a href="../chapters/ch09-tactical-domain-modeling.md#sec-aggregates">9.3</a>, <a href="../chapters/ch09-tactical-domain-modeling.md#sec-tactical-worked-example">9.7</a> |
| Performance at peak | 500 placements per second; p99 acknowledgment under 2 s | Short transactions, read models, asynchronous confirmation | <a href="../chapters/ch10-data-design.md#sec-data-worked-example">10.8</a>, <a href="../chapters/ch19-performance-concurrency.md#sec-performance-worked-example">19.6</a> |
| Availability and resilience to dependencies | Checkout available when Loyalty or the provider degrades | Saga with pending states, timeouts, breakers, bulkheads | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-resilience-worked-example">15.7</a> |
| Modifiability | A new payment provider touches one adapter | Ports owned by the core, contract tests per port | <a href="../chapters/ch05-domain-centric-architectures.md#sec-domain-centric-worked-example">5.7</a>, <a href="../chapters/ch06-modularity.md#sec-modularity-worked-example">6.6</a> |
| Testability | Core suite without infrastructure, under one minute | Functional core, fakes verified against contracts | <a href="../chapters/ch16-testable-architecture.md#sec-testing-worked-example">16.9</a> |
| Deployability | Daily deployment with rollback under ten minutes | Trunk-based delivery, flags, expand-and-contract | <a href="../chapters/ch21-designing-for-deployment.md#sec-deployment-worked-example">21.6</a> |



**Structure.** The service follows ports and adapters (<a href="../chapters/ch05-domain-centric-architectures.md#sec-hexagonal-architecture">Section 5.2</a>). Driving adapters — the HTTP adapter of the Order API, the event consumers with their inbox and the reconciliation job — call use cases such as `PlaceOrder`, `CancelOrder` and `ConfirmPayment`. The use cases load one `Order` aggregate, invoke its behaviour and save it. Driven ports for the repository, payment authorization and inventory reservation are declared in domain terms and implemented by adapters. A configurator wires real adapters in production and fakes in tests.

**Data.** Ordering owns one relational schema as system of record, with the outbox table in the same schema so that the order and its events commit together (Sections <a href="../chapters/ch10-data-design.md#sec-data-worked-example">10.8</a> and <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-outbox-inbox">15.3</a>). Customer order history is a read model built from events; it is eventually consistent within one second and supports read-your-writes for thirty seconds. No other module or service reads the `ordering` schema; the database grants enforce it.

**Contracts.** The Order API is resource-oriented, design-first and versioned by major version in the path, with problem details for errors, cursor pagination and a required `Idempotency-Key` on every `POST` (<a href="../chapters/ch12-api-design.md#sec-api-worked-example">Section 12.7</a>). `OrderAccepted`, `OrderConfirmed`, `OrderRejected` and `OrderCancelled` are published as integration events with event-carried state, registered schemas and full compatibility (<a href="../chapters/ch14-messaging-events.md#sec-messaging-worked-example">Section 14.7</a>).

**Failure scenarios.** Each scenario has a test and an expected result (<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-resilience-worked-example">Section 15.7</a>). The provider times out after charging the card: the order stays in `PAYMENT_PENDING`, a status query by `payment_attempt_id` finds the authorization within five minutes and the order is confirmed without a second charge. The outbox relay crashes between publishing a row and marking it: the row is published again and every consumer’s inbox discards the duplicate. Inventory cannot reserve stock after payment has been authorized: the saga voids the authorization, rejects the order and tells the customer why. The broker is unavailable for an hour: orders are still accepted and acknowledged, because the order and its event commit together, and the relay drains the outbox when the broker returns. A message cannot be processed: it reaches the dead-letter channel after five attempts and the on-call engineer replays it with the runbook.

**Decisions on record.** The decision records in the repository (<a href="../chapters/ch22-architecture-as-code.md#sec-living-docs-worked-example">Section 22.6</a>) include the style choice (modular monolith first, <a href="../chapters/ch04-architectural-styles.md#sec-styles-worked-example">Section 4.8</a>), the aggregate boundary, the outbox, the orchestrated saga, the API versioning policy and the later extraction of Payment (<a href="#sec_a_5">A.5</a>). Each record states the alternatives, consequences and the trigger that would reopen it.

**Verification.** Architecture tests enforce the dependency rule and the module matrix in every build; contract tests verify each port and each consumer of the API; fault-injection tests exercise every saga step; and a load test at three times peak runs before each sales season. The review checklist of <a href="appendix-e-design-review-checklist.md#sec_app_e">Appendix E</a> has been applied to every significant change since the rebuild.

*Developed as a case:* [The Order service, from prototype to reference design](https://cesarcastrocuba.github.io/docforge-software-architecture/site/order-service/index.html).

<a id="sec_a_2"></a>

## A.2 Placing an Order End to End

This case follows one order through the layers of the design and names the decision that governs each step. It is a useful reading path for a new team member, because every row points to the section that explains it. <a href="#tbl-a-2">Table A.2</a> lists the steps in order.

<a id="tbl-a-2"></a>



Table A.2: One order through the layers of the design

| Step | What happens | Decision that governs it | Sections |
|:---|:---|:---|:---|
| 1 | The customer presses *Place order* in the client-rendered checkout; a state machine moves to `submitting` and disables the button | Explicit client states for pending outcomes | <a href="../chapters/ch13-front-end-architecture.md#sec-client-state">13.2</a> |
| 2 | The web backend for frontend adds the customer’s token server-side and calls `POST /v1/orders` with a fresh `Idempotency-Key` | Tokens kept out of the browser; idempotent creation | <a href="../chapters/ch13-front-end-architecture.md#sec-bff">13.3</a>, <a href="../chapters/ch12-api-design.md#sec-api-errors-idempotency">12.3</a> |
| 3 | The HTTP adapter validates the request shape and the token, maps it to a `PlaceOrder` command and sets a 3-second deadline | Adapters translate, use cases decide; propagated deadlines | <a href="../chapters/ch05-domain-centric-architectures.md#sec-hexagonal-architecture">5.2</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-timeouts-retries-breakers">15.4</a> |
| 4 | `PlaceOrder` checks object-level authorization, asks Pricing for a final quote and creates an `Order` in `ACCEPTED` through `Cart.checkout()` | Authorization in the owning component; factory creates valid aggregates | <a href="../chapters/ch18-secure-software-design.md#sec-authn-authz">18.4</a>, <a href="../chapters/ch09-tactical-domain-modeling.md#sec-domain-services">9.4</a> |
| 5 | The repository reduces the count of sellable stock and saves the order and an `OrderAccepted` row in the outbox in one transaction | One transaction per use case; transactional outbox | <a href="../chapters/ch10-data-design.md#sec-transactions">10.3</a>, <a href="../chapters/ch10-data-design.md#sec-data-worked-example">10.8</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-outbox-inbox">15.3</a> |
| 6 | The API returns `202 Accepted` with the order resource in `ACCEPTED`; the client shows “We are confirming your payment” | Asynchronous confirmation exposed as a resource state | <a href="../chapters/ch12-api-design.md#sec-api-styles">12.1</a>, <a href="../chapters/ch13-front-end-architecture.md#sec-client-state">13.2</a> |
| 7 | The outbox relay publishes `OrderAccepted`; the saga orchestrator in Ordering sends `ReserveStock` and then `AuthorizePayment` with the `payment_attempt_id` | Orchestrated saga; commands on queues | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-sagas">15.2</a>, <a href="../chapters/ch14-messaging-events.md#sec-messages-commands-events">14.1</a> |
| 8 | Payment calls the provider through an ambassador with one retry layer; the order is in `PAYMENT_PENDING` meanwhile, and after a timeout a status query resolves it | Ambiguous outcomes modelled, not guessed | <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-fallacies-failure-modes">15.1</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-timeouts-retries-breakers">15.4</a> |
| 9 | On `PaymentAuthorized`, the inbox discards duplicates and `ConfirmPayment` moves the order to `CONFIRMED` — the pivot of the saga | Idempotent consumers; pivot step | <a href="../chapters/ch14-messaging-events.md#sec-delivery-semantics">14.6</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-sagas">15.2</a> |
| 10 | `OrderConfirmed` is published; Notification, Loyalty and Fulfilment react independently; the history read model updates | Event-carried state transfer; read models | <a href="../chapters/ch14-messaging-events.md#sec-event-forms">14.3</a>, <a href="../chapters/ch10-data-design.md#sec-cqrs">10.4</a> |
| 11 | The client polls the order resource with backoff, or receives a push, and shows the confirmation | Freshness handled by the query cache | <a href="../chapters/ch13-front-end-architecture.md#sec-client-state">13.2</a> |



Each boundary crossed in this path has a test that pins its behaviour: unit tests for steps 4 and 9 in the aggregate, contract tests for steps 2, 3 and 7, an integration test for step 5 against a real database, and three end-to-end journeys that cover the whole path (<a href="../chapters/ch16-testable-architecture.md#sec-testing-worked-example">Section 16.9</a>). Tracing carries one correlation identifier from step 2 to step 11 (<a href="../chapters/ch20-observability-operability.md#sec-instrumentation">Section 20.1</a>), so the same path can be followed in production.

<a id="sec_a_3"></a>

## A.3 Adding a Feature: Gift Cards

**Request.** Marketing asks for gift cards: customers buy them as products and redeem them at checkout, alone or together with a card payment.

**Where the change lands.** The team first asks which bounded context owns the new language (<a href="../chapters/ch08-strategic-ddd.md#sec-bounded-contexts">Section 8.3</a>). Buying a gift card is ordinary ordering of a digital product. Redeeming one is a payment method, so the balance and its rules belong to Payment, not to Ordering. The analysis shows one new concept in Ordering — an order can now be paid by more than one payment attempt — which the aggregate already allows, because the invariant is that successful authorizations sum to the order total (<a href="../chapters/ch09-tactical-domain-modeling.md#sec-tactical-worked-example">Section 9.7</a>).

**Change impact.** <a href="#tbl-a-3">Table A.3</a> shows where each part of the change was made and why it stayed compatible.

<a id="tbl-a-3"></a>



Table A.3: Change impact of gift cards

| Element | Change | Compatibility |
|:---|:---|:---|
| Payment module | New `GiftCardBalance` aggregate, `redeem` and `reverse` operations, a ledger stream | Internal; new adapter behind the existing payment port |
| Ordering | Saga sends one `AuthorizePayment` per payment method; compensation reverses redemptions | No change to invariants; new saga step covered by tests |
| Order API | Optional `payments` array in the request; the old single-method field still accepted | Additive, within version 1 (<a href="../chapters/ch12-api-design.md#sec-api-evolution">Section 12.4</a>) |
| `OrderConfirmed` event | Optional `paymentMethods` field | Full compatibility checked by the registry (<a href="../chapters/ch14-messaging-events.md#sec-event-schemas">Section 14.5</a>) |
| Storefront | Gift-card field in the checkout feature; design-system input reused | Behind a feature flag per market (<a href="../chapters/ch21-designing-for-deployment.md#sec-feature-flags">Section 21.5</a>) |



**Alternatives considered.** Two other placements were discussed. Treating a gift card as a discount applied by Pricing would have avoided a second payment attempt, but a gift card is stored value with a balance, an expiry and legal reporting duties, not a price reduction, and a partly used card could not be represented as a discount. A separate gift-card service was proposed by the marketing team’s vendor, but it would have added a dependency to every checkout that uses a gift card and a reconciliation between two ledgers. Keeping the balance in Payment, as a payment method with its own ledger stream, put the rules where the language placed them and reused the saga’s compensation.

**Verification.** New unit tests cover the balance rules and the reversal path; a consumer-driven contract from the storefront covers the new request shape; the saga’s fault-injection suite gains a case where card authorization fails after a gift card has been redeemed. The flag was enabled in one market for two weeks before the rest.

**Result.** The feature shipped in four weeks without a change to another team’s code and without a new API version. The case shows the main benefit of boundaries drawn around the domain: a business change lands where the business language says it belongs.

<a id="sec_a_4"></a>

## A.4 Responding to an Incident: Duplicate Notifications

**Symptom.** After a broker maintenance window, about two thousand customers received two or three order-confirmation emails. No order or payment was affected.

**Diagnosis.** Traces showed the same `OrderConfirmed` message delivered several times after consumer rebalancing, which at-least-once delivery permits (<a href="../chapters/ch14-messaging-events.md#sec-delivery-semantics">Section 14.6</a>). Loyalty was unaffected because it kept an inbox; Notification had been written before the inbox convention and sent an email for every delivery.

**Timeline.** The maintenance window ended at 02:10, and the consumer group rebalanced three times in the following twenty minutes. The first customer complaint reached the contact centre at 07:45, and an alert on the email provider’s sending volume, which had fired at 02:30 as a warning, was linked to it at 08:20. The team stopped the Notification consumer of the two partitions that still repeated messages at 08:35, which paused their confirmations without affecting orders, and restarted it at 11:05 with the fix deployed. The 2,100 affected customers received an apology the same day, and the 640 confirmations held during the pause were sent within ten minutes of the restart. Detection took six hours because the sending-volume warning had no runbook and nobody owned it; the review gave it an owner and made it a page.

**Fix.** The team applied the idempotent consumer pattern: Notification records the message identifier with the notification in one transaction and ignores a repeated identifier. Because an email cannot be unsent, the record is written before the send and marked complete after it; a crash between the two can at worst lose one email, which the team judged preferable to duplicates and recorded as a decision.

**Preventing recurrence.** A fitness function now runs in every consumer’s build: a shared test fixture delivers each message twice and asserts a single effect (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">Section 3.7</a>). The blameless review also added “every consumer is idempotent” to the review checklist in <a href="appendix-e-design-review-checklist.md#sec_app_e">Appendix E</a> and to the service template.

**Lesson.** The defect was not in the broker but in an assumption that a design convention had already ruled out. Conventions that are not checked by a machine are eventually broken (<a href="../chapters/ch06-modularity.md#sec-enforcing-boundaries">Section 6.3</a>).

<a id="sec_a_5"></a>

## A.5 Extracting Payment into a Separate Service

**Driver.** Eighteen months after the modular core was built, a new regulatory audit required that the component handling payment data run with its own access controls, deployment approvals and audit trail. Payment also had a different release cadence from Ordering. These were the measured disintegrators that <a href="../chapters/ch11-decomposition.md#sec-granularity-drivers">Section 11.3</a> asks for; team size alone would not have justified the move.

**Preparation already in place.** Payment had its own schema, its own transaction boundary and an interface called only through the orchestrator in Ordering (<a href="../chapters/ch06-modularity.md#sec-modularity-worked-example">Section 6.6</a>). There were no joins across the boundary. The extraction therefore changed the deployment topology, not the design.

**Steps.** The team followed the incremental pattern of <a href="../chapters/ch11-decomposition.md#sec-migration-patterns">Section 11.5</a>: it deployed Payment as a separate service reading and writing its existing schema; moved the consumers of `AuthorizePayment` and `CapturePayment` to the new service, which needed only configuration because the orchestrator in Ordering already sent them through the broker behind the same port; moved the schema to a separate database with change data capture during a short dual-run; and removed Payment’s code from the core once all traffic had moved. Each step was reversible by configuration until the last.

**Alternatives considered.** The team compared the extraction with two other answers to the audit. Applying stricter access controls to the whole core would have met the audit’s wording, but it would have placed every Ordering and Pricing developer under the payment controls and slowed their releases to Payment’s approval process. Buying a hosted payment orchestration product was rejected because the gift-card ledger and the reconciliation process were already built and would have had to be rebuilt around the product. Extraction gave Payment its own controls and cadence while leaving the rest of the core as it was, and the earlier modular design made it a six-week change rather than a project.

**Verification.** Contract tests for the payment port ran against both adapters during the transition. A shadow period compared authorizations from both paths for a week, and reconciliation with the provider showed no difference.

**Result.** The extraction took six weeks, with no customer-visible incident. The cost was real: one more deployment pipeline, a network hop with its own timeouts, and on-call ownership for a second service, all recorded in the decision record together with the condition that would justify merging the services back.

*Developed as a case:* [Extracting Payment from the core](https://cesarcastrocuba.github.io/docforge-software-architecture/site/payment-extraction/index.html).

<a id="sec_a_6"></a>

## A.6 Reviewing a Design Proposal: Saved Carts Across Devices

**Proposal.** A team proposes that saved carts follow the customer across web and mobile. Its draft design stores the cart in the browser, synchronizes it to a new `cart_sync` table in the `ordering` schema and lets the mobile backend read that table directly.

**Review.** The architect reviewed the proposal with the checklist of <a href="appendix-e-design-review-checklist.md#sec_app_e">Appendix E</a>. <a href="#tbl-a-4">Table A.4</a> records the findings and how each was resolved.

<a id="tbl-a-4"></a>



Table A.4: Review findings for the saved-cart proposal

| Finding | Classification | Resolution |
|:---|:---|:---|
| Cart data placed in the `ordering` schema, owned by another module | Major — breaks data ownership (<a href="../chapters/ch06-modularity.md#sec-module-communication">Section 6.4</a>) | Cart state stays in the Cart and Pricing module’s schema |
| Mobile backend reads the table directly | Major — bypasses the module interface | Mobile backend calls the cart interface through its own backend for frontend |
| No conflict rule when two devices edit the cart offline | Major — undefined behaviour | Last-writer-wins per line with a merge of added lines, stated in the design (<a href="../chapters/ch13-front-end-architecture.md#sec-mobile-offline">Section 13.6</a>) |
| No measure for synchronization delay | Minor — untestable claim | Target: a change visible on another device within five seconds at p95 |
| Prices stored in the synchronized cart | Minor — stale prices at checkout | Store product and quantity only; price at checkout through Pricing |
| No decision record | Minor | Decision record added with the rejected browser-only option |



**Outcome.** The revised design reused the existing module and interfaces, added one event, `CartChanged`, for the mobile client, and needed no change in Ordering. The review took one hour; the findings it prevented would each have been a cross-team change after release. The case illustrates that a review is most valuable when it checks a proposal against explicit rules — ownership, interfaces, conflict behaviour and measures — rather than against preference.

*Developed as a case:* [Saved carts across devices](https://cesarcastrocuba.github.io/docforge-software-architecture/site/saved-carts/index.html).

<a id="sec_a_7"></a>

## A.7 Reference Figures and Case Index

The chapters use one set of figures for the checkout so that a number in one chapter can be compared with the same number in another. <a href="#tbl-a-5">Table A.5</a> collects them. Figures that come from the companion book’s reference scenario are fixed; the others are illustrative and chosen to be consistent with them. In this book, “Order service” names the core deployable unit: the Cart and Pricing, Ordering, Payment and Customer modules until Payment’s extraction in <a href="#sec_a_5">A.5</a>, after which Payment is the companion book’s Payments service.

<a id="tbl-a-5"></a>



Table A.5: Reference figures used across the chapters

| Figure | Value | Where it is used |
|:---|:---|:---|
| Design peak | 500 order submissions per second; about 100 in the busiest minute of an ordinary day and about one on average | 1.6, 3.8, 4.8, 10.8 |
| Acknowledgment objective | p99 within 2 seconds at the design peak; 99.9% of valid requests over 28 days | 1.3.4, 3.1.3, 12.7 |
| Request deadline and payment timeout | 3 seconds per order request; 1.5 seconds per authorization call | 3.8, 15.7, A.2 |
| Annual sale target | Three times last year’s peak of 500, about 1,500 placements per second; p99 of 800 ms | 19.1.5, 19.6 |
| Unresolved payment | Order held in `PAYMENT_PENDING`; status query every five minutes; nightly settlement comparison | 3.8, 15.7, A.1 |
| Order states | `ACCEPTED`, `PAYMENT_PENDING`, `CONFIRMED`, `REJECTED`, `CANCELLED` | 9.7, A.2 |
| Read model freshness | Order history within 1 second; read-your-writes for 30 seconds | 10.8, A.1 |
| Ordering database recovery | Recovery point 5 minutes; recovery time 1 hour; restore rehearsed quarterly | 10.8 |
| Event retention and partitions | 30 days; order topic keyed by order identifier, 24 partitions | 14.7 |
| Consumers | Web and mobile backends for frontend, three logistics partners, Notification, Loyalty, Fulfilment, analytics | 12.7, 14.7 |
| Teams | Before: three layer-based teams. Rebuild: ordering and catalogue teams of four. After eighteen months: five stream-aligned teams, a pricing team and a platform team | 4.8, 24.6 |



Each chapter’s closing example describes one decision or change on this system, and together with A.1 to <a href="#sec_a_6">A.6</a> they form a library of cases. <a href="#tbl-a-6">Table A.6</a> lists the main ones with the problem each solves and the architecture documents that would record it, so that a reader can pick a case to study or to reproduce as a set of documents.

<a id="tbl-a-6"></a>



Table A.6: Index of cases on the reference scenario

| Case | Problem | Documents that would record it | Worked case |
|:---|:---|:---|:---|
| 1.6 Framing the Order service | No shared description four weeks before release | Architecture description, decision records, evaluation notes | — |
| 3.8 Tactics for the scenarios | Meet integrity, availability, modifiability and performance at peak | Quality scenarios, decision records, readiness review | — |
| 4.8 Choosing the style | Two teams, three markets, five times normal load | Decision record with alternatives, cost estimate | — |
| 6.6 The modular core | Turn a style into enforced modules and schemas | Module contracts, dependency rules, migration plan | — |
| 8.7 Mapping the domain | One `Order` table shared by sales, warehouse and finance | Context map, subdomain classification, glossaries | — |
| 9.7 The Order aggregate | Status updates from many code paths broke invariants | Low-level design, state diagram | — |
| 10.8 Data design | Slow search and no read models | Data design with access patterns, recovery objectives | — |
| 11.7 Incremental decomposition | A monolith that could not scale or release independently | Migration plan, decision records per boundary | — |
| 12.7 The Order API | Endpoints grown over eight years | Interface specification, service levels | [The Order API and its events](https://cesarcastrocuba.github.io/docforge-software-architecture/site/order-api/index.html) |
| 13.8 The storefront client | Slow first visits, inconsistent prices, queued releases | Front-end architecture decisions, budgets | — |
| 14.7 Order confirmation events | A synchronous chain that delayed confirmation | Event contract, messaging design | — |
| 15.7 Resilient order placement | A provider slowdown that took the storefront down | Resilience design, failure scenarios, runbooks | — |
| 16.9 Test architecture | A three-hour, flaky nightly suite | Test strategy | — |
| 18.8 Saved payment methods | An access-control flaw in the earlier design | Threat model, security requirements | — |
| 19.6 The annual sale | Latency and errors at last year’s peak | Performance plan, capacity model, readiness review | [The annual sale](https://cesarcastrocuba.github.io/docforge-software-architecture/site/annual-sale/index.html) |
| 20.6 Observable order placement | Three-hour diagnoses and forty alerts a week | Observability design, objectives, runbooks | — |
| 21.6 Daily deployment | Monthly releases with frequent rollbacks | Delivery design, release policy | — |
| 22.6 Living documentation | A stale ninety-page document | Documentation plan, decision log | — |
| 23.6 Two years of evolution | Rising lead time and a legacy module | Evolution plan, debt register | [Two years of evolution](https://cesarcastrocuba.github.io/docforge-software-architecture/site/platform-evolution/index.html) |
| 24.6 Reorganizing the teams | Layer-based teams and a six-week lead time | Team design, ownership map | — |
| 25.6 Order-support assistant | A fifth of contact volume about orders in progress | Specification, plan, evaluation set, decision records | [The order-support assistant](https://cesarcastrocuba.github.io/docforge-software-architecture/site/order-assistant/index.html) |
| A.3 Gift cards | A new payment method across contexts | Change proposal, impact analysis | — |
| A.4 Duplicate notifications | An incident after broker maintenance | Postmortem | — |
| A.5 Extracting Payment | An audit requiring separate controls | Decision record, migration plan | [Extracting Payment from the core](https://cesarcastrocuba.github.io/docforge-software-architecture/site/payment-extraction/index.html) |
| A.6 Saved carts | A proposal that broke ownership rules | Design review | [Saved carts across devices](https://cesarcastrocuba.github.io/docforge-software-architecture/site/saved-carts/index.html) |

---

← [Conclusions](../back-matter/conclusions.md) · [Contents](../../README.md) · [Appendix B — Design and Architecture Pattern Catalog](appendix-b-pattern-catalog.md) →
