← [14. Messaging and Event-Driven Design](ch14-messaging-events.md) · [Contents](../../README.md) · [16. Testable Architecture](ch16-testable-architecture.md) →

<a id="sec-distributed-workflows"></a>

# 15. Distributed Workflows and Resilience

Once a business operation spans several components, each with its own data and its own failures, two questions dominate the design. How does the operation stay correct when no single transaction covers it? And how does each component stay responsive when the others are slow, overloaded or gone? This chapter answers both. It starts with the failure modes that distribution introduces, then covers sagas for multi-step workflows, the transactional outbox and inbox for reliable messaging, timeouts, retries and circuit breakers for calls between components, bulkheads, backpressure and load shedding for overload, and the sidecar, ambassador and leader election patterns that package these concerns. <a href="ch03-quality-attribute-tactics.md#sec-availability-tactics">Section 3.4</a> introduced availability tactics and <a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a> covered messaging; the *Solutions Architecture Handbook* treats integration reliability across systems in its [Chapter 10](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch10-integration-architecture.md). This chapter covers the design inside and between the components of one system.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A business operation must update data owned by more than one component.
> - Messages are lost or published twice when a component crashes between saving and publishing.
> - A slow dependency makes its callers slow, and an outage spreads from one component to many.
> - The team is choosing where resilience logic should live: in code, in a library or in the platform.

> [!TIP]
>
> ### Key Takeaway
>
> Assume that every remote interaction can be slow, fail, or succeed without telling you. Replace distributed transactions with sagas and explicit compensation, couple state changes to messages with an outbox and an idempotent inbox, bound every call with a timeout, retry only what is safe and with backoff, isolate resources so that one failure cannot exhaust them all, and shed load deliberately before overload sheds it for you.

<a id="sec-fallacies-failure-modes"></a>

## 15.1 Fallacies and Failure Modes

Distributed designs fail in ways that in-process designs do not. Engineers who carry in-process assumptions into a distributed system produce designs that work in tests and fail in production. <a href="#fig-15-1">Figure 15.1</a> shows the failure modes a remote interaction can exhibit.



<a id="fig-15-1"></a>

![Failure modes of a remote call between two components](../../assets/diagrams/rendered/ch15-failure-modes.png)

*Figure 15.1: Failure modes of a remote call between two components*



<a id="sec_15_1_1"></a>

### 15.1.1 The Fallacies of Distributed Computing

**Definition.** The fallacies of distributed computing are a list of false assumptions that designers commonly make about networks: that the network is reliable, latency is zero, bandwidth is infinite, the network is secure, topology does not change, there is one administrator, transport cost is zero and the network is homogeneous.

**Purpose.** The list is a review aid. It turns vague optimism into specific questions that a design must answer before it reaches production.

**What it includes.** For each remote interaction: what happens if the request or the reply is lost; how latency adds up across a chain of calls; how much data crosses the network per operation; how traffic is authenticated and encrypted (<a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a>); how addresses are discovered when instances move; who operates each dependency and how changes are coordinated; what each call costs in serialization and infrastructure; and how heterogeneous clients and protocols interoperate. Most items map directly to a tactic in this chapter or in <a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a>.

**Why it is needed.** A method call becomes a network call when a module is extracted into a service (<a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a>), but the calling code often looks identical. The fallacies remind designers that the semantics have changed even when the syntax has not.

<a id="sec_15_1_2"></a>

### 15.1.2 Partial Failure and Ambiguous Outcomes

**Definition.** A partial failure is a situation in which some parts of a system work while others do not. An ambiguous outcome is a remote operation whose result the caller cannot know, because the request, the processing or the reply may each have failed.

**Purpose.** Recognizing ambiguity forces the design to decide what a caller does when it does not know whether an action happened, which is the normal case after a timeout.

**What it includes.** The three possibilities after a timeout: the request never arrived, it was processed but the reply was lost, or it is still being processed; the consequence that retries can duplicate effects unless operations are idempotent (<a href="ch12-api-design.md#sec-api-errors-idempotency">Section 12.3</a> and <a href="ch14-messaging-events.md#sec-delivery-semantics">Section 14.6</a>); status queries that let a caller find out what happened; reconciliation processes that compare state across components periodically and repair differences; and explicit “unknown” states in workflows rather than an assumption of failure.

**Why it is needed.** Designs that treat a timeout as a definite failure double-charge customers and ship orders twice. Designs that treat it as success lose orders. Only designs that model the unknown state handle it correctly.

<a id="sec_15_1_3"></a>

### 15.1.3 Cascading Failure

**Definition.** A cascading failure is a failure that spreads from one component to others through the dependencies between them, typically because callers wait on a slow dependency and exhaust their own resources.

**Purpose.** Understanding the mechanism shows where to break the chain: at the waiting, at the shared resources and at the retries that amplify load.

**What it includes.** Thread, connection and memory pools that fill with requests waiting on a slow dependency; queues that grow until latency exceeds every timeout; retries from several layers that multiply traffic to an already struggling component, known as retry storms; synchronized clients that reconnect at the same moment after an outage; and shared infrastructure, such as a database or a gateway, whose failure affects every component that uses it. Sections <a href="#sec-timeouts-retries-breakers">15.4</a> and <a href="#sec-bulkheads-backpressure">15.5</a> present the tactics that contain each mechanism.

**Why it is needed.** Most large outages are not caused by the first failure but by the system’s reaction to it. A component that fails fast and alone is an incident; a component that drags its callers down with it is an outage.

<a id="sec_15_1_4"></a>

### 15.1.4 Clocks, Time and Ordering

**Definition.** Time in a distributed system is the set of assumptions components make about clocks, durations and the order of events across machines.

**Purpose.** Explicit assumptions about time keep timeouts, expiry, deduplication windows and ordering correct when clocks disagree.

**What it includes.** Wall clocks that drift and jump, and so are unsuitable for measuring durations or ordering events across machines; monotonic clocks for timeouts and elapsed time within a process; version numbers or sequence numbers assigned by the owner of the data for ordering (<a href="ch14-messaging-events.md#sec-delivery-semantics">Section 14.6</a>); leases with safety margins rather than exact expiry; and processes that pause, for example during garbage collection, long enough for a lease to expire while the holder still believes it is valid (Kleppmann).

**Why it is needed.** Bugs caused by time are rare, hard to reproduce and often severe: two instances both believing they hold a lock, an event rejected as stale because a clock jumped, or a deduplication window that closes too early. Designing them out is cheaper than debugging them.

**Example.** A review of the checkout applied the fallacies to the call from Ordering to Payment. It found that a timeout was treated as a failure, so a slow provider caused orders to be cancelled after the card had been charged. The redesign introduced a `PAYMENT_PENDING` state, a status query to the provider using the idempotency key, and a nightly reconciliation between Payment’s records and the provider’s settlement report. The review also found that the order expiry job compared wall-clock times written by different hosts; it now uses times recorded by the database.

> [!WARNING]
>
> ### Common Pitfall
>
> Treating every timeout as a failure. The caller cancels and the callee completes, leaving the two components with different views of the same operation. Model the unknown outcome explicitly, and resolve it with a status query, an idempotent retry or reconciliation.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a caller resolves an ambiguous outcome.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Idempotent retry | The operation accepts an idempotency key | Simple and safe; depends on the callee supporting keys |
> | Status query | The callee can report the outcome of a request | Precise; extra interface and latency |
> | Periodic reconciliation | Both sides keep durable records | Catches every discrepancy eventually; delay before correction |

<a id="sec-sagas"></a>

## 15.2 Sagas: Orchestration and Choreography

A saga is the standard alternative to a distributed transaction: a sequence of local transactions, each in one component, with compensating actions that undo the effect of earlier steps if a later step fails (Richardson). <a href="#fig-15-2">Figure 15.2</a> contrasts the two ways of coordinating one.



<a id="fig-15-2"></a>

![An order saga coordinated by orchestration and by choreography](../../assets/diagrams/rendered/ch15-sagas.png)

*Figure 15.2: An order saga coordinated by orchestration and by choreography*



<a id="sec_15_2_1"></a>

### 15.2.1 Why Sagas Replace Distributed Transactions

**Definition.** A saga is a business transaction implemented as a sequence of local transactions in different components, where each step publishes a message or calls the next, and each step that can be undone has a compensating transaction.

**Purpose.** It keeps a multi-component operation consistent without locking resources across components, which two-phase commit would require.

**What it includes.** Local transactions that each commit immediately; compensating transactions that semantically undo a committed step, such as refunding rather than deleting a payment; the loss of isolation, because other operations can see intermediate states; and countermeasures for that loss, such as semantic locks expressed as states (`pending`, `reserved`), commutative updates and rereading values before acting (Richardson). Two-phase commit remains possible where all participants support it, but it couples their availability and is rarely supported by brokers and managed data stores.

**Why it is needed.** Splitting data across components (<a href="ch10-data-design.md#sec-data-design">Chapter 10</a> and <a href="ch11-decomposition.md#sec-decomposition">Chapter 11</a>) removes the single database transaction that used to guarantee consistency. Without an explicit replacement, failures leave orders paid but not reserved, or reserved but never paid.

<a id="sec_15_2_2"></a>

### 15.2.2 Orchestration

**Definition.** An orchestrated saga is coordinated by one component, the orchestrator, which tells each participant what to do with commands and decides the next step from their replies.

**Purpose.** It makes the workflow explicit in one place, where it can be read, tested, monitored and changed.

**What it includes.** An orchestrator implemented as a state machine with persisted state per saga instance; commands to participants and replies or events from them (<a href="ch14-messaging-events.md#sec-messages-commands-events">Section 14.1</a>); a compensation path for each failure point; timeouts for steps that do not reply; idempotent participants, because commands may be redelivered; and visibility of each instance’s current state for support teams. Orchestrators may be hand-written in the owning service or run on a workflow engine, which adds durable timers, retries and history at the cost of a platform dependency.

**Why it is needed.** Workflows with many steps, conditional paths or strict compensation rules become impossible to follow when the logic is spread across event handlers. An orchestrator puts that logic where a reader can find it.

<a id="sec_15_2_3"></a>

### 15.2.3 Choreography

**Definition.** A choreographed saga has no central coordinator. Each participant reacts to events from others, performs its local transaction and publishes events of its own.

**Purpose.** It keeps participants loosely coupled: each depends on events, not on a coordinator’s commands, and new reactions can be added without changing existing participants.

**What it includes.** Events as facts in each participant’s published language (<a href="ch14-messaging-events.md#sec-event-forms">Section 14.3</a>); each participant listening for failure events and compensating its own work; correlation identifiers so that a flow can be traced (<a href="ch14-messaging-events.md#sec-messages-commands-events">Section 14.1</a>); and an explicit document or diagram of the flow, because no code holds it. Choreography fits short flows with few participants and stable rules.

**Why it is needed.** Not every workflow deserves a coordinator. When three components react independently to an order being confirmed, an orchestrator would add coupling and a component to operate without adding clarity.

<a id="sec_15_2_4"></a>

### 15.2.4 Designing Compensations and Pivot Steps

**Definition.** Compensation design is the analysis of each saga step to decide whether it can be undone, how, and in what order the steps should run so that irreversible actions happen last.

**Purpose.** It turns “roll back” from an assumption into a set of specified business actions.

**What it includes.** Classification of steps into compensatable steps, which can be undone; a pivot step, after which the saga is committed to completing; and retriable steps after the pivot, which must eventually succeed (Richardson); ordering that places reversible steps first and actions with external effects, such as charging a card or sending a parcel, as late as possible; compensations that are themselves idempotent and retriable; and business review of compensations, because an apology email or a voucher may be the only possible “undo”.

**Why it is needed.** Some actions cannot be undone. A saga that sends a confirmation email in step two and fails in step four cannot unsend it. Ordering steps around a pivot keeps such actions from happening until the outcome is certain.

Orchestration and choreography differ mainly in where the knowledge of the whole flow lives.

<a id="tbl-15-1"></a>



Table 15.1: Orchestration and choreography compared

| Aspect | Orchestration | Choreography |
|:---|:---|:---|
| Flow knowledge | In the orchestrator | Spread across participants |
| Coupling | Participants depend on the orchestrator’s commands | Participants depend on each other’s events |
| Visibility of state | One place to see each saga instance | Reconstructed from events |
| Adding a step | Change the orchestrator | Change publishers or consumers |
| Fits | Many steps, compensations and timeouts | Few steps with simple reactions |



**Example.** The checkout’s order saga is orchestrated by Ordering. It reserves stock (compensatable: release), authorizes payment (compensatable: void), confirms the order (pivot), captures payment and requests fulfilment (retriable). Loyalty and Notification react to `OrderConfirmed` by choreography, because their work does not affect the order’s outcome. Each saga instance is stored with its current step, and support staff can see every order stuck in a step for longer than its timeout.

<a id="sec_15_2_5"></a>

### 15.2.5 Saga State, Timeouts and Stuck Workflows

**Definition.** Saga state is the durable record of where each saga instance is: which steps have completed, which are in progress, which compensations have run and what data the next step needs. A stuck saga is an instance that has stopped progressing because a reply never arrived, a participant failed permanently or a defect prevents the next step.

**Purpose.** A saga replaces one atomic transaction with many steps over time, so its correctness depends on never losing its place and never waiting forever. Durable state and step timeouts make the saga recoverable after crashes and make stuck instances visible before customers notice them.

**What it includes.** Saga state persisted in the orchestrator’s database in the same transaction as each state change and outgoing command, through the outbox (<a href="#sec_15_3_2">Section 15.3.2</a>). A timeout for each step, after which the saga retries the command, queries the participant’s status or moves to compensation, depending on whether the step’s outcome may be unknown (<a href="#sec_15_1_2">Section 15.1.2</a>). A deadline for the saga as a whole, after which it is escalated rather than retried indefinitely. Metrics on the number of instances in each state, their age and the rate of compensations, with an alert on instances older than their expected duration. Tooling for operators to inspect an instance, retry a step or trigger a compensation, with every manual action audited. And versioning of saga definitions, so that instances started under an old definition can finish under it after a deployment.

**Why it is needed.** Sagas fail quietly. A lost reply leaves an order pending; a defect in one step leaves thousands pending; and without age metrics, the first signal is a customer complaint days later. Deployments add another risk: changing a saga’s steps while instances are in flight can strand them.

**Example.** The order-placement saga has a five-second timeout on stock reservation, after which it retries once and then rejects the order with a customer message; and a payment step that, on timeout, keeps the order in `PAYMENT_PENDING` and queries the provider by idempotency key. A dashboard shows sagas by state and age, and an alert fires when any instance has been in a non-terminal state for more than fifteen minutes.

<a id="sec_15_2_6"></a>

### 15.2.6 Durable Execution

**Definition.** Durable execution is a way of running workflow code so that its progress is recorded step by step, and the code continues from the last completed step after a crash, a deployment or a wait of days.

**Purpose.** It lets developers write a long-running saga as ordinary sequential code, while the platform supplies persistence, retries, timers and history.

**What it includes.** A workflow function that calls activities, the steps with side effects; a history of completed steps that the engine replays to restore state; durable timers and waits for external signals; retries per activity with backoff; versioning rules, because a running workflow must still replay after the code changes; and visibility of each instance for support. The participants still need idempotent operations (<a href="ch14-messaging-events.md#sec_14_6_3">Section 14.6.3</a>), because an activity can run again after a timeout.

<a id="tbl-15-2"></a>



Table 15.2: Market examples of workflow engines (December 2026)

| Kind | Open source or self-hosted | Cloud services |
|:---|:---|:---|
| Code-first durable execution engines | <span data-product="cadence-workflow">Cadence</span>, <span data-product="dbos">DBOS</span>, <span data-product="restate">Restate</span>, <span data-product="temporal">Temporal</span> | <span data-product="restate-cloud">Restate Cloud</span>, <span data-product="temporal-cloud">Temporal Cloud</span> |
| State machines defined as configuration | — | <span data-product="aws-step-functions">AWS Step Functions</span>, <span data-product="google-cloud-workflows">Google Cloud Workflows</span> |
| Durable functions on a serverless platform | <span data-product="azure-durable-functions">Azure Durable Functions</span> (Durable Task framework), <span data-product="inngest">Inngest</span> | <span data-product="azure-durable-functions">Azure Durable Functions</span>, <span data-product="inngest">hosted Inngest</span> |
| Business process engines with diagrams | <span data-product="camunda">Camunda</span> (BPMN), <span data-product="flowable">Flowable</span> | <span data-product="camunda">Camunda SaaS</span> |



Examples, not recommendations; names and offers change, so check the provider’s current documentation.

The kinds differ in where the workflow is written. Code-first engines keep the workflow in the application’s language and replay its history; developers must keep workflow code deterministic and version it carefully. State machines defined as configuration are visible and need no replay rules, but the logic moves out of the code into a provider format. Durable functions bring the same model to serverless platforms. Process engines suit flows that business people read and change as diagrams. Durable execution has also become common for AI agents, whose long runs of model and tool calls must survive failures and wait for human approval.

**Why it is needed.** Hand-written orchestrators repeat the same machinery in every team: state tables, retry loops, timers and recovery after a crash. The machinery is hard to get right and easy to get almost right. A durable execution engine takes it over, and the team writes the business steps. The cost is a platform dependency and new rules for changing running workflows.

**Example.** The returns team ran its refund saga on a hand-written orchestrator with a state table and a scheduler for timeouts. Two incidents in a year left refunds stuck after a deployment. The team moved the saga to a durable execution engine: a workflow function of about 120 lines replaced roughly 900 lines of state handling. Stuck refunds now resume after deployments, and support sees each refund’s history in the engine’s interface. A versioning rule was added to the review checklist after the first change broke the replay of running workflows in a test.

> [!WARNING]
>
> ### Common Pitfall
>
> Choreography without a map. Ten services react to each other’s events, and nobody can say what happens when payment fails after stock is reserved. Use orchestration for flows with compensation logic, and document every choreographed flow with its events and owners.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how to coordinate a multi-component workflow.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Orchestration | Many steps, branches or compensations | Explicit and observable; orchestrator coupled to participants |
> | Choreography | Few participants reacting independently to facts | Loose coupling; flow is implicit and harder to trace |
> | Single component and transaction | The data can live in one component | Simplest and strongly consistent; revisits the decomposition |

<a id="sec-outbox-inbox"></a>

## 15.3 Transactional Outbox and Inbox

A component that changes its database and publishes a message performs two writes to two systems. If it crashes between them, the system is inconsistent. The outbox and inbox patterns make those writes atomic from the point of view of other components. <a href="#fig-15-3">Figure 15.3</a> shows both.



<a id="fig-15-3"></a>

![Transactional outbox on the producer and inbox on the consumer](../../assets/diagrams/rendered/ch15-outbox-inbox.png)

*Figure 15.3: Transactional outbox on the producer and inbox on the consumer*



<a id="sec_15_3_1"></a>

### 15.3.1 The Dual-Write Problem

**Definition.** The dual-write problem is the inconsistency that arises when a component writes to its database and to a message broker in two separate operations that cannot share a transaction.

**Purpose.** Naming it makes teams look for it in every place where state changes and messages are published together.

**What it includes.** Two failure orders: the database commits and the publication fails, so other components never hear of the change; or the publication succeeds and the transaction rolls back, so others hear of a change that never happened. Publishing inside the transaction does not help, because the broker is not part of it. Distributed transactions across database and broker remove the problem but are rarely available or desirable (<a href="#sec-sagas">Section 15.2</a>).

**Why it is needed.** The window between the two writes is small, so the bug survives testing. In production, with many deployments and restarts a day, it eventually loses events, and downstream components silently diverge.

<a id="sec_15_3_2"></a>

### 15.3.2 Transactional Outbox

**Definition.** A transactional outbox is a table in the producer’s database where messages are written in the same local transaction as the business change, and from which a separate relay publishes them to the broker.

**Purpose.** It guarantees that a message is published if and only if the business change committed, with at-least-once delivery.

**What it includes.** An outbox table with message identifier, type, payload, metadata and status or position; insertion in the same transaction as the aggregate change (<a href="ch09-tactical-domain-modeling.md#sec-domain-events">Section 9.5</a>); a relay that reads new rows in order and publishes them, either by polling or by reading the database’s change log; marking or deleting published rows; ordering per aggregate preserved by publishing in insertion order and using the aggregate identifier as partition key (<a href="ch14-messaging-events.md#sec-event-streams">Section 14.4</a>); and monitoring of relay lag. Because the relay can publish a row and crash before marking it, consumers must still be idempotent.

**Why it is needed.** It is the simplest reliable answer to the dual-write problem and works with any relational or document store that supports local transactions.

<a id="sec_15_3_3"></a>

### 15.3.3 Change Data Capture as a Relay

**Definition.** Change data capture (CDC) reads committed changes from a database’s transaction or replication log and turns them into a stream of change events.

**Purpose.** As an outbox relay, it publishes outbox rows with low latency and without polling queries. Used directly on business tables, it exposes data changes to other components.

**What it includes.** A connector that tails the database log and publishes each committed insert, update or delete; the outbox-routing variant that publishes only outbox rows and shapes them into integration events; ordering guarantees inherited from the log; operational concerns such as log retention, connector restarts and snapshots; and the risk of publishing raw table changes, which turns the producer’s schema into a public contract (<a href="ch14-messaging-events.md#sec-event-forms">Section 14.3</a>).

**Why it is needed.** Polling relays add load and latency at high volumes. CDC removes both, but only the outbox variant keeps the published contract separate from the internal schema.

<a id="sec_15_3_4"></a>

### 15.3.4 Inbox and Idempotent Consumption

**Definition.** An inbox is a table in the consumer’s database that records the identifiers of messages already processed, written in the same transaction as the effect of processing (<a href="ch14-messaging-events.md#sec-delivery-semantics">Section 14.6</a>).

**Purpose.** It turns at-least-once delivery into effectively-once processing for effects inside the consumer’s own database.

**What it includes.** A lookup of the message identifier before processing; insertion of the identifier in the same transaction as the business change; acknowledgement to the broker only after commit; retention of inbox records longer than the maximum redelivery window; and, for effects outside the consumer’s database, idempotency keys passed to the external system instead. Some designs combine the inbox with a queue of received messages processed asynchronously, which also decouples receipt from processing.

**Why it is needed.** The outbox guarantees that messages are published, not that they are published once. Without an inbox or another form of idempotency, the reliability gained on the producer side turns into duplicate effects on the consumer side.

**Example.** Ordering writes `OrderConfirmed` to its outbox table in the transaction that confirms the order. A CDC connector publishes outbox rows to the order events log within a second, keyed by order identifier. Loyalty’s handler checks its inbox, adds points and records the message identifier in one transaction. During a broker maintenance window, outbox rows accumulated for twenty minutes and were published in order when the broker returned; no order confirmation was lost and none was applied twice.

<a id="sec_15_3_5"></a>

### 15.3.5 Operating the Outbox and Inbox

**Definition.** Operating the outbox and inbox means running the tables and relay processes that make messaging reliable as production components: monitoring their lag, cleaning up processed rows, preserving ordering where required and handling failures of the relay itself.

**Purpose.** The outbox and inbox move reliability from the network into the database. That only holds if the relay keeps up, the tables do not grow without bound and failures are detected; otherwise messages are delayed silently and the guarantees the design relies on are lost.

**What it includes.** Lag metrics: the age of the oldest unpublished outbox row and the number of pending rows, with alerts set from the end-to-end latency the business expects. Clean-up of published outbox rows and of inbox entries older than the longest possible redelivery window, by partition or scheduled deletion, so that the tables stay small and fast. Ordering: the relay publishes rows for the same aggregate in commit order, using the aggregate identifier as the partition key (<a href="ch14-messaging-events.md#sec_14_6_2">Section 14.6.2</a>). A single active relay per outbox, using leader election with fencing where several instances run (<a href="#sec_15_6_3">Section 15.6.3</a>), or a change-data-capture connector that provides the same guarantee (<a href="#sec_15_3_3">Section 15.3.3</a>). Handling of rows that cannot be published, for example because a schema check fails, by moving them aside with an alert rather than blocking the rows behind them. And a runbook for relay outages, including how to verify that every committed row was eventually published.

**Why it is needed.** The outbox is often added as a pattern and then forgotten as a component. Teams discover months later that the outbox table has grown to hundreds of millions of rows, or that the relay has been stopped for hours while orders kept being accepted and no events were published.

**Example.** The Ordering outbox is published by change data capture, partitioned by order identifier. Processed rows are deleted after seven days by a scheduled job; inbox entries in consumers are kept for fourteen days, twice the broker’s maximum redelivery window. An alert fires when the oldest unpublished row is older than thirty seconds; it fired once during a connector upgrade and the backlog of 18,000 rows drained in two minutes after restart.

> [!WARNING]
>
> ### Common Pitfall
>
> Publishing after commit “because it almost never fails”. It fails during deployments, node restarts and broker failovers, which happen every week. Use an outbox wherever a missing message would leave another component inconsistent.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how state changes and messages are kept consistent.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Outbox with polling relay | Moderate volume; simple operations | Reliable; polling load and some latency |
> | Outbox with change data capture | High volume or low latency | Reliable and fast; connector to operate |
> | Event sourcing (<a href="ch14-messaging-events.md#sec-event-forms">Section 14.3</a>) | Events are already the source of truth | No dual write; event-sourced model and tooling |

<a id="sec-timeouts-retries-breakers"></a>

## 15.4 Timeouts, Retries and Circuit Breakers

Every synchronous call to another component needs three decisions: how long to wait, whether and how to try again, and when to stop calling altogether. <a href="#fig-15-4">Figure 15.4</a> shows how the three tactics combine around a call.



<a id="fig-15-4"></a>

![Timeout, retry with backoff and circuit breaker around a remote call](../../assets/diagrams/rendered/ch15-call-protection.png)

*Figure 15.4: Timeout, retry with backoff and circuit breaker around a remote call*



<a id="sec_15_4_1"></a>

### 15.4.1 Timeouts and Deadlines

**Definition.** A timeout is the maximum time a caller waits for an operation. A deadline is an absolute point in time by which a whole request must complete, propagated to every call made on its behalf.

**Purpose.** Timeouts free resources held by calls that will not complete in useful time, and deadlines keep downstream components from working on requests whose caller has already given up.

**What it includes.** Separate timeouts for connecting and for reading; values derived from the dependency’s measured latency, typically slightly above its p99, not from defaults; a timeout budget for the whole user request divided among its calls; deadline propagation in request metadata so that each component can compute the time remaining; cancellation of work when a deadline passes; and alignment between client, gateway, service and database timeouts so that inner timeouts are shorter than outer ones.

**Why it is needed.** Default timeouts in many libraries are minutes or infinite. A single slow dependency then holds threads and connections until the caller is exhausted, which is how cascading failures start (<a href="#sec-fallacies-failure-modes">Section 15.1</a>).

<a id="sec_15_4_2"></a>

### 15.4.2 Retries with Backoff and Jitter

**Definition.** A retry repeats a failed operation in the expectation that the failure was transient. Backoff increases the delay between attempts, and jitter randomizes it.

**Purpose.** Retries hide brief failures, such as a dropped connection or a failover, from users. Backoff and jitter keep retries from overloading the dependency they are meant to help.

**What it includes.** Retrying only operations that are idempotent or carry an idempotency key; retrying only transient errors, such as timeouts, connection failures and explicit “try again” responses, never validation errors; a small maximum number of attempts; exponential backoff with random jitter; honouring retry hints sent by the dependency; a retry budget that limits retries to a fraction of normal traffic; and retrying at one layer only, because retries at every layer multiply (three layers of three attempts make twenty-seven calls).

**Why it is needed.** Retries are the most common cause of retry storms. Used without limits they turn a partial outage into a total one; used with them they absorb most transient failures invisibly.

<a id="sec_15_4_3"></a>

### 15.4.3 Circuit Breakers

**Definition.** A circuit breaker is a component in the caller that tracks failures of calls to a dependency and, after a threshold, fails calls immediately for a period instead of attempting them (Nygard).

**Purpose.** It stops a caller from wasting resources on a dependency that is failing, and gives the dependency time to recover without load.

**What it includes.** Three states: closed, where calls pass and failures are counted; open, where calls fail immediately; and half-open, where a few trial calls test recovery. It also includes thresholds based on failure rate or slow-call rate over a sliding window, a cool-down period before half-open, a fallback for calls rejected while open, metrics and alerts on state changes, and one breaker per dependency or per operation, not one for everything.

**Why it is needed.** Timeouts alone still cost a full timeout per call while a dependency is down. A breaker turns those slow failures into fast ones, which keeps the caller’s own latency and resources under control.

<a id="sec_15_4_4"></a>

### 15.4.4 Fallbacks and Graceful Degradation

**Definition.** A fallback is the behaviour a component adopts when a dependency fails or a breaker is open. Graceful degradation is the design of a system so that losing a non-essential capability reduces function rather than causing failure.

**Purpose.** It keeps the core user journey working when supporting capabilities are unavailable.

**What it includes.** Classification of dependencies into essential, without which the operation cannot proceed, and optional, which enrich it; fallbacks such as cached values, defaults, empty results or a simplified path; asynchronous deferral, where work is queued and completed later; user-interface designs that hide or label missing content (<a href="ch13-front-end-architecture.md#sec-front-end-architecture">Chapter 13</a>); clear limits on how stale a fallback may be; and tests that run the system with each optional dependency disabled.

A call to a language model is an optional dependency in almost every journey, and one of the slowest and least predictable. Its deadline, fallback and kill switch are designed like those of any other optional dependency: the order-support assistant of <a href="ch25-ai-in-software-architecture.md#sec-ai-worked-example">Section 25.6</a> falls back to a standard order-status message with a link to the order page, and a failure exercise that blocked the model provider in pre-production showed the fallback serving every request within the deadline (Section 25.2.2).

**Why it is needed.** A product page that fails because recommendations are unavailable loses a sale for no reason. Deciding fallbacks in advance turns many dependency outages into minor degradations.

**Example.** The web BFF calls Recommendations with a 300-millisecond timeout, no retries and a circuit breaker that opens at a 50 % failure rate over twenty calls; when open, the product page renders without recommendations. Ordering calls Inventory with a 500-millisecond timeout and two retries with jittered backoff, using the reservation identifier as idempotency key. Payment calls the provider with a deadline derived from the order request and never retries a capture without the provider’s idempotency key.

> [!WARNING]
>
> ### Common Pitfall
>
> Retries at every layer. The client, the gateway, the BFF and the service each retry three times, and a single slow database turns one user request into eighty-one queries. Retry at one deliberate layer, with a budget, and fail fast everywhere else.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a caller protects itself from a dependency.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Timeout only | Dependency is reliable and calls are infrequent | Simple; slow failures still cost a full timeout |
> | Timeout and bounded retries | Transient failures are common; operation is idempotent | Hides blips; adds load during outages |
> | Timeout, retries and circuit breaker with fallback | Dependency failures must not affect the caller | Resilient; more configuration and testing |

<a id="sec-bulkheads-backpressure"></a>

## 15.5 Bulkheads, Backpressure and Load Shedding

Protecting a call is not enough when the problem is capacity. A component also needs to keep one workload from starving others, to slow producers that outpace it, and to refuse work it cannot finish. <a href="#fig-15-5">Figure 15.5</a> places the three tactics in a request path.



<a id="fig-15-5"></a>

![Bulkheads, backpressure and load shedding in a component under load](../../assets/diagrams/rendered/ch15-overload.png)

*Figure 15.5: Bulkheads, backpressure and load shedding in a component under load*



<a id="sec_15_5_1"></a>

### 15.5.1 Bulkheads

**Definition.** A bulkhead is a partition of resources, such as thread pools, connection pools, instances or queues, so that the exhaustion of one partition does not affect the others (Nygard).

**Purpose.** It contains the damage of a slow dependency or a noisy workload to the part of the system that uses it.

**What it includes.** Separate connection or thread pools per dependency; separate instance groups or deployments for critical and non-critical traffic, such as checkout and catalogue browsing; separate queues and consumers per message type or tenant; limits on concurrent requests per client; and cell-based designs at larger scale, where each cell serves a subset of customers with its own copy of the stack. Bulkheads trade some efficiency, since partitions cannot borrow idle capacity from each other, for isolation.

**Why it is needed.** Shared pools turn every dependency into a single point of failure. When one slow dependency holds every thread, healthy dependencies become unreachable too.

<a id="sec_15_5_2"></a>

### 15.5.2 Backpressure

**Definition.** Backpressure is a mechanism by which a component that cannot keep up signals its producers to slow down, rather than accepting work it cannot process.

**Purpose.** It keeps queues and memory bounded and makes overload visible at its source.

**What it includes.** Bounded queues and buffers that reject or block when full; pull-based consumption, where consumers request work at the rate they can process it, as in competing consumers on a queue (<a href="ch14-messaging-events.md#sec-messaging-patterns">Section 14.2</a>); flow-control signals in streaming protocols and reactive libraries; responses that tell clients to retry later; and monitoring of queue depth and consumer lag as leading indicators of overload. Asynchronous messaging moves backpressure into the broker, which absorbs bursts but only up to its retention and storage limits.

**Why it is needed.** Unbounded queues hide overload until memory runs out or latency exceeds every timeout, at which point all queued work is wasted. Bounded queues fail early and visibly.

<a id="sec_15_5_3"></a>

### 15.5.3 Load Shedding and Rate Limiting

**Definition.** Load shedding is the deliberate rejection of some requests when a component is near capacity. Rate limiting caps the requests a client or tenant may make in a period.

**Purpose.** Both keep a component serving the work it accepts within its latency objectives, instead of serving all work too slowly to be useful.

**What it includes.** Admission control based on concurrency, queue depth or latency; priorities, so that health checks, checkout and paying customers are shed last and background or batch work first; quick, cheap rejections with clear “try again later” responses; per-client and per-tenant rate limits enforced at the gateway (<a href="ch12-api-design.md#sec-api-security">Section 12.6</a>); rejection of requests whose deadline has already passed; and autoscaling as a complement, not a substitute, because scaling takes minutes and overload takes seconds.

**Why it is needed.** A component at full capacity that accepts every request slows down for everyone, until every request times out and the useful throughput falls to zero. Shedding some load keeps the rest fast.

<a id="sec_15_5_4"></a>

### 15.5.4 Health Checks and Self-Protection

**Definition.** Health checks are endpoints or probes that report whether an instance is alive and whether it is ready to receive traffic. Self-protection is the set of behaviours by which an instance avoids accepting work it cannot handle.

**Purpose.** They let the platform route traffic only to instances that can serve it and restart those that cannot recover.

**What it includes.** A liveness check that reports whether the process should be restarted and does not depend on downstream services; a readiness check that reports whether the instance can serve traffic now, for example after warm-up or while draining; startup checks for slow initialization; graceful shutdown that stops accepting new work and finishes in-flight requests; and care that readiness checks do not all fail together because of one shared dependency, which would remove every instance at once.

**Why it is needed.** Badly designed health checks cause outages: a liveness check that calls the database restarts every instance when the database is slow, turning a brief slowdown into a full outage.

**Example.** The Order service runs separate deployments for the order API and the event consumers, so a backlog of events cannot slow checkout. Its database pool is split between checkout writes and reporting queries. The gateway limits each client to a fixed request rate and returns “try again later” with a retry hint. During a sales peak, the service sheds requests for order history when its p99 latency crosses 800 milliseconds, keeping order placement within its objective.

> [!WARNING]
>
> ### Common Pitfall
>
> Relying on autoscaling to absorb overload. Traffic doubles in thirty seconds, new instances take three minutes to become ready, and in the meantime every instance falls over. Bound queues and shed load first; autoscaling restores capacity afterwards.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a component behaves under overload.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Bulkheads by workload | Workloads differ in criticality or behaviour | Isolation; less efficient use of capacity |
> | Backpressure through bounded queues | Producers can slow down or buffer | Bounded resources; producers must handle rejection |
> | Prioritized load shedding | Some requests matter more than others | Core journeys protected; some users see errors |

<a id="sec-sidecar-ambassador"></a>

## 15.6 Sidecar, Ambassador and Leader Election

Resilience logic can live in application code, in a shared library or in separate processes deployed next to each instance. Distributed-system patterns package these concerns so that they are consistent across components and languages (Burns). <a href="#fig-15-6">Figure 15.6</a> shows the main options.



<a id="fig-15-6"></a>

![Sidecar, ambassador and leader election around application instances](../../assets/diagrams/rendered/ch15-sidecar.png)

*Figure 15.6: Sidecar, ambassador and leader election around application instances*



<a id="sec_15_6_1"></a>

### 15.6.1 Sidecar

**Definition.** A sidecar is a separate process or container deployed alongside each instance of an application, sharing its lifecycle and network, that adds capabilities without changing the application’s code (Burns).

**Purpose.** It moves cross-cutting concerns, such as encryption of traffic, telemetry, configuration reloading and log shipping, out of each service and into a component maintained once.

**What it includes.** A co-located process with access to the application’s network and file system; capabilities such as mutual TLS (<a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a>), metrics and trace export (<a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a>) and certificate rotation; a contract between application and sidecar, typically local network calls or shared files; resource limits and versioning for the sidecar itself; and the service-mesh pattern, where sidecars on every instance form a data plane managed by a central control plane.

**Why it is needed.** Implementing the same cross-cutting concern in every service and every language produces inconsistent behaviour and repeated work. A sidecar implements it once, at the cost of an extra process per instance.

<a id="sec_15_6_2"></a>

### 15.6.2 Ambassador

**Definition.** An ambassador is a sidecar that acts as a proxy for the application’s outbound calls, presenting a simple local endpoint and handling the complexity of reaching remote services (Burns).

**Purpose.** It lets applications call dependencies as if they were local while the ambassador handles discovery, routing, retries, timeouts and circuit breaking.

**What it includes.** A local endpoint per dependency; service discovery and load balancing; retries, timeouts and breakers configured per route (<a href="#sec-timeouts-retries-breakers">Section 15.4</a>); routing for tests and progressive delivery, such as sending a percentage of traffic to a new version (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); sharding a client’s requests across partitions of a dependency; and consistent telemetry for every outbound call. Policies that depend on business semantics, such as which operations are idempotent, still need input from the application team.

**Why it is needed.** Resilience policies coded separately in every client drift apart. An ambassador makes them configuration, applied uniformly and changed without redeploying the application.

<a id="sec_15_6_3"></a>

### 15.6.3 Leader Election

**Definition.** Leader election is a mechanism by which several instances of a component agree that one of them, the leader, performs a task that must not run concurrently, and choose a new leader when the current one fails.

**Purpose.** It provides single-instance behaviour, such as running a scheduler or a relay, while keeping the redundancy of several instances.

**What it includes.** A coordination service or store offering leases with expiry, such as a consensus system or a database with conditional writes; renewal of the lease by the leader; fencing tokens, which increase with each new lease and let downstream systems reject writes from a former leader that still believes it leads (Kleppmann); handling of pauses that outlast the lease (<a href="#sec-fallacies-failure-modes">Section 15.1</a>); and preference for designs that avoid leaders, such as partitioned work or idempotent tasks, when they are possible.

**Why it is needed.** Tasks such as the outbox relay or a nightly reconciliation must run exactly once at a time. Running them on one fixed instance loses availability; running them on all instances duplicates work. Leader election does neither, if fencing is designed in.

<a id="sec_15_6_4"></a>

### 15.6.4 Choosing Where Resilience Lives

**Definition.** Placing resilience is the decision of which concerns are handled in application code, in shared libraries, in sidecars or in the platform.

**Purpose.** It avoids both duplicated logic in every service and generic platform policies that ignore business semantics.

**What it includes.** Application code for decisions that depend on the domain, such as compensations, fallbacks and which operations are safe to retry; libraries for consistent in-process behaviour in a single-language estate; sidecars or a mesh for language-neutral transport concerns such as encryption, telemetry and basic timeouts; platform services for rate limiting, load balancing and health-based routing; and a documented division of responsibility, so that a timeout is not configured in three places with three values. The *Solutions Architecture Handbook* covers platform architecture in its [Chapter 17](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch17-platform-architecture.md).

**Why it is needed.** A service mesh cannot decide whether to refund a payment, and an application should not reimplement mutual TLS. Clear placement keeps each concern where it can be done well.

**Example.** The checkout runs on a platform with a service mesh. Sidecars provide mutual TLS, telemetry and default timeouts for every call; Ordering’s configuration overrides the timeout and retry policy for Inventory. The outbox relay and the nightly payment reconciliation run in Ordering’s instances under leader election through a lease in the database, and each publication batch carries the lease’s fencing token. Compensations, fallbacks and idempotency rules stay in application code.

> [!WARNING]
>
> ### Common Pitfall
>
> Assuming the mesh made services resilient. Default mesh retries now apply to non-idempotent operations, and payments are captured twice. Review mesh policies per route with the owning team, and keep semantic decisions in the application.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where cross-cutting resilience logic lives.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Shared library | One language, few services | In-process and fast; upgrades need redeployment of every service |
> | Sidecar or service mesh | Many services or languages | Uniform and language-neutral; extra processes and platform complexity |
> | Application code | Behaviour depends on domain semantics | Precise; must be designed and tested per service |

<a id="sec-resilience-worked-example"></a>

## 15.7 Worked Example — Making Order Placement Resilient

*In practice:* In the old checkout, placing an order ran a distributed transaction across the order database and the stock database, then called the payment provider synchronously with a 60-second timeout. On a busy day the provider slowed down, threads filled, and the whole storefront became unavailable for forty minutes; afterwards, 212 orders had been charged but not recorded.

**Design.** <a href="#tbl-15-3">Table 15.3</a> records the resilience design of the rebuilt order placement.

<a id="tbl-15-3"></a>



Table 15.3: Resilience design for order placement

| Concern | Decision |
|:---|:---|
| Workflow | Orchestrated saga in Ordering: reserve stock, authorize payment, confirm (pivot), capture, fulfil |
| Ambiguity | `PAYMENT_PENDING` state; status query by idempotency key every five minutes; nightly settlement comparison |
| Messaging | Outbox with change data capture in Ordering; inbox in every consumer |
| Timeouts | Deadline of 3 seconds per order request, propagated; per-call timeouts above dependency p99 |
| Retries | One layer only, in the ambassador, for idempotent calls; jittered backoff and retry budget |
| Breakers | Per dependency; Recommendations and Loyalty optional with fallbacks |
| Isolation | Separate deployments for API and consumers; split database pools |
| Overload | Gateway rate limits; shedding of order history before order placement |
| Single-run tasks | Leader election with fencing tokens for relay and reconciliation |



**Operations.** The design was completed with the operational controls of Sections <a href="#sec_15_2_5">15.2.5</a> and 15.3.5. Each saga step has a timeout and a defined action when it expires, and a dashboard shows saga instances by state and age, with an alert on any instance older than fifteen minutes. The outbox has a lag alert at thirty seconds, scheduled clean-up of published rows and a runbook for relay outages; consumers keep inbox entries for twice the broker’s redelivery window.

**Verification.** Fault-injection tests in a pre-production environment added latency and errors to each dependency in turn and killed instances during saga steps. Every saga reached a completed or compensated state, no payment was captured twice, and checkout p99 stayed under its objective while Recommendations and Loyalty were unavailable. A load test at three times peak traffic shed order history requests and kept order placement within objective.

**Failure scenarios.** The design was reviewed scenario by scenario, and each scenario has a test and an expected result. When the provider times out after charging the card, the order stays in `PAYMENT_PENDING`, the status query by `payment_attempt_id` finds the authorization within five minutes and the order is confirmed; no second charge is attempted. When the outbox relay crashes after publishing a row but before marking it, the row is published again and the inbox of every consumer discards the duplicate. When a payment callback arrives twice or out of order, the attempt’s recorded outcome makes the second delivery a no-operation. When Inventory fails after payment has been authorized, the saga voids the authorization and rejects the order, and the customer is told why. When a message cannot be processed, it reaches the dead-letter channel after five attempts and the on-call engineer is alerted with the runbook for replay.

**Alternatives considered.** The decision record for the workflow kept two alternatives. Choreography of the payment steps through events would have avoided an orchestrator, but the compensations of <a href="#sec-sagas">Section 15.2</a> would have been spread across three components and nobody could have answered “where is this order?” without assembling events. A distributed transaction across the order and stock databases, as in the old design, was rejected because the provider cannot take part in one and because it had caused the forty-minute outage. Synchronous payment inside the order request was kept as a reference for comparison: it is simpler, but it ties the customer’s wait to the provider’s latency and cannot meet the 2-second acknowledgment when the provider degrades.

**Operated processes.** The design created three processes that people must run, and each has an owner. Reconciliation of pending payments is owned by the payment team and has a backlog alert at one hundred orders older than one hour. Dead-letter review is owned by the ordering team, with a target of handling each message within one working day. Saga instances older than fifteen minutes page the ordering team’s on-call engineer. The readiness review before go-live checked that each process had a runbook that someone other than its author had followed.

**Result.** During the next provider slowdown, orders waited in `PAYMENT_PENDING` and were resolved by status queries within minutes; the storefront remained available. Reconciliation has reported no unrecorded charges since the rebuild.

> [!NOTE]
>
> ### Review Checklist — Distributed Workflows and Resilience
>
> - Every remote call has a timeout derived from measured latency, and requests carry deadlines.
> - Ambiguous outcomes are modelled and resolved by idempotent retry, status query or reconciliation.
> - Multi-component operations use sagas with specified compensations and a pivot step.
> - State changes and messages are published through an outbox, and consumers are idempotent.
> - Retries happen at one layer, only for idempotent operations, with backoff, jitter and a budget.
> - Circuit breakers and fallbacks protect callers from optional dependencies.
> - Bulkheads, bounded queues and prioritized load shedding contain overload.
> - Single-run tasks use leader election with fencing, and the placement of resilience logic is documented.
> - Saga instances have durable state, step timeouts and age alerts; outbox lag and table size are monitored.

<a id="sec_15_8"></a>

## 15.8 Chapter Review

<a id="sec_15_8_1"></a>

### 15.8.1 Key Takeaways

- Distributed designs fail through partial failure, ambiguous outcomes and cascades; a timeout does not tell the caller whether the work was done.
- Sagas replace distributed transactions with local transactions and compensations; orchestration keeps the workflow visible, choreography keeps components independent.
- The transactional outbox and inbox solve the dual-write problem, so a state change and its message are never lost or duplicated in effect.
- Every synchronous call needs a timeout within the caller’s deadline, bounded retries with backoff and jitter, and a circuit breaker with a fallback where degradation is acceptable.
- Bulkheads, backpressure and load shedding protect capacity, so that one workload or one slow dependency cannot take the whole component down.
- Resilience logic can live in code, a shared library or a sidecar; place it where it stays consistent across components and languages.

<a id="sec_15_8_2"></a>

### 15.8.2 Review Questions

1.  How should a caller resolve an ambiguous outcome, such as a payment call that timed out after the card may have been charged (<a href="#sec-fallacies-failure-modes">Section 15.1</a>)?
2.  When would you coordinate a workflow by orchestration rather than choreography, and how do pivot steps shape the compensations (<a href="#sec-sagas">Section 15.2</a>)?
3.  What is the dual-write problem, and how do the transactional outbox and change data capture solve it (<a href="#sec-outbox-inbox">Section 15.3</a>)?
4.  Why can retries make an outage worse, and what limits them (<a href="#sec-timeouts-retries-breakers">Section 15.4</a>)?
5.  In <a href="#sec-resilience-worked-example">Section 15.7</a>, what replaced the distributed transaction and the 60-second payment timeout, and which operated processes did the new design create?

<a id="sec_15_9"></a>

## 15.9 Further Reading

<!-- library:further-reading ch15 -->

- Richardson, C. *Microservices Patterns*. Manning, 2019. Sagas, transactional outbox, idempotent consumers and service communication patterns.
- Burns, B. *Designing Distributed Systems*. O’Reilly, 2018. Sidecar, ambassador, adapter, sharding and leader election patterns.
- Nygard, M. T. *Release It! Design and Deploy Production-Ready Software*. Pragmatic Bookshelf, 2nd edition, 2018. Stability patterns and antipatterns, including timeouts, circuit breakers and bulkheads.
- Kleppmann, M. *Designing Data-Intensive Applications*. O’Reilly, 2017. Faults, unreliable clocks, leases and fencing tokens.
- Betsy Beyer, Chris Jones, Jennifer Petoff and Niall Richard Murphy (eds.). *Site Reliability Engineering: How Google Runs Production Systems*. O’Reilly Media, 2016. Handling overload and addressing cascading failures.
- Joshi, U. *Patterns of Distributed Systems*. Addison-Wesley, 2023. Replication, leader election, consensus and clocks as patterns drawn from real systems.
- Temporal Technologies. *Temporal Documentation: Workflows and Activities*. docs.temporal.io.
- Microsoft. *Durable Functions Overview*. Microsoft Learn.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 10](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch10-integration-architecture.md): integration reliability, delivery guarantees and workflows across systems.

---

← [14. Messaging and Event-Driven Design](ch14-messaging-events.md) · [Contents](../../README.md) · [16. Testable Architecture](ch16-testable-architecture.md) →
